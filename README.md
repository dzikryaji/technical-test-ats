# MovieApp

MovieApp is a native iOS app that browses movies from The Movie Database (TMDB). It shows official movie genres, discovers movies by genre, shows movie details, lists user reviews, and plays a YouTube trailer when one is available.

## Features

- Browse official movie genres.
- Browse movies by selected genre with endless scrolling.
- View movie details including poster, backdrop, title, tagline, rating, release year, runtime, genres, and overview.
- Read user reviews with endless scrolling and expandable long content.
- Watch an official YouTube trailer from the movie detail screen.
- Show cached content with an offline banner when the network is unavailable.
- Show clear loading, empty, error, and retry states.
- Show no navigation title until the real movie title is available.

## Requirements

- Xcode 16 or newer
- iOS 17.0 simulator or device
- A TMDB API Read Access Token

No third-party libraries are used. The app uses Apple frameworks only (SwiftUI, SwiftData, Foundation, Observation, WebKit, XCTest/Swift Testing).

## Documentation

Repository map:

```text
MovieApp/                         Xcode project root
  MovieApp/                       App source
    App/                          App entry, dependencies, root navigation
    Common/
      Config/                     AppConfig and configuration errors
      Data/
        Cache/                    MovieCache protocol, SwiftData cache, cached models
        DTO/                      Decodable API response models
        Mapper/                   DTO to entity mapping
        Network/                  APIClient, URLSession client, endpoint, stub
        Repository/               MovieRepository protocol and TMDB implementation
      Entity/                     Shared value types (Genre, Movie, MovieDetail, Review, Video, Page, Loaded)
      Navigation/                 AppRoute, NavigationRouter, TrailerSheetItem
      Pagination/                 PaginationTracker
      UI/                         Shared state views and RemoteImageView
      Utilities/                  PresentationErrorMessage
    Modules/
      GenreList/                  Genre screen (Builder/Interactor/Presenter/Router/View)
      MovieList/                  Movie list screen
      MovieDetail/                Movie detail screen
      ReviewList/                 Review list screen
      TrailerPlayer/              Trailer sheet screen
  MovieAppTests/                  Unit tests mirroring Common and Modules
  MovieAppUITests/                UI tests
  README.md                       This file
```

Key files:

- `MovieApp/App/MovieAppApp.swift`: app entry point.
- `MovieApp/App/AppDependencies.swift`: composition root for config, cache, API client, repository, and navigator.
- `MovieApp/App/RootView.swift`: `NavigationStack` and trailer sheet presentation.
- `MovieApp/Common/Navigation/NavigationRouter.swift`: shared navigation path and trailer sheet state.
- `MovieApp/Common/Data/Repository/TMDBMovieRepository.swift`: cache/network policy implementation.
- `MovieApp/Common/Data/Cache/SwiftDataMovieCache.swift`: SwiftData-backed cache actor.
- `MovieApp/Common/Pagination/PaginationTracker.swift`: reusable endless scrolling state.

How to run:

1. Open `MovieApp.xcodeproj` in Xcode.
2. Create `MovieApp/Resources/Secrets.plist` from `MovieApp/Resources/Secrets.example.plist`.
3. Set `TMDB_ACCESS_TOKEN` to your TMDB Read Access Token.
4. Select the `MovieApp` scheme and an iPhone simulator.
5. Build and run.

Run commands from the project root:

```bash
xcodebuild build -project "MovieApp.xcodeproj" -scheme "MovieApp" -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'
xcodebuild test -project "MovieApp.xcodeproj" -scheme "MovieApp" -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5'
xcodebuild test -project "MovieApp.xcodeproj" -scheme "MovieApp" -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' -only-testing:MovieAppTests
xcodebuild test -project "MovieApp.xcodeproj" -scheme "MovieApp" -destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5' -only-testing:MovieAppUITests
```

`Secrets.plist` is ignored by git and must not be committed. Simulator builds do not require a signing team. Running on a physical device requires selecting your own development team in Xcode.

## How VIPER is implemented here

Example module: `Modules/GenreList`.

