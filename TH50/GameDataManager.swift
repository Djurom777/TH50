//
//  GameDataManager.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

class GameDataManager: ObservableObject {
    @Published var gamesPlayed: Int {
        didSet {
            UserDefaults.standard.set(gamesPlayed, forKey: "gamesPlayed")
        }
    }
    
    @Published var crosswordsSolved: Int {
        didSet {
            UserDefaults.standard.set(crosswordsSolved, forKey: "crosswordsSolved")
        }
    }
    
    @Published var bestScore: Int {
        didSet {
            UserDefaults.standard.set(bestScore, forKey: "bestScore")
        }
    }
    
    init() {
        self.gamesPlayed = UserDefaults.standard.integer(forKey: "gamesPlayed")
        self.crosswordsSolved = UserDefaults.standard.integer(forKey: "crosswordsSolved")
        self.bestScore = UserDefaults.standard.integer(forKey: "bestScore")
    }
    
    func incrementGamesPlayed() {
        gamesPlayed += 1
    }
    
    func incrementCrosswordsSolved() {
        crosswordsSolved += 1
    }
    
    func updateBestScore(_ score: Int) {
        if score > bestScore {
            bestScore = score
        }
    }
    
    func resetProgress() {
        gamesPlayed = 0
        crosswordsSolved = 0
        bestScore = 0
    }
}