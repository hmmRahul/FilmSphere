//
//  AllMoviesViewModel.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation
import Combine

/// ViewModel responsible for managing the list of movies, including fetching popular movies, searching, and pagination.
class AllMoviesViewModel: ObservableObject {
    /// Published array of movies to display.
    @Published var movies: [Movie] = []
    /// Indicates if the initial load is in progress.
    @Published var isLoading = false
    /// Error message to display if something goes wrong.
    @Published var errorMessage: String?
    /// Current search query entered by the user.
    @Published var searchQuery = ""
    /// Indicates if a search is currently active.
    @Published var isSearching = false
    /// Indicates if more movies are being loaded for pagination.
    @Published var isLoadingMore = false
    
    /// Current page for pagination.
    private var currentPage = 1
    /// Total number of pages available.
    private var totalPages = 1
    /// Set of cancellables for Combine subscriptions.
    private var cancellables = Set<AnyCancellable>()
    
    /// Initializes the ViewModel and sets up search query observation.
    init() {
        $searchQuery
            .dropFirst()
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                if query.isEmpty {
                    self?.resetAndFetchPopularMovies()
                } else {
                    self?.resetAndSearchMovies(query: query)
                }
            }
            .store(in: &cancellables)
    }
    
    /// Fetches popular movies from the API with pagination support.
    func fetchPopularMovies() {
        guard !isLoading && !isLoadingMore && currentPage <= totalPages else {
            return
        }
        isLoading = currentPage == 1
        isLoadingMore = currentPage > 1
        errorMessage = nil
        Task { [weak self] in
            guard let self = self else { return }
            do {
                let response: MovieResponse = try await APIService.shared.fetch(endpoint: .popularMovies(page: self.currentPage))
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    if self.currentPage == 1 {
                        self.movies = response.results
                    } else {
                        self.movies.append(contentsOf: response.results)
                    }
                    self.totalPages = response.totalPages ?? 1
                    self.currentPage += 1
                    self.isLoading = false
                    self.isLoadingMore = false
                    self.isSearching = false
                }
            } catch {
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.errorMessage = "Failed to load movies list. Please try again."
                    self.isLoading = false
                    self.isLoadingMore = false
                }
            }
        }
    }
    
    /// Searches for movies based on the query.
    /// - Parameter query: The search query string.
    func searchMovies(query: String) {
        guard !query.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        isSearching = true
        Task { [weak self] in
            guard let self = self else { return }
            do {
                let response: MovieResponse = try await APIService.shared.fetch(endpoint: .searchMovies(query: query, page: 1))
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.movies = response.results
                    self.isLoading = false
                }
            } catch {
                await MainActor.run { [weak self] in
                    guard let self = self else { return }
                    self.errorMessage = "Failed to search movies. Please try again."
                    self.isLoading = false
                }
            }
        }
    }
    
    /// Loads more movies for pagination.
    func loadMoreMovies() {
        if !isSearching {
            fetchPopularMovies()
        }
    }
    
    /// Resets pagination and fetches popular movies from the beginning.
    func resetAndFetchPopularMovies() {
        currentPage = 1
        totalPages = 1
        fetchPopularMovies()
    }
    
    /// Resets and performs a new search.
    /// - Parameter query: The search query string.
    func resetAndSearchMovies(query: String) {
        searchMovies(query: query)
    }
    
    /// Retries the last operation (fetch or search).
    func retry() {
        if searchQuery.isEmpty {
            resetAndFetchPopularMovies()
        } else {
            searchMovies(query: searchQuery)
        }
    }
}
