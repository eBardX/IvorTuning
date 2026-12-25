// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct ShiftSmootherTests {
    private let cMajor: [Pitch] = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]

    // `cMajor` spelled one enharmonic step sharp: 12 fifths up, on the same keys.
    private let cMajorShiftedSharp: [Pitch] = ["B#3", "Cx4", "Dx4", "E#4", "Fx4", "Gx4", "Ax4", "B#4"]

    private let smoother = ShiftSmoother()

    private let toKey = StandardToKeyboardPitchConverter()
}

// MARK: -

extension ShiftSmootherTests {
    @Test
    func init_defaults() {
        #expect(smoother.chunkSize == 4)
        #expect(smoother.pull == 0.2)
    }

    @Test
    func smooth_empty() {
        #expect(smoother.smooth([]).isEmpty)
    }

    @Test
    func smooth_finalShortChunk_isRestored() {
        let pitches = cMajor + ["B#3", "Cx4", "Dx4"]

        #expect(smoother.smooth(pitches) == cMajor + ["C4", "D4", "E4"])
    }

    @Test
    func smooth_gradualModulation_isUnchanged() {
        let gMajor: [Pitch] = ["G4", "A4", "B4", "C5", "D5", "E5", "F#5", "G5"]
        let dMajor: [Pitch] = ["D5", "E5", "F#5", "G5", "A5", "B5", "C#6", "D6"]
        let pitches = cMajor + gMajor + dMajor

        #expect(smoother.smooth(pitches) == pitches)
    }

    @Test
    func smooth_keepsEveryKey() {
        // A fixed pseudo-random sequence over all 35 pitch classes.
        var state: UInt64 = 12_345
        var pitches: [Pitch] = []

        for _ in 0..<400 {
            state = (state &* 6_364_136_223_846_793_005) &+ 1_442_695_040_888_963_407

            let letter = Pitch.Letter.allCases[Int((state >> 33) % 7)]
            let accidental = Pitch.Accidental.allCases[Int((state >> 40) % 5)]
            let octave = Pitch.Octave(intValue: Int((state >> 48) % 7) + 1).require()

            pitches.append(Pitch(pitchClass: PitchClass(letter: letter,
                                                        accidental: accidental),
                                 octave: octave))
        }

        let smoothed = smoother.smooth(pitches)

        #expect(smoothed.count == pitches.count)
        #expect(smoothed.map(toKey.convert) == pitches.map(toKey.convert))
    }

    @Test
    func smooth_loneNoteSpellings_areUnchanged() {
        // The spellings a context-aware speller gives a lone note. G♯ is 6 fifths from D, and so
        // is its enharmonic A♭, so it is a tie, and a tie leaves the note alone.
        let loneNotes: [Pitch] = ["C4", "C#4", "D4", "Eb4", "E4", "F4", "F#4", "G4", "G#4", "A4", "Bb4", "B4"]

        for pitch in loneNotes {
            #expect(smoother.smooth([pitch]) == [pitch])
        }
    }

    @Test
    func smooth_remoteKeyThroughout_movesTowardNaturals() {
        // A whole passage in C♯ major is pulled to D♭ major, its enharmonic nearer D.
        let cSharpMajor: [Pitch] = ["C#4", "D#4", "E#4", "F#4", "G#4", "A#4", "B#4", "C#5"]
        let dFlatMajor: [Pitch] = ["Db4", "Eb4", "F4", "Gb4", "Ab4", "Bb4", "C5", "Db5"]

        #expect(smoother.smooth(cSharpMajor + cSharpMajor) == dFlatMajor + dFlatMajor)
    }

    @Test
    func smooth_shiftedPassage_isRestored() {
        let pitches = cMajor + cMajorShiftedSharp + cMajor

        #expect(smoother.smooth(pitches) == cMajor + cMajor + cMajor)
    }

    @Test
    func smooth_shiftedSpellingOutOfRange_keepsOriginal() {
        // The chunk shifts 12 fifths sharp. G♯ would need a triple sharp, and C-1 would become
        // B♯-2, below the lowest octave, so both keep their spellings.
        let pitches: [Pitch] = ["Dbb4", "Dbb4", "Dbb4", "Dbb4", "Dbb4", "Dbb4", "G#4", "C-1"]

        #expect(ShiftSmoother(chunkSize: 8).smooth(pitches)
            == ["C4", "C4", "C4", "C4", "C4", "C4", "G#4", "C-1"])
    }
}
