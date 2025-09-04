//
//  SettingsView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    @State private var showingResetAlert = false
    @State private var animateSettings = false
    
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
                    
                    Text("Settings")
                        .font(.largeTitle)
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(.neonWhite)
                        .neonGlow(color: .neonBlue)
                    
                    Spacer()
                    
                    // Placeholder for visual balance
                    Color.clear
                        .frame(width: 80, height: 44)
                }
                .padding()
                
                Spacer()
                
                // Settings content
                VStack(spacing: 25) {
                    // User Statistics Summary
                    VStack(spacing: 20) {
                        Text("Your Progress")
                            .font(.title2)
                            .font(.title2.weight(.semibold))
                            .foregroundColor(.neonWhite)
                            .neonGlow(color: .neonGreen)
                        
                        VStack(spacing: 15) {
                            SettingRow(
                                icon: "gamecontroller.fill",
                                title: "Games Played",
                                value: "\(gameData.gamesPlayed)",
                                color: .neonGreen
                            )
                            
                            SettingRow(
                                icon: "grid.circle.fill",
                                title: "Crosswords Solved",
                                value: "\(gameData.crosswordsSolved)",
                                color: .neonBlue
                            )
                            
                            SettingRow(
                                icon: "star.fill",
                                title: "Best Score",
                                value: "\(gameData.bestScore)",
                                color: .neonPink
                            )
                        }
                    }
                    .padding(25)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.neonBackground.opacity(0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.neonGreen.opacity(0.5), lineWidth: 1)
                                    .neonGlow(color: .neonGreen, radius: 10)
                            )
                    )
                    
                    // Reset Progress Section
                    VStack(spacing: 20) {
                        Text("Data Management")
                            .font(.title2)
                            .font(.title2.weight(.semibold))
                            .foregroundColor(.neonWhite)
                            .neonGlow(color: .neonPink)
                        
                        Button("Reset Progress") {
                            showingResetAlert = true
                        }
                        .buttonStyle(DangerButtonStyle())
                        
                        Text("This will permanently delete all your game statistics and progress.")
                            .font(.caption)
                            .foregroundColor(.neonGray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(25)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.neonBackground.opacity(0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.neonPink.opacity(0.5), lineWidth: 1)
                                    .neonGlow(color: .neonPink, radius: 10)
                            )
                    )
                }
                .padding(.horizontal, 30)
                .scaleEffect(animateSettings ? 1.0 : 0.9)
                .opacity(animateSettings ? 1.0 : 0.0)
                
                Spacer()
                
                // App info
                VStack(spacing: 5) {
                    Text("Arcade Glow")
                        .font(.headline)
                        .foregroundColor(.neonWhite)
                        .neonGlow(color: .neonBlue, radius: 5)
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                animateSettings = true
            }
        }
        .alert("Reset Progress", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    gameData.resetProgress()
                }
            }
        } message: {
            Text("Are you sure you want to reset all your progress? This action cannot be undone.")
        }
    }
}

struct SettingRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .neonGlow(color: color, radius: 5)
                .frame(width: 30)
            
            Text(title)
                .font(.body)
                .foregroundColor(.neonGray)
            
            Spacer()
            
            Text(value)
                .font(.headline)
                .font(.title2.weight(.semibold))
                .foregroundColor(.neonWhite)
                .neonGlow(color: color, radius: 3)
        }
    }
}

struct DangerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundColor(.neonWhite)
            .padding(.horizontal, 30)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.neonPink.opacity(0.2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.neonPink, lineWidth: 2)
                            .neonGlow(color: .neonPink, radius: configuration.isPressed ? 5 : 10)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}