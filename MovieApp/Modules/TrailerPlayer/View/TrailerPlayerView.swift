import SwiftUI
import WebKit

struct TrailerPlayerView: View {
    @State private var presenter: TrailerPlayerPresenter

    @MainActor
    init(presenter: TrailerPlayerPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(presenter.item.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Open in YouTube") {
                            presenter.openInYouTube()
                        }
                    }
                }
        }
        .task {
            presenter.loadIfNeeded()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .idle, .loading, .ready:
            ZStack {
                TrailerWebView(
                    videoKey: presenter.item.key,
                    onFinish: presenter.didFinishLoading,
                    onFail: presenter.didFailLoading
                )
                if presenter.state == .loading || presenter.state == .idle {
                    ProgressView("Loading trailer")
                }
            }
        case .failed:
            ContentUnavailableView {
                Label("Trailer could not be loaded", systemImage: "play.slash")
            } description: {
                Text("Open the trailer in YouTube instead.")
            } actions: {
                Button("Open in YouTube") {
                    presenter.openInYouTube()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }
}

private struct TrailerWebView: UIViewRepresentable {
    let videoKey: String
    let onFinish: @MainActor () -> Void
    let onFail: @MainActor () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinish: onFinish, onFail: onFail)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false

        let embedURL = "https://www.youtube-nocookie.com/embed/\(videoKey)?playsinline=1&rel=0&modestbranding=1"
        let html = """
        <!doctype html>
        <html>
        <head>
          <meta name='viewport' content='initial-scale=1.0, maximum-scale=1.0'>
          <style>
            html, body { margin: 0; padding: 0; background: black; height: 100%; }
            iframe { border: 0; width: 100%; height: 100%; }
          </style>
        </head>
        <body>
          <iframe src="\(embedURL)" title="YouTube trailer"
            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
            allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube-nocookie.com"))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        private let onFinish: @MainActor () -> Void
        private let onFail: @MainActor () -> Void

        init(onFinish: @escaping @MainActor () -> Void, onFail: @escaping @MainActor () -> Void) {
            self.onFinish = onFinish
            self.onFail = onFail
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            onFinish()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            onFail()
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            onFail()
        }
    }
}

#Preview {
    TrailerPlayerView(
        presenter: TrailerPlayerPresenter(
            item: TrailerSheetItem(id: "1", name: "Trailer", key: "hEJnMQG9ev8"),
            router: PreviewTrailerPlayerRouter()
        )
    )
}
