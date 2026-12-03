// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

extension KeyDetector {

    // MARK: Internal Instance Methods

    // Which keys to keep, by dynamic programming over the keys in order: each is kept, costing
    // the change penalty (except the first, always kept and free), or dropped, its span then
    // costed in the key last kept. Ties go to dropping.
    internal func keptKeys(_ keys: [Key],
                           weightedSpans spans: [[PitchClassWeights]],
                           sensitivity: Sensitivity) -> [Bool] {
        precondition(keys.count == spans.count,
                     "keys and spans must have the same number of elements")

        guard !keys.isEmpty
        else { return [] }

        func cost(_ span: Int,
                  _ key: Int) -> Double {
            spans[span].reduce(0) { $0 + finder.cost(of: keys[key], for: $1) }
        }

        let penalty = parameters.changePenalty(for: sensitivity)

        // totals[j]: the cheapest cost so far with key j the last kept.
        var totals = [cost(0, 0)]
        var predecessors = [0]

        for index in keys.indices.dropFirst() {
            let best = totals.indices.min { totals[$0] < totals[$1] }.require()
            let kept = totals[best] + penalty + cost(index, index)

            totals = totals.indices.map { totals[$0] + cost(index, $0) }
            totals.append(kept)
            predecessors.append(best)
        }

        var last = totals.indices.min { totals[$0] < totals[$1] }.require()
        var result = Array(repeating: false,
                           count: keys.count)

        for index in keys.indices.reversed() where index == last {
            result[index] = true
            last = predecessors[index]
        }

        result[0] = true

        return result
    }

    // A key per segment:
    //
    // 1. Each segment is costed in every `KeyCandidate`. With no changes the candidate cheapest
    //    over the whole passage wins; otherwise `KeySmoother` chooses one per segment.
    // 2. A run of one major or minor key whose relative costs about as little (within
    //    `Parameters.modeMargin`, as a mean per segment with pitches) gets no mode. Neighboring runs that
    //    end up the same are one run.
    // 3. A run at six fifths takes the side its spellings lean toward, if spelled (their mean
    //    place on the line of fifths against D, midway between the two collections’ centers),
    //    otherwise F♯ major, E♭ minor, or six sharps with no mode.
    internal func keys(forWeights weights: [PitchClassWeights]) -> [Key] {
        guard weights.contains(where: { !$0.isEmpty })
        else { return Array(repeating: .atonal,
                            count: weights.count) }

        let candidates = KeyCandidate.all
        let costs = weights.map { segment in candidates.map { finder.cost(of: $0.key, for: segment) } }
        let path: [Int]

        switch changes {
        case let .allowed(sensitivity):
            path = KeySmoother(changePenalty: parameters.changePenalty(for: sensitivity),
                               minimumSpan: parameters.minimumSpan).smooth(costs)

        case .none:
            let totals = candidates.indices.map { state in costs.reduce(0) { $0 + $1[state] } }
            let best = totals.indices.min { totals[$0] < totals[$1] }.require()

            path = Array(repeating: best,
                         count: weights.count)
        }

        var labels = path.map { candidates[$0] }.map { KeyLabel.candidate($0) }

        for run in _runs(labels) {
            labels.replaceSubrange(run.range,
                                   with: repeatElement(_label(run.label,
                                                              weights: weights[run.range]),
                                                       count: run.range.count))
        }

        var result: [Key] = []

        for run in _runs(labels) {
            result += repeatElement(_key(run.label,
                                         weights: weights[run.range]),
                                    count: run.range.count)
        }

        return result
    }

    // MARK: Private Nested Types

    // A run’s key before the enharmonic choice at six fifths: a candidate, or a signature
    // (−5…+6) with no mode.
    private enum KeyLabel: Equatable {
        case candidate(KeyCandidate)
        case modeless(fifths: Int)
    }

    // MARK: Private Type Properties

    // The mean place on the line of fifths of the naturals, D, midway between the centers of
    // the collections six fifths either side (B♭♭…C♭’s mean is −4, F♯…E♯’s is 8).
    private static let naturalsCenter = 2.0

    // MARK: Private Instance Methods

    // The key for a run, choosing the side at six fifths.
    private func _key(_ label: KeyLabel,
                      weights: ArraySlice<PitchClassWeights>) -> Key {
        let fifths: Int
        let mode: Key.Mode?

        switch label {
        case .candidate(.atonal):
            return .atonal

        case let .candidate(.tonal(candidateFifths, candidateMode)):
            fifths = candidateFifths
            mode = candidateMode

        case let .modeless(modelessFifths):
            fifths = modelessFifths
            mode = nil
        }

        var chosenFifths = fifths

        if fifths == 6 {
            let fifthsWeight = weights.reduce(0) { $0 + $1.fifthsWeight }
            let fifthsSum = weights.reduce(0) { $0 + $1.fifthsSum }

            if fifthsWeight > 0,
               fifthsSum / fifthsWeight != Self.naturalsCenter {
                chosenFifths = fifthsSum / fifthsWeight > Self.naturalsCenter ? 6 : -6
            } else if mode == .minor {
                chosenFifths = -6
            }
        }

        return Key.diatonic(fifths: chosenFifths,
                            mode: mode).require()
    }

    // A run’s label after the mode check.
    private func _label(_ label: KeyLabel,
                        weights: ArraySlice<PitchClassWeights>) -> KeyLabel {
        guard case let .candidate(candidate) = label,
              case let .tonal(fifths, _) = candidate
        else { return label }

        let voiced = weights.filter { !$0.isEmpty }

        guard !voiced.isEmpty
        else { return label }

        let difference = voiced.reduce(0) {
            $0 + finder.cost(of: candidate.key, for: $1) - finder.cost(of: candidate.relative.key, for: $1)
        }

        return abs(difference) / Double(voiced.count) <= parameters.modeMargin ? .modeless(fifths: fifths) : label
    }

    private func _runs(_ labels: [KeyLabel]) -> [(label: KeyLabel, range: Range<Int>)] {
        var result: [(label: KeyLabel, range: Range<Int>)] = []
        var start = 0

        for index in labels.indices where index == labels.count - 1 || labels[index + 1] != labels[index] {
            result.append((labels[index], start..<(index + 1)))

            start = index + 1
        }

        return result
    }
}
