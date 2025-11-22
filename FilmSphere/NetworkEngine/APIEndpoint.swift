//
//  APIEndpoint.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//
import Foundation

enum APIEndpoint {
    case popularMovies(page: Int)
    case movieDetails(id: Int)
    case movieVideos(id: Int)
    case movieCredits(id: Int)
    case searchMovies(query: String, page: Int)
    
    var path: String {
        switch self {
        case .popularMovies:
            return "movie/popular"
        case .movieDetails(let id):
            return "movie/\(id)"
        case .movieVideos(let id):
            return "movie/\(id)/videos"
        case .movieCredits(let id):
            return "movie/\(id)/credits"
        case .searchMovies:
            return "search/movie"
        }
    }
    
    var queryItems: [URLQueryItem] {
        // Note: API key is kept static here for demo purpose but it should be well secured using Arkana or other methods.
        var items = [URLQueryItem(name: "api_key", value: "5983873bb250e2e8e060ddc3db6a5154")]
        switch self {
        case .popularMovies(let page):
            items.append(URLQueryItem(name: "page", value: "\(page)"))
        case .searchMovies(let query, let page):
            items.append(URLQueryItem(name: "query", value: query))
            items.append(URLQueryItem(name: "page", value: "\(page)"))
        default:
            break
        }
        return items
    }
}
