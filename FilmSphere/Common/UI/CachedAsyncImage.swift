//
//  ImageCache.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import Foundation
import SwiftUI

/// A view that asynchronously loads and caches images from a URL.
struct CachedAsyncImage: View {
    /// State object for loading the image.
    @StateObject private var loader: ImageLoader
    /// Closure to build the content view with the loaded image.
    private let content: (Image) -> AnyView
    /// Closure to build the placeholder view while loading.
    private let placeholder: () -> AnyView
    
    /// Initializes the cached async image view.
    /// - Parameters:
    ///   - url: The URL of the image to load.
    ///   - content: A view builder for the loaded image.
    ///   - placeholder: A view builder for the placeholder.
    init(url: URL?, @ViewBuilder content: @escaping (Image) -> some View, @ViewBuilder placeholder: @escaping () -> some View) {
        self.content = { image in AnyView(content(image)) }
        self.placeholder = { AnyView(placeholder()) }
        _loader = StateObject(wrappedValue: ImageLoader(url: url ?? URL(string: "https://via.placeholder.com/150")!))
    }
    
    /// The body of the cached async image view.
    var body: some View {
        if let image = loader.image {
            content(Image(uiImage: image))
        } else {
            placeholder()
        }
    }
}

/// Singleton cache for storing images in memory.
class ImageCache {
    /// Shared instance of the image cache.
    static let shared = ImageCache()
    
    /// NSCache for storing images with string keys.
    private let cache = NSCache<NSString, UIImage>()
    
    /// Private initializer to enforce singleton pattern.
    private init() {}
    
    /// Retrieves an image from the cache.
    /// - Parameter key: The key for the cached image.
    /// - Returns: The cached image or nil if not found.
    func getImage(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    /// Stores an image in the cache.
    /// - Parameters:
    ///   - image: The image to cache.
    ///   - key: The key for the image.
    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}

/// Observable object that loads an image from a URL with caching.
class ImageLoader: ObservableObject {
    /// Published property for the loaded image.
    @Published var image: UIImage?
    /// Published property indicating if loading is in progress.
    @Published var isLoading = false
    
    /// The URL of the image to load.
    private var url: URL
    /// The URL session data task for loading the image.
    private var task: URLSessionDataTask?
    
    /// Initializes the image loader with a URL.
    /// - Parameter url: The URL of the image.
    init(url: URL) {
        self.url = url
        load()
    }
    
    /// Loads the image, checking cache first, then fetching from network.
    private func load() {
        if let cachedImage = ImageCache.shared.getImage(forKey: url.absoluteString) {
            self.image = cachedImage
            return
        }
        
        isLoading = true
        task = URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, let image = UIImage(data: data), error == nil else {
                DispatchQueue.main.async {
                    self.isLoading = false
                }
                return
            }
            
            ImageCache.shared.setImage(image, forKey: self.url.absoluteString)
            DispatchQueue.main.async {
                self.image = image
                self.isLoading = false
            }
        }
        task?.resume()
    }
    
    /// Cancels the ongoing image loading task.
    func cancel() {
        task?.cancel()
    }
}
