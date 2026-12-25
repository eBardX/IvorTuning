// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct IntervalPitchSpellerTests {
    private let speller = IntervalPitchSpeller()

    private let toKey = StandardToKeyboardPitchConverter()
}

// MARK: -

extension IntervalPitchSpellerTests {
    @Test
    func spell_belowA0_matchesHigherOctaves() {
        let eMajor: [NoteNumber] = [64, 66, 68, 69, 71, 73, 75, 76]
        let high = speller.spell(eMajor)
        let low = speller.spell(eMajor.map { NoteNumber(uintValue: $0.uintValue - 60).require() })

        #expect(low.map(\.pitchClass) == high.map(\.pitchClass))
        #expect(low.map(\.octave.intValue) == high.map { $0.octave.intValue - 5 })
    }

    @Test
    func spell_contexts_semitoneStepTakesTheNextLetter() {
        // C E G C, then the key between G and A, on its way up to A or down to G.
        let up: [NoteNumber] = [60, 64, 67, 72, 68, 69, 65, 60]
        let down: [NoteNumber] = [60, 64, 67, 72, 68, 67, 64, 60]

        #expect(speller.spell(up)[4] == "Ab4")
        #expect(speller.spell(up, contexts: melody(8))[4] == "G#4")
        #expect(speller.spell(down, contexts: melody(8))[4] == "Ab4")
    }

    @Test
    func spell_emptyInput() {
        #expect(speller.spell([]).isEmpty)
        #expect(speller.spell([], contexts: []).isEmpty)
    }

    @Test
    func spell_keepsEveryKey() {
        // A fixed pseudo-random sequence over every key.
        var state: UInt64 = 12_345
        let noteNumbers = (0..<500).map { _ -> NoteNumber in
            state = (state &* 6_364_136_223_846_793_005) &+ 1_442_695_040_888_963_407

            return NoteNumber(uintValue: UInt((state >> 33) % 128)).require()
        }

        #expect(speller.spell(noteNumbers).map(toKey.convert) == noteNumbers)
        #expect(speller.spell(noteNumbers, contexts: melody(500)).map(toKey.convert) == noteNumbers)
    }

    @Test
    func spell_laterNotesDecideEarlierOnes() {
        // The same first note, before E♭ major and before E major.
        let flats: [NoteNumber] = [68, 63, 67, 70, 75]
        let sharps: [NoteNumber] = [68, 64, 71, 66, 69, 73]

        #expect(speller.spell(flats)[0] == "Ab4")
        #expect(speller.spell(sharps)[0] == "G#4")
    }

    @Test
    func spell_loneNote_getsDefaultSpelling() {
        let expected: [Pitch] = ["C4", "C#4", "D4", "Eb4", "E4", "F4", "F#4", "G4", "G#4", "A4", "Bb4", "B4"]

        for (offset, pitch) in expected.enumerated() {
            let noteNumber = NoteNumber(uintValue: UInt(60 + offset)).require()

            #expect(speller.spell([noteNumber]) == [pitch])
            #expect(speller.spell([noteNumber], contexts: melody(1)) == [pitch])
        }
    }

    @Test
    func spell_lowestAndHighestKeys() {
        #expect(speller.spell([0]) == ["C-1"])
        #expect(speller.spell([20]) == ["G#0"])
        #expect(speller.spell([127]) == ["G9"])
    }

    @Test
    func spell_lowestKey_neverLeavesTheLowestOctave() {
        // In C♯ major, MIDI note 0 would be B♯-2, below the lowest octave.
        let cSharpMajor: [NoteNumber] = [1, 3, 5, 6, 8, 10, 0, 1]

        #expect(speller.spell(cSharpMajor)[6] == "C-1")
    }

    @Test
    func spell_majorScales() {
        let bFlatMajor: [Pitch] = ["Bb3", "C4", "D4", "Eb4", "F4", "G4", "A4", "Bb4"]
        let cMajor: [Pitch] = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]
        let dMajor: [Pitch] = ["D4", "E4", "F#4", "G4", "A4", "B4", "C#5", "D5"]
        let eMajor: [Pitch] = ["E4", "F#4", "G#4", "A4", "B4", "C#5", "D#5", "E5"]
        let fMajor: [Pitch] = ["F4", "G4", "A4", "Bb4", "C5", "D5", "E5", "F5"]

        for scale in [bFlatMajor, cMajor, dMajor, eMajor, fMajor] {
            let noteNumbers = toKey.convert(scale).compactMap(\.self)

            #expect(speller.spell(noteNumbers) == scale)
            #expect(speller.spell(noteNumbers, contexts: melody(8)) == scale)
        }
    }
}
