//
//  FavoritesManager.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation
import SwiftData

/// Singleton manager for handling favorite movies using SwiftData.
class FavoritesManager: ObservableObject {
    /// Shared instance of the favorites manager.
    static let shared = FavoritesManager()
    
    /// Published array of favorite movies with complete data.
    @Published var favorites: [FavoriteMovie] = []
    
    /// Model context for SwiftData operations.
    var modelContext: ModelContext?
    
    /// Private initializer to enforce singleton pattern.
    private init() {}
    
    /// Sets the model context and loads existing favorites.
    /// - Parameter context: The ModelContext to use for data operations.
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadFavorites()
    }
    
    /// Toggles the favorite status of a movie.
    /// - Parameter movie: The complete movie object to toggle as favorite.
    func toggleFavorite(movie: Movie) {
        guard let modelContext = modelContext else { return }
        
        if let existing = favorites.first(where: { $0.id == movie.id }) {
            modelContext.delete(existing)
            favorites.removeAll { $0.id == movie.id }
        } else {
            let newFavorite = FavoriteMovie(movie: movie)
            modelContext.insert(newFavorite)
            favorites.insert(newFavorite, at: 0)
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Error saving favorites: \(error)")
        }
    }
    
    /// Checks if a movie is marked as favorite.
    /// - Parameter movieID: The ID of the movie to check.
    /// - Returns: True if the movie is a favorite, false otherwise.
    func isFavorite(movieID: Int) -> Bool {
        favoriteIDs.contains(movieID)
    }
    
    /// Computed set of favorite movie IDs for efficient lookups.
    var favoriteIDs: Set<Int> {
        Set(favorites.map { $0.id })
    }
    
    /// Gets the complete movie object for a favorite by ID.
    /// - Parameter movieID: The ID of the movie to retrieve.
    /// - Returns: The complete movie object if it's a favorite, nil otherwise.
    func getFavoriteMovie(movieID: Int) -> Movie? {
        favorites.first(where: { $0.id == movieID })?.getMovie()
    }
    
    /// Loads all favorite movies from the persistent store.
    private func loadFavorites() {
        guard let modelContext = modelContext else { return }
        
        do {
            let descriptor = FetchDescriptor<FavoriteMovie>(sortBy: [SortDescriptor(\.dateAdded, order: .reverse)])
            favorites = try modelContext.fetch(descriptor)
        } catch {
            print("Error loading favorites: \(error)")
        }
    }
}
