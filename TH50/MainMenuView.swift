//
//  MainMenuView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct MainMenuView: View {
    @EnvironmentObject var gameData: GameDataManager
    @State private var showingMiniGames = false
    @State private var showingCrossword = false
    @State private var showingStatistics = false
    @State private var showingSettings = false
    @State private var pulseAnimation = false
    @State private var backgroundOrbs: [BackgroundOrb] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                NeonGradientBackground()
                
                // Background floating orbs
                ForEach(backgroundOrbs, id: \.id) { orb in
                    Circle()
                        .fill(orb.color.opacity(0.3))
                        .frame(width: orb.size, height: orb.size)
                        .position(x: orb.x, y: orb.y)
                        .neonGlow(color: orb.color, radius: 5)
                        .animation(.easeInOut(duration: orb.animationDuration).repeatForever(autoreverses: true), value: orb.y)
                }
                
                VStack(spacing: 50) {
                    // Title
                    VStack(spacing: 10) {
                        Text("ARCADE")
                            .font(.system(size: 48, weight: .black, design: .rounded))
                            .foregroundColor(.neonGreen)
                            .neonGlow(color: .neonGreen, radius: 15)
                        
                        Text("GLOW")
                            .font(.system(size: 48, weight: .black, design: .rounded))
                            .foregroundColor(.neonPink)
                            .neonGlow(color: .neonPink, radius: 15)
                    }
                    .scaleEffect(pulseAnimation ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: pulseAnimation)
                    
                    // Menu buttons
                    VStack(spacing: 25) {
                        MenuButton(
                            title: "Mini-Games",
                            icon: "gamecontroller.fill",
                            color: .neonGreen
                        ) {
                            showingMiniGames = true
                        }
                        
                        MenuButton(
                            title: "Crossword",
                            icon: "grid.circle.fill",
                            color: .neonBlue
                        ) {
                            showingCrossword = true
                        }
                        
                        MenuButton(
                            title: "Statistics",
                            icon: "chart.bar.fill",
                            color: .neonPink
                        ) {
                            showingStatistics = true
                        }
                        
                        MenuButton(
                            title: "Settings",
                            icon: "gearshape.fill",
                            color: .neonBlue
                        ) {
                            showingSettings = true
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Spacer()
                }
                .padding(.top, 80)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            pulseAnimation = true
            createBackgroundOrbs()
        }
        .fullScreenCover(isPresented: $showingMiniGames) {
            MiniGamesView()
                .environmentObject(gameData)
        }
        .fullScreenCover(isPresented: $showingCrossword) {
            CrosswordView()
                .environmentObject(gameData)
        }
        .fullScreenCover(isPresented: $showingStatistics) {
            StatisticsView()
                .environmentObject(gameData)
        }
        .fullScreenCover(isPresented: $showingSettings) {
            SettingsView()
                .environmentObject(gameData)
        }
    }
    
    private func createBackgroundOrbs() {
        let colors: [Color] = [.neonGreen, .neonPink, .neonBlue]
        
        for _ in 0..<8 {
            let orb = BackgroundOrb(
                id: UUID(),
                x: Double.random(in: 50...350),
                y: Double.random(in: 100...700),
                size: Double.random(in: 20...40),
                color: colors.randomElement() ?? .neonGreen,
                animationDuration: Double.random(in: 3...6)
            )
            backgroundOrbs.append(orb)
        }
    }
}

struct MenuButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.neonWhite)
                
                Text(title)
                    .font(.title2)
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.neonWhite)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .foregroundColor(.neonWhite.opacity(0.7))
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(color.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(color, lineWidth: 2)
                            .neonGlow(color: color, radius: isPressed ? 5 : 12)
                    )
            )
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isPressed = false
                }
                action()
            }
        }
    }
}

struct BackgroundOrb {
    let id: UUID
    let x: Double
    var y: Double
    let size: Double
    let color: Color
    let animationDuration: Double
}