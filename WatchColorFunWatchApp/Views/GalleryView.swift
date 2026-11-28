import SwiftUI
import WatchColorCore

/// Kid-friendly picture gallery showing all 8 preset coloring pages with live colored previews.
struct GalleryView: View {
    let appModel: AppViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(ArtworkCatalog.all) { artwork in
                    NavigationLink {
                        ColoringCanvasView(artwork: artwork, appModel: appModel)
                    } label: {
                        ArtworkCardView(
                            artwork: artwork,
                            regionColors: appModel.colors(for: artwork.id),
                            progress: appModel.completionRatio(for: artwork),
                            isComplete: appModel.isComplete(artwork)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 10)
        }
        .navigationTitle("Color Fun 🎨")
    }
}

private struct ArtworkCardView: View {
    let artwork: ColoringArtwork
    let regionColors: [String: String]
    let progress: Double
    let isComplete: Bool

    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .topTrailing) {
                ArtworkThumbnailView(artwork: artwork, regionColors: regionColors)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                if isComplete {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.yellow)
                        .padding(3)
                        .background(Circle().fill(.black.opacity(0.55)))
                        .padding(3)
                }
            }

            HStack(spacing: 3) {
                Text(artwork.emoji)
                    .font(.system(size: 12))
                Text(artwork.title)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(.white)

            // Tiny cheerful progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.white.opacity(0.18))
                    Capsule()
                        .fill(isComplete ? Color.yellow : Color.cyan)
                        .frame(width: geo.size.width * CGFloat(progress))
                }
            }
            .frame(height: 3.5)
            .padding(.horizontal, 4)
        }
        .padding(5)
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(.white.opacity(0.12))
        )
    }
}
