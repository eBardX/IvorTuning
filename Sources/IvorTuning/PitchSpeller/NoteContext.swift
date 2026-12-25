// © 2026 John Gary Pusey (see LICENSE.md)

/// The timing of a note and the part it belongs to: what a context-aware converter can use,
/// besides the notes themselves, to spell them.
///
/// ``KeyboardToStandardPitchConverter/convert(_:contexts:)`` and
/// ``AbsoluteToStandardPitchConverter/convert(_:contexts:)`` take one for each note. With them,
/// the converter can follow the lines within a part, and so spell a note by the note it moves to:
/// G♯ on its way to A, but A♭ on its way to G.
public struct NoteContext {

    // MARK: Public Initializers

    /// Creates a note context.
    ///
    /// Times are in whole notes. For music timed by the clock, count two seconds to the whole
    /// note. The times needn’t be exact: small differences, as in a live performance, are
    /// allowed for.
    ///
    /// - Parameter attack:     When the note starts, in whole notes from any fixed point.
    /// - Parameter duration:   How long the note lasts, in whole notes.
    /// - Parameter part:       A number for the part the note belongs to. Any numbers will do, as
    ///                         long as each part has its own. Defaults to 0.
    public init(attack: Double,
                duration: Double,
                part: Int = 0) {
        self.attack = attack
        self.duration = duration
        self.part = part
    }

    // MARK: Public Instance Properties

    /// The time at which the note starts, in whole notes.
    public let attack: Double

    /// The length of the note, in whole notes.
    public let duration: Double

    /// The number of the part the note belongs to.
    public let part: Int
}

// MARK: - Equatable

extension NoteContext: Equatable {
}

// MARK: - Sendable

extension NoteContext: Sendable {
}
