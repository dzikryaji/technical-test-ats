import SwiftUI
import WebKit

struct TrailerPlayerView: View {
    let item: TrailerSheetItem

    @State private var isLoading = true
    @State private var loadFailed = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if loadFailed {
                    ContentUnavailableView {
                        Label("Trailer could not be loaded", systemImage: "play.slash")
                    } description: {
                        Text("Open the trailer in YouTube instead.")
                    } actions: {
                        if let url = item.youtubeURL {
                            Button("Open in YouTube") {
                                openURL(url)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .padding()
                } else {
                    ZStack {
                        if let embedURL = item.embedURL {
                            TrailerWebView(url: embedURL, isLoading: $isLoading, loadFailed: $loadFailed)
                        } else {
                            ContentUnavailableView("Trailer unavailable", systemImage: "play.slash")
                        }

                        if isLoading {
                            ProgressView("Loading trailer")
                        }
                    }
                }
            }
            .navigationTitle(item.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let url = item.youtubeURL {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Open in YouTube") {
                            openURL(url)
                        }
                    }
                }
            }
        }
    }
}

private struct TrailerWebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    @Binding var loadFailed: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading, loadFailed: $loadFailed)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        private let isLoading: Binding<Bool>
        private let loadFailed: Binding<Bool>

        init(isLoading: Binding<Bool>, loadFailed: Binding<Bool>) {
            self.isLoading = isLoading
            self.loadFailed = loadFailed
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoading.wrappedValue = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            isLoading.wrappedValue = false
            loadFailed.wrappedValue = true
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            isLoading.wrappedValue = false
            loadFailed.wrappedValue = true
        }
    }
}

#Preview {
    TrailerPlayerView(item: TrailerSheetItem(id: "1", name: "Trailer", key: "dQw4w9WgXcQ"))
}
