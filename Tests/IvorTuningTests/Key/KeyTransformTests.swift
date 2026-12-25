// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiNumbers
import XestiTools

struct KeyTransformTests {
}

// MARK: -

extension KeyTransformTests {

    @Test
    func atonal_unchanged() {
        #expect(Key.atonal.inverted(around: Pitch.c4...Pitch.g4) == .atonal)
        #expect(Key.atonal.inverted(around: 60...67) == .atonal)
        #expect(Key.atonal.transposed(by: ascending(.major2)) == .atonal)
        #expect(Key.atonal.transposed(by: keySteps(5)) == .atonal)
        #expect(Key.atonal.transposed(by: ascending(Ratio(3, 2))) == .atonal)
    }

    @Test
    func atonal_unchangedEvenWhenOthersFail() {
        #expect(Key.atonal.transposed(by: ascending(Ratio(7, 4))) == .atonal)
    }

    @Test
    func invariant_customStaysCustom() throws {
        let customs = try [[PitchClass.fSharp, .gSharp],
                           [.bFlat, .fSharp],
                           [.bFlat, .aFlat],
                           [.eFlat],
                           [.cSharp],
                           [.aSharp, .bFlat],
                           [.fFlat, .bSharp]].map { try #require(Key(accidentals: $0)) }

        for custom in customs {
            var results = Fixtures.transformIntervals.map { custom.transposed(by: ascending($0)) }

            results += Fixtures.transformIntervals.map { custom.transposed(by: descending($0)) }
            results += (-11...11).map { custom.transposed(by: keySteps($0)) }
            results += Fixtures.transformPitchRanges.map { custom.inverted(around: $0) }
            results += Fixtures.transformNoteRanges.map { custom.inverted(around: $0) }

            for result in results {
                if let result, case .custom = result {
                    continue
                }

                #expect(result == nil, "\(custom) gave \(String(describing: result))")
            }
        }
    }

    @Test
    func invariant_diatonicStaysDiatonic() throws {
        for fifths in -7...7 {
            let diatonic = try #require(diatonicKey(fifths, .major))
            var results = Fixtures.transformIntervals.map { diatonic.transposed(by: ascending($0)) }

            results += (-11...11).map { diatonic.transposed(by: keySteps($0)) }
            results += Fixtures.transformPitchRanges.map { diatonic.inverted(around: $0) }
            results += Fixtures.transformNoteRanges.map { diatonic.inverted(around: $0) }

            for result in results {
                guard case let .diatonic(payload)? = result
                else { Issue.record("\(diatonic) gave \(String(describing: result))"); continue }

                #expect(payload.mode != nil)
            }
        }
    }

    @Test
    func invertedAroundNoteRange_diatonic() {
        #expect(diatonicKey(1)?.inverted(around: 60...67) == diatonicKey(-4))
        #expect(diatonicKey(0)?.inverted(around: 60...72) == diatonicKey(-4))
        #expect(diatonicKey(0)?.inverted(around: 60...61) == diatonicKey(3))
    }

    @Test
    func invertedAroundNoteRange_mapsMode() {
        #expect(diatonicKey(0, .major)?.inverted(around: 60...60) == Key.diatonic(tonic: .c, mode: .phrygian))
        #expect(diatonicKey(0, .minor)?.inverted(around: 60...60) == Key.diatonic(tonic: .eFlat, mode: .mixolydian))
    }

    @Test
    func invertedAroundNoteRange_matchesStandard() {
        let standard = diatonicKey(2)?.inverted(around: Pitch.c4...Pitch.g4)
        let keyboard = diatonicKey(2)?.inverted(around: 60...67)

        #expect(standard == keyboard)
    }

    @Test
    func invertedAroundNoteRange_prefersFewerAccidentals() {
        // C major inverted around C4…B♭4 is G♭ major (n ↦ 130 − n), kept over the tied F♯ major.
        #expect(diatonicKey(0)?.inverted(around: 60...70) == diatonicKey(-6))

        // C major inverted around C4…C♯4 is A major, not B𝄫 major.
        #expect(diatonicKey(0)?.inverted(around: 60...61) == diatonicKey(3))
    }

    @Test
    func invertedAroundPitchRange_custom() {
        let custom = Key(accidentals: [PitchClass.bFlat, .fSharp])
        let expected = Key(accidentals: [PitchClass.bFlat, .eFlat, .aFlat, .gFlat])

        #expect(custom?.inverted(around: Pitch.c4...Pitch.c4) == expected)
    }

    @Test
    func invertedAroundPitchRange_diatonic() {
        #expect(diatonicKey(1)?.inverted(around: Pitch.c4...Pitch.g4) == diatonicKey(-4))
        #expect(diatonicKey(0)?.inverted(around: Pitch.c4...Pitch.c5) == diatonicKey(-4))
        #expect(diatonicKey(-4)?.inverted(around: Pitch.c4...Pitch.c5) == diatonicKey(0))
    }

    @Test
    func invertedAroundPitchRange_enharmonicFallback() {
        // C♯ major inverted around C4…G4 needs G♭ C♭ F♭ B𝄫 E𝄫 A𝄫 D𝄫, so it becomes D major.
        #expect(diatonicKey(7)?.inverted(around: Pitch.c4...Pitch.g4) == diatonicKey(2))
    }

    @Test
    func invertedAroundPitchRange_everyMode() throws {
        for fifths in -7...7 {
            for mode in Key.Mode.allCases {
                let original = try #require(diatonicKey(fifths, mode))
                let inverted = try #require(original.inverted(around: Pitch.c4...Pitch.c4))
                let tonic = try #require(original.tonic)
                let invertedTonic = try #require(inverted.tonic)

                #expect(inverted.mode == mode.inverted)
                #expect((tonic.fifthChainPosition + invertedTonic.fifthChainPosition).isMultiple(of: 12))
            }
        }
    }

    @Test
    func invertedAroundPitchRange_mapsMode() {
        // C major inverted around C is C phrygian.
        #expect(diatonicKey(0, .major)?.inverted(around: Pitch.c4...Pitch.c4) == Key.diatonic(tonic: .c, mode: .phrygian))

        // A minor inverted around C4…G4 (A ↦ B♭) is B♭ mixolydian.
        #expect(diatonicKey(0, .minor)?.inverted(around: Pitch.c4...Pitch.g4) == Key.diatonic(tonic: .bFlat, mode: .mixolydian))

        // D dorian inverted around C is B♭ dorian.
        #expect(Key.diatonic(tonic: .d, mode: .dorian)?.inverted(around: Pitch.c4...Pitch.c4)
                    == Key.diatonic(tonic: .bFlat, mode: .dorian))
    }

