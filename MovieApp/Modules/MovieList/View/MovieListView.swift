import SwiftUI

struct MovieListView: View {
    @State private var presenter: MovieListPresenter

    @MainActor
    init(presenter: MovieListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        MovieListStateView(
            state: presenter.state,
            onRetry: retry,
            onRefresh: refresh,
            onLoadNext: loadNext,
            onSelect: select
        )
        .navigationTitle(presenter.genreName)
        .task {
            await presenter.loadIfNeeded()
        }
    }

    private func retry() async {
        await presenter.retry()
    }

    private func refresh() async {
        await presenter.refresh()
    }

    private func loadNext() async {
        await presenter.loadNextPageIfNeeded()
    }

    private func select(_ movie: Movie) {
        presenter.select(movie)
    }
}

#Preview {
    NavigationStack {
        MovieListView(
            presenter: MovieListPresenter(
                genreID: 28,
                genreName: "Action",
                interactor: PreviewMovieListInteractor(),
                router: PreviewMovieListRouter()
            )
        )
    }
}
