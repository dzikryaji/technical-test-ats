import SwiftUI

struct GenreListContent: View {
    let genres: [Genre]
    let isFromCache: Bool
    let isRefreshing: Bool
    let onSelect: (Genre) -> Void
    let onRefresh: () async -> Void

    var body: some View {
        List(genres) { genre in
            Button {
                onSelect(genre)
            } label: {
                GenreRowView(genre: genre)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shows movies in this genre")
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
                        .accessibilityLabel("Refreshing genres")
                }
                if isFromCache {
                    OfflineBanner()
                }
            }
        }
    }
}

#Preview {
    GenreListContent(
        genres: [
            Genre(id: 28, name: "Action"),
            Genre(id: 35, name: "Comedy"),
            Genre(id: 18, name: "Drama"),
        ],
        isFromCache: true,
        isRefreshing: false,
        onSelect: { _ in },
        onRefresh: {}
    )
}
