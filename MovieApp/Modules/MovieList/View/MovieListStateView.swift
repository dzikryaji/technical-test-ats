import SwiftUI

struct MovieListStateView: View {
    let state: MovieListViewState
    let onRetry: () async -> Void
    let onRefresh: () async -> Void
    let onRowAppeared: (Int) -> Void
    let onSelect: (Movie) -> Void

    @ViewBuilder
    var body: some View {
        switch state {
        case .idle, .loading:
            LoadingView()
        case let .content(movies, footer, isFromCache):
            MovieListContent(
                movies: movies,
                footer: footer,
                isFromCache: isFromCache,
                isRefreshing: false,
                onSelect: onSelect,
                onRefresh: onRefresh,
                onRowAppeared: onRowAppeared,
                onRetry: onRetry
            )
        case let .refreshing(movies, isFromCache):
            MovieListContent(
                movies: movies,
                footer: .none,
                isFromCache: isFromCache,
                isRefreshing: true,
                onSelect: onSelect,
                onRefresh: onRefresh,
                onRowAppeared: onRowAppeared,
                onRetry: onRetry
            )
        case let .empty(isFromCache):
            VStack(spacing: 0) {
                if isFromCache {
                    OfflineBanner()
                }
                EmptyStateView(
                    title: "No movies yet",
                    message: "There are no movies in this genre right now.",
                    systemImage: "film.stack",
                    onRetry: onRetry
                )
            }
        case let .error(message):
            ErrorStateView(
                title: "Could not load movies",
                message: message,
                onRetry: onRetry
            )
        }
    }
}

#Preview {
    MovieListStateView(
        state: .content(movies: [], footer: .none, isFromCache: false),
        onRetry: {},
        onRefresh: {},
        onRowAppeared: { _ in },
        onSelect: { _ in }
    )
}
