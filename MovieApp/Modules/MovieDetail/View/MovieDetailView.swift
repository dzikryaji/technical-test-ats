import SwiftUI

struct MovieDetailView: View {
    @State private var presenter: MovieDetailPresenter

    @MainActor
    init(presenter: MovieDetailPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        MovieDetailStateView(state: presenter.state, onRetry: retry)
            .navigationTitle(presenter.title)
            .task {
                await presenter.loadIfNeeded()
            }
    }

    private func retry() async {
        await presenter.retry()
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
        .navigationTitle("Movie")
    }
}
