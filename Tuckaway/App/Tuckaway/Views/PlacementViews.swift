import SwiftUI
import TuckawayCore

struct PlacementListView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ZStack {
            MenuBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Arrange each shelf until every rule is satisfied. Swap two items by tapping one, then the other, or drag one onto another.")
                        .font(Theme.body(.subheadline)).foregroundStyle(Theme.inkSoft)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 10) {
                        ForEach(1...ShelfGenerator.collectionSize, id: \.self) { n in
                            let solved = app.profile.stars["placement:\(n)"] != nil
                            let unlocked = n == 1 || app.profile.stars["placement:\(n - 1)"] != nil
                            Button { app.path.append(.placementPuzzle(n)) } label: {
                                VStack(spacing: 2) {
                                    Text("\(n)").font(Theme.body(.headline)).monospacedDigit()
                                    Image(systemName: solved ? "checkmark.circle.fill" : "circle").font(.caption2).foregroundStyle(solved ? Theme.leaf : Theme.inkSoft)
                                }
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.cream))
                                .foregroundStyle(unlocked ? Theme.ink : Theme.inkSoft.opacity(0.4))
                            }
                            .disabled(!unlocked)
                            .accessibilityLabel(Text("Shelf \(n)"))
                            .accessibilityValue(Text(solved ? String(localized: "Solved") : ""))
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(Text("Perfect Placement"))
    }
}

struct PlacementPuzzleView: View {
    @Environment(AppModel.self) private var app
    let number: Int
    @State private var puzzle: ShelfPuzzle?
    @State private var cells: [String] = []
    @State private var selected: Int?
    @State private var swaps = 0
    @State private var solved = false
    @State private var hintPair: (Int, Int)?

    var body: some View {
        ZStack {
            if let puzzle {
                Image("room_\(puzzle.environment)").resizable().scaledToFill().ignoresSafeArea().blur(radius: 6).opacity(0.6)
                VStack(spacing: 16) {
                    rules(puzzle)
                    shelf(puzzle)
                    HStack {
                        Text("Swaps: \(swaps)").font(Theme.body(.subheadline)).monospacedDigit()
                        Spacer()
                        Button { hintPair = ShelfJudge.hint(puzzle, cells); app.audio.play("hint", volume: 0.6) } label: { Label(String(localized: "Hint"), systemImage: "lightbulb") }
                            .buttonStyle(.bordered)
                        Button { cells = puzzle.start; swaps = 0; selected = nil } label: { Label(String(localized: "Reset"), systemImage: "arrow.counterclockwise") }
                            .buttonStyle(.bordered)
                    }
                    .padding(.horizontal)
                    if solved {
                        Card {
                            VStack(spacing: 10) {
                                Text("Perfectly placed!").font(Theme.title(.title2))
                                if number < ShelfGenerator.collectionSize {
                                    Button(String(localized: "Next shelf")) { app.path.removeLast(); app.path.append(.placementPuzzle(number + 1)) }
                                        .buttonStyle(ChunkyButtonStyle())
                                }
                            }
                        }
                        .padding(.horizontal)
                        .transition(.scale.combined(with: .opacity))
                    }
                    Spacer()
                }
                .padding(.top, 12)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(Text("Shelf \(number)"))
        .task {
            guard puzzle == nil, let p = ShelfGenerator.puzzle(number) else { return }
            puzzle = p
            if let saved = app.save.placementProgress[String(number)], saved.count == p.start.count {
                // Saved progress is stored as a permutation of the starting cells.
                cells = saved.map { p.start[$0] }
            } else {
                cells = p.start
            }
            solved = ShelfJudge.isSolved(p, cells)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: solved)
    }

    private func rules(_ p: ShelfPuzzle) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(p.rules, id: \.self) { rule in
                    let ok = ShelfJudge.check(rule, cells, rows: p.rows, cols: p.cols)
                    Label(text(rule), systemImage: ok ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(ok ? Theme.leaf : Theme.ink)
                        .font(Theme.body(.subheadline))
                        .accessibilityValue(Text(ok ? String(localized: "Satisfied") : String(localized: "Not yet")))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal)
    }

    private func text(_ r: ShelfRule) -> String {
        switch r {
        case .oneCategoryPerShelf: return String(localized: "Each shelf holds one kind of thing, and no two shelves match")
        case .mirrored: return String(localized: "Each shelf is a mirror image of itself")
        case .smallToLarge: return String(localized: "Small to large, left to right")
        case .columnsByMaterial: return String(localized: "Each column is one material")
        }
    }

    private func shelf(_ p: ShelfPuzzle) -> some View {
        VStack(spacing: 0) {
            ForEach(0..<p.rows, id: \.self) { r in
                VStack(spacing: 0) {
                    HStack(spacing: 6) {
                        ForEach(0..<p.cols, id: \.self) { c in
                            let i = r * p.cols + c
                            cell(i)
                        }
                    }
                    .padding(.horizontal, 10)
                    RoundedRectangle(cornerRadius: 4).fill(Color(red: 0.72, green: 0.52, blue: 0.32)).frame(height: 12)
                        .shadow(color: .black.opacity(0.2), radius: 2, y: 2)
                }
                .padding(.bottom, 10)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 20).fill(Theme.cream.opacity(0.85)))
        .padding(.horizontal)
    }

    private func cell(_ i: Int) -> some View {
        let kind = cells.indices.contains(i) ? cells[i] : ""
        let isHint = hintPair.map { $0.0 == i || $0.1 == i } ?? false
        return Button { tap(i) } label: {
            Image("obj_\(kind)").resizable().scaledToFit()
                .padding(4)
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)
                .background(RoundedRectangle(cornerRadius: 12).fill(selected == i ? Theme.gold.opacity(0.35) : Color.white.opacity(0.4)))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(isHint ? Theme.gold : .clear, lineWidth: 3))
                .scaleEffect(selected == i ? 1.08 : 1)
        }
        .buttonStyle(.plain)
        .draggable(String(i))
        .dropDestination(for: String.self) { items, _ in
            guard let from = items.first.flatMap(Int.init) else { return false }
            swap(from, i)
            return true
        }
        .accessibilityLabel(Text(L10n.kind(kind)))
        .accessibilityHint(Text(selected == nil ? String(localized: "Select to swap") : String(localized: "Swap with the selected item")))
        .accessibilityAddTraits(selected == i ? .isSelected : [])
    }

    private func tap(_ i: Int) {
        guard !solved else { return }
        if let s = selected {
            if s != i { swap(s, i) }
            selected = nil
        } else {
            selected = i
            app.haptics.select()
            app.audio.pick(kind: cells[i])
        }
    }

    private func swap(_ a: Int, _ b: Int) {
        guard let p = puzzle, !solved, a != b, cells.indices.contains(a), cells.indices.contains(b) else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) { cells.swapAt(a, b) }
        swaps += 1
        hintPair = nil
        app.audio.place(kind: cells[b])
        app.haptics.place()
        // Persist as a permutation of the start so partially solved shelves resume.
        var used = Set<Int>()
        app.save.placementProgress[String(number)] = cells.map { k in
            let idx = p.start.indices.first { p.start[$0] == k && !used.contains($0) } ?? 0
            used.insert(idx)
            return idx
        }
        if ShelfJudge.isSolved(p, cells) {
            solved = true
            app.audio.play("win")
            app.haptics.win()
            app.placementSolved(number, swaps: swaps)
        }
    }
}
