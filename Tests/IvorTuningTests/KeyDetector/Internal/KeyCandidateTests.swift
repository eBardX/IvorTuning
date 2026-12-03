// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct KeyCandidateTests {
}

// MARK: -

extension KeyCandidateTests {
    @Test
    func all_coversMajorMinorAndAtonal() {
        let all = KeyCandidate.all

        #expect(all.count == 25)
        #expect(Set(all).count == 25)
        #expect(all.last == .atonal)
        #expect(all.contains(.tonal(fifths: -5, mode: .major)))
        #expect(all.contains(.tonal(fifths: 6, mode: .minor)))
        #expect(!all.contains(.tonal(fifths: -6, mode: .major)))
        #expect(!all.contains(.tonal(fifths: 7, mode: .minor)))
    }

    @Test
    func key_atonal() {
        #expect(KeyCandidate.atonal.key == .atonal)
    }

    @Test
    func key_tonal() {
        #expect(KeyCandidate.tonal(fifths: 6, mode: .major).key == knownDiatonicKey(6, .major))
        #expect(KeyCandidate.tonal(fifths: -3, mode: .minor).key == knownDiatonicKey(-3, .minor))
    }

    @Test
    func relative_atonal() {
        #expect(KeyCandidate.atonal.relative == .atonal)
    }

    @Test
    func relative_tonal() {
        #expect(KeyCandidate.tonal(fifths: 2, mode: .major).relative == .tonal(fifths: 2, mode: .minor))
        #expect(KeyCandidate.tonal(fifths: 2, mode: .minor).relative == .tonal(fifths: 2, mode: .major))
    }
}
