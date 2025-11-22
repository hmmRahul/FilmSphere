//
//  AllMoviesView.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import SwiftUI

/// View displaying the list of movies with search and pagination.
struct AllMoviesView: View {
    /// State object for the movies view model.
    @StateObject private var viewModel = AllMoviesViewModel()
    /// Environment object for favorites manager.
    @EnvironmentObject private var favoritesManager: FavoritesManager
    
    /// The body of the all movies view.
    var body: some View {
        NavigationView {
            VStack {
                searchBar
                if viewModel.isLoading {
                    ProgressView()
                        .padding(.top, 50)
                } else if let error = viewModel.errorMessage {
                    errorView(message: error)
                } else {
                    moviesList
                }
                Spacer()
            }
            .navigationTitle("FilmSphere")
        }
    }
    
    /// Search bar view for entering movie queries.
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search movies...", text: $viewModel.searchQuery)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(.white)
            if !viewModel.searchQuery.isEmpty {
                Button(action: {
                    viewModel.searchQuery = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(10)
        .padding(.horizontal)
    }
    
    /// Scrollable list of movies in a grid layout.
    private var moviesList: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                ForEach(viewModel.movies) { movie in
                    NavigationLink(destination: MovieDetailView(movieID: movie.id)) {
                        MovieCardView(movie: movie)
                    }
                }
                // For pagination
                Color.clear
                    .frame(height: 1)
                    .onAppear {
                        viewModel.loadMoreMovies()
                    }
            }
            .padding()
        }
        .background(Color.black.edgesIgnoringSafeArea(.all))
        .overlay(alignment: .bottom) {
            if viewModel.isLoadingMore {
                ProgressView()
            }
        }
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

/// Card view for displaying a movie in the grid.
struct MovieCardView: View {
    /// The movie to display.
    let movie: Movie
    /// Environment object for favorites manager.
    @EnvironmentObject private var favoritesManager: FavoritesManager
    
    /// The body of the movie card view.
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading) {
                posterImage
                    .frame(height: 250)
                    .cornerRadius(15)
                    .shadow(color: .red.opacity(0.3), radius: 10)
                movieInfo
            }
            favoriteButton
        }
        .background(Color(.systemBackground).opacity(0.1))
        .cornerRadius(15)
    }
    
    /// Poster image view with overlay gradient.
    private var posterImage: some View {
        CachedAsyncImage(url: movie.posterURL) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .clipped()
                .overlay(
                    Rectangle().fill(
                        LinearGradient(gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.7)]), startPoint: .top, endPoint: .bottom)
                    )
                )
        } placeholder: {
            Rectangle().fill(Color.gray.opacity(0.5))
        }
    }
    
    /// Button to toggle favorite status.
    private var favoriteButton: some View {
        Button(action: {
            favoritesManager.toggleFavorite(movie: movie)
        }) {
            Image(systemName: favoritesManager.isFavorite(movieID: movie.id) ? "heart.fill" : "heart")
                .resizable()
                .foregroundColor(favoritesManager.isFavorite(movieID: movie.id) ? .red : .white)
                .frame(width: 18, height: 18)
                .padding(12)
                .background(Color.black.opacity(0.6))
                .clipShape(Circle())
                .padding(8)
        }
    }
    
    /// Movie information including title, year, and rating.
    private var movieInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(movie.title)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
            HStack {
                Text("\(movie.releaseYear)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                Spacer()
                Text("⭐ \(movie.rating)")
                    .font(.subheadline)
                    .foregroundColor(.yellow)
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }
}
