// © 2025–2026 John Gary Pusey (see LICENSE.md)

// A type that can assign spelled pitch names to a sequence of MIDI note numbers.
internal protocol PitchSpeller: Equatable,
                                Sendable {

    // MARK: Internal Instance Methods

    // Returns a spelled `Pitch` for each note number in the input, index-aligned with it.
    // `noteNumbers` is sorted by increasing onset time, then chromatic pitch, with priority given
    // to onset time. `contexts`, if any, is index-aligned with `noteNumbers`.
    func spell(_ noteNumbers: [NoteNumber],
               contexts: [NoteContext]?) -> [Pitch]
}

// MARK: -

extension PitchSpeller {

    // MARK: Internal Instance Methods

    // Spells note numbers with nothing known of their times or parts.
    internal func spell(_ noteNumbers: [NoteNumber]) -> [Pitch] {
        spell(noteNumbers,
              contexts: nil)
    }

    // Spells the non-`nil` note numbers together, as one sequence, and leaves each `nil` in
    // place.
    internal func spellMapped(_ noteNumbers: [NoteNumber?],
                              contexts: [NoteContext]?) -> [Pitch?] {
        let mappedContexts = contexts.map { contexts in
            zip(noteNumbers, contexts).compactMap { $0 == nil ? nil : $1 }
        }
        var spelled = spell(noteNumbers.compactMap(\.self),
                            contexts: mappedContexts).makeIterator()

        return noteNumbers.map { $0 == nil ? nil : spelled.next() }
    }
}
