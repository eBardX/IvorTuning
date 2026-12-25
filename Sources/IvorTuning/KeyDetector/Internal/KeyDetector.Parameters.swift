// © 2026 John Gary Pusey (see LICENSE.md)

extension KeyDetector {

    // MARK: Internal Nested Types

    // The constants a `KeyDetector` works with, apart from its finder’s. `default` holds the values
    // calibrated on the music21 corpora (chorales, madrigals, quartets and songs); an evaluation
    // harness tries others.
    internal struct Parameters {

        // MARK: Internal Initializers

        internal init(changePenalties: [Sensitivity: Double],
                      minimumSpan: Int,
                      modeMargin: Double) {
            self.changePenalties = changePenalties
            self.minimumSpan = minimumSpan
            self.modeMargin = modeMargin
        }

        // MARK: Internal Instance Properties

        // The cost of a change of key at each sensitivity, in the units of `KeyFinder` costs
        // (summed over segments).
        internal var changePenalties: [Sensitivity: Double]

        // The fewest segments a detected key lasts; a shorter run merges into a neighbor.
        internal var minimumSpan: Int

        // The largest mean cost difference, per segment with pitches, between a run’s relative
        // major and minor at which the run is given no mode.
        internal var modeMargin: Double
    }
}

// MARK: -

extension KeyDetector.Parameters {

    // MARK: Internal Type Properties

    //
    // From the evaluation on the music21 corpora: at `.usual` the works that change key had about
    // as many changes as their editions (71 against 61); `.fewer` added no change to any one-key
    // work; `.more` found the most spliced-in changes within two bars. The steps between are
    // roughly geometric. A span of 4 did as well as 2 at these penalties, and better than 8. A mode
    // margin of 0 already named the edition’s mode in 91% of works.
    internal static let `default` = Self(changePenalties: [.fewer: 32,
                                                           .fewerThanUsual: 12,
                                                           .usual: 6,
                                                           .moreThanUsual: 2,
                                                           .more: 0.75],
                                         minimumSpan: 4,
                                         modeMargin: 0)

    // MARK: Internal Instance Methods

    internal func changePenalty(for sensitivity: KeyDetector.Sensitivity) -> Double {
        changePenalties[sensitivity] ?? 0
    }
}

// MARK: - Equatable

extension KeyDetector.Parameters: Equatable {
}

// MARK: - Sendable

extension KeyDetector.Parameters: Sendable {
}
