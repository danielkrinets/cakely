import SwiftUI

/// Folders on top, blocks (treemap) below, status line at the bottom.
/// The border between the list and the blocks can be dragged.
struct AnalysisView: View {
    @Environment(AppModel.self) private var model
    @AppStorage("listFraction") private var listFraction = 0.42
    @State private var dragStart: Double?

    var body: some View {
        if let current = model.current {
            VStack(spacing: 0) {
                PathBar(current: current)
                GeometryReader { g in
                    let total = max(1, g.size.height)
                    let listHeight = min(total - 160, max(150, total * listFraction))
                    VStack(spacing: 0) {
                        FolderList(current: current)
                            .frame(height: listHeight)
                        SplitHandle()
                            .gesture(DragGesture(minimumDistance: 1)
                                .onChanged { v in
                                    if !model.isResizingSplit { model.isResizingSplit = true }
                                    let start = dragStart ?? listFraction
                                    dragStart = start
                                    listFraction = min(0.8, max(0.15, start + v.translation.height / total))
                                }
                                .onEnded { _ in dragStart = nil; model.isResizingSplit = false })
                        Group {
                            switch model.chartStyle {
                            case .blocks: TreemapView(root: current)
                            case .pie: SunburstView(root: current)
                            }
                        }
                            .padding(6)
                            .background(Flat.fill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                }
                .padding(.horizontal, 20)
                StatusLine(current: current)
            }
        }
    }
}

private struct SplitHandle: View {
    @State private var hover = false
    var body: some View {
        Capsule()
            .fill(hover ? Flat.ink.opacity(0.35) : Flat.ink.opacity(0.12))
            .frame(width: 44, height: 4)
            .frame(maxWidth: .infinity)
            .frame(height: 14)
            .contentShape(Rectangle())
            .onHover { h in
                hover = h
                if h { NSCursor.resizeUpDown.push() } else { NSCursor.pop() }
            }
            .help("Drag to change the list height")
    }
}

// MARK: - Folder list (custom rows: soft grey selection instead of system blue)
//
// Works like the blocks: one click on a folder opens it, one click on a file selects it.
// The arrow shows a folder's contents in place. Keyboard: ↑↓ move, ↩ or → open, ← or ⌫ go up.
// Hovering a row shows its two everyday actions: show in Finder and move to Trash.

private enum SortKey { case name, size, files, modified }

struct FolderList: View {
    @Environment(AppModel.self) private var model
    let current: Node
    @State private var expanded: Set<ObjectIdentifier> = []
    @State private var key: SortKey = .size
    @State private var ascending = false
    @FocusState private var focused: Bool

    private func sorted(_ nodes: [Node]) -> [Node] {
        if key == .size && !ascending { return nodes } // already largest first
        let s: [Node]
        switch key {
        case .name: s = nodes.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .size: s = nodes.sorted { $0.allocated < $1.allocated }
        case .files: s = nodes.sorted { $0.fileCount < $1.fileCount }
        case .modified: s = nodes.sorted { $0.modifiedTime < $1.modifiedTime }
        }
        return ascending ? s : s.reversed()
    }

    private var rows: [(Node, Int)] {
        _ = model.treeVersion
        var out: [(Node, Int)] = []
        func walk(_ nodes: [Node], _ depth: Int) {
            for n in sorted(nodes) {
                out.append((n, depth))
                if expanded.contains(n.id), let kids = n.children { walk(kids, depth + 1) }
            }
        }
        walk(current.children ?? [], 0)
        return out
    }

    var body: some View {
        let rows = rows
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                header("Name", .name).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 26)
                header("Size", .size).frame(width: 230, alignment: .trailing)
                header("Files", .files).frame(width: 100, alignment: .trailing)
                header("Modified", .modified).frame(width: 140, alignment: .trailing)
            }
            .font(.system(size: 13))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .frame(height: 32)

            if rows.isEmpty {
                Text("This folder is empty").font(.system(size: 15)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            if current.parent != nil { UpRow() }
                            ForEach(rows, id: \.0.id) { n, depth in
                                FolderRow(node: n, depth: depth, expanded: expanded.contains(n.id),
                                          maxInLevel: n.parent?.children?.first?.allocated ?? n.allocated) {
                                    toggle(n)
                                }
                                .id(n.id)
                            }
                        }
                        .padding(.bottom, 8)
                    }
                    // Selecting a block below scrolls its row into view.
                    .onChange(of: model.selected?.id) { _, id in
                        guard let id, rows.contains(where: { $0.0.id == id }) else { return }
                        withAnimation(.easeOut(duration: 0.2)) { proxy.scrollTo(id) }
                    }
                    // A newly opened folder starts at the top of its list.
                    .onChange(of: current.id) { _, _ in
                        if let first = rows.first?.0.id { proxy.scrollTo(first, anchor: .bottom) }
                    }
                }
            }
        }
        .focusable()
        .focused($focused)
        .focusEffectDisabled()
        .onKeyPress(.downArrow) { move(1, rows); return .handled }
        .onKeyPress(.upArrow) { move(-1, rows); return .handled }
        .onKeyPress(.return) { openSelected(); return .handled }
        .onKeyPress(.rightArrow) { openSelected(); return .handled }
        .onKeyPress(.leftArrow) { model.goUp(); return .handled }
        .onKeyPress(.delete) { model.goUp(); return .handled }
        .onTapGesture { focused = true }
        .onAppear { focused = true }
        .onChange(of: current.id) { _, _ in expanded = []; focused = true }
    }

    private func toggle(_ n: Node) {
        if expanded.contains(n.id) { expanded.remove(n.id) } else { expanded.insert(n.id) }
    }

    private func move(_ step: Int, _ rows: [(Node, Int)]) {
        guard !rows.isEmpty else { return }
        let i = rows.firstIndex { $0.0 === model.selected }
        let next = i.map { min(rows.count - 1, max(0, $0 + step)) } ?? (step > 0 ? 0 : rows.count - 1)
        model.selected = rows[next].0
    }

    private func openSelected() {
        guard let n = model.selected, n.parent != nil else { return }
        if n.isFolder { model.open(n) }
    }

    private func header(_ title: LocalizedStringKey, _ k: SortKey) -> some View {
        Button {
            if key == k { ascending.toggle() } else { key = k; ascending = k == .name }
        } label: {
            HStack(spacing: 4) {
                Text(title)
                if key == k {
                    Image(systemName: ascending ? "chevron.up" : "chevron.down").font(.system(size: 10, weight: .semibold))
                }
            }
            .fontWeight(key == k ? .medium : .regular)
            .foregroundStyle(key == k ? Flat.ink : .secondary)
            .padding(.horizontal, 8)
            .frame(height: 26)
            .hoverable()
        }
        .buttonStyle(.plain)
        .help("Sort by this column")
    }
}

