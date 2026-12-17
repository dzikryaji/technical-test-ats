import SwiftUI

struct EmptyStateView: View {
    let title: String
    let message: String
    let systemImage: String
    let onRetry: (() async -> Void)?

    init(
        title: String,
        message: String,
        systemImage: String = "tray",
        onRetry: (() async -> Void)? = nil
    ) {
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.onRetry = onRetry
    }

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(message)
        } actions: {
            if onRetry != nil {
                Button("Try again") {
                    retry()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private func retry() {
        guard let onRetry else { return }
        Task { await onRetry() }
    }
}

#Preview {
    EmptyStateView(
        title: "No genres yet",
        message: "TMDB did not return any genres. Try again in a moment.",
        systemImage: "film.stack"
    )
}
