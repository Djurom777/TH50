//
//  OnboardingView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0
    @State private var animatingOrbs: [FallingOrb] = []
    
    let onboardingPages = [
        OnboardingPage(
            title: "Welcome to Gaming",
            subtitle: "Experience the future of mobile gaming",
            description: "Immerse yourself in neon-lit adventures"
        ),
        OnboardingPage(
            title: "Play Mini-Games",
            subtitle: "Test your reflexes and skills",
            description: "Catch falling orbs and beat your high score"
        ),
        OnboardingPage(
            title: "Solve Crosswords",
            subtitle: "Challenge your mind",
            description: "Complete puzzles with glowing neon style"
        ),
        OnboardingPage(
            title: "Track Your Progress",
            subtitle: "Monitor your achievements",
            description: "View stats and improve your performance"
        )
    ]
    
    var body: some View {
        ZStack {
            NeonGradientBackground()
            
            // Animated falling orbs
            ForEach(animatingOrbs, id: \.id) { orb in
                Circle()
                    .fill(orb.color)
                    .frame(width: orb.size, height: orb.size)
                    .neonGlow(color: orb.color, radius: 8)
                    .position(x: orb.x, y: orb.y)
                    .animation(.linear(duration: orb.duration), value: orb.y)
            }
            
            VStack(spacing: 40) {
                Spacer()
                
                VStack(spacing: 20) {
                    Text(onboardingPages[currentPage].title)
                        .font(.largeTitle)
                        .font(.largeTitle.weight(.bold))
                        .foregroundColor(.neonWhite)
                        .neonGlow(color: .neonGreen)
                        .multilineTextAlignment(.center)
                    
                    Text(onboardingPages[currentPage].subtitle)
                        .font(.title2)
                        .foregroundColor(.neonBlue)
                        .neonGlow(color: .neonBlue, radius: 5)
                        .multilineTextAlignment(.center)
                    
                    Text(onboardingPages[currentPage].description)
                        .font(.body)
                        .foregroundColor(.neonGray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
                
                Spacer()
                
                // Page indicator
                HStack(spacing: 10) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color.neonGreen : Color.neonGray.opacity(0.3))
                            .frame(width: 10, height: 10)
                            .neonGlow(color: index == currentPage ? .neonGreen : .clear, radius: 3)
                    }
                }
                .padding(.bottom, 20)
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button("Previous") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage -= 1
                            }
                        }
                        .buttonStyle(NeonButtonStyle(color: .neonPink))
                    }
                    
                    Spacer()
                    
                    Button(currentPage == onboardingPages.count - 1 ? "Start Playing" : "Next") {
                        if currentPage == onboardingPages.count - 1 {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                hasCompletedOnboarding = true
                            }
                        } else {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        }
                    }
                    .buttonStyle(NeonButtonStyle(color: .neonGreen))
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            startOrbAnimation()
        }
        .onChange(of: currentPage) { _ in
            refreshOrbs()
        }
    }
    
    private func startOrbAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            addNewOrb()
        }
    }
    
    private func addNewOrb() {
        let colors: [Color] = [.neonGreen, .neonPink, .neonBlue]
        let newOrb = FallingOrb(
            id: UUID(),
            x: Double.random(in: 50...350),
            y: -50,
            size: Double.random(in: 15...30),
            color: colors.randomElement() ?? .neonGreen,
            duration: Double.random(in: 3...6)
        )
        
        animatingOrbs.append(newOrb)
        
        // Animate the orb falling
        withAnimation(.linear(duration: newOrb.duration)) {
            if let index = animatingOrbs.firstIndex(where: { $0.id == newOrb.id }) {
                animatingOrbs[index].y = UIScreen.main.bounds.height + 100
            }
        }
        
        // Remove orb after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + newOrb.duration) {
            animatingOrbs.removeAll { $0.id == newOrb.id }
        }
    }
    
    private func refreshOrbs() {
        animatingOrbs.removeAll()
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
}

struct FallingOrb {
    let id: UUID
    let x: Double
    var y: Double
    let size: Double
    let color: Color
    let duration: Double
}

struct NeonButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.neonWhite)
            .padding(.horizontal, 30)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(color)
                    .neonGlow(color: color, radius: configuration.isPressed ? 5 : 10)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}