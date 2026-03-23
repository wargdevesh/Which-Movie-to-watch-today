//
//  ContentView.swift
//  AgenticCodinnngggg
//
//  Created by Devesh Pandey on 20/03/26.
//

import SDWebImageSwiftUI
import SwiftUI

struct ContentView: View {
    @State private var viewModel: ContentViewModel

    private let onCardTapped: (IMDbTitle) -> Void

    init(
        viewModel: ContentViewModel,
        onCardTapped: @escaping (IMDbTitle) -> Void = { _ in }
    ) {
        _viewModel = State(initialValue: viewModel)
        self.onCardTapped = onCardTapped
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle, .loading:
                ProgressView("Loading cast titles...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .offline:
                OfflineStateView {
                    Task {
                        await viewModel.refresh()
                    }
                }
            case .failed(let message):
                ContentUnavailableView(
                    "Request Failed",
                    systemImage: "network.slash",
                    description: Text(message)
                )
            case .loaded:
                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                        Section {
                            ForEach(viewModel.titles) { title in
                                TitleCardView(
                                    title: title,
                                    onCardTapped: {
                                        onCardTapped(title)
                                    },
                                    onLikeTapped: {
                                        Task {
                                            await viewModel.toggleLike(for: title.id)
                                        }
                                    }
                                )
                            }
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .refreshable {
                    await viewModel.refresh()
                }
            }
        }
        .background(Color(.systemBackground))
        .task {
            await viewModel.loadTitles(for: "nm0000190")
        }
    }
}

private struct TitleCardView: View {
    let title: IMDbTitle
    let onCardTapped: () -> Void
    let onLikeTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .topTrailing) {
                WebImage(url: title.primaryImage) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding()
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
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding()

                        Image(systemName: "photo")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundStyle(.white.opacity(0.9))
                            .frame(width: 150, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .padding()
                    }
                }
                .indicator(.activity)
                .transition(.fade(duration: 0.25))
                .frame(maxWidth: .infinity)
                .padding()
                .padding(.horizontal, 40)
                .frame(height: 300)
                .clipped()

                Button(action: onLikeTapped) {
                    Image(systemName: title.isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(title.isLiked ? .red : .white)
                        .padding(10)
                        .background(.black.opacity(0.24), in: Circle())
                }
                .buttonStyle(.plain)
                .padding(14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

            VStack(alignment: .leading) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(title.primaryTitle)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Spacer(minLength: 8)

                    if let averageRating = title.averageRating {
                        Label {
                            Text(averageRating.formatted(.number.precision(.fractionLength(1))))
                        } icon: {
                            Image(systemName: "star.fill")
                        }
                        .font(.headline)
                        .foregroundStyle(.primary)
                    }
                }

                Text(subtitleText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(dateText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(bottomText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .underline()
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(.systemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
        .contentShape(Rectangle())
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .onTapGesture(perform: onCardTapped)
    }

    private var subtitleText: String {
        var components: [String] = []

        if let runtimeMinutes = title.runtimeMinutes {
            components.append("\(runtimeMinutes) min")
        }

        if let primaryGenre = title.genres?.first {
            components.append(primaryGenre)
        }

        if components.isEmpty {
            components.append(title.type.capitalized)
        }

        return components.joined(separator: " away")
    }

    private var dateText: String {
        if let releaseDate = title.releaseDate, let date = Self.inputDateFormatter.date(from: releaseDate) {
            return Self.outputDateFormatter.string(from: date)
        }

        if let startYear = title.startYear {
            return String(startYear)
        }

        return "Coming soon"
    }

    private var bottomText: String {
        if let votes = title.numVotes {
            return "\(votes.formatted(.number.grouping(.automatic))) votes total"
        }

        return "No votes yet"
    }

    private static let inputDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    private static let outputDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
}

#Preview {
    ContentView(viewModel: ContentViewModel())
}
