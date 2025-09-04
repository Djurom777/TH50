//
//  ContentView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        MainMenuView()
            .environmentObject(GameDataManager())
    }
}

#Preview {
    ContentView()
        .environmentObject(GameDataManager())
}
