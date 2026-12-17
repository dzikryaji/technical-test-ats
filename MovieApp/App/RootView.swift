import SwiftUI

struct RootView: View {
    @State private var dependencies: AppDependencies
    @Environment(\.openURL) private var openURL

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
            TrailerPlayerBuilder.build(item: item) { url in
                openURL(url)
            }
        }
    }
}

#Preview {
    RootView()
}
