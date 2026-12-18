import SwiftUI

struct RefreshErrorBanner: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.footnote)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.thinMaterial)
            .accessibilityLabel(message)
    }
}

#Preview {
    RefreshErrorBanner(message: "Could not refresh. Showing saved data.")
}
