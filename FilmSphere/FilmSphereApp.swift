//
//  FilmSphereApp.swift
//  FilmSphere
//
//  Created by Rahul Yadav on 22/11/25.
//

import SwiftUI
import SwiftData

/// The main entry point of the FilmSphere app.
/// Sets up the SwiftData model container and enforces dark mode.
@main
struct FilmSphereApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .modelContainer(for: FavoriteMovie.self)
                .preferredColorScheme(.dark)
        }
    }
}
