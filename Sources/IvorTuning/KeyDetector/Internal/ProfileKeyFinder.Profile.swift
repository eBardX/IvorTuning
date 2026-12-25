// © 2026 John Gary Pusey (see LICENSE.md)

extension ProfileKeyFinder {

    // MARK: Internal Nested Types

    // The key profiles the evaluation on the music21 corpora compared. Each gives a weight for each
    // pitch class above the tonic, from the tonic to the major seventh. The values are as published
    // (checked against the AMADS and music21 tables).
    internal enum Profile {

        // Albrecht, J., and Shanahan, D. (2013). “The Use of Large Corpora to Train a New Type
        // of Key-Finding Algorithm: An Improved Treatment of the Minor Mode.” *Music
        // Perception* 31(1), 59–67.
        case albrechtShanahan

        // Krumhansl, C. L., and Kessler, E. J. (1982). “Tracing the Dynamic Changes in Perceived
        // Tonal Organization in a Spatial Representation of Musical Keys.” *Psychological
        // Review* 89(4), 334–368.
        case krumhanslKessler

        // Scale membership: 1 for each note of the major scale, or of the harmonic minor
        // scale, 0 otherwise.
        case scaleMembership

        // Temperley, D. (2007). *Music and Probability*. MIT Press. Pitch-class distributions
        // from the excerpts of Kostka and Payne’s *Tonal Harmony*.
        case temperleyKostkaPayne
    }
}

// MARK: -

extension ProfileKeyFinder.Profile {

    // MARK: Internal Instance Methods

    internal func values(for mode: Key.Mode) -> [Double] {
        let isMinor = mode == .minor

        switch self {
        case .albrechtShanahan:
            return isMinor
                ? [0.220, 0.006, 0.104, 0.123, 0.019, 0.103, 0.012, 0.214, 0.062, 0.022, 0.061, 0.052]
                : [0.238, 0.006, 0.111, 0.006, 0.137, 0.094, 0.016, 0.214, 0.009, 0.080, 0.008, 0.081]

        case .krumhanslKessler:
            return isMinor
                ? [6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17]
                : [6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88]

        case .scaleMembership:
            return isMinor
                ? [1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 1]
                : [1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 1]

        case .temperleyKostkaPayne:
            return isMinor
                ? [0.712, 0.084, 0.474, 0.618, 0.049, 0.460, 0.105, 0.747, 0.404, 0.067, 0.133, 0.330]
                : [0.748, 0.060, 0.488, 0.082, 0.670, 0.460, 0.096, 0.715, 0.104, 0.366, 0.057, 0.400]
        }
    }
}

// MARK: - CaseIterable

extension ProfileKeyFinder.Profile: CaseIterable {
}

// MARK: - Equatable

extension ProfileKeyFinder.Profile: Equatable {
}

// MARK: - Sendable

extension ProfileKeyFinder.Profile: Sendable {
}
