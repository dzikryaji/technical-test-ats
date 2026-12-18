import SwiftUI

struct GenreListStateView: View {
    let state: GenreListViewState
    let onRetry: () async -> Void
    let onRefresh: () async -> Void
    let onSelect: (Genre) -> Void

    @ViewBuilder
    var body: some View {
        switch state {
        case .idle, .loading:
            LoadingView()
        case let .content(genres, isFromCache, refreshErrorMessage):
            GenreListContent(
                genres: genres,
                isFromCache: isFromCache,
                isRefreshing: false,
                refreshErrorMessage: refreshErrorMessage,
                onSelect: onSelect,
                onRefresh: onRefresh
            )
        case let .refreshing(genres, isFromCache):
            GenreListContent(
                genres: genres,
                isFromCache: isFromCache,
                isRefreshing: true,
                refreshErrorMessage: nil,
                onSelect: onSelect,
                onRefresh: onRefresh
            )
        case let .empty(isFromCache):
            VStack(spacing: 0) {
                if isFromCache {
                    OfflineBanner()
                }
                EmptyStateView(
                    title: "No genres yet",
                    message: "TMDB did not return any genres. Try again in a moment.",
                    systemImage: "film.stack",
                    onRetry: onRetry
                )
            }
        case let .error(message):
            ErrorStateView(
                title: "Could not load genres",
                message: message,
                onRetry: onRetry
            )
        }
    }
}

#Preview {
    GenreListStateView(
        state: .content(genres: [Genre(id: 28, name: "Action")], isFromCache: true),
        onRetry: {},
        onRefresh: {},
        onSelect: { _ in }
    )
}
