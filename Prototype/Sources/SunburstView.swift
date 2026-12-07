import SwiftUI

// MARK: - Pie (sunburst) view
//
// The open folder sits in the centre; each ring is one level deeper. Angles only depend on the
// tree, not on the view size, so resizing the window never re-computes the layout.

struct Arc {
    let node: Node      // for a "rest" arc: the folder whose small items it merges
    let depth: Int      // 1 = first ring
    let a0: Double      // radians, 0 = 12 o'clock, clockwise
    let a1: Double
    let top: Int
    var index = 0       // position among siblings, to shade neighbours apart
    var restCount = 0
    var restBytes: Int64 = 0
    var isRest: Bool { restCount > 0 }
    func same(as o: Arc?) -> Bool { o != nil && o!.node === node && o!.isRest == isRest }
}

enum SunburstLayout {
    static let rings = 4
    static let minAngle = 0.012 // ≈ 0.7°; thinner slices are merged into "N more"

    static func arcs(for root: Node) -> [Arc] {
        var out: [Arc] = []
        func recurse(_ node: Node, _ a0: Double, _ a1: Double, _ depth: Int, _ top: Int) {
            guard depth <= rings, let kids = node.children else { return }
            let total = Double(kids.reduce(Int64(0)) { $0 + max(0, $1.allocated) })
            guard total > 0 else { return }
            let span = a1 - a0
            var a = a0
            var restCount = 0
            var restBytes: Int64 = 0
            for (i, k) in kids.enumerated() where k.allocated > 0 {
                let w = span * Double(k.allocated) / total
                if w < minAngle { restCount += 1; restBytes += k.allocated; continue }
                let t = depth == 1 ? i : top
                out.append(Arc(node: k, depth: depth, a0: a, a1: a + w, top: t, index: i))
                if k.isFolder && !k.isPackage { recurse(k, a, a + w, depth + 1, t) }
                a += w
            }
            if restCount > 0 {
                out.append(Arc(node: node, depth: depth, a0: a, a1: a1, top: top, restCount: restCount, restBytes: restBytes))
            }
        }
        recurse(root, 0, 2 * .pi, 1, 0)
        return out
    }
}

final class ArcCache {
    private var key: (ObjectIdentifier, Int)?
    private(set) var arcs: [Arc] = []
    func arcs(for root: Node, version: Int) -> [Arc] {
        if let k = key, k.0 == root.id, k.1 == version { return arcs }
        arcs = SunburstLayout.arcs(for: root)
        key = (root.id, version)
        return arcs
    }
}

@Observable
final class SunburstHover { var arc: Arc? }

private struct Geometry {
    let center: CGPoint
    let inner: CGFloat
    let ring: CGFloat
    init(_ size: CGSize) {
        center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = max(40, min(size.width, size.height) / 2 - 10)
        inner = radius * 0.3
        ring = (radius - inner) / CGFloat(SunburstLayout.rings)
    }
    func radii(_ depth: Int) -> (CGFloat, CGFloat) {
        (inner + CGFloat(depth - 1) * ring + 1, inner + CGFloat(depth) * ring - 1)
    }
    func path(_ a: Arc, sweep: Double = 1) -> Path {
        let (r0, r1) = radii(a.depth)
        let s = Angle(radians: a.a0 * sweep - .pi / 2)
        let e = Angle(radians: a.a1 * sweep - .pi / 2)
        var p = Path()
        p.addArc(center: center, radius: r1, startAngle: s, endAngle: e, clockwise: false)
        p.addArc(center: center, radius: r0, startAngle: e, endAngle: s, clockwise: true)
        p.closeSubpath()
        return p
    }
}

struct SunburstView: View {
    @Environment(AppModel.self) private var model
    let root: Node
    @State private var cache = ArcCache()
    @State private var hover = SunburstHover()
    @State private var appear = Date()
    @State private var animating = true

