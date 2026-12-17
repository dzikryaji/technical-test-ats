import SwiftUI

struct ReviewListFooterView: View {
    let footer: PaginationFooter
    let onLoadNext: () async -> Void
    let onRetry: () async -> Void

    var body: some View {
        switch footer {
        case .none:
            Color.clear
                .frame(height: 1)
                .task {
                    await onLoadNext()
                }
        case .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text("Loading more reviews")
                    .font(.caption)
            }
            .padding(.vertical, 8)
        case .retry:
            VStack(spacing: 8) {
                Text("Could not load more reviews.")
                    .font(.caption)
                Button("Try again", action: retry)
                    .buttonStyle(.bordered)
            }
            .padding(.vertical, 8)
        case .end:
            Text("You have reached the end of the list.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
        }
    }

    private func retry() {
        Task { await onRetry() }
    }
}

#Preview {
    ReviewListFooterView(footer: .loading, onLoadNext: {}, onRetry: {})
}
