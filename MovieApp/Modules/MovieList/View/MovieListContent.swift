import SwiftUI

struct MovieListContent: View {
    let movies: [Movie]
    let footer: PaginationFooter
    let isFromCache: Bool
    let isRefreshing: Bool
    let refreshErrorMessage: String?
    let onSelect: (Movie) -> Void
    let onRefresh: () async -> Void
    let onRowAppeared: (Int) -> Void
    let onRetry: () async -> Void

    var body: some View {
        List {

            ForEach(movies) { movie in
                Button {
                    onSelect(movie)
                } label: {
                    MovieRowView(movie: movie)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(movie.title)
                .accessibilityHint("Shows movie details")
                .onAppear {
                    onRowAppeared(movie.id)
                }
            }

            LoadMoreFooterView(
                footer: footer,
                loadingLabel: "Loading more movies",
                failureLabel: "Could not load more movies.",
                onRetry: onRetry
            )
        }
        .listStyle(.plain)
        .refreshable {
            await onRefresh()
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            VStack(spacing: 0) {
                if isRefreshing {
                    ProgressView()
                        .padding(.vertical, 8)
                        .accessibilityLabel("Refreshing movies")
                }
                if let refreshErrorMessage {
                    RefreshErrorBanner(message: refreshErrorMessage)
                }
                if isFromCache {
                    OfflineBanner()
                }
            }
        }
    }
}

#Preview {
    MovieListContent(
        movies: [
            Movie(
                id: 1,
                title: "Mad Max: Fury Road",
                posterPath: nil,
                releaseDate: "2015-05-15",
                voteAverage: 8.1,
                overview: "A story of survival."
            ),
        ],
        footer: .end,
        isFromCache: true,
        isRefreshing: false,
        refreshErrorMessage: nil,
        onSelect: { _ in },
        onRefresh: {},
        onRowAppeared: { _ in },
        onRetry: {}
    )
}
