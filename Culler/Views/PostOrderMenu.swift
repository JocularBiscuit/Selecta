import SwiftUI

/// Posting-order controls for a set of photos: give them numbers (1 = post
/// first), clear them, or close gaps. Used by the grid's batch bar (numbers
/// the selection in tap order) and the loupe (numbers the shot on screen).
///
/// Taking a number that's already used moves the older photo later, and
/// everything directly after it, so the sequence "adapts" — see
/// `Library.placePostOrder`. Only meaningful inside an open project, where
/// the numbers live.
struct PostOrderMenu<MenuLabel: View>: View {
    @Bindable var library: Library
    /// Photos to number, in the order they should receive consecutive numbers.
    let ids: [String]
    @ViewBuilder var label: () -> MenuLabel

    @State private var showAlert = false
    @State private var text = ""

    private var hasNumber: Bool {
        ids.contains { library.item(id: $0)?.postOrder != nil }
    }

    /// One photo that already has a number → edit that number. Otherwise
    /// continue after the highest number in use.
    private var suggestedStart: Int {
        if ids.count == 1, let current = library.item(id: ids[0])?.postOrder { return current }
        return library.nextFreePostOrder
    }

    var body: some View {
        Menu {
            Button {
                text = String(suggestedStart)
                showAlert = true
            } label: {
                Label("Set Number…", systemImage: "number")
            }
            if hasNumber {
                Button(role: .destructive) {
                    library.clearPostOrder(ids: Set(ids))
                    Haptics.tap()
                } label: {
                    Label(ids.count == 1 ? "Clear Number" : "Clear Numbers", systemImage: "minus.circle")
                }
            }
            Button {
                library.closePostOrderGaps()
                Haptics.tap()
            } label: {
                Label("Close Gaps (renumber 1…N)", systemImage: "arrow.up.and.down.text.horizontal")
            }
        } label: {
            label()
        }
        .disabled(ids.isEmpty || library.openedProject == nil)
        .alert("Posting order", isPresented: $showAlert) {
            TextField("Number", text: $text)
                .keyboardType(.numberPad)
            Button("Set") { apply() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(ids.count == 1
                 ? "Number for this photo. A photo already using it moves later, and so does everything right after it."
                 : "Number the \(ids.count) selected photos in the order you tapped them, starting here. Photos already using these numbers move later.")
        }
    }

    private func apply() {
        guard let number = Int(text.trimmingCharacters(in: .whitespaces)), number >= 1 else { return }
        library.placePostOrder(ids: ids, startingAt: number)
        Haptics.tap()
    }
}

// MARK: - Posting order list (drag to reorder)

/// The project's numbered photos as a list in posting order. Drag to
/// reorder (numbers follow, 1…N), swipe to take one out (the rest close
/// up), share them in order, or clear the whole order.
struct PostingOrderSheet: View {
    @Bindable var library: Library
    /// Hands the photos, in posting order, to the share flow.
    var onShare: ([CardItem]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var confirmClear = false
    @State private var showPreview = false
    /// Grid is the default: it's how the photos will sit next to each
    /// other, and dragging a tile is quicker than a row's ≡ handle.
    @State private var layout: ArrangeLayout = .grid

    var body: some View {
        let numbered = library.numberedItems
        NavigationStack {
            Group {
                if numbered.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "list.number")
                            .font(.system(size: 34, weight: .light))
                            .foregroundStyle(Theme.textTertiary)
                        Text("No numbered photos yet")
                            .font(.headline)
                            .foregroundStyle(Theme.textPrimary)
                        Text("Tap the 1-2-3 button in the project, then tap photos in the order you want to post them.")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if layout == .grid {
                    ArrangeGrid(library: library, numbered: numbered)
                } else {
                    List {
                        Section {
                            ForEach(numbered) { item in
                                PostingOrderRow(item: item)
                                    .listRowBackground(Theme.surface)
                            }
                            .onMove { source, destination in
                                var ids = numbered.map(\.id)
                                ids.move(fromOffsets: source, toOffset: destination)
                                library.setPostOrderSequence(ids)
                                Haptics.tap()
                            }
                            .onDelete { offsets in
                                // Highest first, so each removal's renumbering
                                // doesn't shift the next one.
                                for index in offsets.sorted(by: >) {
                                    library.removePostOrderClosingGap(id: numbered[index].id)
                                }
                            }
                        } footer: {
                            Text("Drag ≡ to change the order. Tap ⊖ to take a photo out; the rest move up.")
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, .constant(.active))
                    .animation(nil, value: numbered.map(\.id))
                }
            }
            .background(Theme.bg)
            .safeAreaInset(edge: .top, spacing: 0) {
                if !numbered.isEmpty {
                    Picker("Layout", selection: $layout) {
                        ForEach(ArrangeLayout.allCases) { Label($0.rawValue, systemImage: $0.icon).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Theme.bg)
                }
            }
            .navigationTitle("Posting Order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .tint(Theme.accent)
                }
                if !numbered.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Clear All", role: .destructive) { confirmClear = true }
                            .tint(Theme.reject)
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !numbered.isEmpty {
                    HStack(spacing: 10) {
                        Button { showPreview = true } label: {
                            Label("Preview", systemImage: "play.rectangle")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.textPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Theme.surfaceElevated, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        Button {
                            dismiss()
                            onShare(numbered)
                        } label: {
                            Label("Share \(numbered.count) in Order", systemImage: "square.and.arrow.up")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(Theme.accent, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Theme.bg)
                }
            }
            .fullScreenCover(isPresented: $showPreview) {
                PostPreviewView(title: library.openedProject?.name ?? "Preview", items: library.numberedItems)
            }
            .confirmationDialog("Remove all numbers in this project?", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("Clear All Numbers", role: .destructive) {
                    library.clearAllPostOrder()
                    Haptics.tap()
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct PostingOrderRow: View {
    let item: CardItem
    @State private var image: UIImage?

    var body: some View {
        HStack(spacing: 12) {
            Text(verbatim: "\(item.postOrder ?? 0)")
                .font(.system(size: 13, weight: .bold).monospacedDigit())
                .foregroundStyle(.black)
                .frame(minWidth: 26, minHeight: 26)
                .padding(.horizontal, 2)
                .background(Theme.accent, in: Capsule())
            ZStack {
                Theme.cell
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            VStack(alignment: .leading, spacing: 3) {
                Text(item.assetLocalID == nil ? item.baseName : LoupeDate.day(item.fileDate))
                    .font(.subheadline.monospaced())
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                if item.rating > 0 {
                    Text(String(repeating: "★", count: item.rating))
                        .font(.caption2)
                        .foregroundStyle(Theme.star)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
        .task(id: item.id) {
            image = await ThumbnailStore.shared.thumbnail(for: item, maxPixel: 160)
        }
    }
}

enum ArrangeLayout: String, CaseIterable, Identifiable {
    case grid = "Grid"
    case list = "List"
    var id: String { rawValue }
    var icon: String { self == .grid ? "square.grid.3x3" : "list.bullet" }
}

// MARK: - Arrange as a grid (drag a tile onto another to move it there)

private struct ArrangeGrid: View {
    @Bindable var library: Library
    let numbered: [CardItem]

    /// Photo being dragged, where the finger is, and where it would drop
    /// (an index in `numbered` to insert before; == count means at the end).
    @State private var draggingID: String?
    @State private var dragPoint: CGPoint = .zero
    @State private var insertIndex: Int?
    @State private var frames: [String: CGRect] = [:]

    private let space = "arrangeGrid"
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 3), count: 3)

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 3) {
                ForEach(numbered) { item in
                    ArrangeTile(item: item)
                        .opacity(draggingID == item.id ? 0.3 : 1)
                        .overlay(alignment: .topTrailing) {
                            Button {
                                library.removePostOrderClosingGap(id: item.id)
                                Haptics.tap()
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(.white, Theme.reject)
                                    .font(.system(size: 20))
                                    .padding(5)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Take out of the order")
                        }
                        .overlay(alignment: .leading) { insertBar(before: item) }
                        .overlay(alignment: .trailing) { insertBar(after: item) }
                        .background {
                            GeometryReader { geo in
                                Color.clear.preference(
                                    key: ArrangeFrameKey.self,
                                    value: [item.id: geo.frame(in: .named(space))]
                                )
                            }
                        }
                        // simultaneous, not exclusive: an exclusive gesture on every tile
                        // swallows the ScrollView's pan and breaks scrolling.
                        .simultaneousGesture(dragGesture(for: item))
                }
            }
            .padding(.horizontal, 3)
            .coordinateSpace(name: space)
            .onPreferenceChange(ArrangeFrameKey.self) { frames = $0 }
            .overlay(alignment: .topLeading) {
                if let id = draggingID, let item = numbered.first(where: { $0.id == id }) {
                    ArrangeTile(item: item)
                        .frame(width: 96)
                        .shadow(color: .black.opacity(0.5), radius: 8, y: 4)
                        .position(dragPoint)
                        .allowsHitTesting(false)
                }
            }
            Text("Hold a photo, then drag it between two others to slot it in; the rest renumber. ⊖ takes one out of the order.")
                .font(.footnote)
                .foregroundStyle(Theme.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
        }
        .scrollDisabled(draggingID != nil)
        .animation(nil, value: numbered.map(\.id))
    }

    /// Accent bar in the gap where the dragged photo would land.
    @ViewBuilder
    private func insertBar(before item: CardItem) -> some View {
        if draggingID != nil, let i = numbered.firstIndex(where: { $0.id == item.id }), insertIndex == i {
            Capsule().fill(Theme.accent).frame(width: 4).padding(.vertical, 4).offset(x: -3.5)
        }
    }

    @ViewBuilder
    private func insertBar(after item: CardItem) -> some View {
        // Only the very last tile shows an "after" bar (dropping at the end).
        if draggingID != nil, item.id == numbered.last?.id, insertIndex == numbered.count {
            Capsule().fill(Theme.accent).frame(width: 4).padding(.vertical, 4).offset(x: 3.5)
        }
    }

    private func dragGesture(for item: CardItem) -> some Gesture {
        LongPressGesture(minimumDuration: 0.3)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .named(space)))
            .onChanged { value in
                guard case .second(true, let drag) = value else { return }
                if draggingID == nil {
                    draggingID = item.id
                    Haptics.tap()
                }
                if let drag {
                    dragPoint = drag.location
                    insertIndex = slot(at: drag.location)
                } else if let f = frames[item.id] {
                    dragPoint = CGPoint(x: f.midX, y: f.midY)
                }
            }
            .onEnded { _ in
                if let id = draggingID, let target = insertIndex { move(id, to: target) }
                draggingID = nil
                insertIndex = nil
            }
    }

    /// The gap nearest the finger: left half of a tile → before it, right
    /// half → after it.
    private func slot(at point: CGPoint) -> Int? {
        var best: (index: Int, distance: CGFloat)?
        for (i, item) in numbered.enumerated() {
            guard let f = frames[item.id] else { continue }
            let rowDistance = point.y < f.minY ? f.minY - point.y : (point.y > f.maxY ? point.y - f.maxY : 0)
            let colDistance = point.x < f.minX ? f.minX - point.x : (point.x > f.maxX ? point.x - f.maxX : 0)
            let d = rowDistance * 4 + colDistance
            if best == nil || d < best!.distance {
                best = (point.x > f.midX ? i + 1 : i, d)
            }
        }
        return best?.index
    }

    /// Put the dragged photo at `target` (an insert-before index in the
    /// current order); everything else renumbers around it.
    private func move(_ movedID: String, to target: Int) {
        var ids = numbered.map(\.id)
        guard let from = ids.firstIndex(of: movedID) else { return }
        let destination = target > from ? target - 1 : target
        guard destination != from else { return }
        ids.remove(at: from)
        ids.insert(movedID, at: min(destination, ids.count))
        library.setPostOrderSequence(ids)
        Haptics.tap()
    }
}

private struct ArrangeFrameKey: PreferenceKey {
    static var defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

private struct ArrangeTile: View {
    let item: CardItem
    @State private var image: UIImage?

    var body: some View {
        Color.clear
            .aspectRatio(3.0 / 4.0, contentMode: .fit)
            .overlay {
                ZStack {
                    Theme.cell
                    if let image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                }
            }
            .clipped()
            .overlay(alignment: .topLeading) {
                Text(verbatim: "\(item.postOrder ?? 0)")
                    .font(.system(size: 13, weight: .bold).monospacedDigit())
                    .foregroundStyle(.black)
                    .frame(minWidth: 24, minHeight: 24)
                    .padding(.horizontal, 2)
                    .background(Theme.accent, in: Capsule())
                    .padding(5)
            }
            .contentShape(Rectangle())
            .task(id: item.id) {
                image = await ThumbnailStore.shared.thumbnail(for: item, maxPixel: 400)
            }
    }
}
