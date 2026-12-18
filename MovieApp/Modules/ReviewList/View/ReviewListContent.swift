import SwiftUI

struct ReviewListContent: View {
    let reviews: [Review]
    let footer: PaginationFooter
    let isFromCache: Bool
    let onRowAppeared: (String) -> Void
    let onRetry: () async -> Void

    var body: some View {
        List {
            if isFromCache {
                OfflineBanner()
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
            }

            ForEach(reviews) { review in
                ReviewRowView(review: review)
                    .onAppear {
                        onRowAppeared(review.id)
                    }
            }

            LoadMoreFooterView(
                footer: footer,
                loadingLabel: "Loading more reviews",
                failureLabel: "Could not load more reviews.",
                onRetry: onRetry
            )
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
    }
}

#Preview {
    ReviewListContent(
        reviews: [
            Review(
                id: "1",
                author: "Goddard",
                content: "Pretty awesome movie.",
                avatarURL: nil,
                createdAt: "2018-06-09T17:51:53.359Z"
            ),
        ],
        footer: .none,
        isFromCache: false,
        onRowAppeared: { _ in },
        onRetry: {}
    )
}
