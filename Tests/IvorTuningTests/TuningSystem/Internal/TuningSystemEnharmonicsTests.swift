// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct TuningSystemEnharmonicsTests {
}

// MARK: -

extension TuningSystemEnharmonicsTests {
    @Test
    func hasEnharmonicEquivalence_distinctEnharmonics_isFalse() {
        #expect(!EqualTemperament.edo19.hasEnharmonicEquivalence)
        #expect(!EqualTemperament.edo31.hasEnharmonicEquivalence)
        #expect(!LinearTemperament.pythagorean.hasEnharmonicEquivalence)
        #expect(!LinearTemperament.quarterCommaMeantone.hasEnharmonicEquivalence)
        #expect(!LinearTemperament.sixthCommaMeantone.hasEnharmonicEquivalence)
    }

    @Test
    func hasEnharmonicEquivalence_noStandardNotation_isFalse() {
        #expect(!EqualTemperament.bohlenPierce.hasEnharmonicEquivalence)
        #expect(!JustIntonation.fiveLimitJI.hasEnharmonicEquivalence)
    }

    @Test
    func hasEnharmonicEquivalence_twelveEDO_isTrue() {
        #expect(EqualTemperament.edo12.hasEnharmonicEquivalence)
    }

    @Test
    func hasEnharmonicEquivalence_wellTemperaments_isTrue() {
        #expect(WellTemperament.kellner.hasEnharmonicEquivalence)
        #expect(WellTemperament.vallotti.hasEnharmonicEquivalence)
        #expect(WellTemperament.werckmeisterIII.hasEnharmonicEquivalence)
    }
}