    var body: some View {
        GeometryReader { geo in
            let arcs = cache.arcs(for: root, version: model.treeVersion)
            let g = Geometry(geo.size)
            let mode = model.colorMode
            let now = Date().timeIntervalSince1970
            ZStack {
                TimelineView(.animation(paused: !animating)) { tl in
                    let t = min(1, tl.date.timeIntervalSince(appear) / 0.45)
                    let sweep = 1 - pow(1 - t, 3) // ease-out
                    Canvas { ctx, _ in
                        for a in arcs {
                            let p = g.path(a, sweep: sweep)
                            ctx.fill(p, with: .color(color(a, mode, now)))
                            ctx.stroke(p, with: .color(Flat.fill), lineWidth: 1.5) // thin gaps between slices
                        }
                    }
                }
                HoverRing(arcs: arcs, hover: hover, geometry: g)
                CenterLabel(root: root, hover: hover, diameter: g.inner * 2 - 16)
                    .position(g.center)
                    .allowsHitTesting(false)
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let p):
                    let hit = hitTest(p, arcs, g)
                    if !(hit?.same(as: hover.arc) ?? (hover.arc == nil)) { hover.arc = hit }
                case .ended:
                    if hover.arc != nil { hover.arc = nil }
                }
            }
            .onTapGesture(coordinateSpace: .local) { p in
                if hypot(p.x - g.center.x, p.y - g.center.y) < g.inner { model.goUp(); return }
                guard let a = hitTest(p, arcs, g) else { return }
                if a.isRest { if a.node !== root { model.open(a.node) } }
                else if a.node.isFolder && !a.node.isPackage { model.open(a.node) }
                else { model.selected = a.node }
            }
            .contextMenu { if let a = hover.arc, !a.isRest { NodeMenu(node: a.node) } }
            .onChange(of: root.id) { restartAnimation() }
            .onAppear { restartAnimation() }
        }
    }

    private func restartAnimation() {
        hover.arc = nil
        appear = Date()
        animating = true
        Task { try? await Task.sleep(for: .milliseconds(500)); animating = false }
    }

    private func color(_ a: Arc, _ mode: TreemapColorMode, _ now: Double) -> Color {
        if a.isRest { return Color.white.opacity(0.10) }
        if mode == .type && a.node.isFolder {
            // Folders take the colour of their top-level branch, lighter further out.
            let base = TreemapPalette.hierarchy[a.top % TreemapPalette.hierarchy.count]
            let shade = a.depth == 1 ? 0 : Double(a.index % 3) * 0.08
            return base.opacity(max(0.4, 0.95 - Double(a.depth - 1) * 0.14 - shade))
        }
        let tile = Tile(node: a.node, rect: .zero, depth: a.depth, isFrame: false, top: a.top)
        return TreemapPalette.color(for: tile, mode: mode, now: now)
    }

    private func hitTest(_ p: CGPoint, _ arcs: [Arc], _ g: Geometry) -> Arc? {
        let dx = p.x - g.center.x, dy = p.y - g.center.y
        let r = hypot(dx, dy)
        guard r >= g.inner else { return nil }
        let depth = Int((r - g.inner) / g.ring) + 1
        guard depth <= SunburstLayout.rings else { return nil }
        var ang = atan2(Double(dy), Double(dx)) + .pi / 2
        if ang < 0 { ang += 2 * .pi }
        return arcs.first { $0.depth == depth && ang >= $0.a0 && ang < $0.a1 }
    }
}

private struct HoverRing: View {
    @Environment(AppModel.self) private var model
    let arcs: [Arc]
    let hover: SunburstHover
    let geometry: Geometry

    var body: some View {
        Canvas { ctx, _ in
            for a in arcs {
                let sel = !a.isRest && a.node === model.selected
                guard sel || a.same(as: hover.arc) else { continue }
                let p = geometry.path(a)
                if !sel { ctx.fill(p, with: .color(.white.opacity(0.18))) }
                ctx.stroke(p, with: .color(Flat.ink.opacity(sel ? 1 : 0.8)), lineWidth: sel ? 2.5 : 1.5)
            }
        }
        .allowsHitTesting(false)
    }
}

private struct CenterLabel: View {
    @Environment(AppModel.self) private var model
    let root: Node
    let hover: SunburstHover
    let diameter: CGFloat

    var body: some View {
        let a = hover.arc
        let title = a.map { $0.isRest ? String(localized: "\($0.restCount) more") : $0.node.name }
            ?? (root.parent == nil ? model.targetTitle : root.displayName)
        let size = a.map { Fmt.bytes($0.isRest ? $0.restBytes : $0.node.allocated) } ?? Fmt.bytes(root.allocated)
        VStack(spacing: 4) {
            Text(title).font(.system(size: 14, weight: .medium)).foregroundStyle(.secondary)
                .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
            Text(size).font(.system(size: 24, weight: .semibold)).monospacedDigit().foregroundStyle(Flat.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
            if a == nil && root.parent != nil {
                Text("Click to go back").font(.system(size: 11)).foregroundStyle(.tertiary)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .frame(width: max(60, diameter))
        .padding(8)
        .background(Circle().fill(Flat.content).frame(width: diameter + 16, height: diameter + 16))
    }
}
