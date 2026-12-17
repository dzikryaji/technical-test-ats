#if DEBUG
import Foundation

struct PreviewGenreListInteractor: GenreListInteractorProtocol {
    func fetchGenres() async throws -> Loaded<[Genre]> {
        Loaded(
            value: [
                Genre(id: 28, name: "Action"),
                Genre(id: 35, name: "Comedy"),
                Genre(id: 18, name: "Drama"),
            ],
            isFromCache: false
        )
    }
}
#endif
