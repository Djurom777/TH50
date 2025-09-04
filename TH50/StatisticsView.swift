//
//  StatisticsView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    @State private var animateStats = false
    
    var body: some View {
        ZStack {
            NeonGradientBackground()
            
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button("Back") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(NeonButtonStyle(color: .neonPink))
                    
                    Spacer()
                    
                    Text("Your Stats")
                        .font(.largeTitle)
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(.neonWhite)
                        .neonGlow(color: .neonGreen)
                    
                    Spacer()
                    
                    // Placeholder for visual balance
                    Color.clear
                        .frame(width: 80, height: 44)
                }
                .padding()
                
                Spacer()
                
                // Statistics cards
                VStack(spacing: 25) {
                    StatCard(
                        title: "Games Played",
                        value: "\(gameData.gamesPlayed)",
                        icon: "gamecontroller.fill",
                        color: .neonGreen,
                        delay: 0.0
                    )
                    
                    StatCard(
                        title: "Crosswords Solved",
                        value: "\(gameData.crosswordsSolved)",
                        icon: "grid.circle.fill",
                        color: .neonBlue,
                        delay: 0.2
                    )
                    
                    StatCard(
                        title: "Best Score",
                        value: "\(gameData.bestScore)",
                        icon: "star.fill",
                        color: .neonPink,
                        delay: 0.4
                    )
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                // Achievement section
                VStack(spacing: 15) {
                    Text("Achievements")
                        .font(.title2)
                        .font(.body.weight(.semibold))
                        .foregroundColor(.neonWhite)
                        .neonGlow(color: .neonBlue)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 15) {
                        AchievementBadge(
                            title: "First Game",
                            icon: "play.fill",
                            isUnlocked: gameData.gamesPlayed > 0,
                            color: .neonGreen
                        )
                        
                        AchievementBadge(
                            title: "Puzzle Master",
                            icon: "puzzlepiece.fill",
                            isUnlocked: gameData.crosswordsSolved > 0,
                            color: .neonBlue
                        )
                        
                        AchievementBadge(
                            title: "High Scorer",
                            icon: "trophy.fill",
                            isUnlocked: gameData.bestScore >= 100,
                            color: .neonPink
                        )
                        
                        AchievementBadge(
                            title: "Dedicated",
                            icon: "flame.fill",
                            isUnlocked: gameData.gamesPlayed >= 10,
                            color: .neonGreen
                        )
                        
                        AchievementBadge(
                            title: "Word Wizard",
                            icon: "text.book.closed.fill",
                            isUnlocked: gameData.crosswordsSolved >= 5,
                            color: .neonBlue
                        )
                        
                        AchievementBadge(
                            title: "Legend",
                            icon: "crown.fill",
                            isUnlocked: gameData.bestScore >= 500,
                            color: .neonPink
                        )
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                animateStats = true
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let delay: Double
    
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .neonGlow(color: color, radius: 8)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.neonGray)
                
                Text(value)
                    .font(.largeTitle)
                    .font(.largeTitle.weight(.bold))
                    .foregroundColor(.neonWhite)
                    .neonGlow(color: color, radius: 5)
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.neonBackground.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(color.opacity(0.8), lineWidth: 1)
                        .neonGlow(color: color, radius: animate ? 12 : 8)
                )
        )
        .scaleEffect(animate ? 1.0 : 0.8)
        .opacity(animate ? 1.0 : 0.0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(delay)) {
                animate = true
            }
        }
    }
}

struct AchievementBadge: View {
    let title: String
    let icon: String
    let isUnlocked: Bool
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(isUnlocked ? color : .neonGray.opacity(0.5))
                .neonGlow(color: isUnlocked ? color : .clear, radius: 5)
            
            Text(title)
                .font(.caption)
                .font(.caption.weight(.medium))
                .foregroundColor(isUnlocked ? .neonWhite : .neonGray.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.neonBackground.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isUnlocked ? color.opacity(0.8) : Color.neonGray.opacity(0.3), lineWidth: 1)
                        .neonGlow(color: isUnlocked ? color : .clear, radius: isUnlocked ? 8 : 0)
                )
        )
        .scaleEffect(isUnlocked ? 1.0 : 0.9)
        .animation(.easeInOut(duration: 0.3), value: isUnlocked)
    }
}