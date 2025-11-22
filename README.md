# FilmSphere

A modern SwiftUI iOS application for browsing and discovering movies using The Movie Database (TMDb) API. Features include movie search, detailed views with trailers and cast information, and a favorites system with offline storage.

## Features

### Core Functionality
- **Movie Browsing**: Browse popular movies in a grid layout with posters and basic information
- **Search**: Real-time search functionality with debounced input for efficient API calls
- **Movie Details**: Comprehensive movie information including:
  - Backdrop and poster images
  - Release date, runtime, and rating
  - Genre information
  - Cast and crew details
  - YouTube trailer playback
  - Expandable movie overview with "Read More/Less" functionality
- **Favorites System**: 
  - Add/remove movies from favorites
  - Complete offline storage of favorite movies
  - Favorites sorted by most recently added
  - Search within favorites
- **Modern UI**: Clean, responsive design with smooth animations and transitions

### Technical Features
- **SwiftUI**: Declarative UI framework for iOS
- **SwiftData**: Modern persistence framework for offline favorites storage
- **Swift 6 Concurrency**: Async/await patterns with proper MainActor usage
- **Combine Framework**: Reactive programming for search debouncing
- **AVKit**: Video playback for movie trailers
- **Custom Components**: CachedAsyncImage for efficient image loading

## Setup

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0 or later (deployment target)

### TMDb API Setup
- A free dummy API key for testing is already setup in App. 
Note: Never put the API Key's Directly inside the project. Always use Arkana or Safety measures to prevent you API key exposure.

### Dependencies
The project uses only Apple's native frameworks:
- SwiftUI
- SwiftData
- Combine
- AVKit
- Foundation

No external dependencies are required.

### Build and Run
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/FilmSphere.git
   cd FilmSphere
   ```

2. Open the project in Xcode:
   ```bash
   open FilmSphere.xcodeproj
   ```

3. Select a simulator or connected device

4. Build and run the application (⌘R)

## Assumptions

- Users have a stable internet connection for initial movie browsing and API calls
- iOS 17+ for SwiftData compatibility
- Standard iOS device capabilities (video playback, network access)

## Known Limitations

- **API Rate Limits**: TMDb API has rate limits; excessive requests may be throttled
- **Offline Functionality**: Only favorited movies are available offline; search and browsing require internet
- **Video Playback**: Trailer playback depends on YouTube availability and device network
- **Image Caching**: Poster and backdrop images are cached in memory only (no disk persistence)
- **Search Scope**: Search is limited to movie titles; no advanced filters or categories
- **Data Freshness**: Movie data is fetched on-demand; no background refresh mechanism

## Architecture

### MVVM Pattern
- **Models**: Data structures for Movie, Genre, Video, Cast, etc.
- **ViewModels**: ObservableObject classes managing state and API calls
- **Views**: SwiftUI views with declarative UI

### Key Components
- `APIService`: Singleton for TMDb API communication
- `FavoritesManager`: SwiftData-based favorites management
- `CachedAsyncImage`: Custom image loading component
- `OverviewTextView`: Dynamic text expansion component

### Data Flow
1. User interacts with UI
2. ViewModels handle business logic and API calls
3. SwiftData manages local persistence
4. UI updates reactively via Combine publishers