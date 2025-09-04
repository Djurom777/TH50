//
//  CrosswordView.swift
//  Arcade Glow
//
//  Created by IGOR on 01/09/2025.
//

import SwiftUI

struct CrosswordView: View {
    @EnvironmentObject var gameData: GameDataManager
    @Environment(\.presentationMode) var presentationMode
    @State private var crosswordGrid: [[CrosswordCell]] = []
    @State private var selectedCell: (row: Int, col: Int)?
    @State private var currentInput = ""
    @State private var showingSuccess = false
    @State private var completedWords: Set<String> = []
    @State private var currentPuzzleIndex = 0
    
    let gridSize = 7
    let crosswordPuzzles = CrosswordPuzzles()
    
    var currentCrosswordData: CrosswordData {
        crosswordPuzzles.puzzles[currentPuzzleIndex]
    }
    
    var body: some View {
        ZStack {
            NeonGradientBackground()
            
            VStack {
                // Header
                HStack {
                    Button("Back") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .buttonStyle(NeonButtonStyle(color: .neonPink))
                    
                    VStack(spacing: 5) {
                        Text("Neon Crossword")
                            .font(.title)
                            .font(.title.weight(.bold))
                            .foregroundColor(.neonWhite)
                            .neonGlow(color: .neonBlue)
                        
                        HStack(spacing: 15) {
                            Button(action: {
                                if currentPuzzleIndex > 0 {
                                    currentPuzzleIndex -= 1
                                    setupCrossword()
                                }
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.title3)
                                    .foregroundColor(currentPuzzleIndex > 0 ? .neonBlue : .neonGray.opacity(0.5))
                            }
                            .disabled(currentPuzzleIndex == 0)
                            
                            Text("Puzzle \(currentPuzzleIndex + 1) of \(crosswordPuzzles.puzzles.count)")
                                .font(.caption)
                                .foregroundColor(.neonGray)
                            
                            Button(action: {
                                if currentPuzzleIndex < crosswordPuzzles.puzzles.count - 1 {
                                    currentPuzzleIndex += 1
                                    setupCrossword()
                                }
                            }) {
                                Image(systemName: "chevron.right")
                                    .font(.title3)
                                    .foregroundColor(currentPuzzleIndex < crosswordPuzzles.puzzles.count - 1 ? .neonBlue : .neonGray.opacity(0.5))
                            }
                            .disabled(currentPuzzleIndex >= crosswordPuzzles.puzzles.count - 1)
                        }
                    }
                    
                    Spacer()
                    
                    Text("\(completedWords.count)/\(currentCrosswordData.words.count)")
                        .font(.headline)
                        .foregroundColor(.neonGreen)
                        .neonGlow(color: .neonGreen, radius: 5)
                }
                .padding()
                
                // Crossword grid
                VStack(spacing: 2) {
                    ForEach(0..<gridSize, id: \.self) { row in
                        HStack(spacing: 2) {
                            ForEach(0..<gridSize, id: \.self) { col in
                                CrosswordCellView(
                                    cell: crosswordGrid.indices.contains(row) && crosswordGrid[row].indices.contains(col) ? crosswordGrid[row][col] : CrosswordCell(),
                                    isSelected: selectedCell?.row == row && selectedCell?.col == col,
                                    onTap: {
                                        if crosswordGrid[row][col].isActive {
                                            selectedCell = (row, col)
                                        }
                                    }
                                )
                            }
                        }
                    }
                }
                .padding()
                
                // Clues
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Clues")
                            .font(.title2)
                            .font(.title.weight(.bold))
                            .foregroundColor(.neonWhite)
                            .neonGlow(color: .neonGreen)
                        
                        ForEach(currentCrosswordData.clues, id: \.number) { clue in
                            HStack {
                                Text("\(clue.number).")
                                    .font(.headline)
                                    .foregroundColor(.neonBlue)
                                    .neonGlow(color: .neonBlue, radius: 3)
                                
                                Text(clue.text)
                                    .font(.body)
                                    .foregroundColor(completedWords.contains(clue.answer) ? .neonGreen : .neonGray)
                                
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .frame(maxHeight: 200)
                
                // Input section
                if selectedCell != nil {
                    HStack {
                        TextField("Enter letter", text: $currentInput)
                            .textFieldStyle(NeonTextFieldStyle())
                            .onChange(of: currentInput) { newValue in
                                if !newValue.isEmpty {
                                    let letter = String(newValue.uppercased().prefix(1))
                                    updateSelectedCell(with: letter)
                                    currentInput = ""
                                    moveToNextCell()
                                }
                            }
                        
                        Button("Clear") {
                            if let selected = selectedCell {
                                crosswordGrid[selected.row][selected.col].userLetter = ""
                                checkForCompletedWords()
                            }
                        }
                        .buttonStyle(NeonButtonStyle(color: .neonPink))
                    }
                    .padding()
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            setupCrossword()
        }
        .alert("Puzzle Complete!", isPresented: $showingSuccess) {
            if currentPuzzleIndex < crosswordPuzzles.puzzles.count - 1 {
                Button("Next Puzzle") {
                    currentPuzzleIndex += 1
                    setupCrossword()
                }
            }
            Button("New Puzzle") {
                currentPuzzleIndex = (currentPuzzleIndex + 1) % crosswordPuzzles.puzzles.count
                setupCrossword()
            }
            Button("Main Menu") {
                presentationMode.wrappedValue.dismiss()
            }
        } message: {
            if currentPuzzleIndex < crosswordPuzzles.puzzles.count - 1 {
                Text("Congratulations! Ready for the next challenge?")
            } else {
                Text("Amazing! You've completed all puzzles!")
            }
        }
    }
    
    private func setupCrossword() {
        crosswordGrid = Array(repeating: Array(repeating: CrosswordCell(), count: gridSize), count: gridSize)
        completedWords.removeAll()
        
        // Place words in grid
        for word in currentCrosswordData.words {
            placeWord(word)
        }
    }
    
    private func placeWord(_ word: CrosswordWord) {
        let startRow = word.startRow
        let startCol = word.startCol
        
        for (index, char) in word.answer.enumerated() {
            let row = word.isHorizontal ? startRow : startRow + index
            let col = word.isHorizontal ? startCol + index : startCol
            
            if row < gridSize && col < gridSize {
                crosswordGrid[row][col] = CrosswordCell(
                    correctLetter: String(char),
                    isActive: true,
                    number: index == 0 ? word.number : crosswordGrid[row][col].number
                )
            }
        }
    }
    
    private func updateSelectedCell(with letter: String) {
        guard let selected = selectedCell else { return }
        crosswordGrid[selected.row][selected.col].userLetter = letter
        checkForCompletedWords()
    }
    
    private func moveToNextCell() {
        guard selectedCell != nil else { return }
        
        // Find next active cell
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if crosswordGrid[row][col].isActive && crosswordGrid[row][col].userLetter.isEmpty {
                    selectedCell = (row, col)
                    return
                }
            }
        }
    }
    
    private func checkForCompletedWords() {
        for word in currentCrosswordData.words {
            var isComplete = true
            
            for (index, char) in word.answer.enumerated() {
                let row = word.isHorizontal ? word.startRow : word.startRow + index
                let col = word.isHorizontal ? word.startCol + index : word.startCol
                
                if row < gridSize && col < gridSize {
                    let userLetter = crosswordGrid[row][col].userLetter
                    if userLetter != String(char) {
                        isComplete = false
                        break
                    }
                }
            }
            
            if isComplete && !completedWords.contains(word.answer) {
                completedWords.insert(word.answer)
                
                // Animate completed word
                animateCompletedWord(word)
                
                // Check if puzzle is complete
                if completedWords.count == currentCrosswordData.words.count {
                    gameData.incrementCrosswordsSolved()
                    showingSuccess = true
                }
            }
        }
    }
    
    private func animateCompletedWord(_ word: CrosswordWord) {
        for (index, _) in word.answer.enumerated() {
            let row = word.isHorizontal ? word.startRow : word.startRow + index
            let col = word.isHorizontal ? word.startCol + index : word.startCol
            
            if row < gridSize && col < gridSize {
                withAnimation(.easeInOut(duration: 0.5)) {
                    crosswordGrid[row][col].isCompleted = true
                }
            }
        }
    }
    
    private func endGame() {
        // Clean up any timers or ongoing processes
    }
}

struct CrosswordCell {
    var correctLetter: String = ""
    var userLetter: String = ""
    var isActive: Bool = false
    var number: Int? = nil
    var isCompleted: Bool = false
}

struct CrosswordCellView: View {
    let cell: CrosswordCell
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(cell.isActive ? Color.neonBackground.opacity(0.8) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(
                                cell.isCompleted ? Color.neonGreen :
                                isSelected ? Color.neonBlue :
                                cell.isActive ? Color.neonGray.opacity(0.5) : Color.clear,
                                lineWidth: cell.isActive ? 2 : 0
                            )
                            .neonGlow(
                                color: cell.isCompleted ? .neonGreen :
                                       isSelected ? .neonBlue : .clear,
                                radius: cell.isCompleted || isSelected ? 8 : 0
                            )
                    )
                
                VStack {
                    if let number = cell.number {
                        HStack {
                            Text("\(number)")
                                .font(.caption2)
                                .foregroundColor(.neonBlue)
                            Spacer()
                        }
                    }
                    
                    Spacer()
                    
                    Text(cell.userLetter)
                        .font(.title2)
                        .font(.title.weight(.bold))
                        .foregroundColor(cell.isCompleted ? .neonGreen : .neonWhite)
                        .neonGlow(color: cell.isCompleted ? .neonGreen : .clear, radius: 3)
                    
                    Spacer()
                }
                .padding(4)
            }
        }
        .frame(width: 45, height: 45)
        .disabled(!cell.isActive)
    }
}

