// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct PitchSpellerTests {
}

// MARK: -

extension PitchSpellerTests {
    @Test
    func spellMapped_allNil() {
        #expect(IntervalPitchSpeller().spellMapped([nil, nil], contexts: nil) == [nil, nil])
    }

    @Test
    func spellMapped_empty() {
        #expect(IntervalPitchSpeller().spellMapped([], contexts: nil).isEmpty)
    }

    @Test
    func spellMapped_keepsNilInPlace() {
        let result = IntervalPitchSpeller().spellMapped([nil, 60, nil, 69, nil], contexts: nil)

        #expect(result == [nil, "C4", nil, "A4", nil])
    }

    @Test
    func spellMapped_spellsNonNilNotesTogether() {
        let speller = IntervalPitchSpeller()
        let eMajor: [NoteNumber] = [64, 66, 68, 69, 71, 73, 75, 76]
        let withGaps: [NoteNumber?] = [64, nil, 66, 68, 69, 71, 73, nil, 75, 76]

        let expected = speller.spell(eMajor)
        let result = speller.spellMapped(withGaps, contexts: nil)

        #expect(result.compactMap(\.self) == expected)
        #expect(result[8] == "D#5")
    }
}
