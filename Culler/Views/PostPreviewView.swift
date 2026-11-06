import SwiftUI

/// Rehearse a posting order the way people will see it: as a story you tap
/// through, or as a carousel post you swipe. Purely a preview — nothing is
/// posted or changed.
struct PostPreviewView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case story = "Story"
        case post = "Post"
        case grid = "Grid"
        var id: String { rawValue }
    }

    let title: String
    let items: [CardItem]
    @State var mode: Mode = .story

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            switch mode {
            case .story: StoryPreview(title: title, items: items, onClose: { dismiss() })
            case .post: CarouselPostPreview(title: title, items: items)
            case .grid: ProfileGridPreview(title: title, items: items)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: 12) {
                Picker("Preview", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 260)
                Spacer()
                Button("Done") { dismiss() }
                    .font(.subheadline.weight(.semibold))
                    .tint(Theme.accent)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.black)
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(mode == .story)
    }
}

// MARK: - Shared image loading

/// Large preview image for one item (decoded off the main thread, cached by
/// ThumbnailStore). Videos show their poster frame.
private struct PreviewImage: View {
    let item: CardItem
    var contentMode: ContentMode = .fit
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            } else {
                ProgressView().tint(.white)
            }
        }
        .task(id: item.id) {
            image = await ThumbnailStore.shared.thumbnail(for: item, maxPixel: 1600)
        }
    }
}

// MARK: - Story

/// Instagram-style story: one photo at a time, segmented progress bars,
/// tap right/left for next/previous, hold to pause, auto-advance.
private struct StoryPreview: View {
    let title: String
    let items: [CardItem]
    var onClose: () -> Void

    /// Seconds each photo stays up before advancing (Instagram uses 5).
    private let duration: Double = 5
    @State private var index = 0
    @State private var progress: Double = 0
    @State private var paused = false

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                if items.indices.contains(index) {
                    PreviewImage(item: items[index], contentMode: .fill)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .id(items[index].id)
                }
                // Top scrim so the bars and name read on bright photos.
                LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 110)
                    .allowsHitTesting(false)
                VStack(spacing: 10) {
                    progressBars
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Theme.accent)
                            .frame(width: 28, height: 28)
                            .overlay(Text(String(title.prefix(1)).uppercased())
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.black))
                        Text(title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(verbatim: "\(index + 1)/\(items.count)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.white.opacity(0.7))
                        Spacer()
                        if paused {
                            Image(systemName: "pause.fill")
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 8)
            }
            .contentShape(Rectangle())
            // Tap left third → back, anywhere else → forward; hold → pause.
            .gesture(
                SpatialTapGesture().onEnded { value in
                    if value.location.x < geo.size.width / 3 { step(-1) } else { step(1) }
                }
            )
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.25)
                    .onChanged { _ in paused = true }
                    .onEnded { _ in paused = false }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 30).onEnded { _ in paused = false }
            )
        }
        .ignoresSafeArea(edges: .top)
        .task(id: index) { await run() }
        .animation(nil, value: index)
    }

    private var progressBars: some View {
        HStack(spacing: 3) {
            ForEach(items.indices, id: \.self) { i in
                GeometryReader { bar in
                    Capsule().fill(.white.opacity(0.35))
                        .overlay(alignment: .leading) {
                            Capsule().fill(.white)
                                .frame(width: bar.size.width * fill(for: i))
                        }
                }
                .frame(height: 2.5)
            }
        }
        .padding(.top, 54)
    }

    private func fill(for i: Int) -> Double {
        i < index ? 1 : (i == index ? progress : 0)
    }

    private func step(_ delta: Int) {
        let next = index + delta
        if next < 0 {
            progress = 0           // restart the first photo
            paused = false
        } else if next >= items.count {
            progress = 1           // stay on the last one, finished
            paused = true
        } else {
            paused = false         // moving on resumes (e.g. after the end)
            index = next
        }
    }

    /// Ticks the current bar forward; advances when it fills.
    private func run() async {
        progress = 0
        let tick = 0.05
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: UInt64(tick * 1_000_000_000))
            guard !Task.isCancelled else { return }
            if paused { continue }
            progress = min(1, progress + tick / duration)
            if progress >= 1 {
                if index + 1 < items.count { index += 1 } else { paused = true }
                return
            }
        }
    }
}

