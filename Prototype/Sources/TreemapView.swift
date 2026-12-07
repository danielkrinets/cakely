import SwiftUI

// MARK: - Layout
//
// Readability rules (the treemap is a map, not a dump of every file):
// - At most two levels: the children of the open folder, and inside big folders their children.
// - A block is drawn only if it is big enough to see and point at (minimum ~46×46 pt, no side under 36 pt).
//   Everything smaller in a folder is merged into one "N more" block, so there are no
//   invisible specks and no empty holes where tiny files used to be.

struct Tile {
    let node: Node      // the item; for a "rest" block, the folder whose small items it merges
    let rect: CGRect
    let depth: Int
    let isFrame: Bool   // folder drawn as a container with nested children
    let top: Int        // index of the top-level block, for "by folders" colouring
    var chain: [Node] = []  // frame only: single-child folders skipped inside it (rust › target › release)
    var restCount = 0   // > 0: this block merges `restCount` small items worth `restBytes`
    var restBytes: Int64 = 0

    var isRest: Bool { restCount > 0 }
    func same(as other: Tile?) -> Bool { other != nil && other!.node === node && other!.isRest == isRest }
}

enum TreemapLayout {
    static let minSide: CGFloat = 46
    static let maxBlocksPerFolder = 80

    /// Squarified treemap (Bruls, Huizing, van Wijk) for weights sorted largest first.
    static func squarify(_ weights: [Double], in rect: CGRect) -> [CGRect] {
        let total = weights.reduce(0, +)
        guard total > 0, rect.width > 1, rect.height > 1 else { return [] }
        let scale = Double(rect.width * rect.height) / total
        let areas = weights.map { $0 * scale }
        var result: [CGRect] = []
        var r = rect
        var row: [Double] = []
        var i = 0

        func worst(_ row: [Double], _ side: Double) -> Double {
            let s = row.reduce(0, +)
            guard let mx = row.max(), let mn = row.min(), s > 0, mn > 0 else { return .infinity }
            return max(side * side * mx / (s * s), (s * s) / (side * side * mn))
        }

        func place(_ row: [Double]) {
            let s = row.reduce(0, +)
            if r.width >= r.height {
                let w = s / Double(r.height)
                var y = Double(r.minY)
                for a in row {
                    let h = a / w
                    result.append(CGRect(x: Double(r.minX), y: y, width: w, height: h))
                    y += h
                }
                r = CGRect(x: r.minX + w, y: r.minY, width: max(0, r.width - w), height: r.height)
            } else {
                let h = s / Double(r.width)
                var x = Double(r.minX)
                for a in row {
                    let w = a / h
                    result.append(CGRect(x: x, y: Double(r.minY), width: w, height: h))
                    x += w
                }
                r = CGRect(x: r.minX, y: r.minY + h, width: r.width, height: max(0, r.height - h))
            }
        }

        while i < areas.count {
            let side = Double(min(r.width, r.height))
            if row.isEmpty || worst(row + [areas[i]], side) <= worst(row, side) {
                row.append(areas[i]); i += 1
            } else {
                place(row); row = []
            }
        }
        if !row.isEmpty { place(row) }
        return result
    }

