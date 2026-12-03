// © 2026 John Gary Pusey (see LICENSE.md)

extension KeyDetector {

    // MARK: Public Nested Types

    /// A stretch of music, such as a bar, given to a ``KeyDetector`` as the pitches sounding in
    /// it, each with a weight.
    ///
    /// A pitch’s weight is usually how long it sounds within the segment, in any unit used
    /// throughout the passage. The same pitch may be added more than once.
    public struct Segment<PitchType: PitchProtocol> {

        // MARK: Public Initializers

        /// Creates an empty segment.
        public init() {
            self.pitches = []
            self.weights = []
        }

        // MARK: Internal Instance Properties

        internal private(set) var pitches: [PitchType]
        internal private(set) var weights: [Double]
    }
}

// MARK: -

extension KeyDetector.Segment {

    // MARK: Public Instance Properties

    /// A Boolean value indicating whether this segment has no pitches.
    public var isEmpty: Bool {
        pitches.isEmpty
    }

    // MARK: Public Instance Methods

    /// Adds a pitch to this segment.
    ///
    /// - Parameter pitch:  The pitch.
    /// - Parameter weight: How much the pitch counts, usually how long it sounds. A weight that
    ///                     isn’t positive and finite is ignored.
    public mutating func add(_ pitch: PitchType,
                             weight: Double) {
        guard weight.isFinite,
              weight > 0
        else { return }

        pitches.append(pitch)
        weights.append(weight)
    }
}

// MARK: - Equatable

extension KeyDetector.Segment: Equatable {
}

// MARK: - Sendable

extension KeyDetector.Segment: Sendable {
}
