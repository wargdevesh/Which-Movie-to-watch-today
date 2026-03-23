//
//  TitleDetailView.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import SDWebImageSwiftUI
import SwiftUI

struct TitleDetailView: View {
    let title: IMDbTitle

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                WebImage(url: title.primaryImage) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ZStack {
                        LinearGradient(
                            colors: [
                                Color(.systemGray5),
                                Color(.systemGray4)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Image(systemName: "photo")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
                .indicator(.activity)
                .transition(.fade(duration: 0.25))
                .frame(maxWidth: .infinity)
               // .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                Text(title.primaryTitle)
                    .font(.title2.weight(.semibold))

                Text(subtitleText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(title.description ?? "No description available.")
                    .font(.body)
            }
            .padding(24)
        }
    }

    private var subtitleText: String {
        var components: [String] = [title.type.capitalized]

        if let startYear = title.startYear {
            components.append(String(startYear))
        }

        if let averageRating = title.averageRating {
            components.append(String(format: "%.1f", averageRating))
        }

        return components.joined(separator: " • ")
    }
}
