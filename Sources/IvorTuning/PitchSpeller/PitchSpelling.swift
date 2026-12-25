// © 2026 John Gary Pusey (see LICENSE.md)

// How a to-standard converter spells its keys, chosen from the keyboard layout and the tuning
// system when the converter is built:
//
// - A pitch-class layout is spelled with its own names (`layout`), unless it has 12 slots per
//   octave in a tuning system where enharmonics sound the same: then the names are arbitrary, and
//   context decides. In a tuning that tells enharmonics apart, the names are the pitches the
//   instrument has: on a meantone keyboard, the key between G and A *is* G♯.
// - Every other layout is spelled by context (`contextual`): `IntervalPitchSpeller`, then
//   `ShiftSmoother`. It spells every key as a 12-TET pitch, so it needs 12 keys per octave.
internal enum PitchSpelling {
    case contextual
    case layout(KeyboardLayoutSpeller)

    // MARK: Internal Initializers

    // The spelling for a pitch-class or degree layout, whose keyboard map `tuningSystem` has
    // already built.
    //
    // Throws `notTwelveKeysPerOctave` if the layout must be spelled by context but doesn’t have 12
    // keys per octave.
    internal init(keyboardLayout: KeyboardLayout,
                  keyboardMap: KeyboardMap,
                  tuningSystem: some TuningSystem) throws(TuningError) {
        let hasTwelveKeys = keyboardLayout.hasTwelveKeysPerOctave(period: tuningSystem.equivalenceRatio)

        if let pitches = keyboardMap.pitches,
           !(hasTwelveKeys && tuningSystem.hasEnharmonicEquivalence) {
            self = .layout(KeyboardLayoutSpeller(pitches: pitches))
        } else {
            guard hasTwelveKeys
            else { throw .invalidKeyboardLayout(.notTwelveKeysPerOctave) }

            self = .contextual
        }
    }

    // The spelling for a raw layout, which has no names of its own.
    //
    // Throws `notTwelveKeysPerOctave` if the layout doesn’t have 12 keys per octave.
    internal init(rawLayout: KeyboardLayout) throws(TuningError) {
        guard rawLayout.hasTwelveKeysPerOctave(period: nil)
        else { throw .invalidKeyboardLayout(.notTwelveKeysPerOctave) }

        self = .contextual
    }
}

// MARK: -

extension PitchSpelling {

    // MARK: Internal Instance Methods

    // Whether the given key can be spelled: always, by context; by the layout, only if its
    // spelling’s octave is in range.
    internal func canSpell(_ noteNumber: NoteNumber) -> Bool {
        switch self {
        case .contextual:
            true

        case let .layout(speller):
            speller.pitches[Int(noteNumber.uintValue)] != nil
        }
    }
}

// MARK: - PitchSpeller

extension PitchSpelling: PitchSpeller {

    // MARK: Internal Instance Methods

    internal func spell(_ noteNumbers: [NoteNumber],
                        contexts: [NoteContext]?) -> [Pitch] {
        switch self {
        case .contextual:
            ShiftSmoother().smooth(IntervalPitchSpeller().spell(noteNumbers,
                                                                contexts: contexts))

        case let .layout(speller):
            speller.spell(noteNumbers,
                          contexts: contexts)
        }
    }
}

// MARK: - Equatable

extension PitchSpelling: Equatable {
}

// MARK: - Sendable

extension PitchSpelling: Sendable {
}
