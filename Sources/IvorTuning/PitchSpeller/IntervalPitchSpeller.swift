// © 2026 John Gary Pusey (see LICENSE.md)

// A context-aware speller that gives each note the name making the fewest awkward intervals with
// the notes just before it.
//
// Charging a spelling for its augmented and diminished intervals and for its enharmonic names is
// from Emilios Cambouropoulos, “Pitch Spelling: A Computational Model”, Music Perception 20(4),
// 2003. He tries every spelling of a short sliding window. This keeps the best few spellings of
// everything so far instead, so a later note can still change how earlier ones are spelled; counts
// each interval less the further back it reaches; and, where the notes’ times and parts are known,
// charges for a semitone step that keeps its letter.
//
// The costs were tuned on half of a collection of works, against the spellings in their editions,
// and checked on the other half: chorales, madrigals and string quartets from the music21 corpus,
// Romantic piano music, piano performances matched to their scores, and lead sheets. There, for
// every 100 passages misspelled by Meredith’s PS13s1 with the same kind of smoothing, it misspelled
// from 11 (chorales) to 74 (lead sheets).
//
// `ShiftSmoother` runs after it, and moves whole passages this leaves an enharmonic step away.
internal struct IntervalPitchSpeller {
}

// MARK: - PitchSpeller

extension IntervalPitchSpeller: PitchSpeller {

    // MARK: Internal Instance Methods

    internal func spell(_ noteNumbers: [NoteNumber],
                        contexts: [NoteContext]?) -> [Pitch] {
        guard !noteNumbers.isEmpty
        else { return [] }

        let costs: Costs = contexts == nil ? .withoutLines : .withLines
        let previous = contexts.map {
            StepwiseLines(noteNumbers: noteNumbers,
                          contexts: $0).previous
        }
        let weights = (0..<costs.memory).reduce(into: [1.0]) { weights, _ in
            weights.append(weights[weights.count - 1] * costs.decay)
        }
        let names = noteNumbers.map { Self._names(for: $0) }
        var paths = [Path(choice: 0, choices: 0, cost: 0, parent: 0)]
        var steps: [[Step]] = []

        steps.reserveCapacity(names.count)

        for index in names.indices {
            let chromaticStepFrom = previous?[index].flatMap { from -> Int? in
                let isSemitone = abs(Int(noteNumbers[index].uintValue) - Int(noteNumbers[from].uintValue)) == 1

                return isSemitone && index - from <= costs.memory ? from : nil
            }

            paths = Self._extend(paths,
                                 to: index,
                                 names: names,
                                 weights: weights,
                                 chromaticStepFrom: chromaticStepFrom,
                                 costs: costs)
            steps.append(paths.map { Step(choice: $0.choice, parent: $0.parent) })
        }

        // The paths are sorted, so the best is the first. Follow it back to the start.
        var at = 0
        var pitches: [Pitch] = []

        pitches.reserveCapacity(names.count)

        for index in steps.indices.reversed() {
            let step = steps[index][at]

            pitches.append(names[index][step.choice].pitch)
            at = step.parent
        }

        return pitches.reversed()
    }

    // MARK: Private Nested Types

    // A name a note can take, with its place on the line of fifths.
    private struct Name {
        fileprivate let pitch: Pitch
        fileprivate let position: Int
    }

    // One spelling of everything so far. `choices` holds the names chosen for the last notes, two
    // bits each, the latest lowest: all that later notes can see of it.
    private struct Path {
        fileprivate let choice: Int
        fileprivate let choices: UInt64
        fileprivate let cost: Double
        fileprivate let parent: Int
    }

    // How a path reached a note: the path it extends, by its rank then, and the name it chose.
    private struct Step {
        fileprivate let choice: Int
        fileprivate let parent: Int
    }

    // MARK: Private Type Properties

    // The number of spellings kept open at each note. More changes almost nothing.
    private static let beamWidth = 12

    // The place of D on the line of fifths, the center of the naturals.
    private static let center = 2

    // MARK: Private Type Methods

    // Each path extended by each name of the note at `index`, the cheapest first, keeping only
    // the best and none that later notes couldn’t tell from a cheaper one.
    private static func _extend(_ paths: [Path],
                                to index: Int,
                                names: [[Name]],
                                weights: [Double],
                                chromaticStepFrom: Int?,
                                costs: Costs) -> [Path] {
        let mask: UInt64 = (1 << (2 * UInt64(costs.memory))) - 1
        let reach = min(costs.memory, index)
        var newPaths: [Path] = []

        newPaths.reserveCapacity(paths.count * 3)

        for (choice, name) in names[index].enumerated() {
            let ownCost = _ownCost(of: name.position, costs: costs)

            // What each name of each earlier note would add.
            let intervalCosts = (0..<reach).map { back in
                names[index - 1 - back].map { earlier in
                    weights[back] * costs.intervals[min(abs(name.position - earlier.position),
                                                        costs.intervals.count - 1)]
                }
            }

            for (parent, path) in paths.enumerated() {
                func earlierChoice(_ back: Int) -> Int {
                    Int((path.choices >> (2 * UInt64(back))) & 3)
                }

                var cost = path.cost + ownCost

                for back in 0..<reach {
                    cost += intervalCosts[back][earlierChoice(back)]
                }

                if let from = chromaticStepFrom,
                   abs(names[from][earlierChoice(index - 1 - from)].position - name.position) == 7 {
                    cost += costs.chromaticStep
                }

                newPaths.append(Path(choice: choice,
                                     choices: ((path.choices << 2) | UInt64(choice)) & mask,
                                     cost: cost,
                                     parent: parent))
            }
        }

        // Equal costs keep the sharper name, listed first, so a lone G♯ isn’t an A♭.
        let order = newPaths.indices.sorted { (newPaths[$0].cost, $0) < (newPaths[$1].cost, $1) }
        var kept: [Path] = []

        for path in order.lazy.map({ newPaths[$0] }) where !kept.contains(where: { $0.choices == path.choices }) {
            kept.append(path)

            if kept.count == beamWidth {
                break
            }
        }

        return kept
    }

    // The names of a key with at most a double accidental, the sharpest first. There are two or
    // three, except where the lowest or highest octave runs out.
    private static func _names(for noteNumber: NoteNumber) -> [Name] {
        let key = Int(noteNumber.uintValue)
        let position = (key * 7) % 12

        return [12, 0, -12, -24].compactMap { shift in
            Pitch(key: key,
                  fifthChainPosition: position + shift).map {
                Name(pitch: $0,
                     position: position + shift)
            }
        }
    }

    // The cost of a name whatever is around it.
    private static func _ownCost(of position: Int,
                                 costs: Costs) -> Double {
        let accidentalCost = switch position {
        case -8 ... -7,
             11...12:    // F♭ C♭, E♯ B♯
            costs.rareName

        case -6...10:
            0.0

        default:
            costs.doubleAccidental
        }

        return accidentalCost + (costs.pull * Double(abs(position - center)))
    }
}

// MARK: - Equatable

extension IntervalPitchSpeller: Equatable {
}

// MARK: - Sendable

extension IntervalPitchSpeller: Sendable {
}
