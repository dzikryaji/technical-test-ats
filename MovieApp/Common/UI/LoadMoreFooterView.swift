import SwiftUI

struct LoadMoreFooterView: View {
    let footer: PaginationFooter
    let loadingLabel: String
    let failureLabel: String
    let onRetry: () async -> Void

    var body: some View {
        switch footer {
        case .none:
            EmptyView()
        case .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text(loadingLabel)
                    .font(.caption)
            }
            .padding(.vertical, 8)
        case .retry:
            VStack(spacing: 8) {
                Text(failureLabel)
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