struct NeonTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.headline)
            .foregroundColor(.neonWhite)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.neonBackground.opacity(0.8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.neonBlue, lineWidth: 2)
                            .neonGlow(color: .neonBlue, radius: 8)
                    )
            )
    }
}

struct CrosswordPuzzles {
    let puzzles: [CrosswordData] = [
        // Puzzle 1: Neon Theme
        CrosswordData(
            words: [
                CrosswordWord(number: 1, answer: "GLOW", startRow: 1, startCol: 1, isHorizontal: true),
                CrosswordWord(number: 2, answer: "NEON", startRow: 0, startCol: 2, isHorizontal: false),
                CrosswordWord(number: 3, answer: "GAME", startRow: 3, startCol: 0, isHorizontal: true),
                CrosswordWord(number: 4, answer: "PLAY", startRow: 2, startCol: 3, isHorizontal: false),
                CrosswordWord(number: 5, answer: "ARCADE", startRow: 5, startCol: 1, isHorizontal: true)
            ],
            clues: [
                CrosswordClue(number: 1, text: "Bright light effect", answer: "GLOW"),
                CrosswordClue(number: 2, text: "Bright colorful light", answer: "NEON"),
                CrosswordClue(number: 3, text: "Fun activity", answer: "GAME"),
                CrosswordClue(number: 4, text: "Have fun", answer: "PLAY"),
                CrosswordClue(number: 5, text: "Gaming venue", answer: "ARCADE")
            ]
        ),
        
        // Puzzle 2: Tech Theme
        CrosswordData(
            words: [
                CrosswordWord(number: 1, answer: "CODE", startRow: 1, startCol: 1, isHorizontal: true),
                CrosswordWord(number: 2, answer: "CYBER", startRow: 0, startCol: 3, isHorizontal: false),
                CrosswordWord(number: 3, answer: "DATA", startRow: 3, startCol: 0, isHorizontal: true),
                CrosswordWord(number: 4, answer: "PIXEL", startRow: 2, startCol: 2, isHorizontal: false),
                CrosswordWord(number: 5, answer: "DIGITAL", startRow: 5, startCol: 0, isHorizontal: true)
            ],
            clues: [
                CrosswordClue(number: 1, text: "Programming instructions", answer: "CODE"),
                CrosswordClue(number: 2, text: "Digital space prefix", answer: "CYBER"),
                CrosswordClue(number: 3, text: "Information storage", answer: "DATA"),
                CrosswordClue(number: 4, text: "Screen dot", answer: "PIXEL"),
                CrosswordClue(number: 5, text: "Electronic format", answer: "DIGITAL")
            ]
        ),
        
        // Puzzle 3: Space Theme
        CrosswordData(
            words: [
                CrosswordWord(number: 1, answer: "STAR", startRow: 1, startCol: 1, isHorizontal: true),
                CrosswordWord(number: 2, answer: "SPACE", startRow: 0, startCol: 3, isHorizontal: false),
                CrosswordWord(number: 3, answer: "MOON", startRow: 3, startCol: 0, isHorizontal: true),
                CrosswordWord(number: 4, answer: "ORBIT", startRow: 2, startCol: 2, isHorizontal: false),
                CrosswordWord(number: 5, answer: "GALAXY", startRow: 5, startCol: 1, isHorizontal: true)
            ],
            clues: [
                CrosswordClue(number: 1, text: "Bright celestial body", answer: "STAR"),
                CrosswordClue(number: 2, text: "The final frontier", answer: "SPACE"),
                CrosswordClue(number: 3, text: "Earth's satellite", answer: "MOON"),
                CrosswordClue(number: 4, text: "Circular path around planet", answer: "ORBIT"),
                CrosswordClue(number: 5, text: "Star system collection", answer: "GALAXY")
            ]
        ),
        
        // Puzzle 4: Color Theme
        CrosswordData(
            words: [
                CrosswordWord(number: 1, answer: "BLUE", startRow: 1, startCol: 1, isHorizontal: true),
                CrosswordWord(number: 2, answer: "BRIGHT", startRow: 0, startCol: 2, isHorizontal: false),
                CrosswordWord(number: 3, answer: "PINK", startRow: 3, startCol: 0, isHorizontal: true),
                CrosswordWord(number: 4, answer: "LIGHT", startRow: 2, startCol: 3, isHorizontal: false),
                CrosswordWord(number: 5, answer: "RAINBOW", startRow: 5, startCol: 0, isHorizontal: true)
            ],
            clues: [
                CrosswordClue(number: 1, text: "Sky color", answer: "BLUE"),
                CrosswordClue(number: 2, text: "Very luminous", answer: "BRIGHT"),
                CrosswordClue(number: 3, text: "Rose color", answer: "PINK"),
                CrosswordClue(number: 4, text: "Illumination", answer: "LIGHT"),
                CrosswordClue(number: 5, text: "Colorful arc in sky", answer: "RAINBOW")
            ]
        ),
        
        // Puzzle 5: Music Theme
        CrosswordData(
            words: [
                CrosswordWord(number: 1, answer: "BEAT", startRow: 1, startCol: 1, isHorizontal: true),
                CrosswordWord(number: 2, answer: "BASS", startRow: 0, startCol: 3, isHorizontal: false),
                CrosswordWord(number: 3, answer: "TUNE", startRow: 3, startCol: 0, isHorizontal: true),
                CrosswordWord(number: 4, answer: "SOUND", startRow: 2, startCol: 2, isHorizontal: false),
                CrosswordWord(number: 5, answer: "MELODY", startRow: 5, startCol: 1, isHorizontal: true)
            ],
            clues: [
                CrosswordClue(number: 1, text: "Musical rhythm", answer: "BEAT"),
                CrosswordClue(number: 2, text: "Low frequency sound", answer: "BASS"),
                CrosswordClue(number: 3, text: "Musical composition", answer: "TUNE"),
                CrosswordClue(number: 4, text: "Audio vibration", answer: "SOUND"),
                CrosswordClue(number: 5, text: "Musical sequence", answer: "MELODY")
            ]
        )
    ]
}

struct CrosswordData {
    let words: [CrosswordWord]
    let clues: [CrosswordClue]
}

struct CrosswordWord {
    let number: Int
    let answer: String
    let startRow: Int
    let startCol: Int
    let isHorizontal: Bool
}

struct CrosswordClue {
    let number: Int
    let text: String
    let answer: String
}