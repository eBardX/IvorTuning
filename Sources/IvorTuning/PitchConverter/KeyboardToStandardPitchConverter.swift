// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

/// A converter from MIDI note numbers (``NoteNumber``) to standard notation pitches (``Pitch``),
/// using a keyboard layout.
///
/// The layout decides which keys are mapped, and an unmapped key converts to `nil`. No
/// frequencies are produced. The converter chooses how to spell the keys:
///
/// - A pitch-class layout in a tuning system that tells enharmonics apart, such as a meantone or
///   19-EDO, is spelled with the layout’s own names: they are the pitches the instrument has. So
///   is a pitch-class layout without 12 slots per octave.
/// - Every other layout is spelled by context, as 12-TET pitches: each key gets the spelling the
///   surrounding passage implies, so it needs 12 keys per octave.
///
/// Context-aware spelling needs the whole passage, so convert a sequence with
/// ``convert(_:contexts:)``, or with ``convert(_:)-([NoteNumber])`` if the notes’ times aren’t
/// known. Converting a single note number gives it no context: a lone
/// note always gets the default spelling — naturals for white keys, and B♭, C♯, E♭, F♯ and G♯ for
/// black keys.
public struct KeyboardToStandardPitchConverter {

    // MARK: Public Initializers

    /// Creates a converter for the usual piano numbering: ``KeyboardLayout/piano`` in 12-tone
    /// equal temperament, spelled by context.
    public init() {
        self = (try? Self(keyboardLayout: .piano,
                          tuningSystem: EqualTemperament.edo12)).require()
    }

    /// Creates a converter with the given raw keyboard layout, which tunes its own keys.
    ///
    /// A raw layout has no spellings of its own, so its keys are spelled by context.
    ///
    /// - Parameter keyboardLayout: A raw-ratio layout with 12 slots per octave.
    ///
    /// - Throws:   ``TuningError/invalidKeyboardLayout(_:)`` with
    ///             ``KeyboardLayout/Problem/rawLayoutRequired`` for a pitch-class or degree layout,
    ///             or ``KeyboardLayout/Problem/notTwelveKeysPerOctave`` for a frequency layout or a
    ///             raw-ratio layout without 12 slots per octave.
    public init(keyboardLayout: KeyboardLayout) throws(TuningError) {
        guard keyboardLayout.isRaw
        else { throw .invalidKeyboardLayout(.rawLayoutRequired) }

        try self.init(mappedKeys: keyboardLayout.mappedKeys,
                      pitchSpelling: PitchSpelling(rawLayout: keyboardLayout))
    }

    /// Creates a converter with the given keyboard layout, placed by the given tuning system.
    ///
    /// The tuning system decides how the keys are spelled (see
    /// ``KeyboardToStandardPitchConverter``) and, for a pitch-class layout, which octave each key
    /// is in: each mapped slot takes the lowest octave of its pitch class that sounds above the
    /// previous mapped slot. So a final C♭ in a C-to-C layout is C♭5, and a key spells exactly as
    /// ``AbsoluteToStandardPitchConverter`` spells it with the same layout and tuning system. No
    /// frequencies are produced, so no pitch standard is needed. A key whose octave lies outside
    /// the range of ``Pitch/Octave`` converts to `nil`.
    ///
    /// - Parameter keyboardLayout: A pitch-class or degree layout.
    /// - Parameter tuningSystem:   The tuning system that places the keys. A pitch-class layout
    ///                             needs one that supports standard pitch notation.
    ///
    /// - Throws:   ``TuningError/invalidKeyboardLayout(_:)`` if `keyboardLayout` is a raw layout
    ///             (``KeyboardLayout/Problem/rawLayoutNotAllowed``), is spelled by context but
    ///             doesn’t have 12 slots per octave
    ///             (``KeyboardLayout/Problem/notTwelveKeysPerOctave``), or is invalid in
    ///             `tuningSystem`; or ``TuningError/unsupportedStandardConversion`` for a
    ///             pitch-class layout used with a tuning system that does not support standard
    ///             notation.
    public init(keyboardLayout: KeyboardLayout,
                tuningSystem: some TuningSystem) throws(TuningError) {
        guard !keyboardLayout.isRaw
        else { throw .invalidKeyboardLayout(.rawLayoutNotAllowed) }

        // Placement doesn't depend on the pitch standard, so any one will do.
        let keyboardMap = try KeyboardMap(keyboardLayout: keyboardLayout,
                                          tuningSystem: tuningSystem,
                                          pitchStandard: .a440)

        try self.init(mappedKeys: keyboardLayout.mappedKeys,
                      pitchSpelling: PitchSpelling(keyboardLayout: keyboardLayout,
                                                   keyboardMap: keyboardMap,
                                                   tuningSystem: tuningSystem))
    }