/// "Back to the parent folder" as the first row, like in Finder's column view.
private struct UpRow: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.turn.left.up").font(.system(size: 13, weight: .medium))
                .frame(width: 24, height: 24)
            Text("Back to “\(model.current?.parent?.parent == nil ? model.targetTitle : model.current?.parent?.displayName ?? "")”")
                .font(.system(size: 15))
            Spacer()
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 10)
        .frame(height: 38)
        .hoverable(radius: 14)
        .onTapGesture { model.goUp() }
        .help("Up one level (←)")
    }
}

private struct FolderRow: View {
    @Environment(AppModel.self) private var model
    let node: Node
    let depth: Int
    let expanded: Bool
    let maxInLevel: Int64
    let toggle: () -> Void
    @State private var hover = false

    private var opensOnClick: Bool { node.isFolder && !node.isPackage }

    var body: some View {
        let selected = model.selected === node
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                if node.isFolder && !(node.children ?? []).isEmpty {
                    Button(action: toggle) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .rotationEffect(.degrees(expanded ? 90 : 0))
                            .foregroundStyle(.secondary)
                            .frame(width: 24, height: 24)
                            .hoverable(radius: 8)
                    }
                    .buttonStyle(.plain)
                    .help(expanded ? String(localized: "Collapse") : String(localized: "Show contents here"))
                } else {
                    Color.clear.frame(width: 24, height: 24)
                }
                Image(systemName: node.symbol)
                    .font(.system(size: 16))
                    .foregroundStyle(node.kind == .folder ? AnyShapeStyle(Flat.bar) : AnyShapeStyle(node.category.color))
                    .frame(width: 20)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(node.name).font(.system(size: 15)).lineLimit(1).truncationMode(.middle)
                        badge
                    }
                    if let peek = insidePreview {
                        Text(peek).font(.system(size: 12)).foregroundStyle(.tertiary).lineLimit(1)
                    }
                }
            }
            .padding(.leading, CGFloat(depth) * 22)
            .frame(maxWidth: .infinity, alignment: .leading)

            // Size and its bar together: the bar is relative to the biggest item next to it,
            // so the difference between neighbours is easy to see.
            HStack(spacing: 10) {
                SoftBar(fraction: maxInLevel > 0 ? Double(node.allocated) / Double(maxInLevel) : 0, height: 6)
                    .frame(width: 90)
                    .help("\(Fmt.percent(node.fractionOfParent)) of “\(node.parent?.displayName ?? "")”")
                Text(Fmt.bytes(node.allocated)).font(.system(size: 15, weight: .medium)).monospacedDigit()
                    .frame(width: 92, alignment: .trailing)
            }
            .padding(.horizontal, 8)
            .frame(width: 230, alignment: .trailing)

            Text(node.isFolder ? Fmt.count(Int(node.fileCount)) : "—").font(.system(size: 14)).foregroundStyle(.secondary)
                .monospacedDigit().padding(.horizontal, 8).frame(width: 100, alignment: .trailing)

            ZStack(alignment: .trailing) {
                Text(Fmt.shortDate(node.modified)).font(.system(size: 14)).foregroundStyle(.secondary)
                    .lineLimit(1).monospacedDigit().padding(.horizontal, 8)
                    .opacity(hover ? 0 : 1)
                if hover { actions }
            }
            .frame(width: 140, alignment: .trailing)
        }
        .padding(.horizontal, 10)
        .frame(height: insidePreview == nil ? 42 : 50)
        .hoverable(selected: selected, radius: 14)
        .onHover { hover = $0 }
        .onTapGesture {
            if opensOnClick { model.open(node) } else { model.selected = node }
        }
        .contextMenu { NodeMenu(node: node) }
        .help(opensOnClick ? String(localized: "Click to open") : "")
    }

    /// The biggest things inside a folder, so you can see what is in it without opening it
    /// (e.g. "Application Support" → "Google 4.1 GB · Code 2 GB · Slack 900 MB").
    private var insidePreview: String? {
        guard node.isFolder, !expanded, let kids = node.children, !kids.isEmpty else { return nil }
        let top = kids.prefix(3).filter { $0.allocated > 0 }
        guard !top.isEmpty else { return nil }
        var s = top.map { "\($0.name) \(Fmt.bytes($0.allocated))" }.joined(separator: "  ·  ")
        if kids.count > top.count { s += "  ·  " + String(localized: "\(kids.count - top.count) more") }
        return s
    }

    @ViewBuilder private var badge: some View {
        if node.isRestricted {
            Image(systemName: "lock").font(.system(size: 11)).foregroundStyle(.secondary)
                .help("Protected by macOS. Can’t be changed.")
        } else if node.flags.contains(.denied) {
            Image(systemName: "eye.slash").font(.system(size: 11)).foregroundStyle(.orange)
                .help("No access: this folder’s size wasn’t counted.")
        } else if node.flags.contains(.hardLink) {
            Image(systemName: "link").font(.system(size: 11)).foregroundStyle(.secondary)
                .help("Another link to a file that’s already counted — it doesn’t take up extra space.")
        } else if node.flags.contains(.dataless) {
            Image(systemName: "icloud").font(.system(size: 11)).foregroundStyle(.secondary)
                .help("This file is in iCloud and isn’t downloaded to this Mac.")
        }
    }

    private var actions: some View {
        HStack(spacing: 4) {
            rowButton("magnifyingglass", "Show in Finder") { model.reveal([node]) }
            if !node.isRestricted {
                rowButton("trash", "Move to Trash…") { model.requestTrash([node]) }
            }
        }
        .padding(.trailing, 4)
    }

    private func rowButton(_ symbol: String, _ help: LocalizedStringKey, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13, weight: .medium))
                .foregroundStyle(Flat.ink.opacity(0.8))
                .frame(width: 32, height: 30)
                .background(Flat.fill, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .hoverable(radius: 9)
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

/// Same actions for a row and a treemap block.
struct NodeMenu: View {
    @Environment(AppModel.self) private var model
    let node: Node

    var body: some View {
        Button(node.isFolder ? String(localized: "Open Folder") : String(localized: "Open")) { model.open(node) }
        Button("Show in Finder") { model.reveal([node]) }
        Button("Copy Path") { model.copyPath([node]) }
        Divider()
        Button("Move to Trash…") { model.requestTrash([node]) }
        .disabled(node.parent == nil)
    }
}

// MARK: - Path and status

struct PathBar: View {
    @Environment(AppModel.self) private var model
    let current: Node

    var body: some View {
        HStack(spacing: 4) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(Array(current.ancestry.enumerated()), id: \.element.id) { i, n in
                        if i > 0 {
                            Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(.tertiary)
                        }
                        let isCurrent = n === current
                        Button { model.open(n) } label: {
                            Text(i == 0 ? model.targetTitle : n.displayName)
                                .foregroundStyle(isCurrent ? Flat.ink : .secondary)
                                .fontWeight(isCurrent ? .medium : .regular)
                                .padding(.horizontal, 12)
                                .frame(height: 32)
                                .hoverable(selected: isCurrent)
                        }
                        .buttonStyle(.plain)
                        .help(isCurrent ? String(localized: "You’re here") : String(localized: "Go here"))
                    }
                }
            }
            Spacer(minLength: 12)
            ChartStylePicker()
            Menu {
                Picker("Color Blocks", selection: Bindable(model).colorMode) {
                    ForEach(TreemapColorMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.inline)
            } label: {
                HStack(spacing: 6) {
                    Text(model.colorMode.title)
                    Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
                }
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(Flat.fill, in: Capsule())
                .hoverable()
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .fixedSize()
            .help("Choose how to color the blocks below")
        }
        .font(.system(size: 15))
        .padding(.horizontal, 22)
        .padding(.bottom, 10)
    }
}

