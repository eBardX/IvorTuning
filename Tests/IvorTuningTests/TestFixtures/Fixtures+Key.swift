// © 2026 John Gary Pusey (see LICENSE.md)

import IvorTuning
import XestiTools

extension Fixtures {

    // MARK: Internal Type Properties

    // `{F♭, B♯}` spans the whole line of fifths that single accidentals reach, so it can’t move.
    static let extremeKey = Key(accidentals: [PitchClass.fFlat, .bSharp])

    // `{F♭, B♯}` as a custom signature.
    static let extremeSignature = Key.Signature(accidentals: [PitchClass.fFlat, .bSharp])

    static let transformIntervals: [Interval] = [.augmented1,
                                                 .minor2,
                                                 .major2,
                                                 .minor3,
                                                 .major3,
                                                 .diminished4,
                                                 .perfect4,
                                                 .augmented4,
                                                 .diminished5,
                                                 .perfect5,
                                                 .minor6,
                                                 .major6,
                                                 .minor7,
                                                 .major7,
                                                 .perfect8]

    static let transformNoteRanges: [ClosedRange<NoteNumber>] = [60...60,
                                                                 60...61,
                                                                 60...67,
                                                                 60...70]

    static let transformPitchRanges: [ClosedRange<Pitch>] = [Pitch.c4...Pitch.c4,
                                                             Pitch.c4...Pitch.g4,
                                                             Pitch.c4...Pitch.c5]
}
