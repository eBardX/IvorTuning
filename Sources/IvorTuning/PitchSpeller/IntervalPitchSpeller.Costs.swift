// © 2026 John Gary Pusey (see LICENSE.md)

extension IntervalPitchSpeller {

    // MARK: Internal Nested Types

    // What a spelling is charged for. Only the costs’ sizes against each other matter.
    internal struct Costs {

        // MARK: Internal Instance Properties

        // The cost of a semitone step that keeps its letter: A♭–A for G♯–A.
        internal let chromaticStep: Double

        // How much each note further back counts, against the one after it.
        internal let decay: Double

        // The cost of a double sharp or double flat.
        internal let doubleAccidental: Double

        // The cost of an interval by its size in fifths. 0 to 5 are the perfect, major and minor
        // intervals; then come A4/d5, A1/d8, d4/A5, A2/d7, d3/A6, A3/d6, and last d2/A7, which
        // stands for anything wider too.
        internal let intervals: [Double]

        // How many of the notes before it each note forms intervals with, at most 32.
        internal let memory: Int

        // The cost, per fifth, of lying away from D, the center of the naturals. It settles what
        // the intervals leave open.
        internal let pull: Double

        // The cost of E♯, B♯, C♭ or F♭.
        internal let rareName: Double
    }
}

// MARK: -

extension IntervalPitchSpeller.Costs {

    // MARK: Internal Type Properties

    // For notes whose times and parts are known.
    internal static let withLines = Self(chromaticStep: 4,
                                         decay: 0.85,
                                         doubleAccidental: 4,
                                         intervals: [0, 0, 0, 0, 0, 0, 0, 1.5, 1.25, 1, 0.5, 2, 8],
                                         memory: 14,
                                         pull: 0.025,
                                         rareName: 0.5)

    // For notes alone. With no lines to follow, the other costs settle best at other sizes.
    internal static let withoutLines = Self(chromaticStep: 0,
                                            decay: 0.8,
                                            doubleAccidental: 2,
                                            intervals: [0, 0, 0, 0, 0, 0, 0, 1.5, 1, 0.6, 0.6, 2, 6],
                                            memory: 16,
                                            pull: 0.01,
                                            rareName: 0.25)
}

// MARK: - Equatable

extension IntervalPitchSpeller.Costs: Equatable {
}

// MARK: - Sendable

extension IntervalPitchSpeller.Costs: Sendable {
}