/// Two-way switch: blocks or pie.
private struct ChartStylePicker: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        HStack(spacing: 2) {
            option(.blocks, "square.grid.2x2", "Blocks")
            option(.pie, "chart.pie", "Pie")
        }
        .padding(3)
        .background(Flat.fill, in: Capsule())
        .fixedSize()
    }
    private func option(_ s: ChartStyle, _ symbol: String, _ title: LocalizedStringKey) -> some View {
        let on = model.chartStyle == s
        return Button { model.chartStyle = s } label: {
            HStack(spacing: 6) {
                Image(systemName: symbol).font(.system(size: 12, weight: .medium))
                Text(title)
            }
            .foregroundStyle(on ? Flat.ink : .secondary)
            .padding(.horizontal, 12)
            .frame(height: 26)
            .hoverable(selected: on)
        }
        .buttonStyle(.plain)
        .help(s == .blocks ? String(localized: "Show as blocks") : String(localized: "Show as a pie chart"))
    }
}

struct StatusLine: View {
    @Environment(AppModel.self) private var model
    let current: Node

    var body: some View {
        let _ = model.treeVersion
        HStack(spacing: 10) {
            if let n = model.selected {
                Text(n.name).fontWeight(.medium).lineLimit(1)
                Text("— \(Fmt.bytes(n.allocated)), \(Fmt.percent(n.fractionOfParent)) of “\(n.parent?.displayName ?? "")”")
                    .foregroundStyle(.secondary).monospacedDigit().lineLimit(1)
                Text(n.path).foregroundStyle(.tertiary).lineLimit(1).truncationMode(.middle)
            } else {
                Text("In “\(current.parent == nil ? model.targetTitle : current.displayName)”").fontWeight(.medium)
                Text("\(Fmt.bytes(current.allocated)): \(Int(current.fileCount)) files, \(Int(current.folderCount)) folders")
                    .foregroundStyle(.secondary).monospacedDigit()
            }
            Spacer()
            if let r = model.result {
                Text("Scanned \(Fmt.shortDate(r.date)) in \(Fmt.duration(r.duration))")
                    .foregroundStyle(.tertiary)
            }
        }
        .font(.system(size: 14))
        .padding(.horizontal, 30)
        .frame(height: 38)
    }
}
