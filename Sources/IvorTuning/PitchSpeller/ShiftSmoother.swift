// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

// A correction pass that runs after a context-aware speller and moves whole passages one
// enharmonic step (12 places on the line of fifths, such as B♯→C or F♭→E), changing nothing
// else.
//
// The sequence is cut into chunks, and each chunk takes a shift of −12, 0 or +12 fifths, chosen
// by Viterbi to minimize the jumps between neighboring chunks’ mean positions on the line of
// fifths, plus a weak pull toward D, the center of the naturals. A real modulation moves the
// mean a few fifths at a time; a passage spelled one enharmonic step off jumps by 8 to 12 and
// back, which the smoothing undoes.
//
// The defaults were measured, after `IntervalPitchSpeller`, against the spellings in editions of
// chorales, madrigals, string quartets and Romantic piano music. Cutting by beat or bar did no
// better than cutting by notes.
internal struct ShiftSmoother {

    // MARK: Internal Initializers

    internal init(chunkSize: Int = 4,
                  pull: Double = 0.2) {
        self.chunkSize = chunkSize
        self.pull = pull
    }

    // MARK: Internal Instance Properties

    // The number of notes in each chunk; the last chunk may be shorter.
    internal let chunkSize: Int

    // The cost, per fifth, of a chunk’s shifted mean lying away from D.
    internal let pull: Double
}

// MARK: -

extension ShiftSmoother {

    // MARK: Internal Instance Methods

    // Returns `pitches` with each shifted chunk respelled. Every pitch keeps its 12-TET key; a
    // pitch whose shifted spelling would need a triple accidental, or an octave outside
    // `Pitch.Octave`, keeps its own spelling.
    internal func smooth(_ pitches: [Pitch]) -> [Pitch] {
        guard !pitches.isEmpty
        else { return pitches }

        let positions = pitches.map(\.pitchClass.fifthChainPosition)
        let starts = Array(stride(from: 0,
                                  to: positions.count,
                                  by: chunkSize))
        let means = starts.map { start in
            let chunk = positions[start..<min(start + chunkSize, positions.count)]

            return Double(chunk.reduce(0, +)) / Double(chunk.count)
        }
        let shifts = _chooseShifts(means)
        var result = pitches

        for (start, shift) in zip(starts, shifts) where shift != 0 {
            for index in start..<min(start + chunkSize, pitches.count) {
                result[index] = Pitch(key: pitches[index].key,
                                      fifthChainPosition: positions[index] + shift) ?? pitches[index]
            }
        }

        return result
    }

    // MARK: Private Type Properties

    // The shifts a chunk can take, in fifths.
    private static let candidateShifts = [-12, 0, 12]

    // The mean line-of-fifths position of the naturals: D.
    private static let center = 2.0

    // Breaks ties toward leaving a chunk alone.
    private static let shiftPenalty = 1e-6

    // MARK: Private Instance Methods

    // The shift chosen for each chunk, by Viterbi over the chunks’ mean positions.
    private func _chooseShifts(_ means: [Double]) -> [Int] {
        let shifts = Self.candidateShifts

        func localCost(_ mean: Double,
                       _ shift: Int) -> Double {
            (pull * abs(mean + Double(shift) - Self.center)) + (shift == 0 ? 0 : Self.shiftPenalty)
        }

        var costs = shifts.map { localCost(means[0], $0) }
        var backPointers: [[Int]] = []

        for index in means.indices.dropFirst() {
            var nextCosts: [Double] = []
            var pointers: [Int] = []

            for shift in shifts {
                let here = means[index] + Double(shift)

                func pathCost(_ from: Int) -> Double {
                    costs[from] + abs(here - means[index - 1] - Double(shifts[from]))
                }

                let best = shifts.indices.min { pathCost($0) < pathCost($1) }.require()

                pointers.append(best)
                nextCosts.append(pathCost(best) + localCost(means[index], shift))
            }

            backPointers.append(pointers)
            costs = nextCosts
        }

        var state = costs.indices.min { costs[$0] < costs[$1] }.require()
        var chosen = [Int](repeating: 0, count: means.count)

        for index in means.indices.reversed() {
            chosen[index] = shifts[state]

            if index > 0 {
                state = backPointers[index - 1][state]
            }
        }

        return chosen
    }
}

// MARK: - Equatable

extension ShiftSmoother: Equatable {
}

// MARK: - Sendable

extension ShiftSmoother: Sendable {
}
