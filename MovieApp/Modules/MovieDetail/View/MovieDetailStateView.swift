import SwiftUI

struct MovieDetailStateView: View {
    let state: MovieDetailViewState
    let onRetry: () async -> Void
    let onShowReviews: () -> Void
    let onPlayTrailer: () -> Void

    var body: some View {
        switch state {
        case .idle, .loading:
            LoadingView()
        case let .content(detail, year, runtime, isFromCache, trailer):
            MovieDetailContent(
                detail: detail,
                year: year,
                runtime: runtime,
                isFromCache: isFromCache,
                trailer: trailer,
                onShowReviews: onShowReviews,
                onPlayTrailer: onPlayTrailer
            )
        case let .error(message):
            ErrorStateView(
                title: "Could not load movie details",
                message: message,
                onRetry: onRetry
            )
        }
    }
}

#Preview {
    MovieDetailStateView(state: .loading, onRetry: {}, onShowReviews: {}, onPlayTrailer: {})
}
