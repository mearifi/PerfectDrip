import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: 22))
                    .foregroundColor(star <= rating ? .brewBrown : .brewSeparator)
                    .onTapGesture { rating = star }
            }
        }
    }
}

struct StarRatingReadOnly: View {
    let rating: Int
    var maxRating: Int = 5

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: 14))
                    .foregroundColor(star <= rating ? .brewBrown : .brewSeparator)
            }
        }
    }
}
