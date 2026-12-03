// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

// Chooses a state per segment from a table of costs, keeping the music in one state unless a
// change pays for itself.
//
// Viterbi finds the cheapest path, where each change of state costs `changePenalty`; then any
// run shorter than `minimumSpan` segments merges into the neighbor whose state costs it less,
// until no short run is left or only one run remains. The shape follows `ShiftSmoother`.
internal struct KeySmoother {

    // MARK: Internal Instance Properties

    internal let changePenalty: Double
    internal let minimumSpan: Int
}

// MARK: -

extension KeySmoother {

    // MARK: Internal Instance Methods

    // The state chosen for each segment. `costs[segment][state]`; every row has the same
    // number of states.
    internal func smooth(_ costs: [[Double]]) -> [Int] {
        guard !costs.isEmpty
        else { return [] }

        return _mergeShortRuns(_cheapestPath(costs),
                               costs: costs)
    }

    // MARK: Private Type Methods

    private static func _runs(_ path: [Int]) -> [(state: Int, range: Range<Int>)] {
        var result: [(state: Int, range: Range<Int>)] = []
        var start = 0

        for index in path.indices where index == path.count - 1 || path[index + 1] != path[index] {
            result.append((path[index], start..<(index + 1)))

            start = index + 1
        }

        return result
    }

    // MARK: Private Instance Methods

    // The cheapest path by Viterbi. Ties go to staying in the same state, then to the lowest
    // state.
    private func _cheapestPath(_ costs: [[Double]]) -> [Int] {
        let states = costs[0].indices
        var totals = costs[0]
        var backPointers: [[Int]] = []

        for segment in costs.indices.dropFirst() {
            var nextTotals: [Double] = []
            var pointers: [Int] = []

            // The cheapest state to change from, whatever the target.
            let cheapest = states.min { totals[$0] < totals[$1] }.require()

            for state in states {
                let from = totals[state] <= totals[cheapest] + changePenalty ? state : cheapest
                let total = totals[from] + (from == state ? 0 : changePenalty)

                pointers.append(from)
                nextTotals.append(total + costs[segment][state])
            }

            backPointers.append(pointers)
            totals = nextTotals
        }

        var state = states.min { totals[$0] < totals[$1] }.require()
        var path = Array(repeating: 0,
                         count: costs.count)

        for segment in costs.indices.reversed() {
            path[segment] = state

            if segment > 0 {
                state = backPointers[segment - 1][state]
            }
        }

        return path
    }

    // Merges runs shorter than `minimumSpan`, shortest first (the earliest among equals), each
    // into the neighbor whose state costs its segments less (the earlier, if equal).
    private func _mergeShortRuns(_ path: [Int],
                                 costs: [[Double]]) -> [Int] {
        var runs = Self._runs(path)

        while runs.count > 1,
              let index = runs.indices
              .filter({ runs[$0].range.count < minimumSpan })
              .min(by: { runs[$0].range.count < runs[$1].range.count }) {
            let range = runs[index].range

            func cost(_ state: Int) -> Double {
                range.reduce(0) { $0 + costs[$1][state] }
            }

            let before = index > 0 ? runs[index - 1].state : nil
            let after = index < runs.count - 1 ? runs[index + 1].state : nil
            let target: Int = switch (before, after) {
            case let (before?, after?):
                cost(after) < cost(before) ? after : before

            case let (before?, nil):
                before

            case let (nil, after?):
                after

            case (nil, nil):
                runs[index].state
            }

            runs[index].state = target
            runs = Self._runs(runs.flatMap { run in run.range.map { _ in run.state } })
        }

        return runs.flatMap { run in run.range.map { _ in run.state } }
    }
}

// MARK: - Equatable

extension KeySmoother: Equatable {
}

// MARK: - Sendable

extension KeySmoother: Sendable {
}
