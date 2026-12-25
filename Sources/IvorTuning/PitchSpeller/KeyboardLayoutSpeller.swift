// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

// A pitch speller that reads each key’s spelling from a pitch-class `KeyboardLayout`.
//
// A pitch-class layout names every key it maps, and in a tuning system that tells enharmonics
// apart, those names are what the instrument plays: on a 12-key meantone keyboard, the black key
// between G and A *is* G♯. The spelling is fixed and context-free, so each key always gets its
// layout spelling, in the octave the layout’s placement gives it. `PitchSpelling` chooses it.
internal struct KeyboardLayoutSpeller {

    // MARK: Internal Instance Properties

    // Indexed by MIDI note number; `nil` for a key the layout leaves unmapped or can’t spell.
    internal let pitches: [Pitch?]
}

// MARK: - PitchSpeller

extension KeyboardLayoutSpeller: PitchSpeller {

    // MARK: Internal Instance Methods

    // Returns the layout’s spelling of each note number. Order doesn’t matter: the spelling is
    // context-free. Callers pass only keys it can spell.
    internal func spell(_ noteNumbers: [NoteNumber],
                        contexts _: [NoteContext]?) -> [Pitch] {
        noteNumbers.map { pitches[Int($0.uintValue)].require() }
    }
}

// MARK: - Equatable

extension KeyboardLayoutSpeller: Equatable {
}

// MARK: - Sendable

extension KeyboardLayoutSpeller: Sendable {
}
