import SwiftUI

struct GenreRowView: View {
    let genre: Genre

    var body: some View {
        HStack(spacing: 12) {
            Text(genre.name)
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .padding(.vertical, 4)
        .contentShape(.rect)
    }
}

#Preview {
    GenreRowView(genre: Genre(id: 28, name: "Action"))
        .padding()
}