- **View** (`Modules/GenreList/View/GenreListView.swift`): SwiftUI view. Owns `GenreListPresenter` with `@State`, renders `GenreListViewState`, and forwards actions. It starts loading with `.task { await presenter.loadIfNeeded() }` and has no networking or business logic.
- **Interactor** (`Modules/GenreList/Interactor/GenreListInteractor.swift`): implements `GenreListInteractorProtocol`. Calls `MovieRepository.genres()` and returns domain data. No UI and no navigation.
- **Presenter** (`Modules/GenreList/Presenter/GenreListPresenter.swift`): `@MainActor @Observable`. Holds state, maps errors to user messages, prevents duplicate loads, and asks the router to navigate. Depends on `GenreListInteractorProtocol` and `GenreListRouterProtocol`.
- **Entity** (`Common/Entity/Genre.swift`, `Loaded.swift`): plain `Sendable` value types.
- **Router** (`Modules/GenreList/Router/GenreListRouter.swift`): implements `GenreListRouterProtocol`. Mutates `NavigationRouter` by pushing `.movieList`.
- **Builder** (`Modules/GenreList/Builder/GenreListBuilder.swift`): creates interactor, router, presenter, and returns the configured view.

Data flow for one action (tap a genre):

1. `GenreListContent` calls `onSelect(genre)`.
2. `GenreListView` forwards to `presenter.select(genre)`.
3. `GenreListPresenter` calls `router.showMovieList(genreID:genreName:)`.
4. `GenreListRouter` calls `navigator.push(.movieList(...))`.
5. `RootView`'s `NavigationStack` destination resolves `.movieList` and builds `MovieListView`.
6. `MovieListView.task` calls `presenter.loadIfNeeded()`.
7. `MovieListPresenter` sets loading state, calls `MovieListInteractor.movies(...)`.
8. `MovieListInteractor` calls `MovieRepository.movies(...)`.
9. `TMDBMovieRepository` checks SwiftData cache freshness, calls `URLSessionAPIClient` when needed, saves fresh data, or falls back to stale cache on network failure.
10. Presenter maps result into `MovieListViewState`, and SwiftUI renders content, empty, error, or offline banner.

Deliberate SwiftUI adaptations:

- No View protocol. The observable presenter state is the view contract.
- Presenters are `@MainActor @Observable` and owned by views in `@State`.
- Routers mutate a real `NavigationRouter` (`path` and `trailer` sheet state).
- Routes carry ids and small values only (`AppRoute`).
- Builders return views.
- Presenter `init` has no side effects. Work starts from `.task`.
- Shared entities are plain value types. SwiftData `@Model` types stay in `Common/Data/Cache`.

Protocols and testability:

- Protocols live beside implementations (`MovieListInteractorProtocol` in the interactor file, router/presenter-facing protocols in their files, `MovieRepository` and `MovieCache` in data layer).
- Unit tests inject mock interactors, spy routers, mock repositories, mock API clients, and mock caches.

Why VIPER fits here and what it costs:

- VIPER fits because each feature has clear boundaries: navigation, screen state, use case, and data access are separate and easy to test.
- The cost is more files and boilerplate than a simpler MVVM approach. For this small app it is heavier, but the module boundaries and protocol-based tests are explicit.

## Technology choices

- **SwiftUI**: declarative UI for screens, navigation, and state rendering.
- **Observation (`@Observable`)**: SwiftUI-native presenter state updates.
- **SwiftData**: local cache for genres, movie pages, movie details, reviews, and videos.
- **Swift 6 strict concurrency**: enabled for app and test targets; async work uses actors and `Sendable` value types.
- **async/await**: networking, repository, cache, and presenter loading flows.
- **Swift Testing**: unit tests for presenters, routers, repository, cache, mapping, config, and pagination.
- **No third-party libraries**: avoids dependency/setup risk and keeps behavior easy to review.
- **iOS 17 deployment target**: matches the project configuration.

## Requirements coverage

