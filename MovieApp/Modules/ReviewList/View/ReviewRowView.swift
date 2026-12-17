import SwiftUI

struct ReviewRowView: View {
    let review: Review

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                avatar
                VStack(alignment: .leading, spacing: 2) {
                    Text(review.author)
                        .font(.headline)
                    if !review.createdAt.isEmpty {
                        Text(review.createdAt.prefix(10))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Text(review.content)
                .font(.body)
                .lineLimit(isExpanded ? nil : 6)

            if review.content.count > 180 {
                Button(isExpanded ? "Show less" : "Show more") {
                    isExpanded.toggle()
                }
                .font(.subheadline.weight(.medium))
                .buttonStyle(.plain)
                .foregroundStyle(.tint)
                .accessibilityLabel(isExpanded ? "Show less" : "Show more")
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var avatar: some View {
        if let avatarURL = review.avatarURL {
            AsyncImage(url: avatarURL) { phase in
                switch phase {
                case let .success(image):
                    image.resizable().scaledToFill()
                default:
                    placeholder
                }
            }
            .frame(width: 36, height: 36)
            .clipShape(.circle)
            .accessibilityHidden(true)
        } else {
            placeholder
                .frame(width: 36, height: 36)
                .clipShape(.circle)
                .accessibilityHidden(true)
        }
    }

    private var placeholder: some View {
        Image(systemName: "person.circle.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.secondary)
    }
}

#Preview {
    ReviewRowView(
        review: Review(
            id: "1",
            author: "Goddard",
            content: "Pretty awesome movie.",
            avatarURL: nil,
            createdAt: "2018-06-09T17:51:53.359Z"
        )
    )
    .padding()
}
