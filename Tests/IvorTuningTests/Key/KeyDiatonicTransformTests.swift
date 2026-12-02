// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiNumbers
import XestiTools

struct KeyDiatonicTransformTests {
}

// MARK: -

extension KeyDiatonicTransformTests {

    @Test
    func invertedAroundNoteRange() {
        let original = Key.Diatonic(fifths: 1,
                                    mode: nil)

        #expect(original?.inverted(around: 60...67) == Key.Diatonic(fifths: -4,
                                                                    mode: nil))
    }

    @Test
    func invertedAroundNoteRange_mapsMode() {
        let original = Key.Diatonic(fifths: 0,
                                    mode: .minor)

        #expect(original?.inverted(around: 60...60) == Key.Diatonic(tonic: .eFlat,
                                                                    mode: .mixolydian))
    }

    @Test
    func invertedAroundNoteRange_prefersFewerAccidentals() {
        let original = Key.Diatonic(fifths: 0,
                                    mode: nil)

        #expect(original?.inverted(around: 60...70) == Key.Diatonic(fifths: -6,
                                                                    mode: nil))
    }

    @Test
    func invertedAroundPitchRange() {
        let original = Key.Diatonic(fifths: -4,
                                    mode: nil)

        #expect(original?.inverted(around: Pitch.c4...Pitch.c5) == Key.Diatonic(fifths: 0,
                                                                                mode: nil))
    }

    @Test
    func invertedAroundPitchRange_enharmonicFallback() {
        let original = Key.Diatonic(fifths: 7,
                                    mode: .major)

        #expect(original?.inverted(around: Pitch.c4...Pitch.g4) == Key.Diatonic(fifths: 2,
                                                                                mode: .phrygian))
    }

    @Test
    func invertedAroundPitchRange_mapsEveryMode() throws {
        for mode in Key.Mode.allCases {
            let original = try #require(Key.Diatonic(fifths: 0,
                                                     mode: mode))

            #expect(original.inverted(around: Pitch.c4...Pitch.c4)?.mode == mode.inverted)
        }
    }

    @Test
    func invertedAroundPitchRange_mapsMode() {
        let original = Key.Diatonic(fifths: 0,
                                    mode: .major)

        #expect(original?.inverted(around: Pitch.c4...Pitch.c4) == Key.Diatonic(tonic: .c,
                                                                                mode: .phrygian))
    }

    @Test
    func invertedAroundPitchRange_noMode() {
        let original = Key.Diatonic(fifths: 1,
                                    mode: nil)

        #expect(original?.inverted(around: Pitch.c4...Pitch.g4) == Key.Diatonic(fifths: -4,
                                                                                mode: nil))
    }

    @Test
    func transposedByInterval() {
        let original = Key.Diatonic(fifths: 0,
                                    mode: .major)

        #expect(original?.transposed(by: ascending(Interval.perfect5)) == Key.Diatonic(fifths: 1,
                                                                                       mode: .major))
        #expect(original?.transposed(by: descending(Interval.major2)) == Key.Diatonic(fifths: -2,
                                                                                      mode: .major))
    }

    @Test
    func transposedByInterval_enharmonicFallback() {
        // G♯ major (8♯) is out of reach, so G major up an augmented unison is A♭ major.
        let original = Key.Diatonic(tonic: .g,
                                    mode: .major)

        #expect(original?.transposed(by: ascending(Interval.augmented1)) == Key.Diatonic(tonic: .aFlat,
                                                                                         mode: .major))
    }

    @Test
    func transposedByInterval_keepsMode() {
        let original = Key.Diatonic(tonic: .d,
                                    mode: .dorian)

        #expect(original?.transposed(by: descending(Interval.minor3)) == Key.Diatonic(tonic: .b,
                                                                                      mode: .dorian))
    }

    @Test
    func transposedByKeySteps() {
        let original = Key.Diatonic(fifths: 0,
                                    mode: .minor)

        #expect(original?.transposed(by: keySteps(7)) == Key.Diatonic(fifths: 1,
                                                                      mode: .minor))
        #expect(original?.transposed(by: keySteps(-1)) == Key.Diatonic(fifths: 5,
                                                                       mode: .minor))
    }

    @Test
    func transposedByKeySteps_tiesKeepInterval() {
        // F major up a semitone is G♭ major (a minor second), not F♯ major.
        let original = Key.Diatonic(fifths: -1,
                                    mode: .major)

        #expect(original?.transposed(by: keySteps(1)) == Key.Diatonic(fifths: -6,
                                                                      mode: .major))
    }

    @Test
    func transposedByRatio() {
        let original = Key.Diatonic(fifths: -3,
                                    mode: .minor)

        #expect(original?.transposed(by: ascending(Ratio(3, 2))) == Key.Diatonic(fifths: -2,
                                                                                 mode: .minor))
    }

    @Test
    func transposedByRatio_offSemitones() {
        let original = Key.Diatonic(fifths: 0,
                                    mode: .major)

        #expect(original?.transposed(by: ascending(Ratio(7, 4))) == nil)
        #expect(original?.transposed(by: descending(Ratio(cents: 50))) == nil)
    }
}
