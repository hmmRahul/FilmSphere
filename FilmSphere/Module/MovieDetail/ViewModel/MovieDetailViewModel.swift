//
//  MovieDetailViewModel.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation

class MovieDetailViewModel: ObservableObject {
    @Published var movie: Movie?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let movieID: Int
    
    init(movieID: Int) {
        self.movieID = movieID
        fetchMovieDetails()
    }
    
    func fetchMovieDetails() {
        isLoading = true
        errorMessage = nil
        Task { [weak self] in
            guard let self = self else { return }
            do {
                async let details: Movie = try APIService.shared.fetch(endpoint: .movieDetails(id: self.movieID))
                async let videos: MovieVideos = try APIService.shared.fetch(endpoint: .movieVideos(id: self.movieID))
                async let credits: Credits = try APIService.shared.fetch(endpoint: .movieCredits(id: self.movieID))
                
                let movieDetails = try await details
                let movieVideos = try await videos
                let movieCredits = try await credits
                
                let fullMovie = Movie(
                    id: movieDetails.id,
                    title: movieDetails.title,
                    posterPath: movieDetails.posterPath,
                    backdropPath: movieDetails.backdropPath,
                    voteAverage: movieDetails.voteAverage,
                    releaseDate: movieDetails.releaseDate,
                    overview: movieDetails.overview,
                    runtime: movieDetails.runtime,
                    genres: movieDetails.genres,
                    videos: movieVideos,
                    credits: movieCredits
                )
                
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.movie = fullMovie
                    self.isLoading = false
                }
            } catch {
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.errorMessage = "Failed to load movie detail. Please try again."
                    self.isLoading = false
                }
            }
        }
    }
    
    func retry() {
        fetchMovieDetails()
    }
}
