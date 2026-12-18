import SwiftUI

struct MovieDetailView: View {
    @State private var presenter: MovieDetailPresenter

    @MainActor
    init(presenter: MovieDetailPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        MovieDetailStateView(
            state: presenter.state,
            onRetry: retry,
            onShowReviews: showReviews,
            onPlayTrailer: playTrailer
        )
        .navigationTitle(presenter.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await presenter.loadIfNeeded()
        }
    }

    private func retry() async {
        await presenter.retry()
    }

    private func showReviews() {
        presenter.showReviews()
    }

    private func playTrailer() {
        presenter.playTrailer()
    }
}

#Preview {
    NavigationStack {
        MovieDetailView(
            presenter: MovieDetailPresenter(
                movieID: PreviewMovieDetailInteractor.detail.id,
                interactor: PreviewMovieDetailInteractor(),
                router: PreviewMovieDetailRouter()
            )
        )
    }
}
