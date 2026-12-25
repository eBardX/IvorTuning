// © 2026 John Gary Pusey (see LICENSE.md)

/// A detector that works out the keys of a passage from its pitches.
///
/// The music is cut into segments, such as bars, and each segment holds the pitches sounding in
/// it, each weighted by how long it sounds. The detector returns a key per segment: either one
/// key for every segment or, if ``Changes-swift.enum/allowed(_:)`` is given, a key that changes
/// where the music does.
///
/// Every detected key is ``Key/atonal`` or a ``Key/diatonic(_:)`` key whose mode is
/// ``Key/Mode/major``, ``Key/Mode/minor`` or `nil`. A `nil` mode means the music fits the
/// signature but doesn’t settle between the relative major and minor. A signature is always
/// within six sharps or flats; at six, spelled pitches choose the side their spellings lean
/// toward, and key numbers and frequencies give F♯ major or E♭ minor.
///
/// Key numbers are read as piano keys (60 is C4). Frequencies are read as the nearest notes of a
/// 12-TET grid fitted to the passage, so music tuned a little sharp or flat still reads right.
public struct KeyDetector {

    // MARK: Public Initializers

    /// Creates a key detector.
    ///
    /// - Parameter changes:    Whether the key may change between segments. Defaults to
    ///                         ``Changes-swift.enum/none``.
    public init(changes: Changes = .none) {
        self.init(changes: changes,
                  finder: ProfileKeyFinder(),
                  parameters: .default)
    }

    // MARK: Public Instance Properties

    /// The setting for whether the key may change between segments.
    public let changes: Changes

    // MARK: Internal Initializers

    internal init(changes: Changes,
                  finder: ProfileKeyFinder,
                  parameters: Parameters) {
        self.changes = changes
        self.finder = finder
        self.parameters = parameters
    }

    // MARK: Internal Instance Properties

    internal let finder: ProfileKeyFinder
    internal let parameters: Parameters
}

// MARK: -

extension KeyDetector {

    // MARK: Public Instance Methods

    /// Returns which of a passage’s keys to keep, so that only its predominant keys remain.
    ///
    /// Each key is weighed against the music it covers, as in detection; a key is dropped when
    /// the music it covers fits the key kept before it nearly as well. The first key is always
    /// kept, and each kept key then covers the spans of the dropped keys after it. A key is never
    /// added or moved. This method ignores ``changes``.
    ///
    /// - Parameter keys:           The passage’s keys, in order. Any key can be given, including
    ///                             church modes and custom signatures.
    /// - Parameter spans:          The music each key covers, as segments: `spans[i]` runs from
    ///                             `keys[i]` to `keys[i + 1]`, the last to the end.
    /// - Parameter sensitivity:    How readily a key is kept: ``Sensitivity/fewer`` keeps the
    ///                             fewest.
    ///
    /// - Returns:  A flag per key, index-aligned with `keys`: `true` to keep it.
    /// - Precondition: `spans` must have as many elements as `keys`.
    public func keptKeys(_ keys: [Key],
                         spans: [[Segment<Pitch>]],
                         sensitivity: Sensitivity) -> [Bool] {
        keptKeys(keys,
                 weightedSpans: PitchClassWeights.read(spans),
                 sensitivity: sensitivity)
    }

    /// Returns which of a passage’s keys to keep, so that only its predominant keys remain.
    ///
    /// As the overload for spelled pitches does, but with key numbers read as piano keys.
    ///
    /// - Parameter keys:           The passage’s keys, in order. Any key can be given, including
    ///                             church modes and custom signatures.
    /// - Parameter spans:          The music each key covers, as segments of key numbers: `spans[i]`
    ///                             runs from `keys[i]` to `keys[i + 1]`, the last to the end.
    /// - Parameter sensitivity:    How readily a key is kept: ``Sensitivity/fewer`` keeps the
    ///                             fewest.
    ///
    /// - Returns:  A flag per key, index-aligned with `keys`: `true` to keep it.
    /// - Precondition: `spans` must have as many elements as `keys`.
    public func keptKeys(_ keys: [Key],
                         spans: [[Segment<NoteNumber>]],
                         sensitivity: Sensitivity) -> [Bool] {
        keptKeys(keys,
                 weightedSpans: PitchClassWeights.read(spans),
                 sensitivity: sensitivity)
    }

    /// Returns which of a passage’s keys to keep, so that only its predominant keys remain.
    ///
    /// As the overload for spelled pitches does, but with frequencies read as the nearest notes
    /// of a 12-TET grid fitted to every span together.
    ///
    /// - Parameter keys:           The passage’s keys, in order. Any key can be given, including
    ///                             church modes and custom signatures.
    /// - Parameter spans:          The music each key covers, as segments of frequencies: `spans[i]`
    ///                             runs from `keys[i]` to `keys[i + 1]`, the last to the end.
    /// - Parameter sensitivity:    How readily a key is kept: ``Sensitivity/fewer`` keeps the
    ///                             fewest.
    ///
    /// - Returns:  A flag per key, index-aligned with `keys`: `true` to keep it.
    /// - Precondition: `spans` must have as many elements as `keys`.
    public func keptKeys(_ keys: [Key],
                         spans: [[Segment<Frequency>]],
                         sensitivity: Sensitivity) -> [Bool] {
        keptKeys(keys,
                 weightedSpans: PitchClassWeights.read(spans),
                 sensitivity: sensitivity)
    }

    /// Returns a key for each segment of spelled pitches.
    ///
    /// - Parameter segments:   The passage, in order.
    ///
    /// - Returns:  A key per segment, index-aligned with `segments`. Every key is ``Key/atonal``
    ///             if no segment has pitches.
    public func keys(for segments: [Segment<Pitch>]) -> [Key] {
        keys(forWeights: PitchClassWeights.read(segments))
    }

    /// Returns a key for each segment of key numbers, read as piano keys.
    ///
    /// - Parameter segments:   The passage, in order.
    ///
    /// - Returns:  A key per segment, index-aligned with `segments`. Every key is ``Key/atonal``
    ///             if no segment has pitches.
    public func keys(for segments: [Segment<NoteNumber>]) -> [Key] {
        keys(forWeights: PitchClassWeights.read(segments))
    }

    /// Returns a key for each segment of frequencies, read as the nearest notes of a 12-TET grid
    /// fitted to the whole passage.
    ///
    /// - Parameter segments:   The passage, in order.
    ///
    /// - Returns:  A key per segment, index-aligned with `segments`. Every key is ``Key/atonal``
    ///             if no segment has pitches.
    public func keys(for segments: [Segment<Frequency>]) -> [Key] {
        keys(forWeights: PitchClassWeights.read(segments))
    }
}

// MARK: - Equatable

extension KeyDetector: Equatable {
}

// MARK: - Sendable

extension KeyDetector: Sendable {
}
