// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiNumbers
import XestiTools

struct LineOfFifthsTests {
}

// MARK: -

extension LineOfFifthsTests {

    @Test
    func alterations_doubleAccidental() {
        #expect(LineOfFifths.alterations(of: [PitchClass.cDoubleSharp]) == nil)
        #expect(LineOfFifths.alterations(of: [PitchClass.bDoubleFlat]) == nil)
    }

    @Test
    func alterations_empty() {
        #expect(LineOfFifths.alterations(of: [PitchClass]()) == Array(repeating: .natural,
                                                                      count: 7))
    }

    @Test
    func alterations_explicitNatural() {
        #expect(LineOfFifths.alterations(of: [PitchClass.d, .fSharp]) == [.natural,
                                                                          .natural,
                                                                          .natural,
                                                                          .sharp,
                                                                          .natural,
                                                                          .natural,
                                                                          .natural])
    }

    @Test
    func alterations_indexedByLetter() {
        #expect(LineOfFifths.alterations(of: [PitchClass.fSharp, .bFlat]) == [.natural,
                                                                              .natural,
                                                                              .natural,
                                                                              .sharp,
                                                                              .natural,
                                                                              .natural,
                                                                              .flat])
    }

    @Test
    func alterations_repeatedLetter() {
        #expect(LineOfFifths.alterations(of: [PitchClass.fSharp, .fFlat]) == nil)
        #expect(LineOfFifths.alterations(of: [PitchClass.f, .fSharp]) == nil)
    }

    @Test
    func canonicalAccidentals() {
        let pitchClasses = [PitchClass.cSharp, .eFlat, .c, .fSharp, .bFlat]

        #expect(LineOfFifths.canonicalAccidentals(of: pitchClasses) == [.bFlat, .eFlat, .fSharp, .cSharp])
    }

    @Test
    func canonicalAccidentals_naturalsOnly() {
        #expect(LineOfFifths.canonicalAccidentals(of: [PitchClass.c, .g, .d]).isEmpty)
    }

    @Test
    func diatonicAlterations_flats() {
        #expect(LineOfFifths.diatonicAlterations(fifths: -1) == [.natural,
                                                                 .natural,
                                                                 .natural,
                                                                 .natural,
                                                                 .natural,
                                                                 .natural,
                                                                 .flat])
        #expect(LineOfFifths.diatonicAlterations(fifths: -7) == Array(repeating: .flat,
                                                                      count: 7))
    }

    @Test
    func diatonicAlterations_none() {
        #expect(LineOfFifths.diatonicAlterations(fifths: 0) == Array(repeating: .natural,
                                                                     count: 7))
    }

    @Test
    func diatonicAlterations_sharps() {
        #expect(LineOfFifths.diatonicAlterations(fifths: 2) == [.sharp,
                                                                .natural,
                                                                .natural,
                                                                .sharp,
                                                                .natural,
                                                                .natural,
                                                                .natural])
        #expect(LineOfFifths.diatonicAlterations(fifths: 7) == Array(repeating: .sharp,
                                                                     count: 7))
    }

    @Test
    func diatonicFifths_adjacent() {
        #expect(LineOfFifths.diatonicFifths(of: Array(-1...5)) == 0)
        #expect(LineOfFifths.diatonicFifths(of: [7, 6, 5, 4, 3, 2, 1]) == 2)
        #expect(LineOfFifths.diatonicFifths(of: Array(-8...(-2))) == -7)
    }

    @Test
    func diatonicFifths_duplicates() {
        #expect(LineOfFifths.diatonicFifths(of: [0, 0, 1, 2, 3, 4, 6]) == nil)
    }

    @Test
    func diatonicFifths_notAdjacent() {
        #expect(LineOfFifths.diatonicFifths(of: [0, 1, 2, 3, 4, 5, 7]) == nil)
    }

    @Test
    func diatonicFifths_wrongCount() {
        #expect(LineOfFifths.diatonicFifths(of: Array(0...5)) == nil)
        #expect(LineOfFifths.diatonicFifths(of: Array(0...7)) == nil)
        #expect(LineOfFifths.diatonicFifths(of: []) == nil)
    }

    @Test
    func indexOfLetter() {
        for (index, letter) in LineOfFifths.letters.enumerated() {
            #expect(LineOfFifths.index(of: letter) == index)
        }
    }

    @Test
    func invertedAroundNoteRange() {
        #expect(LineOfFifths.inverted(Array(-1...5),
                                      around: 60...67) == [2, 1, 0, -1, -2, -3, -4])
    }

    @Test
    func invertedAroundNoteRange_prefersFewerAccidentals() {
        // Around C4…B♭4 the result is G♭ major (6♭), kept over the tied F♯ major (6♯).
        #expect(LineOfFifths.inverted(Array(-1...5),
                                      around: 60...70) == [-1, -2, -3, -4, -5, -6, -7])
    }

    @Test
    func invertedAroundPitchRange() {
        #expect(LineOfFifths.inverted(Array(-1...5),
                                      around: Pitch.c4...Pitch.g4) == [2, 1, 0, -1, -2, -3, -4])
    }

    @Test
    func invertedAroundPitchRange_enharmonicFallback() {
        // C♯ major reflected around C4…G4 needs double flats, so it moves up 12 fifths.
        #expect(LineOfFifths.inverted(Array(6...12),
                                      around: Pitch.c4...Pitch.g4) == [7, 6, 5, 4, 3, 2, 1])
    }

    @Test
    func invertedAroundPitchRange_noFit() {
        #expect(LineOfFifths.inverted([-8, 12],
                                      around: Pitch.c4...Pitch.g4) == nil)
    }

    @Test
    func letters() {
        #expect(LineOfFifths.letters == [.c, .d, .e, .f, .g, .a, .b])
    }

    @Test
    func pitchClassesAtPositions() {
        let expected = [PitchClass.c, .g, .bFlat, .fSharp, .fFlat, .bSharp]

        #expect(LineOfFifths.pitchClasses(atPositions: [0, 1, -2, 6, -8, 12]) == expected)
    }

    @Test
    func pitchClassesAtPositions_outOfReach() {
        #expect(LineOfFifths.pitchClasses(atPositions: [0, 20]) == nil)
        #expect(LineOfFifths.pitchClasses(atPositions: [-16]) == nil)
    }

    @Test
    func pitchClassesOfAlterations() {
        let alterations: [Pitch.Accidental] = [.natural, .natural, .flat, .sharp, .natural, .natural, .flat]

        #expect(LineOfFifths.pitchClasses(of: alterations) == [.c, .d, .eFlat, .fSharp, .g, .a, .bFlat])
    }

    @Test
    func pitchClassesOfAlterations_roundTrip() throws {
        let pitchClasses = [PitchClass.c, .dFlat, .e, .fSharp, .g, .aFlat, .b]
        let alterations = try #require(LineOfFifths.alterations(of: pitchClasses))

        #expect(LineOfFifths.pitchClasses(of: alterations) == pitchClasses)
    }

    @Test
    func transposedByInterval() {
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: ascending(Interval.major2)) == Array(1...7))
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: descending(Interval.major2)) == Array(-3...3))
    }

    @Test
    func transposedByInterval_enharmonicFallback() {
        // C♯ major up an augmented unison would need double sharps, so it becomes D major.
        #expect(LineOfFifths.transposed(Array(6...12),
                                        by: ascending(Interval.augmented1)) == Array(1...7))
    }

    @Test
    func transposedByInterval_noFit() {
        #expect(LineOfFifths.transposed([-8, 12],
                                        by: ascending(Interval.perfect5)) == nil)
    }

    @Test
    func transposedByInterval_same() {
        let unison = DirectedInterval(interval: Interval.perfect1,
                                      direction: .same)

        #expect(LineOfFifths.transposed([-8, 12],
                                        by: unison) == [-8, 12])
    }

    @Test
    func transposedByKeySteps() {
        // Up one step is a minor second: C major becomes D♭ major.
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: keySteps(1)) == Array(-6...0))

        // Down one step is a descending minor second: C major becomes B major.
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: keySteps(-1)) == Array(4...10))
    }

    @Test
    func transposedByKeySteps_octaves() {
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: keySteps(12)) == Array(-1...5))
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: keySteps(19)) == Array(0...6))
    }

    @Test
    func transposedByKeySteps_prefersFewerAccidentals() {
        // B major up two steps is C♯ major (7♯), but D♭ major (5♭) has fewer accidentals.
        #expect(LineOfFifths.transposed(Array(4...10),
                                        by: keySteps(2)) == Array(-6...0))
    }

    @Test
    func transposedByRatio() {
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: ascending(Ratio(3, 2))) == Array(0...6))
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: descending(Ratio(3, 2))) == Array(-2...4))
    }

    @Test
    func transposedByRatio_offSemitones() {
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: ascending(Ratio(7, 4))) == nil)
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: ascending(Ratio(cents: 50))) == nil)
    }

    @Test
    func transposedByRatio_withinTolerance() {
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: ascending(Ratio(cents: 725))) == Array(0...6))
        #expect(LineOfFifths.transposed(Array(-1...5),
                                        by: ascending(Ratio(cents: 726))) == nil)
    }
}
