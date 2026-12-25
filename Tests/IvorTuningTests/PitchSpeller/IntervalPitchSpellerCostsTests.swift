// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct IntervalPitchSpellerCostsTests {
}

// MARK: -

extension IntervalPitchSpellerCostsTests {
    @Test
    func equatable() {
        let withLines = IntervalPitchSpeller.Costs.withLines

        #expect(withLines == .withLines)
        #expect(withLines != .withoutLines)
    }

    @Test
    func presets_areWellFormed() {
        for costs in [IntervalPitchSpeller.Costs.withLines, .withoutLines] {
            // One cost for each size from 0 to 12 fifths, the perfect, major and minor ones free.
            #expect(costs.intervals.count == 13)
            #expect(costs.intervals.prefix(6).allSatisfy { $0 == 0 })
            #expect(costs.intervals.allSatisfy { $0 >= 0 })

            // The names chosen for earlier notes are packed into 64 bits, two each.
            #expect((1...32).contains(costs.memory))

            #expect(costs.decay > 0)
            #expect(costs.decay < 1)
            #expect(costs.pull > 0)
            #expect(costs.rareName < costs.doubleAccidental)
        }
    }

    @Test
    func withoutLines_hasNoStepCost() {
        #expect(IntervalPitchSpeller.Costs.withLines.chromaticStep > 0)
        #expect(IntervalPitchSpeller.Costs.withoutLines.chromaticStep == 0)
    }
}
