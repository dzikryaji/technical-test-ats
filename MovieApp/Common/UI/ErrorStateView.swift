import SwiftUI

struct ErrorStateView: View {
    let title: String
    let message: String
    let onRetry: (() async -> Void)?

    init(title: String, message: String, onRetry: (() async -> Void)? = nil) {
        self.title = title
        self.message = message
        self.onRetry = onRetry
    }

    var body: some View {
        EmptyStateView(
            title: title,
            message: message,
            systemImage: "exclamationmark.triangle",
            onRetry: onRetry
        )
    }
}

#Preview {
    ErrorStateView(
        title: "Could not load genres",
        message: "No internet connection. Check your connection and try again.",
        onRetry: {}
    )
}
