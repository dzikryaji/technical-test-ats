import SwiftUI

struct OfflineBanner: View {
    var body: some View {
        Label("Showing saved data. Connect to refresh.", systemImage: "wifi.slash")
            .font(.footnote)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(.thinMaterial)
            .accessibilityElement(children: .combine)
    }
}

#Preview {
    OfflineBanner()
}
