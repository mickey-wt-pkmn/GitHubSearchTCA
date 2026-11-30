//
//  GitHubSearchTCAApp.swift
//  GitHubSearchTCA
//  
//  Created by mickey-wp on 2026/11/27
//  
//

import SwiftUI
import ComposableArchitecture

@main
struct GitHubSearchTCAApp: App {
    private static let store = Store(initialState: SearchFeature.State()) {
        SearchFeature()
    }
    
    var body: some Scene {
        WindowGroup {
            SearchView(store: Self.store)
        }
    }
}
