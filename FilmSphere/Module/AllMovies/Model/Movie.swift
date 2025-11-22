//
//  Movie.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation

/// Response structure for movie API calls containing a list of movies and pagination info.
struct MovieResponse: Codable {
    /// Array of movie results.
    let results: [Movie]
    /// Total number of pages available for pagination.
    let totalPages: Int?
}

/// Represents a movie with all its details from TMDb API.
struct Movie: Identifiable, Equatable, Codable {
    /// Unique identifier for the movie.
    let id: Int
    /// Title of the movie.
    let title: String
    /// Path to the movie's poster image.
    let posterPath: String?
    /// Path to the movie's backdrop image.
    let backdropPath: String?
    /// Average vote rating from users.
    let voteAverage: Double
    /// Release date of the movie.
    let releaseDate: String?
    /// Overview or synopsis of the movie.
    let overview: String?
    /// Runtime of the movie in minutes.
    let runtime: Int?
    /// List of genres associated with the movie.
    let genres: [Genre]?
    /// Videos associated with the movie, including trailers.
    let videos: MovieVideos?
    /// Credits including cast information.
    let credits: Credits?
    
    /// Computed URL for the movie's poster image.
    var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }
    
    /// Computed URL for the movie's backdrop image.
    var backdropURL: URL? {
        guard let backdropPath = backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w780\(backdropPath)")
    }
    
    /// Formatted duration string (e.g., "2h 30m").
    var duration: String {
        guard let runtime = runtime else { return "N/A" }
        let hours = runtime / 60
        let minutes = runtime % 60
        return "\(hours)h \(minutes)m"
    }
    
    /// Formatted rating string (e.g., "7.5").
    var rating: String {
        String(format: "%.1f", voteAverage)
    }
    
    /// The first YouTube trailer video for the movie.
    var trailer: Video? {
        videos?.results.first { $0.type == "Trailer" && $0.site == "YouTube" }
    }
    
    /// Equatable conformance based on movie ID.
    static func == (lhs: Movie, rhs: Movie) -> Bool {
        lhs.id == rhs.id
    }
    
    var releaseYear: String {
        if let releaseDate = releaseDate, let year = Calendar.current.dateComponents([.year], from: ISO8601DateFormatter().date(from: releaseDate) ?? Date()).year {
            return "\(year)"
        }
        return "N/A"
    }
}

/// Represents a movie genre.
struct Genre: Codable {
    /// Unique identifier for the genre.
    let id: Int
    /// Name of the genre.
    let name: String
}

/// Container for movie videos.
struct MovieVideos: Codable {
    /// Array of video results.
    let results: [Video]
}

/// Represents a video associated with a movie.
struct Video: Codable {
    /// YouTube video key.
    let key: String
    /// Name of the video.
    let name: String
    /// Site where the video is hosted (e.g., YouTube).
    let site: String
    /// Type of video (e.g., Trailer).
    let type: String
    
    /// Computed YouTube URL for the video.
    var youtubeURL: URL? {
        guard site == "YouTube" else { return nil }
        return URL(string: "https://www.youtube.com/watch?v=\(key)")
    }
}

/// Container for movie credits.
struct Credits: Codable {
    /// Array of cast members.
    let cast: [Cast]
}

/// Represents a cast member in a movie.
struct Cast: Codable {
    /// Unique identifier for the cast member.
    let id: Int
    /// Name of the cast member.
    let name: String
    /// Character played by the cast member.
    let character: String
    /// Path to the cast member's profile image.
    let profilePath: String?
    
    /// Computed URL for the cast member's profile image.
    var profileURL: URL? {
        guard let profilePath = profilePath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w185\(profilePath)")
    }
}
