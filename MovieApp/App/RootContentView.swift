import SwiftUI

struct RootContentView: View {
    let dependencies: AppDependencies

    var body: some View {
        if let repository = dependencies.repository {
            GenreListBuilder.build(repository: repository, navigator: dependencies.navigator)
        } else {
            ErrorStateView(
                title: "Configuration required",
                message: dependencies.configurationMessage ?? "Add a TMDB access token to Secrets.plist.",
                onRetry: nil
            )
        }
    }
}

#Preview {
    RootContentView(dependencies: AppDependencies())
}
