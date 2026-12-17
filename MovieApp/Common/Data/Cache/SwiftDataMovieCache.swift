import Foundation
import SwiftData

@ModelActor
actor SwiftDataMovieCache: MovieCache {
    func genres() async throws -> CachedGenres? {
        let descriptor = FetchDescriptor<CachedGenre>(sortBy: [SortDescriptor(\.name)])
        let rows = try modelContext.fetch(descriptor)

        guard let first = rows.first else {
            return nil
        }

        let fetchedAt = rows.map(\.fetchedAt).min() ?? first.fetchedAt
        let genres = rows.map { Genre(id: $0.id, name: $0.name) }
        return CachedGenres(genres: genres, fetchedAt: fetchedAt)
    }

    func saveGenres(_ genres: [Genre], fetchedAt: Date) async throws {
        try modelContext.delete(model: CachedGenre.self)

        for genre in genres {
            modelContext.insert(CachedGenre(id: genre.id, name: genre.name, fetchedAt: fetchedAt))
        }

        try modelContext.save()
    }

    func movies(genreID: Int, page: Int) async throws -> CachedMovies? {
        let key = CachedPageRecord.key(genreID: genreID, page: page)
        let recordDescriptor = FetchDescriptor<CachedPageRecord>(
            predicate: #Predicate { $0.key == key }
        )
        guard let record = try modelContext.fetch(recordDescriptor).first else {
            return nil
        }

        let rows = try modelContext.fetch(FetchDescriptor<CachedMovie>())
        let rowsByID = Dictionary(uniqueKeysWithValues: rows.map { ($0.id, $0) })
        let movies = record.movieIDs.compactMap { rowsByID[$0] }.map { row in
            Movie(
                id: row.id,
                title: row.title,
                posterPath: row.posterPath,
                releaseDate: row.releaseDate,
                voteAverage: row.voteAverage,
                overview: row.overview
            )
        }

        return CachedMovies(
            movies: movies,
            totalPages: record.totalPages,
            fetchedAt: record.fetchedAt
        )
    }

    func saveMovies(
        _ movies: [Movie],
        genreID: Int,
        page: Int,
        totalPages: Int,
        fetchedAt: Date
    ) async throws {
        let ids = Set(movies.map(\.id))
        let movieDescriptor = FetchDescriptor<CachedMovie>(
            predicate: #Predicate { ids.contains($0.id) }
        )
        let existing = Dictionary(
            uniqueKeysWithValues: try modelContext.fetch(movieDescriptor).map { ($0.id, $0) }
        )

        for movie in movies {
            if let row = existing[movie.id] {
                row.update(with: movie, fetchedAt: fetchedAt)
            } else {
                modelContext.insert(CachedMovie(movie: movie, fetchedAt: fetchedAt))
            }
        }

        let key = CachedPageRecord.key(genreID: genreID, page: page)
        let recordDescriptor = FetchDescriptor<CachedPageRecord>(
            predicate: #Predicate { $0.key == key }
        )
        for record in try modelContext.fetch(recordDescriptor) {
            modelContext.delete(record)
        }
        modelContext.insert(
            CachedPageRecord(
                key: key,
                genreID: genreID,
                movieIDs: movies.map(\.id),
                totalPages: totalPages,
                fetchedAt: fetchedAt
            )
        )

        try modelContext.save()
    }

    func clearMoviePages(genreID: Int) async throws {
        let descriptor = FetchDescriptor<CachedPageRecord>(
            predicate: #Predicate { $0.genreID == genreID }
        )
        for record in try modelContext.fetch(descriptor) {
            modelContext.delete(record)
        }
        try modelContext.save()
    }

    func movieDetail(id: Int) async throws -> CachedDetail? {
        let descriptor = FetchDescriptor<CachedMovieDetail>(
            predicate: #Predicate { $0.id == id }
        )
        guard let row = try modelContext.fetch(descriptor).first else {
            return nil
        }

        let detail = MovieDetail(
            id: row.id,
            title: row.title,
            posterPath: row.posterPath,
            backdropPath: row.backdropPath,
            tagline: row.tagline,
            voteAverage: row.voteAverage,
            releaseDate: row.releaseDate,
            runtime: row.runtime,
            genres: zip(row.genreIDs, row.genreNames).map { Genre(id: $0.0, name: $0.1) },
            overview: row.overview
        )
        return CachedDetail(detail: detail, fetchedAt: row.fetchedAt)
    }

    func saveMovieDetail(_ detail: MovieDetail, fetchedAt: Date) async throws {
        let id = detail.id
        let descriptor = FetchDescriptor<CachedMovieDetail>(
            predicate: #Predicate { $0.id == id }
        )
        if let row = try modelContext.fetch(descriptor).first {
            row.update(with: detail, fetchedAt: fetchedAt)
        } else {
            modelContext.insert(CachedMovieDetail(detail: detail, fetchedAt: fetchedAt))
        }
        try modelContext.save()
    }

    func reviews(movieID: Int, page: Int) async throws -> CachedReviews? {
        let key = CachedReviewPageRecord.key(movieID: movieID, page: page)
        let recordDescriptor = FetchDescriptor<CachedReviewPageRecord>(
            predicate: #Predicate { $0.key == key }
        )
        guard let record = try modelContext.fetch(recordDescriptor).first else {
            return nil
        }

        let rows = try modelContext.fetch(FetchDescriptor<CachedReview>())
        let rowsByID = Dictionary(uniqueKeysWithValues: rows.map { ($0.id, $0) })
        let reviews = record.reviewIDs.compactMap { rowsByID[$0] }.map { row in
            Review(
                id: row.id,
                author: row.author,
                content: row.content,
                avatarURL: row.avatarURLString.flatMap(URL.init(string:)),
                createdAt: row.createdAt
            )
        }

        return CachedReviews(reviews: reviews, totalPages: record.totalPages, fetchedAt: record.fetchedAt)
    }

    func saveReviews(
        _ reviews: [Review],
        movieID: Int,
        page: Int,
        totalPages: Int,
        fetchedAt: Date
    ) async throws {
        let ids = Set(reviews.map(\.id))
        let reviewDescriptor = FetchDescriptor<CachedReview>(
            predicate: #Predicate { ids.contains($0.id) }
        )
        let existing = Dictionary(
            uniqueKeysWithValues: try modelContext.fetch(reviewDescriptor).map { ($0.id, $0) }
        )

        for review in reviews {
            if let row = existing[review.id] {
                row.update(with: review, fetchedAt: fetchedAt)
            } else {
                modelContext.insert(CachedReview(review: review, fetchedAt: fetchedAt))
            }
        }

        let key = CachedReviewPageRecord.key(movieID: movieID, page: page)
        let recordDescriptor = FetchDescriptor<CachedReviewPageRecord>(
            predicate: #Predicate { $0.key == key }
        )
        for record in try modelContext.fetch(recordDescriptor) {
            modelContext.delete(record)
        }
        modelContext.insert(
            CachedReviewPageRecord(
                key: key,
                movieID: movieID,
                reviewIDs: reviews.map(\.id),
                totalPages: totalPages,
                fetchedAt: fetchedAt
            )
        )

        try modelContext.save()
    }

    func videos(movieID: Int) async throws -> CachedVideos? {
        let descriptor = FetchDescriptor<CachedVideoList>(
            predicate: #Predicate { $0.movieID == movieID }
        )
        guard let row = try modelContext.fetch(descriptor).first else { return nil }

        let count = min(row.ids.count, row.names.count, row.keys.count, row.sites.count, row.types.count, row.officials.count)
        let videos = (0..<count).map { index in
            Video(
                id: row.ids[index],
                name: row.names[index],
                key: row.keys[index],
                site: row.sites[index],
                type: row.types[index],
                official: row.officials[index]
            )
        }
        return CachedVideos(videos: videos, fetchedAt: row.fetchedAt)
    }

    func saveVideos(_ videos: [Video], movieID: Int, fetchedAt: Date) async throws {
        let descriptor = FetchDescriptor<CachedVideoList>(
            predicate: #Predicate { $0.movieID == movieID }
        )
        if let row = try modelContext.fetch(descriptor).first {
            row.update(movieID: movieID, videos: videos, fetchedAt: fetchedAt)
        } else {
            modelContext.insert(CachedVideoList(movieID: movieID, videos: videos, fetchedAt: fetchedAt))
        }
        try modelContext.save()
    }

    func evictExpired(before date: Date) async throws {
        try evictGenres(before: date)
        try evictMovies(before: date)
        try evictPageRecords(before: date)
        try evictMovieDetails(before: date)
        try evictReviews(before: date)
        try evictReviewPageRecords(before: date)
        try evictVideoLists(before: date)
        try modelContext.save()
    }

    private func evictGenres(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedGenre>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }

    private func evictMovies(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedMovie>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }

    private func evictPageRecords(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedPageRecord>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }

    private func evictMovieDetails(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedMovieDetail>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }

    private func evictReviews(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedReview>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }

    private func evictReviewPageRecords(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedReviewPageRecord>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }

    private func evictVideoLists(before date: Date) throws {
        let descriptor = FetchDescriptor<CachedVideoList>(predicate: #Predicate { $0.fetchedAt < date })
        for row in try modelContext.fetch(descriptor) { modelContext.delete(row) }
    }
}
