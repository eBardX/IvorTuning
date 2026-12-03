// © 2026 John Gary Pusey (see LICENSE.md)

// A type that rates how well any key fits a segment, as a cost: lower fits better. Costs are
// summed over segments, so they must be on one scale for every key, and an empty segment must
// cost the same in every key, so that it never causes a change.
internal protocol KeyFinder: Equatable,
                             Sendable {

    // MARK: Internal Instance Methods

    func cost(of key: Key,
              for weights: PitchClassWeights) -> Double
}
