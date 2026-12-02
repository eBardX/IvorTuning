// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

/// A converter from absolute frequency pitches (``Frequency``) to standard notation pitches
/// (``Pitch``), using a keyboard layout.
///
/// Each frequency first converts to the key that sounds nearest, as in
/// ``AbsoluteToKeyboardPitchConverter``; then the key is spelled. The converter chooses how:
///
/// - A pitch-class layout in a tuning system that tells enharmonics apart, such as a meantone or
///   19-EDO, is spelled with the layout’s own names: they are the pitches the instrument has. So
///   is a pitch-class layout without 12 slots per octave.
/// - Every other layout is spelled by context, as 12-TET pitches: each key gets the spelling the
///   surrounding passage implies, so it needs 12 keys per octave.
///
/// Context-aware spelling needs the whole passage, so convert a sequence with
/// ``convert(_:)-([Frequency])``. Converting a single frequency gives it no context: a lone note
/// always gets the default spelling — naturals for white keys, and B♭, C♯, E♭, F♯ and G♯ for
/// black keys.
public struct AbsoluteToStandardPitchConverter {

    // MARK: Public Initializers

    /// Creates a converter for the usual piano — ``KeyboardLayout/piano``, 12-tone equal
    /// temperament, and ``PitchStandard/a440`` — spelled by context.
    public init() {
        self = (try? Self(keyboardLayout: .piano,
                          tuningSystem: EqualTemperament.edo12)).require()
    }

    /// Creates a converter with the given raw keyboard layout, which tunes its own keys.
    ///
    /// A raw layout has no spellings of its own, so its keys are spelled by context.
    ///
    /// - Parameter keyboardLayout: A raw-ratio layout with 12 slots per octave.
    /// - Parameter keyMatching:    How strictly a frequency must match a key. Defaults to
    ///                             `.nearest`.
    ///
    /// - Throws:   ``TuningError/invalidKeyboardLayout(_:)`` with
    ///             ``KeyboardLayout/Problem/rawLayoutRequired`` for a pitch-class or degree layout,
    ///             or ``KeyboardLayout/Problem/notTwelveKeysPerOctave`` for a frequency layout or a
    ///             raw-ratio layout without 12 slots per octave.
    public init(keyboardLayout: KeyboardLayout,
                keyMatching: KeyMatching = .nearest) throws(TuningError) {
        let keyboardMap = try KeyboardMap(rawLayout: keyboardLayout)

        try self.init(keyboardMap: keyboardMap,
                      keyMatching: keyMatching,
                      pitchSpelling: PitchSpelling(rawLayout: keyboardLayout))
    }

    /// Creates a converter with the given keyboard layout, tuned by the given tuning system and
    /// pitch standard.
    ///
    /// The tuning system also decides how the keys are spelled (see
    /// ``AbsoluteToStandardPitchConverter``).
    ///
    /// - Parameter keyboardLayout: A pitch-class or degree layout.
    /// - Parameter tuningSystem:   The tuning system that tunes the keys. A pitch-class layout
    ///                             needs one that supports standard pitch notation.
    /// - Parameter pitchStandard:  The pitch standard that anchors the tuning. Defaults to `.a440`.
    /// - Parameter keyMatching:    How strictly a frequency must match a key. Defaults to
    ///                             `.nearest`.
    ///
    /// - Throws:   ``TuningError/invalidKeyboardLayout(_:)`` if `keyboardLayout` is a raw layout
    ///             (``KeyboardLayout/Problem/rawLayoutNotAllowed``), is spelled by context but
    ///             doesn’t have 12 slots per octave
    ///             (``KeyboardLayout/Problem/notTwelveKeysPerOctave``), or is invalid in
    ///             `tuningSystem`; or ``TuningError/unsupportedStandardConversion`` for a
    ///             pitch-class layout used with a tuning system that does not support standard
    ///             notation.
    public init(keyboardLayout: KeyboardLayout,
                tuningSystem: some TuningSystem,
                pitchStandard: PitchStandard = .a440,
                keyMatching: KeyMatching = .nearest) throws(TuningError) {
        guard !keyboardLayout.isRaw
        else { throw .invalidKeyboardLayout(.rawLayoutNotAllowed) }

        let keyboardMap = try KeyboardMap(keyboardLayout: keyboardLayout,
                                          tuningSystem: tuningSystem,
                                          pitchStandard: pitchStandard)

        try self.init(keyboardMap: keyboardMap,
                      keyMatching: keyMatching,
                      pitchSpelling: PitchSpelling(keyboardLayout: keyboardLayout,
                                                   keyboardMap: keyboardMap,
                                                   tuningSystem: tuningSystem))
    }

    // MARK: Private Initializers

    private init(keyboardMap: KeyboardMap,
                 keyMatching: KeyMatching,
                 pitchSpelling: PitchSpelling) {
        self.keyboardMap = keyboardMap
        self.keyMatching = keyMatching
        self.pitchSpelling = pitchSpelling
    }

    // MARK: Private Instance Properties

    private let keyboardMap: KeyboardMap
    private let keyMatching: KeyMatching
    private let pitchSpelling: PitchSpelling
}

// MARK: - PitchConverter

extension AbsoluteToStandardPitchConverter: PitchConverter {

    // MARK: Public Instance Methods

    /// Returns the spelled pitch of the key nearest each frequency, spelling the whole sequence
    /// together.
    ///
    /// - Parameter frequencies:    The frequencies to convert, in performance order: by onset
    ///                             time, then from low to high within a chord.
    ///
    /// - Returns:  The spelled pitches, index-aligned with `frequencies`. An element is `nil` if
    ///             no key matches its frequency or its key can’t be spelled.
    public func convert(_ frequencies: [Frequency]) -> [Pitch?] {
        let noteNumbers = frequencies.map { frequency -> NoteNumber? in
            guard let noteNumber = keyboardMap.nearestKey(to: frequency,
                                                          keyMatching: keyMatching),
                  pitchSpelling.canSpell(noteNumber)
            else { return nil }

            return noteNumber
        }

        return pitchSpelling.spellMapped(noteNumbers)
    }

    /// Returns the spelled pitch of the key nearest the given frequency, with no musical context.
    ///
    /// Context-aware spelling sees only this one note, so prefer
    /// ``convert(_:)-([Frequency])`` for a passage.
    ///
    /// - Parameter frequency:  The frequency to convert.
    ///
    /// - Returns:  The spelled pitch, or `nil` if no key matches `frequency` or its key can’t be
    ///             spelled.
    public func convert(_ frequency: Frequency) -> Pitch? {
        convert([frequency])[0]
    }
}