    @Test
    func invertedAroundPitchRange_noFit() {
        #expect(Fixtures.extremeKey?.inverted(around: Pitch.c4...Pitch.g4) == nil)
    }

    @Test
    func invertedAroundPitchRange_noMode() {
        #expect(diatonicKey(1)?.inverted(around: Pitch.c4...Pitch.c4)?.mode == nil)
    }

    @Test
    func transposedByInterval_compound() {
        #expect(diatonicKey(0)?.transposed(by: ascending(.major9)) == diatonicKey(2))
        #expect(diatonicKey(0)?.transposed(by: ascending(.perfect8)) == diatonicKey(0))
    }

    @Test
    func transposedByInterval_custom() {
        let custom = Key(accidentals: [PitchClass.bFlat, .aFlat])
        let expected = Key(accidentals: [PitchClass.fSharp, .bFlat])

        #expect(custom?.transposed(by: ascending(.major2)) == expected)
        #expect(expected?.transposed(by: descending(.major2)) == custom)
    }

    @Test
    func transposedByInterval_diatonic() {
        #expect(diatonicKey(0)?.transposed(by: ascending(.minor2)) == diatonicKey(-5))
        #expect(diatonicKey(0)?.transposed(by: ascending(.major2)) == diatonicKey(2))
        #expect(diatonicKey(0)?.transposed(by: descending(.major2)) == diatonicKey(-2))
        #expect(diatonicKey(0)?.transposed(by: ascending(.minor3)) == diatonicKey(-3))
        #expect(diatonicKey(0)?.transposed(by: ascending(.major3)) == diatonicKey(4))
        #expect(diatonicKey(0)?.transposed(by: ascending(.perfect4)) == diatonicKey(-1))
        #expect(diatonicKey(0)?.transposed(by: ascending(.augmented4)) == diatonicKey(6))
        #expect(diatonicKey(0)?.transposed(by: ascending(.diminished5)) == diatonicKey(-6))
        #expect(diatonicKey(0)?.transposed(by: ascending(.perfect5)) == diatonicKey(1))
        #expect(diatonicKey(0)?.transposed(by: ascending(.augmented1)) == diatonicKey(7))
        #expect(diatonicKey(0)?.transposed(by: ascending(.diminished2)) == diatonicKey(0))     // D𝄫 major is C major
        #expect(diatonicKey(-1)?.transposed(by: ascending(.augmented1)) == diatonicKey(6))
    }