    // MARK: Private Initializers

    private init(mappedKeys: [Bool],
                 pitchSpelling: PitchSpelling) {
        self.mappedKeys = mappedKeys
        self.pitchSpelling = pitchSpelling
    }

    // MARK: Private Instance Properties

    // Which keys are mapped, indexed by note number.
    private let mappedKeys: [Bool]
    private let pitchSpelling: PitchSpelling
}

// MARK: -

extension KeyboardToStandardPitchConverter {

    // MARK: Public Instance Methods

    /// Returns the spelled pitch of each key, spelling the whole sequence together with the help
    /// of the notes’ times and parts.
    ///
    /// The contexts change only how a key is spelled by context. A layout’s own names never
    /// depend on them.
    ///
    /// - Parameter noteNumbers:    The MIDI note numbers to convert, in performance order: by
    ///                             onset time, then from low to high within a chord.
    /// - Parameter contexts:       When each note sounds and in which part, index-aligned with
    ///                             `noteNumbers`.
    ///
    /// - Returns:  The spelled pitches, index-aligned with `noteNumbers`. An element is `nil` if
    ///             its key is unmapped or can’t be spelled.
    /// - Precondition: `contexts` must have as many elements as `noteNumbers`.
    public func convert(_ noteNumbers: [NoteNumber],
                        contexts: [NoteContext]) -> [Pitch?] {
        precondition(contexts.count == noteNumbers.count, "Each note needs a context")

        return _convert(noteNumbers,
                        contexts: contexts)
    }

    // MARK: Private Instance Methods

    private func _convert(_ noteNumbers: [NoteNumber],
                          contexts: [NoteContext]?) -> [Pitch?] {
        let mappedNumbers = noteNumbers.map {
            mappedKeys[Int($0.uintValue)] && pitchSpelling.canSpell($0) ? $0 : nil
        }

        return pitchSpelling.spellMapped(mappedNumbers,
                                         contexts: contexts)
    }
}

// MARK: - PitchConverter

extension KeyboardToStandardPitchConverter: PitchConverter {

    // MARK: Public Instance Methods

    /// Returns the spelled pitch of the given key, with no musical context.
    ///
    /// Context-aware spelling sees only this one note, so prefer
    /// ``convert(_:)-([NoteNumber])`` for a passage.
    ///
    /// - Parameter noteNumber: The MIDI note number to convert.
    ///
    /// - Returns:  The spelled pitch, or `nil` if the key is unmapped or can’t be spelled.
    public func convert(_ noteNumber: NoteNumber) -> Pitch? {
        convert([noteNumber])[0]
    }

    /// Returns the spelled pitch of each key, spelling the whole sequence together.
    ///
    /// Context-aware spelling does better if it knows when each note sounds and in which part, so
    /// prefer ``convert(_:contexts:)`` where that is known.
    ///
    /// - Parameter noteNumbers:    The MIDI note numbers to convert, in performance order: by
    ///                             onset time, then from low to high within a chord.
    ///
    /// - Returns:  The spelled pitches, index-aligned with `noteNumbers`. An element is `nil` if
    ///             its key is unmapped or can’t be spelled.
    public func convert(_ noteNumbers: [NoteNumber]) -> [Pitch?] {
        _convert(noteNumbers,
                 contexts: nil)
    }
}
