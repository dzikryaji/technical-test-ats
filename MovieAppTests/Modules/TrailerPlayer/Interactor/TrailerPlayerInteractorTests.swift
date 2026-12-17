import Foundation
import Testing
@testable import MovieApp

struct TrailerPlayerInteractorTests {
    @Test
    func selectsOfficialYouTubeTrailerFirst() {
        let videos = [
            Video(id: "1", name: "Teaser", key: "aaa", site: "YouTube", type: "Trailer", official: false),
            Video(id: "2", name: "Featurette", key: "bbb", site: "YouTube", type: "Featurette", official: true),
            Video(id: "3", name: "Official Trailer", key: "ccc", site: "YouTube", type: "Trailer", official: true),
        ]

        let selected = TrailerPlayerInteractor.selectTrailer(from: videos)

        #expect(selected?.id == "3")
    }

    @Test
    func ignoresNonYouTubeVideos() {
        let videos = [
            Video(id: "1", name: "Vimeo Trailer", key: "aaa", site: "Vimeo", type: "Trailer", official: true),
        ]

        let selected = TrailerPlayerInteractor.selectTrailer(from: videos)

        #expect(selected == nil)
    }

    @Test
    func returnsNilWhenNoTrailerExists() {
        let videos = [
            Video(id: "1", name: "Clip", key: "aaa", site: "YouTube", type: "Clip", official: true),
        ]

        let selected = TrailerPlayerInteractor.selectTrailer(from: videos)

        #expect(selected == nil)
    }
}
