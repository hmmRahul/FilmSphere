//
//  MovieDetailView.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import SwiftUI

/// View displaying detailed information about a movie, including backdrop, trailer, cast, and favorite toggle.
struct MovieDetailView: View {
    /// The ID of the movie to display.
    let movieID: Int
    /// State object for the movie detail view model.
    @StateObject private var viewModel: MovieDetailViewModel
    /// Environment object for favorites manager.
    @EnvironmentObject private var favoritesManager: FavoritesManager
    /// State to track if overview text is expanded.
    @State private var isOverviewExpanded = false
    
    /// Initializes the view with the movie ID.
    /// - Parameter movieID: The ID of the movie to fetch and display.
    init(movieID: Int) {
        self.movieID = movieID
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(movieID: movieID))
    }
    
    /// The body of the movie detail view.
    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView()
                    .padding(.top, 70)
            } else if let error = viewModel.errorMessage {
                errorView(message: error)
            } else if let movie = viewModel.movie {
                movieDetailContent(movie: movie)
            }
        }
        .background(Color.black.edgesIgnoringSafeArea(.all))
        .navigationBarItems(trailing: favoriteButton)
    }
    
    /// Favorite button in the navigation bar.
    private var favoriteButton: some View {
        Group {
            if let movie = viewModel.movie {
                Button(action: {
                    favoritesManager.toggleFavorite(movie: movie)
                }) {
                    Image(systemName: favoritesManager.isFavorite(movieID: movie.id) ? "heart.fill" : "heart")
                        .foregroundColor(favoritesManager.isFavorite(movieID: movie.id) ? .red : .white)
                        .frame(width: 30, height: 30)
                }
            }
        }
    }
    
    /// Main content view for movie details.
    /// - Parameter movie: The movie to display.
    /// - Returns: A view containing all movie detail sections.
    private func movieDetailContent(movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            backdropImage(movie: movie)
            movieInfoSection(movie: movie)
            trailerSection(movie: movie)
            castSection(movie: movie)
        }
        .padding(.bottom)
    }
    
    /// Backdrop image with overlay text.
    /// - Parameter movie: The movie for the backdrop.
    /// - Returns: A view with the backdrop image and title overlay.
    private func backdropImage(movie: Movie) -> some View {
        CachedAsyncImage(url: movie.backdropURL) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 250)
                .clipped()
                .overlay(
                    Rectangle().fill(
                        LinearGradient(gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.8)]), startPoint: .top, endPoint: .bottom)
                    )
                )
        } placeholder: {
            Rectangle().fill(Color.gray.opacity(0.5)).frame(height: 250)
        }
        .overlay(alignment: .leading) {
            VStack(alignment: .leading) {
                Spacer()
                Text(movie.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .lineLimit(2)
                    .foregroundColor(.white)
                    .padding(.horizontal)
                HStack {
                    Text("⭐ \(movie.rating)")
                        .foregroundColor(.yellow)
                    Text("•")
                        .foregroundColor(.white)
                    Text("\(movie.releaseYear)")
                        .foregroundColor(.white)
                    Text("•")
                        .foregroundColor(.white)
                    Text(movie.duration)
                        .foregroundColor(.white)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
    }
    
    
    /// Trailer section with video player.
    /// - Parameter movie: The movie for the trailer.
    /// - Returns: A view containing the trailer video or placeholder.
    private func trailerSection(movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trailer")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            Group {
                if let trailer = movie.trailer {
                    VideoPlayerView(videoID: trailer.key)
                        .frame(height: 250)
                        .cornerRadius(15)
                        .padding(.horizontal)
                } else {
                    Text("No trailer available")
                        .foregroundColor(.gray)
                        .frame(height: 250)
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(15)
                        .padding(.horizontal)
                }
            }
        }
    }
    
    /// Movie information section with overview and genres.
    /// - Parameter movie: The movie for the info.
    /// - Returns: A view with overview text and genre tags.
    private func movieInfoSection(movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let overview = movie.overview {
                VStack(alignment: .leading, spacing: 8) {
                    OverviewTextView(text: overview, isExpanded: $isOverviewExpanded)
                }
            }
            
            HStack(spacing: 16) {
                if let genres = movie.genres {
                    ForEach(genres.prefix(3), id: \.id) { genre in
                        Text(genre.name)
                            .font(.subheadline)
                            .foregroundColor(.red)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.2))
                            .cornerRadius(20)
                    }
                }
            }
        }
        .padding(.horizontal)
    }
    
    /// Cast section with horizontal scroll of cast members.
    /// - Parameter movie: The movie for the cast.
    /// - Returns: A view with cast list.
    private func castSection(movie: Movie) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cast")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            if let credits = movie.credits {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(credits.cast.prefix(10), id: \.id) { cast in
                            castView(cast: cast)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    /// Individual cast member view.
    /// - Parameter cast: The cast member to display.
    /// - Returns: A view with cast photo, name, and character.
    private func castView(cast: Cast) -> some View {
        VStack {
            CachedAsyncImage(url: cast.profileURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
            } placeholder: {
                Circle()
                    .fill(Color.gray)
                    .frame(width: 80, height: 80)
            }
            
            Text(cast.name)
                .font(.caption)
                .foregroundColor(.white)
                .lineLimit(1)
            Text(cast.character)
                .font(.caption2)
                .foregroundColor(.gray)
                .lineLimit(1)
        }
        .frame(width: 80)
    }
    
    /// Error view displayed when loading fails.
    /// - Parameter message: The error message to display.
    /// - Returns: A view showing the error and retry option.
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
                .frame(height: 100)
            Image(systemName: "wifi.slash")
                .resizable()
                .frame(width: 60, height: 60)
                .foregroundColor(.gray)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(.white)
            Button(action: viewModel.retry) {
                Text("Retry")
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.red.opacity(0.2))
                    .cornerRadius(8)
            }
        }
        .padding(.horizontal, 20)
    }
}
