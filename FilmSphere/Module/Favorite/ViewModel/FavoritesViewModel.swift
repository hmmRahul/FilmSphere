//
//  FavoritesViewModel.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation
import Combine
import SwiftUICore

class FavoritesViewModel: ObservableObject {
    @Published var favoriteMovies: [Movie] = []
    @Published var filteredMovies: [Movie] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchQuery = ""
    
    @ObservedObject var favoritesManager: FavoritesManager
    private var cancellables = Set<AnyCancellable>()
    
    init(favoritesManager: FavoritesManager) {
        self.favoritesManager = favoritesManager
        
        favoritesManager.$favorites
            .sink { [weak self] _ in
                self?.loadFavorites()
            }
            .store(in: &cancellables)
        
        $searchQuery
            .combineLatest($favoriteMovies)
            .map { query, movies in
                query.isEmpty ? movies : movies.filter { $0.title.lowercased().contains(query.lowercased()) }
            }
            .assign(to: &$filteredMovies)
        
        loadFavorites()
    }
    
    func loadFavorites() {
        isLoading = false  // Reset loading state
        errorMessage = nil
        
        // Get movies directly from stored favorites
        favoriteMovies = favoritesManager.favorites.compactMap { $0.getMovie() }
        filteredMovies = favoriteMovies
    }
    
    func removeFavorite(movieID: Int) {
        if let movie = favoritesManager.getFavoriteMovie(movieID: movieID) {
            favoritesManager.toggleFavorite(movie: movie)
        }
        // Immediately update the UI
        favoriteMovies.removeAll { $0.id == movieID }
    }
}
