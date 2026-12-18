import SwiftUI

struct ReviewListStateView: View {
    let state: ReviewListViewState
    let onRetry: () async -> Void
    let onRowAppeared: (String) -> Void

    var body: some View {
        switch state {
        case .idle, .loading:
            LoadingView()
        case let .content(reviews, footer, isFromCache):
            ReviewListContent(
                reviews: reviews,
                footer: footer,
                isFromCache: isFromCache,
                onRowAppeared: onRowAppeared,
                onRetry: onRetry
            )
        case let .empty(isFromCache):
            if isFromCache {
                VStack(spacing: 0) {
                    OfflineBanner()
                    Spacer()
                    EmptyStateView(
                        title: "No reviews yet",
                        message: "Be the first to check back when reviews are available.",
                        systemImage: "text.bubble"
                    )
                    Spacer()
                }
            } else {
                EmptyStateView(
                    title: "No reviews yet",
                    message: "Be the first to check back when reviews are available.",
                    systemImage: "text.bubble"
                )
            }
        case let .error(message):
            ErrorStateView(
                title: "Could not load reviews",
                message: message,
                onRetry: onRetry
            )
        }
    }
}

#Preview {
    ReviewListStateView(state: .loading, onRetry: {}, onRowAppeared: { _ in })
}
