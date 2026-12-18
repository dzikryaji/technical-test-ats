import SwiftUI

struct ReviewListView: View {
    @State private var presenter: ReviewListPresenter

    @MainActor
    init(presenter: ReviewListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        ReviewListStateView(
            state: presenter.state,
            onRetry: retry,
            onRowAppeared: rowAppeared
        )
        .navigationTitle("Reviews")
        .task {
            await presenter.loadIfNeeded()
        }
    }

    private func retry() async {
        await presenter.retry()
    }

    private func rowAppeared(_ id: String) {
        presenter.rowAppeared(id)
    }
}

#Preview {
    NavigationStack {
        ReviewListView(
            presenter: ReviewListPresenter(
                movieID: 76341,
                interactor: PreviewReviewListInteractor(),
                router: PreviewReviewListRouter()
            )
        )
    }
}
