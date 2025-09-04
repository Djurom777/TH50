//
//  MiniGamesView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct MiniGamesView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    @State private var gameOrbs: [GameOrb] = []
    @State private var score = 0
    @State private var gameActive = false
    @State private var timeRemaining = 30
    @State private var gameTimer: Timer?
    @State private var orbTimer: Timer?
    @State private var showingGameOver = false
    
    var body: some View {
        ZStack {
            NeonGradientBackground()
            
            VStack {
                // Header
                HStack {
                    Button("Back") {
                        endGame()
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(NeonButtonStyle(color: .neonPink))
                    
                    Spacer()
                    
                    VStack {
                        Text("Score: \(score)")
                            .font(.title2)
                            .font(.title2.weight(.bold))
                            .foregroundColor(.neonWhite)
                            .neonGlow(color: .neonGreen)
                        
                        if gameActive {
                            Text("Time: \(timeRemaining)")
                                .font(.headline)
                                .foregroundColor(.neonBlue)
                                .neonGlow(color: .neonBlue, radius: 5)
                        }
                    }
                }
                .padding()
                
                Spacer()
                
                // Game area
                ZStack {
                    // Game instructions or start button
                    if !gameActive && !showingGameOver {
                        VStack(spacing: 30) {
                            Text("Catch the Glowing Orbs!")
                                .font(.largeTitle)
                                .font(.title2.weight(.bold))
                                .foregroundColor(.neonWhite)
                                .neonGlow(color: .neonGreen)
                                .multilineTextAlignment(.center)
                            
                            Text("Tap falling orbs before they disappear\nYou have 30 seconds!")
                                .font(.title3)
                                .foregroundColor(.neonGray)
                                .multilineTextAlignment(.center)
                            
                            Button("Start Game") {
                                startGame()
                            }
                            .buttonStyle(NeonButtonStyle(color: .neonGreen))
                            .scaleEffect(1.2)
                        }
                    }
                    
                    // Falling orbs during game
                    ForEach(gameOrbs, id: \.id) { orb in
                        Circle()
                            .fill(orb.color)
                            .frame(width: orb.size, height: orb.size)
                            .neonGlow(color: orb.color, radius: 8)
                            .position(x: orb.x, y: orb.y)
                            .animation(.linear(duration: orb.fallDuration), value: orb.y)
                            .onTapGesture {
                                catchOrb(orb)
                            }
                    }
                    
                    // Game over screen
                    if showingGameOver {
                        VStack(spacing: 30) {
                            Text("Game Over!")
                                .font(.largeTitle)
                                .font(.title2.weight(.bold))
                                .foregroundColor(.neonPink)
                                .neonGlow(color: .neonPink)
                            
                            Text("Final Score: \(score)")
                                .font(.title)
                                .foregroundColor(.neonWhite)
                                .neonGlow(color: .neonGreen)
                            
                            if score > gameData.bestScore {
                                Text("New Best Score!")
                                    .font(.title2)
                                    .foregroundColor(.neonGreen)
                                    .neonGlow(color: .neonGreen)
                            }
                            
                            HStack(spacing: 20) {
                                Button("Play Again") {
                                    resetGame()
                                    startGame()
                                }
                                .buttonStyle(NeonButtonStyle(color: .neonGreen))
                                
                                Button("Main Menu") {
                                    endGame()
                                    presentationMode.wrappedValue.dismiss()
                                }
                                .buttonStyle(NeonButtonStyle(color: .neonBlue))
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.neonBackground.opacity(0.9))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.neonPink, lineWidth: 2)
                                        .neonGlow(color: .neonPink, radius: 15)
                                )
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    private func startGame() {
        gameActive = true
        showingGameOver = false
        score = 0
        timeRemaining = 30
        gameOrbs.removeAll()
        
        // Start game timer
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            timeRemaining -= 1
            if timeRemaining <= 0 {
                endGame()
            }
        }
        
        // Start orb spawning
        orbTimer = Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { _ in
            spawnOrb()
        }
    }
    
    private func spawnOrb() {
        guard gameActive else { return }
        
        let colors: [Color] = [.neonGreen, .neonPink, .neonBlue]
        let newOrb = GameOrb(
            id: UUID(),
            x: Double.random(in: 50...350),
            y: -50,
            size: Double.random(in: 30...50),
            color: colors.randomElement() ?? .neonGreen,
            fallDuration: Double.random(in: 2...4),
            points: Int.random(in: 10...30)
        )
        
        gameOrbs.append(newOrb)
        
        // Animate falling
        withAnimation(.linear(duration: newOrb.fallDuration)) {
            if let index = gameOrbs.firstIndex(where: { $0.id == newOrb.id }) {
                gameOrbs[index].y = UIScreen.main.bounds.height + 100
            }
        }
        
        // Remove orb after falling
        DispatchQueue.main.asyncAfter(deadline: .now() + newOrb.fallDuration) {
            gameOrbs.removeAll { $0.id == newOrb.id }
        }
    }
    
    private func catchOrb(_ orb: GameOrb) {
        score += orb.points
        gameOrbs.removeAll { $0.id == orb.id }
        
        // Add catch animation effect
        withAnimation(.easeOut(duration: 0.3)) {
            // Visual feedback could be added here
        }
    }
    
    private func endGame() {
        gameActive = false
        gameTimer?.invalidate()
        orbTimer?.invalidate()
        gameOrbs.removeAll()
        
        gameData.incrementGamesPlayed()
        gameData.updateBestScore(score)
        
        showingGameOver = true
    }
    
    private func resetGame() {
        showingGameOver = false
        score = 0
        timeRemaining = 30
        gameOrbs.removeAll()
    }
}

struct GameOrb {
    let id: UUID
    let x: Double
    var y: Double
    let size: Double
    let color: Color
    let fallDuration: Double
    let points: Int
}

#Preview {
    MiniGamesView()
        .environmentObject(GameDataManager())
}