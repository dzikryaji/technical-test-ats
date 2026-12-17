#if DEBUG
import Foundation
import Testing
@testable import MovieApp

@Suite("StubAPIClient", .serialized)
struct StubAPIClientTests {
    @Test
    func decodesGenresEndpoint() async throws {
        let client = StubAPIClient(mode: .online)

        let response: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)

        #expect(response.genres.count == 3)
        #expect(response.genres.first == GenreDTO(id: 28, name: "Action"))
    }

    @Test
    func offlineThrowsNotConnected() async throws {
        let client = StubAPIClient(mode: .offline)

        await #expect(throws: NetworkError.notConnected) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    @Test
    func failureThenSuccessRecovers() async throws {
        let client = StubAPIClient(mode: .failureThenSuccess)

        await #expect(throws: NetworkError.serverError) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }

        let response: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        #expect(response.genres.count == 3)
    }

    @Test
    func successThenFailureThrowsOnSecondCall() async throws {
        let client = StubAPIClient(mode: .successThenFailure)

        let first: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        #expect(first.genres.count == 3)

        await #expect(throws: NetworkError.serverError) {
            let _: GenreResponseDTO = try await client.get(TMDBEndpoint.genres.endpoint)
        }
    }

    @Test
    func unsupportedEndpointThrows() async throws {
        let client = StubAPIClient(mode: .online)
        let endpoint = Endpoint(path: "/unsupported")

        await #expect(throws: StubAPIClientError.unsupportedEndpoint(endpoint)) {
            let _: GenreResponseDTO = try await client.get(endpoint)
        }
    }
}
#endif
