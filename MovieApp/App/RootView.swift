import SwiftUI

struct RootView: View {
    @State private var dependencies: AppDependencies

    @MainActor
    init() {
        _dependencies = State(initialValue: AppDependencies())
    }

    var body: some View {
        @Bindable var navigator = dependencies.navigator
        NavigationStack(path: $navigator.path) {
            RootContentView(dependencies: dependencies)
                .navigationDestination(for: AppRoute.self) { route in
                    AppRouteDestinationView(route: route, dependencies: dependencies)
                }
        }
        .sheet(item: $navigator.trailer) { item in
            TrailerPlayerView(item: item)
        }
    }
}

#Preview {
    RootView()
}
