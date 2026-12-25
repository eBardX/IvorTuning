// © 2026 John Gary Pusey (see LICENSE.md)

extension Pitch {

    // MARK: Internal Initializers

    // The pitch that names the 12-TET key `key` (C4 = 60, as on the piano) with the pitch class
    // at `position` on the line of fifths (C = 0, G = 1, F = −1). `nil` if that pitch class
    // doesn’t name the key, needs more than a double accidental, or puts the pitch in an octave
    // outside `Pitch.Octave`.
    internal init?(key: Int,
                   fifthChainPosition position: Int) {
        guard let pitchClass = PerfectFifths.pitchClass(for: position + 1),  // F is 0 there
              let lowest = Pitch.Octave(intValue: -1)
        else { return nil }

        let distance = key - Pitch(pitchClass: pitchClass,
                                   octave: lowest).key

        guard distance.isMultiple(of: 12),
              let octave = Pitch.Octave(intValue: (distance / 12) - 1)
        else { return nil }

        self.init(pitchClass: pitchClass,
                  octave: octave)
    }

    // MARK: Internal Instance Properties

    // The 12-TET key this pitch names, with C4 = 60, as on the piano. It may lie beyond the keys
    // MIDI has.
    internal var key: Int {
        let natural = PitchClass(letter: letter,
                                 accidental: .natural)

        return ((octave.intValue + 1) * 12) + natural.semitone + accidental.order
    }
}
