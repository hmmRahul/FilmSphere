//
//  DashboardView.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import SwiftUI
import SwiftData

/// Main dashboard view with tab navigation for movies and favorites.
struct DashboardView: View {
    /// Environment model context for SwiftData.
    @Environment(\.modelContext) private var modelContext
    
    /// The body of the dashboard view.
    var body: some View {
        TabView {
            AllMoviesView()
                .tabItem {
                    Label("Movies" , systemImage: "film")
                }
            
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
        }
        .accentColor(.red)
        .environmentObject(FavoritesManager.shared)
        .onAppear {
            FavoritesManager.shared.setModelContext(modelContext)
        }
    }
}

#Preview {
    DashboardView()
}
