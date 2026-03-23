//
//  LikedMoviesView.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import SDWebImageSwiftUI
import SwiftUI

struct LikedMoviesView: View {
    @State private var viewModel: LikedMoviesViewModel

    init(viewModel: LikedMoviesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView("Loading liked movies...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .empty:
                ContentUnavailableView(
                    "No Liked Movies",
                    systemImage: "heart.slash",
                    description: Text("Movies you like will appear here.")
                )
            case .failed(let message):
                ContentUnavailableView(
                    "Unable to Load",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )
            case .loaded:
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.movies) { movie in
                            LikedMovieCard(movie: movie) {
                                Task {
                                    await viewModel.delete(movieID: movie.id)
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .task {
            await viewModel.load()
        }
    }
}

private struct LikedMovieCard: View {
    let movie: LikedMovie
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            WebImage(url: movie.primaryImageURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(.systemGray5))

                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                }
            }
            .indicator(.activity)
            .frame(width: 96, height: 128)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text(movie.primaryTitle)
                    .font(.headline)
                    .lineLimit(2)

                Text(releaseText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let averageRating = movie.averageRating {
                    Label {
                        Text(String(format: "%.1f", averageRating))
                    } icon: {
                        Image(systemName: "star.fill")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }

                Text(movie.description ?? "No description available.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)

                Button("Delete", role: .destructive, action: onDelete)
                    .font(.subheadline.weight(.semibold))
                    .padding(.top, 4)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }

    private var releaseText: String {
        if let startYear = movie.startYear {
            return String(startYear)
        }

        return movie.releaseDate ?? "Unknown release"
    }
}
