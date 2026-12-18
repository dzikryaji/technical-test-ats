import Foundation

enum PaginationFooter: Equatable, Sendable {
    case none
    case loading
    case retry
    case end
}

struct PaginationTracker<Item: Identifiable & Hashable & Sendable>: Sendable, Equatable
where Item.ID: Sendable {
    private(set) var items: [Item] = []
    private(set) var nextPage = 1
    private(set) var totalPages = 0
    private(set) var isLoading = false

    private let pageCap: Int
    private var hasLoaded = false
    private var lastFailed = false

    static var loadMoreThreshold: Int { 5 }

    init(pageCap: Int = 500) {
        self.pageCap = pageCap
    }

    var isFinished: Bool {
        hasLoaded && (totalPages <= 0 || nextPage > totalPages)
    }

    var footer: PaginationFooter {
        if isLoading { return .loading }
        if lastFailed { return .retry }
        if isFinished { return .end }
        return .none
    }

    func shouldLoadMore(after id: Item.ID, threshold: Int = Self.loadMoreThreshold) -> Bool {
        guard !isLoading, !isFinished, !lastFailed else { return false }
        guard let index = items.firstIndex(where: { $0.id == id }) else { return false }
        let triggerIndex = max(items.count - threshold, 0)
        return index >= triggerIndex
    }

    mutating func begin() -> Bool {
        guard !isLoading, !isFinished else { return false }
        isLoading = true
        lastFailed = false
        return true
    }

    mutating func finish(_ page: Page<Item>) {
        isLoading = false
        lastFailed = false
        hasLoaded = true
        totalPages = min(page.totalPages, pageCap)
        let knownIDs = Set(items.map(\.id))
        items.append(contentsOf: page.items.filter { !knownIDs.contains($0.id) })
        nextPage = page.page + 1
    }

    mutating func fail() {
        isLoading = false
        lastFailed = true
    }

    mutating func cancelLoad() {
        isLoading = false
    }

    mutating func reset() {
        items = []
        nextPage = 1
        totalPages = 0
        isLoading = false
        hasLoaded = false
        lastFailed = false
    }
}
