import SwiftUI

struct GenreListView: View {
    @State private var presenter: GenreListPresenter

    @MainActor
    init(presenter: GenreListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        GenreListStateView(
            state: presenter.state,
            onRetry: retry,
            onRefresh: refresh,
            onSelect: select
        )
        .navigationTitle("Genres")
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

    private func select(_ genre: Genre) {
        presenter.select(genre)
    }
}

#Preview {
    NavigationStack {
        GenreListView(
            presenter: GenreListPresenter(
                interactor: PreviewGenreListInteractor(),
                router: PreviewGenreListRouter()
            )
        )
    }
}
