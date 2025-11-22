//
//  FavoriteMovie.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation
import SwiftData

/// SwiftData model for storing favorite movies with complete movie data.
@Model
class FavoriteMovie {
    /// Unique identifier for the movie.
    @Attribute(.unique) var id: Int
    /// Encoded movie data for persistence.
    var movieData: Data
    /// Date when the movie was added to favorites.
    var dateAdded: Date?
    
    /// Initializes a favorite movie with complete movie data.
    /// - Parameter movie: The complete movie object to store.
    init(movie: Movie) {
        self.id = movie.id
        // Encode the movie to Data for storage
        do {
            self.movieData = try JSONEncoder().encode(movie)
        } catch {
            // Fallback to empty data if encoding fails
            self.movieData = Data()
        }
        self.dateAdded = Date()
    }
    
    /// Decodes and returns the movie object.
    /// - Returns: The decoded movie object, or nil if decoding fails.
    func getMovie() -> Movie? {
        do {
            return try JSONDecoder().decode(Movie.self, from: movieData)
        } catch {
            return nil
        }
    }
}