    static func tiles(for root: Node, in rect: CGRect, maxDepth: Int = 3) -> [Tile] {
        var out: [Tile] = []

        func recurse(_ node: Node, _ rect: CGRect, _ depth: Int, _ top: Int) {
            let kids = (node.children ?? []).filter { $0.allocated > 0 }.sorted { $0.allocated > $1.allocated }
            let total = Double(kids.reduce(Int64(0)) { $0 + $1.allocated })
            guard total > 0 else { return }
            let area = Double(rect.width * rect.height)
            let minArea = Double(minSide * minSide)

            var shown: [Node] = []
            var restCount = 0
            var restBytes: Int64 = 0
            for k in kids {
                if shown.count < maxBlocksPerFolder, Double(k.allocated) / total * area >= minArea {
                    shown.append(k)
                } else {
                    restCount += 1; restBytes += k.allocated
                }
            }
            // A lone leftover does not need a "rest" block: show it as itself.
            if restCount == 1, let last = kids.last { shown.append(last); restCount = 0; restBytes = 0 }

            // Enough area is not enough: squarify can still cut thin slivers next to a big block.
            // Anything narrower than a comfortable target joins the "rest" block; re-layout until stable.
            var rects: [CGRect] = []
            for _ in 0..<6 {
                var weights = shown.map { Double($0.allocated) }
                if restCount > 0 { weights.append(Double(restBytes)) }
                rects = squarify(weights, in: rect)
                guard let firstThin = rects.prefix(shown.count).firstIndex(where: { min($0.width, $0.height) < 36 }) else { break }
                // Kids are sorted, so everything from the first thin block on is at most as big.
                let moved = shown[firstThin...]
                restCount += moved.count
                restBytes += moved.reduce(Int64(0)) { $0 + $1.allocated }
                shown.removeSubrange(firstThin...)
            }

            for (i, r) in rects.enumerated() {
                guard r.width >= 1, r.height >= 1 else { continue }
                let t = depth == 0 ? i : top
                if i >= shown.count {
                    out.append(Tile(node: node, rect: r, depth: depth, isFrame: false, top: t,
                                    restCount: restCount, restBytes: restBytes))
                    continue
                }
                let n = shown[i]
                let canNest = n.isFolder && !n.isPackage && !(n.children ?? []).isEmpty
                    && depth < maxDepth && r.width >= 150 && r.height >= 110
                let chain = canNest ? dominantChain(from: n) : []
                out.append(Tile(node: n, rect: r, depth: depth, isFrame: canNest, top: t, chain: chain))
                if canNest {
                    let inner = CGRect(x: r.minX + 5, y: r.minY + 28, width: r.width - 10, height: r.height - 33)
                    recurse(chain.last ?? n, inner, depth + 1, t)
                }
            }
        }

        recurse(root, rect, 0, 0)
        return out
    }

    /// Folders like rust/target/release/deps, where one subfolder holds nearly everything,
    /// would otherwise show as one huge useless block. Walk down such chains and show what is inside.
    static func dominantChain(from n: Node) -> [Node] {
        var chain: [Node] = []
        var cur = n
        while chain.count < 8,
              let big = cur.children?.max(by: { $0.allocated < $1.allocated }),
              big.isFolder, !big.isPackage, !(big.children ?? []).isEmpty,
              Double(big.allocated) >= Double(cur.allocated) * 0.85 {
            chain.append(big); cur = big
        }
        return chain
    }
}

// MARK: - Colors

enum TreemapPalette {
    static let hierarchy: [Color] = [
        Color(red: 0.30, green: 0.58, blue: 0.92), Color(red: 0.32, green: 0.72, blue: 0.62),
        Color(red: 0.95, green: 0.62, blue: 0.29), Color(red: 0.75, green: 0.45, blue: 0.85),
        Color(red: 0.86, green: 0.36, blue: 0.40), Color(red: 0.45, green: 0.52, blue: 0.95),
        Color(red: 0.62, green: 0.50, blue: 0.38), Color(red: 0.40, green: 0.70, blue: 0.85),
    ]

    static func color(for t: Tile, mode: TreemapColorMode, now: Double) -> Color {
        let n = t.node
        if t.isRest { return Color.white.opacity(0.10) }
        switch mode {
        case .type:
            return n.isFolder && n.category == .other ? Flat.bar.opacity(0.6) : n.category.color.opacity(0.92)
        case .hierarchy:
            return hierarchy[t.top % hierarchy.count].opacity(0.85)
        case .age:
            let days = (now - n.modifiedTime) / 86_400
            let k = min(1, max(0, days / 730))
            return Color(hue: 0.38 - 0.33 * k, saturation: 0.55 - 0.35 * k, brightness: 0.82 - 0.1 * k)
        case .size:
            let k = min(1, max(0, (log10(Double(max(n.allocated, 1))) - 4) / 6))
            return Color(hue: 0.6, saturation: 0.25 + 0.55 * k, brightness: 0.95 - 0.35 * k)
        }
    }
}

// MARK: - View

@Observable
final class TreemapHover {
    var tile: Tile?
    var location: CGPoint = .zero
}

/// Layout is cached per (folder, size, tree version); hover never triggers re-layout.
final class TileCache {
    private var key: (ObjectIdentifier, CGSize, Int)?
    private(set) var tiles: [Tile] = []

