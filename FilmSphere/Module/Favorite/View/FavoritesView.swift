//
//  FavoritesView.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import SwiftUI

/// View displaying the user's favorite movies with search and removal options.
struct FavoritesView: View {
    /// State object for the favorites view model.
    @StateObject private var viewModel: FavoritesViewModel
    /// Environment object for favorites manager.
    @EnvironmentObject private var favoritesManager: FavoritesManager
    /// State to show the remove confirmation alert.
    @State private var showingRemoveAlert = false
    /// The movie selected for removal.
    @State private var movieToRemove: Movie?
    
    /// Initializes the view with the favorites view model.
    init() {
        _viewModel = StateObject(wrappedValue: FavoritesViewModel(favoritesManager: FavoritesManager.shared))
    }
    
    /// The body of the favorites view.
    var body: some View {
        ZStack {
            NavigationView {
                VStack {
                    searchBar
                    if viewModel.isLoading {
                        ProgressView()
                    } else if viewModel.favoriteMovies.isEmpty {
                        emptyState
                    } else {
                        favoritesList
                    }
                    Spacer()
                }
                .onAppear {
                    viewModel.loadFavorites()
                }
                .navigationTitle("Favorites")
            }
            .background(Color.black.edgesIgnoringSafeArea(.all))
            .blur(radius: showingRemoveAlert ? 3 : 0)
            
            // For showing the confirmation alert when user want to remove favorite
            if showingRemoveAlert {
                ConfirmationView(
                    title: "Remove from Favorites",
                    message: "Are you sure you want to remove \"\(movieToRemove?.title ?? "")\" from your favorites?",
                    confirmText: "Remove",
                    cancelText: "Cancel",
                    onConfirm: {
                        if let movie = movieToRemove {
                            viewModel.removeFavorite(movieID: movie.id)
                        }
                        showingRemoveAlert = false
                    },
                    onCancel: {
                        showingRemoveAlert = false
                    }
                )
            }
        }
    }
    
    /// Search bar for filtering favorite movies.
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search favorites...", text: $viewModel.searchQuery)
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
    
    /// Empty state view when no favorites are present.
    private var emptyState: some View {
        VStack(spacing: 5) {
            Image(systemName: "heart.slash")
                .resizable()
                .frame(width: 60, height: 60)
                .foregroundColor(.gray)
                .padding(.bottom, 10)
            Text("No favorites yet")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Text("Mark movies as favorite to see them here")
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 50)
    }
    
    /// Scrollable grid list of favorite movies.
    private var favoritesList: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                ForEach(viewModel.filteredMovies) { movie in
                    NavigationLink(destination: MovieDetailView(movieID: movie.id)) {
                        FavoriteMovieCardView(movie: movie, onRemove: {
                            movieToRemove = movie
                            showingRemoveAlert = true
                        })
                    }
                }
            }
            .padding()
        }
    }
}

/// Card view for displaying a favorite movie with remove option.
struct FavoriteMovieCardView: View {
    /// The movie to display.
    let movie: Movie
    /// Closure to call when remove button is tapped.
    let onRemove: () -> Void
    
    /// The body of the favorite movie card view.
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading) {
                posterImage
                    .frame(height: 250)
                    .cornerRadius(15)
                    .shadow(color: .red.opacity(0.3), radius: 10)
                movieInfo
            }
            removeButton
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
    
    /// Button to remove the movie from favorites.
    private var removeButton: some View {
        Button(action: onRemove) {
            Image(systemName: "xmark.circle.fill")
                .foregroundColor(.white)
                .padding(4)
                .background(Color.red.opacity(0.8))
                .clipShape(Circle())
                .padding(4)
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
                if let releaseDate = movie.releaseDate, let year = Calendar.current.dateComponents([.year], from: ISO8601DateFormatter().date(from: releaseDate) ?? Date()).year {
                    Text("\(year)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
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
