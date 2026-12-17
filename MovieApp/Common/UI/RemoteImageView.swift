import SwiftUI

struct RemoteImageView: View {
    let path: String?
    let size: String

    var body: some View {
        Group {
            if let url = Self.imageURL(path: path, size: size) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case let .success(image):
                        image.resizable().scaledToFill()
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
    }

    private var placeholder: some View {
        Image(systemName: "photo")
            .foregroundStyle(.secondary)
    }

    static func imageURL(path: String?, size: String) -> URL? {
        guard let path else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/\(size)\(path)")
    }
}

#Preview {
    RemoteImageView(path: nil, size: "w92")
        .frame(width: 60, height: 90)
}