    func tiles(for root: Node, size: CGSize, version: Int, live: Bool = false) -> [Tile] {
        if let k = key, k.0 == root.id, k.1 == size, k.2 == version { return tiles }
        // While the split is dragged, stretch the existing layout (cheap) instead of re-squarifying
        // every frame; the real layout is rebuilt once the drag ends.
        if live, let k = key, k.0 == root.id, k.2 == version, k.1.width > 0, k.1.height > 0 {
            let sx = size.width / k.1.width, sy = size.height / k.1.height
            return tiles.map { t in
                var c = Tile(node: t.node, rect: CGRect(x: t.rect.minX * sx, y: t.rect.minY * sy,
                                                       width: t.rect.width * sx, height: t.rect.height * sy),
                             depth: t.depth, isFrame: t.isFrame, top: t.top, chain: t.chain)
                c.restCount = t.restCount; c.restBytes = t.restBytes
                return c
            }
        }
        tiles = TreemapLayout.tiles(for: root, in: CGRect(origin: .zero, size: size))
        key = (root.id, size, version)
        return tiles
    }
}

struct TreemapView: View {
    @Environment(AppModel.self) private var model
    let root: Node
    @State private var hover = TreemapHover()
    @State private var cache = TileCache()

    var body: some View {
        GeometryReader { geo in
            let tiles = cache.tiles(for: root, size: geo.size, version: model.treeVersion, live: model.isResizingSplit)
            let mode = model.colorMode
            let now = Date().timeIntervalSince1970
            ZStack(alignment: .topLeading) {
                Canvas { ctx, _ in
                    for t in tiles { draw(t, in: &ctx, mode: mode, now: now) }
                }
                HighlightLayer(tiles: tiles, hover: hover)
                TooltipLayer(hover: hover, size: geo.size)
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let p):
                    hover.location = p
                    updateHover(at: p, tiles)
                case .ended:
                    if hover.tile != nil { hover.tile = nil }
                }
            }
            .onChange(of: root.id) { hover.tile = nil }
            .onChange(of: model.treeVersion) { hover.tile = nil }
            // One click does the obvious thing: folders open, files get selected.
            .onTapGesture(coordinateSpace: .local) { p in
                guard let t = hitTile(p, tiles) else { return }
                if t.isRest {
                    if t.node !== root { model.open(t.node) }
                } else if t.node.isFolder && !t.node.isPackage {
                    // A frame titled "rust › target › release › deps" opens the folder whose content it shows.
                    model.open(t.chain.last ?? t.node)
                } else {
                    model.selected = t.node
                }
            }
            .contextMenu { HoverMenu(hover: hover) }
        }
    }

    private func draw(_ t: Tile, in ctx: inout GraphicsContext, mode: TreemapColorMode, now: Double) {
        let r = t.rect.insetBy(dx: 1.5, dy: 1.5)
        guard r.width > 0.5, r.height > 0.5 else { return }
        let path = Path(roundedRect: r, cornerRadius: min(t.isFrame ? 12 : 8, r.width / 3, r.height / 3), style: .continuous)

        if t.isFrame {
            ctx.fill(path, with: .color(Color.white.opacity(0.045)))
            let names = ([t.node] + t.chain).map(\.name).joined(separator: " › ")
            ctx.draw(label("\(names)  ·  \(Fmt.bytes(t.node.allocated))", 13, .semibold, Flat.ink.opacity(0.85)),
                     in: CGRect(x: r.minX + 10, y: r.minY + 6, width: r.width - 20, height: 17))
            return
        }

        ctx.fill(path, with: .color(TreemapPalette.color(for: t, mode: mode, now: now)))
        let title = t.isRest ? String(localized: "\(t.restCount) more") : t.node.name
        let size = Fmt.bytes(t.isRest ? t.restBytes : t.node.allocated)
        let ink: Color = t.isRest ? Flat.ink.opacity(0.75) : .white

        if r.width > 64, r.height > 44 {
            ctx.draw(label(title, 13, .medium, ink), in: CGRect(x: r.minX + 9, y: r.minY + 7, width: r.width - 18, height: 17))
            ctx.draw(label(size, 12, .regular, ink.opacity(0.85)), in: CGRect(x: r.minX + 9, y: r.minY + 25, width: r.width - 18, height: 16))
        } else if r.width > 40, r.height > 22 {
            ctx.draw(label(t.isRest ? title : size, 11.5, .medium, ink),
                     in: CGRect(x: r.minX + 6, y: r.midY - 7, width: r.width - 12, height: 15))
        }
    }

    private func label(_ s: String, _ size: CGFloat, _ weight: Font.Weight, _ color: Color) -> Text {
        Text(s).font(.system(size: size, weight: weight)).foregroundStyle(color)
    }

    private func hitTile(_ p: CGPoint, _ tiles: [Tile]) -> Tile? {
        // Nested blocks come after their frame, so search from the end.
        tiles.last(where: { $0.rect.contains(p) })
    }

    /// Hover is "sticky": crossing the thin gaps and padding between blocks would otherwise hit
    /// the enclosing folder for a moment and make it flash.
    private func updateHover(at p: CGPoint, _ tiles: [Tile]) {
        let hit = hitTile(p, tiles)
        if let cur = hover.tile, !cur.same(as: hit), cur.rect.insetBy(dx: -5, dy: -5).contains(p) {
            if hit == nil || (hit!.isFrame && isAncestor(hit!.node, of: cur.node)) { return }
        }
        if let hit, hit.same(as: hover.tile) { return }
        if hit == nil && hover.tile == nil { return }
        hover.tile = hit
    }

    private func isAncestor(_ a: Node, of n: Node) -> Bool {
        var p: Node? = n
        while let x = p { if x === a { return true }; p = x.parent }
        return false
    }
}

