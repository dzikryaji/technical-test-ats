import SwiftUI

struct MovieRowView: View {
    let movie: Movie

    private var year: String {
        guard movie.releaseDate.count >= 4 else { return "Unknown year" }
        return String(movie.releaseDate.prefix(4))
    }

    var body: some View {
        HStack(spacing: 12) {
            RemoteImageView(path: movie.posterPath, size: "w92")
                .frame(width: 48, height: 72)
                .background(.quaternary)
                .clipShape(.rect(cornerRadius: 6))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.headline)
                HStack(spacing: 8) {
                    Text(year)
                    Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 72)
        .padding(.vertical, 4)
        .contentShape(.rect)
    }
}

#Preview {
    MovieRowView(
        movie: Movie(
            id: 1,
            title: "Mad Max: Fury Road",
            posterPath: nil,
            releaseDate: "2015-05-15",
            voteAverage: 8.1,
            overview: "A story of survival."
        )
    )
    .padding()
}