// MARK: - Carousel post

/// A feed post with a swipeable carousel, the way a multi-photo post looks:
/// header, framed photos at the chosen crop, "n/N" badge, page dots.
private struct CarouselPostPreview: View {
    let title: String
    let items: [CardItem]

    enum Crop: String, CaseIterable, Identifiable {
        case portrait = "4:5"
        case square = "1:1"
        case original = "Original"
        var id: String { rawValue }
        var ratio: CGFloat? {
            switch self {
            case .portrait: return 4.0 / 5.0
            case .square: return 1
            case .original: return nil
            }
        }
    }

    @State private var page = 0
    @State private var crop: Crop = .portrait

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Picker("Crop", selection: $crop) {
                    ForEach(Crop.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                // Header
                HStack(spacing: 10) {
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 32, height: 32)
                        .overlay(Text(String(title.prefix(1)).uppercased())
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.black))
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "ellipsis")
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)

                // Carousel
                GeometryReader { geo in
                    TabView(selection: $page) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { offset, item in
                            PreviewImage(item: item, contentMode: crop.ratio == nil ? .fit : .fill)
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .tag(offset)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .overlay(alignment: .topTrailing) {
                        Text(verbatim: "\(page + 1)/\(items.count)")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9).padding(.vertical, 4)
                            .background(.black.opacity(0.6), in: Capsule())
                            .padding(10)
                    }
                }
                .aspectRatio(crop.ratio ?? 4.0 / 5.0, contentMode: .fit)
                .background(Color(white: 0.06))

                // Actions + dots
                ZStack {
                    HStack(spacing: 16) {
                        Image(systemName: "heart")
                        Image(systemName: "bubble.right")
                        Image(systemName: "paperplane")
                        Spacer()
                        Image(systemName: "bookmark")
                    }
                    .font(.system(size: 21))
                    .foregroundStyle(.white)
                    HStack(spacing: 4) {
                        ForEach(items.indices, id: \.self) { i in
                            Circle()
                                .fill(i == page ? Theme.accent : Color.white.opacity(0.35))
                                .frame(width: 6, height: 6)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)

                Text("Swipe the photo to go through the post in your posting order.")
                    .font(.footnote)
                    .foregroundStyle(Theme.textTertiary)
                    .padding(.horizontal, 14)
            }
        }
        .animation(nil, value: page)
    }
}

// MARK: - Profile grid

/// How the photos sit on a profile grid once posted one by one in order:
/// the last one posted lands top-left, so the sequence reads backwards.
private struct ProfileGridPreview: View {
    let title: String
    let items: [CardItem]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 56, height: 56)
                        .overlay(Text(String(title.prefix(1)).uppercased())
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.black))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(verbatim: "\(items.count) posts")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)

                LazyVGrid(columns: columns, spacing: 2) {
                    ForEach(items.reversed()) { item in
                        Color.clear
                            .aspectRatio(3.0 / 4.0, contentMode: .fit)
                            .overlay { PreviewImage(item: item, contentMode: .fill) }
                            .clipped()
                            .overlay(alignment: .topLeading) {
                                Text(verbatim: "\(item.postOrder ?? 0)")
                                    .font(.system(size: 11, weight: .bold).monospacedDigit())
                                    .foregroundStyle(.black)
                                    .frame(minWidth: 20, minHeight: 20)
                                    .background(Theme.accent.opacity(0.9), in: Capsule())
                                    .padding(4)
                            }
                    }
                }

                Text("Your profile after posting 1, 2, 3… in order: the last one posted shows top-left.")
                    .font(.footnote)
                    .foregroundStyle(Theme.textTertiary)
                    .padding(.horizontal, 14)
            }
        }
    }
}