| User story | Screen / flow | Tests |
|---|---|---|
| List official movie genres | `GenreListView` | `GenreListPresenterTests`, `MovieRepositoryTests`, `GenreMapperTests`, `SwiftDataMovieCacheTests`, `testGenreListShowsGenres`, `testGenreListShowsErrorAndRetries`, `testOfflineGenreListShowsBanner` |
| List discover movies by selected genre | `MovieListView` from genre tap | `MovieListPresenterTests`, `MovieRepositoryMoviesTests`, `PaginationTrackerTests`, `testTappingGenreShowsMovieList`, `testMovieListRetryShowsMovies`, `testOfflineMovieListShowsBanner` |
| Show primary movie information | `MovieDetailView` from movie tap | `MovieDetailPresenterTests`, `MovieRepositoryDetailTests`, `MovieDetailMapperTests`, `SwiftDataMovieCacheDetailTests`, `testTappingMovieShowsDetail`, `testMovieDetailShowsRealTitleWithoutPlaceholder`, `testMovieDetailShowsErrorWhenRequestFails` |
| Show user reviews for a movie | `ReviewListView` from detail | `ReviewListPresenterTests`, `MovieRepositoryReviewsTests`, `ReviewMapperTests`, `SwiftDataMovieCacheReviewsTests`, `testMovieDetailShowsReviews`, `testReviewListShowsErrorWhenRequestFails` |
| Show movie trailer | Trailer sheet from detail | `TrailerPlayerInteractorTests`, `TrailerPlayerPresenterTests`, `MovieRepositoryVideosTests`, `SwiftDataMovieCacheVideosTests`, `testMovieDetailOpensTrailer`, `testMovieDetailHidesTrailerButtonWhenMissing` |
| Endless scrolling for movie list and reviews | `MovieListView`, `ReviewListView` | `PaginationTrackerTests`, `MovieListPresenterTests`, `ReviewListPresenterTests`, `testMovieListRetryShowsMovies`, `testMovieDetailShowsReviews` |
| Positive and negative cases | All screens | Unit tests across Common/Modules and UI tests in `MovieAppUITests/MovieAppUITests.swift` |

## Cache design

The app uses SwiftData for local persistence.

Why SwiftData:

- SwiftData is Apple's current native persistence framework for Swift.
- Swift models can be stored with less boilerplate than Core Data.
- The `@ModelActor` cache fits the app's async/await concurrency model.
- SwiftData uses SQLite storage and supports in-memory containers for tests.

Trade-offs:

- Core Data still offers more fine-grained control for complex graphs, heavy migrations, and older deployment targets.
- SwiftData model objects are not passed across layers. The cache stores and returns plain value types.
- Cached rows are kept lean and do not store image blobs.

Cache policy:

1. Fresh cache hit: return cached data without a network call.
2. Stale or missing cache: fetch from TMDB, save the result to cache, return the network result.
3. Network failure: return stale cached data and mark it as cached when available. If there is no cache, return an error.

Time to live values:

- Genres: 7 days
- Discover movie pages: 1 hour
- Movie details, reviews, and videos: 24 hours

Pull to refresh reloads page 1 and keeps existing content visible. On movie list refresh, cached pages for that genre are replaced only after a successful fetch so a failed refresh keeps old cached data. Cached records older than 30 days are evicted at launch. Records must outlive their TTL so stale fallback works offline.

Endless scrolling: when a row appears, the view calls the presenter (`MovieListPresenter.rowAppeared(_:)` / `ReviewListPresenter.rowAppeared(_:)`). The presenter asks `PaginationTracker.shouldLoadMore(after:threshold:)` (threshold 5). When a load is allowed, the presenter owns the next-page `Task` (not the view) and calls the interactor. A cancelled load (`CancellationError`, including `URLError.cancelled` mapped by `URLSessionAPIClient`) is not shown as an error; `PaginationTracker.cancelLoad()` returns the tracker to a non-failed state so a later row appearance can retry. Real failures set the retry footer and auto-load stays blocked until the user taps retry. Pull to refresh cancels the in-flight next-page task and resets the tracker.

## Networking

Networking uses `URLSession` with async/await. Responses are decoded with `JSONDecoder` using snake case conversion. The TMDB bearer token is read from `Secrets.plist` at runtime. Requests use a 15 second timeout so network failures surface quickly.

## Test coverage

Measured with Xcode code coverage (`xcodebuild test -enableCodeCoverage YES`, unit tests only, 153 tests in 39 suites):

| Layer | Coverage |
|---|---:|
| Presenters | 95.71% (335/350) |
| Interactors | 100.00% (51/51) |
| Repository (`TMDBMovieRepository`) | 100.00% (164/164) |
| Cache (`SwiftDataMovieCache` + models/policy) | 98.82% (420/425) |
| Mappers | 95.83% (92/96) |
| `PaginationTracker` | 100.00% (60/60) |

## Known limitations

- The app depends on TMDB availability and valid API credentials.
- Trailer playback uses an embedded YouTube web view. Playback behavior can vary by simulator, network conditions, and YouTube restrictions. The trailer sheet includes an Open in YouTube fallback.
- The app does not include authentication, favorites, or search.
- Offline mode shows previously cached data only.
