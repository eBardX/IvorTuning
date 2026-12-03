// © 2026 John Gary Pusey (see LICENSE.md)

// A key finder that correlates a segment’s pitch-class weights with a key profile, after
// Krumhansl and Schmuckler (Krumhansl, *Cognitive Foundations of Musical Pitch*, 1990):
//
// - a major or minor key costs 1 − the Pearson correlation of the weights with the mode’s
//   profile rotated to the tonic;
// - a diatonic key with no mode costs the cheaper of its relative major and minor;
// - a church mode or a custom key costs 1 − the correlation with its membership vector (1 for
//   each pitch class in its collection, 0 otherwise);
// - atonal costs `atonalCost`.
//
// An empty segment costs 0 in every key. Weights with no variance (every pitch class alike)
// correlate 0 with every profile.
internal struct ProfileKeyFinder {

    // MARK: Internal Initializers

    internal init(profile: Profile = .temperleyKostkaPayne,
                  atonalCost: Double = 0.85) {
        self.atonalCost = atonalCost
        self.profile = profile
    }

    // MARK: Internal Instance Properties

    // The cost of atonal for a segment with pitches. From the evaluation in stage 3 of
    // DETECT_KEYS_PLAN.md: from 0.80 no tonal work in the corpora came back atonal, and up to
    // 0.90 every generated twelve-tone piece did.
    internal let atonalCost: Double

    internal let profile: Profile
}

// MARK: -

extension ProfileKeyFinder {

    // MARK: Internal Type Methods

    // The Pearson correlation of `values` with `pattern` read from `rotation`: element `i` of
    // `values` pairs with element `(i − rotation) mod 12` of `pattern`. 0 if either has no
    // variance.
    internal static func correlation(_ values: [Double],
                                     _ pattern: [Double],
                                     rotation: Int) -> Double {
        let count = Double(values.count)
        let valuesMean = values.reduce(0, +) / count
        let patternMean = pattern.reduce(0, +) / count
        var covariance = 0.0
        var valuesVariance = 0.0
        var patternVariance = 0.0

        for index in values.indices {
            let x = values[index] - valuesMean
            let y = pattern[((index - rotation) % 12 + 12) % 12] - patternMean

            covariance += x * y
            valuesVariance += x * x
            patternVariance += y * y
        }

        guard valuesVariance > 1e-12,
              patternVariance > 1e-12
        else { return 0 }

        return covariance / (valuesVariance * patternVariance).squareRoot()
    }

    // MARK: Private Type Methods

    // 1 for each semitone in `pitchClasses`, 0 otherwise.
    private static func _membership(_ pitchClasses: [PitchClass]) -> [Double] {
        var result = Array(repeating: 0.0,
                           count: 12)

        for pitchClass in pitchClasses {
            result[pitchClass.semitone] = 1
        }

        return result
    }
}

// MARK: - KeyFinder

extension ProfileKeyFinder: KeyFinder {

    // MARK: Internal Instance Methods

    internal func cost(of key: Key,
                       for weights: PitchClassWeights) -> Double {
        guard !weights.isEmpty
        else { return 0 }

        switch key {
        case .atonal:
            return atonalCost

        case let .custom(signature):
            return 1 - Self.correlation(weights.values,
                                        Self._membership(signature.pitchClasses),
                                        rotation: 0)

        case let .diatonic(diatonic):
            switch diatonic.mode {
            case nil:
                let major = Key.diatonic(fifths: diatonic.fifths,
                                         mode: .major)
                let minor = Key.diatonic(fifths: diatonic.fifths,
                                         mode: .minor)

                return [major, minor]
                    .compactMap(\.self)
                    .map { cost(of: $0, for: weights) }
                    .min() ?? atonalCost

            case .major,
                 .minor:
                guard let mode = diatonic.mode,
                      let tonic = diatonic.tonic
                else { return atonalCost }

                return 1 - Self.correlation(weights.values,
                                            profile.values(for: mode),
                                            rotation: tonic.semitone)

            default:
                return 1 - Self.correlation(weights.values,
                                            Self._membership(diatonic.diatonicCollection),
                                            rotation: 0)
            }
        }
    }
}

// MARK: - Equatable

extension ProfileKeyFinder: Equatable {
}

// MARK: - Sendable

extension ProfileKeyFinder: Sendable {
}
