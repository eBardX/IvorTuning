// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiNumbers
import XestiTools

struct KeySignatureTransformTests {
}

// MARK: -

extension KeySignatureTransformTests {

    @Test
    func invertedAroundNoteRange() {
        let original = Key.Signature(accidentals: [PitchClass.bFlat, .fSharp])
        let expected = Key.Signature(accidentals: [PitchClass.bFlat, .eFlat, .aFlat, .gFlat])

        #expect(original?.inverted(around: 60...60) == expected)
    }

    @Test
    func invertedAroundNoteRange_noFit() {
        #expect(Fixtures.extremeSignature?.inverted(around: 60...61) == nil)
    }

    @Test
    func invertedAroundPitchRange() {
        let original = Key.Signature(accidentals: [PitchClass.bFlat, .fSharp])
        let expected = Key.Signature(accidentals: [PitchClass.bFlat, .eFlat, .aFlat, .gFlat])

        #expect(original?.inverted(around: Pitch.c4...Pitch.c4) == expected)
    }

    @Test
    func invertedAroundPitchRange_noFit() {
        #expect(Fixtures.extremeSignature?.inverted(around: Pitch.c4...Pitch.g4) == nil)
    }

    @Test
    func invertedAroundPitchRange_twiceIsIdentity() throws {
        let original = try #require(Key.Signature(accidentals: [PitchClass.fSharp, .gSharp]))
        let inverted = try #require(original.inverted(around: Pitch.c4...Pitch.g4))

        #expect(inverted.inverted(around: Pitch.c4...Pitch.g4) == original)
    }

    @Test
    func transposedByInterval() {
        let original = Key.Signature(accidentals: [PitchClass.bFlat, .aFlat])
        let expected = Key.Signature(accidentals: [PitchClass.fSharp, .bFlat])

        #expect(original?.transposed(by: ascending(Interval.major2)) == expected)
        #expect(expected?.transposed(by: descending(Interval.major2)) == original)
    }

    @Test
    func transposedByInterval_enharmonicFallback() {
        let original = Key.Signature(accidentals: [PitchClass.bFlat, .fSharp])
        let expected = Key.Signature(accidentals: [PitchClass.dFlat, .eFlat, .aFlat, .bFlat, .cFlat])

        #expect(original?.transposed(by: ascending(Interval.augmented1)) == expected)
    }

    @Test
    func transposedByInterval_noFit() {
        #expect(Fixtures.extremeSignature?.transposed(by: ascending(Interval.perfect5)) == nil)
        #expect(Fixtures.extremeSignature?.transposed(by: descending(Interval.perfect5)) == nil)
    }

    @Test
    func transposedByInterval_same() {
        let unison = DirectedInterval(interval: Interval.perfect1,
                                      direction: .same)

        #expect(Fixtures.extremeSignature?.transposed(by: unison) == Fixtures.extremeSignature)
    }

    @Test
    func transposedByKeySteps() {
        let original = Key.Signature(accidentals: [PitchClass.fSharp, .gSharp])
        let expected = Key.Signature(accidentals: [PitchClass.fSharp, .cSharp, .gSharp, .aSharp])

        #expect(original?.transposed(by: keySteps(2)) == expected)
    }

    @Test
    func transposedByKeySteps_noFit() {
        #expect(Fixtures.extremeSignature?.transposed(by: keySteps(5)) == nil)
    }

    @Test
    func transposedByRatio() {
        let original = Key.Signature(accidentals: [PitchClass.bFlat, .aFlat])
        let expected = Key.Signature(accidentals: [PitchClass.fSharp, .bFlat])

        #expect(original?.transposed(by: ascending(Ratio(9, 8))) == expected)
    }

    @Test
    func transposedByRatio_offSemitones() {
        let original = Key.Signature(accidentals: [PitchClass.bFlat, .aFlat])

        #expect(original?.transposed(by: ascending(Ratio(7, 4))) == nil)
        #expect(original?.transposed(by: ascending(Ratio(cents: 50))) == nil)
    }
}
