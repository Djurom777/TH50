//
//  TH50App.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

@main
struct TH50App: App {
    @StateObject private var gameData = GameDataManager()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                MainMenuView()
                    .environmentObject(gameData)
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .environmentObject(gameData)
            }
        }
    }
}
