//
//  APIService.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//
import Foundation

/// Singleton service for handling API requests to The Movie Database (TMDb).
class APIService {
    /// Shared instance of the API service.
    static let shared = APIService()
    /// Base URL for TMDb API.
    private let baseURL = "https://api.themoviedb.org/3/"
    
    /// Private initializer to enforce singleton pattern.
    private init() {}
    
    /// Fetches and decodes data from the specified API endpoint.
    /// - Parameter endpoint: The API endpoint to fetch from.
    /// - Returns: Decoded data of type T.
    /// - Throws: URLError if the request fails or decoding fails.
    func fetch<T: Decodable>(endpoint: APIEndpoint) async throws -> T {
        var components = URLComponents(string: baseURL + endpoint.path)!
        components.queryItems = endpoint.queryItems
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        return try decoder.decode(T.self, from: data)
    }
}