private struct HighlightLayer: View {
    @Environment(AppModel.self) private var model
    let tiles: [Tile]
    let hover: TreemapHover

    var body: some View {
        Canvas { ctx, _ in
            for t in tiles {
                let isSelected = !t.isRest && t.node === model.selected
                let isHover = t.same(as: hover.tile)
                guard isSelected || isHover else { continue }
                let r = t.rect.insetBy(dx: 1.5, dy: 1.5)
                let path = Path(roundedRect: r, cornerRadius: min(t.isFrame ? 12 : 8, r.width / 3, r.height / 3), style: .continuous)
                if isSelected {
                    ctx.stroke(path, with: .color(Flat.ink), lineWidth: 2.5)
                } else if t.isFrame {
                    ctx.stroke(path, with: .color(Flat.ink.opacity(0.6)), lineWidth: 1.5)
                } else {
                    ctx.fill(path, with: .color(.white.opacity(0.16)))
                    ctx.stroke(path, with: .color(Flat.ink.opacity(0.75)), lineWidth: 1.5)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// Reads hover in its own body so pointer moves never re-render the treemap itself.
private struct HoverMenu: View {
    let hover: TreemapHover
    var body: some View {
        if let t = hover.tile, !t.isRest { NodeMenu(node: t.node) }
    }
}

private struct TooltipLayer: View {
    let hover: TreemapHover
    let size: CGSize
    @State private var tipSize = CGSize(width: 300, height: 110)
    private let gap: CGFloat = 16

    /// Below-right of the pointer; flips to the left / above near the edges so it never covers the cursor.
    private var origin: CGPoint {
        let p = hover.location
        var x = p.x + gap
        if x + tipSize.width > size.width { x = p.x - gap - tipSize.width }
        var y = p.y + gap
        if y + tipSize.height > size.height { y = p.y - gap - tipSize.height }
        return CGPoint(x: max(4, x), y: max(4, y))
    }

    var body: some View {
        if let t = hover.tile {
            content(t)
                .padding(12)
                .frame(width: 300, alignment: .leading)
                .background(Flat.content, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Flat.line))
                .onGeometryChange(for: CGSize.self) { $0.size } action: { tipSize = $0 }
                .offset(x: origin.x, y: origin.y)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder private func content(_ t: Tile) -> some View {
        let node = t.node
        VStack(alignment: .leading, spacing: 5) {
            if t.isRest {
                Text("\(t.restCount) more small items")
                    .font(.system(size: 15, weight: .semibold))
                Text("\(Fmt.bytes(t.restBytes)) in “\(node.displayName)”")
                    .font(.system(size: 13)).foregroundStyle(.secondary)
                Text(t.depth == 0 ? String(localized: "They’re in the list above") : String(localized: "Click to open the folder"))
                    .font(.system(size: 13)).foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    Image(systemName: node.symbol).foregroundStyle(node.kind == .folder ? Flat.bar : node.category.color)
                    Text(node.name).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                }
                HStack(spacing: 10) {
                    Text(Fmt.bytes(node.allocated)).fontWeight(.semibold).foregroundStyle(Flat.ink)
                    Text("\(Fmt.percent(node.fractionOfParent)) of “\(node.parent?.displayName ?? "")”").lineLimit(1)
                }
                .font(.system(size: 13)).foregroundStyle(.secondary)
                Text(node.isFolder && !node.isPackage ? String(localized: "Click to open") : node.typeDescription)
                    .font(.system(size: 13)).foregroundStyle(.secondary)
            }
        }
    }
}
