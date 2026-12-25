// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct PitchSpellingTests {
    // E major: E4 F♯4 G♯4 A4 B4 C♯5 D♯5 E5
    private let eMajor: [NoteNumber] = [64, 66, 68, 69, 71, 73, 75, 76]
}

// MARK: -

extension PitchSpellingTests {
    @Test
    func canSpell() throws {
        let layout = try KeyboardLayout(pitchClasses: [.c, .d, .e, .f, .g, .a, .b, .cFlat],
                                        anchorNote: 0,
                                        anchorOctave: 9)
        let spelling = try makePitchSpelling(layout, EqualTemperament.edo19)

        #expect(PitchSpelling.contextual.canSpell(127))
        #expect(spelling.canSpell(0))
        #expect(!spelling.canSpell(7))    // C♭10 is out of range
    }

    @Test
    func init_degreeLayout_twelveKeys_isContextual() throws {
        let degrees = try KeyboardLayout(degrees: Array(0..<12))

        #expect(try makePitchSpelling(degrees, EqualTemperament.edo12) == .contextual)
        #expect(try makePitchSpelling(degrees, EqualTemperament.edo19) == .contextual)
    }

    @Test
    func init_degreeLayout_wrongShape_throwsNotTwelveKeysPerOctave() throws {
        let lambda = try KeyboardLayout(degrees: [0, nil, 2, 3, 4, 6, nil, 7, 9, 10, nil, 12])

        #expect(throws: TuningError.invalidKeyboardLayout(.notTwelveKeysPerOctave)) {
            try makePitchSpelling(.bohlenPierce, EqualTemperament.bohlenPierce)
        }
        #expect(throws: TuningError.invalidKeyboardLayout(.notTwelveKeysPerOctave)) {
            try makePitchSpelling(lambda, EqualTemperament.bohlenPierce)
        }
    }

    @Test
    func init_pitchClassLayout_distinctEnharmonics_isLayout() throws {
        for tuningSystem: any TuningSystem in [LinearTemperament.quarterCommaMeantone,
                                               LinearTemperament.pythagorean,
                                               EqualTemperament.edo19,
                                               EqualTemperament.edo31] {
            let spelling = try makePitchSpelling(.piano, tuningSystem)

            guard case .layout = spelling
            else {
                Issue.record("\(tuningSystem) should spell .piano by its layout")
                continue
            }

            #expect(spelling.spell(eMajor)[6] == "Eb5")
        }
    }

    @Test
    func init_pitchClassLayout_notTwelveSlots_isLayout() throws {
        let whiteKeys = try KeyboardLayout(pitchClasses: [.c, .d, .e, .f, .g, .a, .b])
        let spelling = try makePitchSpelling(whiteKeys, EqualTemperament.edo12)

        guard case .layout = spelling
        else {
            Issue.record("a 7-slot layout should be spelled by its layout")
            return
        }

        #expect(spelling.spell([60, 61, 67]) == ["C4", "D4", "C5"])
    }

    @Test
    func init_pitchClassLayout_twelveEDO_isContextual() throws {
        #expect(try makePitchSpelling(.piano, EqualTemperament.edo12) == .contextual)
        #expect(try makePitchSpelling(.piano, WellTemperament.werckmeisterIII) == .contextual)
    }

    @Test
    func init_rawLayout() throws {
        let raw = try KeyboardLayout(ratios: Fixtures.twelveETRatios,
                                     equivalenceRatio: .octave,
                                     referenceFrequency: 440)
        let tritave = try KeyboardLayout(ratios: Fixtures.twelveETRatios,
                                         equivalenceRatio: .tritave,
                                         referenceFrequency: 440)

        #expect(try PitchSpelling(rawLayout: raw) == .contextual)
        #expect(throws: TuningError.invalidKeyboardLayout(.notTwelveKeysPerOctave)) {
            try PitchSpelling(rawLayout: tritave)
        }
    }

    @Test
    func spell_contextual_isIntervalsThenSmoothing() {
        // The contextual case spells by intervals, followed by smoothing.
        let passage: [NoteNumber] = [61, 63, 65, 66, 68, 70, 72, 73, 61, 63, 65, 66, 68, 70, 72, 73]
        let contexts = passage.indices.map { NoteContext(attack: Double($0) / 4, duration: 0.25) }
        let speller = IntervalPitchSpeller()

        #expect(PitchSpelling.contextual.spell(passage) == ShiftSmoother().smooth(speller.spell(passage)))
        #expect(PitchSpelling.contextual.spell(passage, contexts: contexts)
            == ShiftSmoother().smooth(speller.spell(passage, contexts: contexts)))
        #expect(PitchSpelling.contextual.spell(eMajor)[6] == "D#5")
    }
}