    @Test
    func transposedByInterval_enharmonicFallback() {
        let custom = Key(accidentals: [PitchClass.bFlat, .fSharp])
        let expected = Key(accidentals: [PitchClass.dFlat, .eFlat, .aFlat, .bFlat, .cFlat])

        #expect(custom?.transposed(by: ascending(.augmented1)) == expected)

        // F♭ major (8♭) is out of reach, so C major up a diminished fourth is E major.
        #expect(diatonicKey(0, .major)?.transposed(by: ascending(.diminished4)) == Key.diatonic(tonic: .e, mode: .major))

        // C𝄪 major (14♯) is out of reach, so C♯ major up an augmented unison is D major.
        #expect(diatonicKey(7)?.transposed(by: ascending(.augmented1)) == diatonicKey(2))

        // G♯ major (8♯) is out of reach, so G major up an augmented unison is A♭ major.
        #expect(Key.diatonic(tonic: .g, mode: .major)?.transposed(by: ascending(.augmented1))
                    == Key.diatonic(tonic: .aFlat, mode: .major))
    }

    @Test
    func transposedByInterval_keepsMode() {
        #expect(Key.diatonic(tonic: .e, mode: .minor)?.transposed(by: ascending(.major2))
                    == Key.diatonic(tonic: .fSharp, mode: .minor))
        #expect(Key.diatonic(tonic: .d, mode: .dorian)?.transposed(by: descending(.minor3))
                    == Key.diatonic(tonic: .b, mode: .dorian))
        #expect(diatonicKey(2)?.transposed(by: ascending(.perfect5))?.mode == nil)
    }

    @Test
    func transposedByInterval_noFit() {
        #expect(Fixtures.extremeKey?.transposed(by: ascending(.perfect5)) == nil)
        #expect(Fixtures.extremeKey?.transposed(by: descending(.perfect5)) == nil)
    }

    @Test
    func transposedByInterval_unison() {
        let unison = DirectedInterval(interval: Interval.perfect1,
                                      direction: .same)

        #expect(diatonicKey(3)?.transposed(by: unison) == diatonicKey(3))
        #expect(Fixtures.extremeKey?.transposed(by: unison) == Fixtures.extremeKey)
    }

    @Test
    func transposedByKeySteps_custom() {
        let custom = Key(accidentals: [PitchClass.fSharp, .gSharp])
        let expected = Key(accidentals: [PitchClass.fSharp, .cSharp, .gSharp, .aSharp])

        #expect(custom?.transposed(by: keySteps(2)) == expected)
    }

    @Test
    func transposedByKeySteps_everyStep() {
        let expected = [0, -5, 2, -3, 4, -1, 6, 1, -4, 3, -2, 5, 0, -5]

        for (count, fifths) in expected.enumerated() {
            #expect(diatonicKey(0)?.transposed(by: keySteps(count)) == diatonicKey(fifths))
        }
    }

    @Test
    func transposedByKeySteps_folds() {
        // B major up two steps is C♯ major (7♯), but D♭ major (5♭) has fewer accidentals.
        #expect(diatonicKey(5, .major)?.transposed(by: keySteps(2)) == Key.diatonic(tonic: .dFlat, mode: .major))

        // G♭ major down two steps would be F♭ major (8♭), so it’s E major.
        #expect(diatonicKey(-6)?.transposed(by: keySteps(-2)) == diatonicKey(4))
    }

    @Test
    func transposedByKeySteps_tiesKeepInterval() {
        // F major up a semitone is G♭ major (a minor second), not F♯ major.
        #expect(diatonicKey(-1)?.transposed(by: keySteps(1)) == diatonicKey(-6))

        // C major up a tritone is F♯ major; down a tritone is G♭ major.
        #expect(diatonicKey(0)?.transposed(by: keySteps(6)) == diatonicKey(6))
        #expect(diatonicKey(0)?.transposed(by: keySteps(-6)) == diatonicKey(-6))
    }

    @Test
    func transposedByRatio_custom() throws {
        let custom = try #require(Key(accidentals: [PitchClass.bFlat, .fSharp]))

        // A fifth is seven key steps.
        #expect(custom.transposed(by: ascending(Ratio(3, 2))) == custom.transposed(by: keySteps(7)))
        #expect(custom.transposed(by: ascending(Ratio(3, 2))) != nil)
        #expect(custom.transposed(by: ascending(Ratio(7, 4))) == nil)
    }

    @Test
    func transposedByRatio_nearSemitones() {
        #expect(diatonicKey(0)?.transposed(by: ascending(Ratio(3, 2))) == diatonicKey(1))
        #expect(diatonicKey(0)?.transposed(by: descending(Ratio(3, 2))) == diatonicKey(-1))
        #expect(diatonicKey(0)?.transposed(by: ascending(Ratio(5, 4))) == diatonicKey(4))
        #expect(diatonicKey(0)?.transposed(by: ascending(Ratio(cents: 75))) == diatonicKey(-5))
        #expect(diatonicKey(0)?.transposed(by: ascending(Ratio(cents: 1_220))) == diatonicKey(0))
        #expect(diatonicKey(2)?.transposed(by: DirectedInterval(interval: Ratio.unison,
                                                                direction: .same)) == diatonicKey(2))
        #expect(diatonicKey(-3, .minor)?.transposed(by: ascending(Ratio(3, 2))) == diatonicKey(-2, .minor))
    }

    @Test
    func transposedByRatio_offSemitones() {
        #expect(diatonicKey(0)?.transposed(by: ascending(Ratio(7, 4))) == nil)
        #expect(diatonicKey(0)?.transposed(by: ascending(Ratio(cents: 50))) == nil)
        #expect(diatonicKey(0)?.transposed(by: descending(Ratio(cents: 74))) == nil)
    }
}
