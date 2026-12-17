import SwiftUI

struct MovieDetailContent: View {
    let detail: MovieDetail
    let year: String
    let runtime: String
    let isFromCache: Bool
    let trailer: TrailerSheetItem?
    let onShowReviews: () -> Void
    let onPlayTrailer: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if isFromCache {
                    OfflineBanner()
                }

                RemoteImageView(path: detail.backdropPath, size: "w780")
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .background(.quaternary)
                    .clipShape(.rect(cornerRadius: 12))
                    .clipped()
                    .accessibilityHidden(true)

                HStack(alignment: .top, spacing: 16) {
                    RemoteImageView(path: detail.posterPath, size: "w500")
                        .frame(width: 100, height: 150)
                        .background(.quaternary)
                        .clipShape(.rect(cornerRadius: 8))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(detail.title)
                            .font(.title2.weight(.bold))
                        if !detail.tagline.isEmpty {
                            Text(detail.tagline)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: 8) {
                            Text(year)
                            Text(runtime)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                                .accessibilityHidden(true)
                            Text(detail.voteAverage, format: .number.precision(.fractionLength(1)))
                        }
                        .font(.caption)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Rating \(detail.voteAverage.formatted(.number.precision(.fractionLength(1)))) out of 10")
                    }
                }

                if !detail.genres.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(detail.genres) { genre in
                                Text(genre.name)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(.quaternary, in: .capsule)
                            }
                        }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Genres")
                }

                if detail.overview.isEmpty {
                    Text("No overview available.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                } else {
                    Text(detail.overview)
                        .font(.body)
                }

                HStack(spacing: 12) {
                    if trailer != nil {
                        Button("Watch trailer", systemImage: "play.fill", action: onPlayTrailer)
                            .buttonStyle(.borderedProminent)
                            .accessibilityLabel("Watch trailer")
                    }
                    Button("Read reviews", systemImage: "text.bubble", action: onShowReviews)
                        .buttonStyle(.bordered)
                        .accessibilityLabel("Read reviews")
                }
            }
            .padding()
        }
    }
}

#Preview {
    MovieDetailContent(
        detail: PreviewMovieDetailInteractor.detail,
        year: "2015",
        runtime: "2h 0m",
        isFromCache: false,
        trailer: TrailerSheetItem(id: "1", name: "Trailer", key: "abc123"),
        onShowReviews: {},
        onPlayTrailer: {}
    )
}
