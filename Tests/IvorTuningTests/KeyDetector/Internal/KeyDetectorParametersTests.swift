// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct KeyDetectorParametersTests {
}

// MARK: -

extension KeyDetectorParametersTests {
    @Test
    func changePenalty_decreasesWithSensitivity() {
        let parameters = KeyDetector.Parameters.default
        let penalties = KeyDetector.Sensitivity.allCases.map { parameters.changePenalty(for: $0) }

        #expect(penalties == penalties.sorted(by: >))
    }

    @Test
    func changePenalty_eachSensitivity() {
        let parameters = KeyDetector.Parameters.default

        #expect(parameters.changePenalty(for: .fewer) == 32)
        #expect(parameters.changePenalty(for: .fewerThanUsual) == 12)
        #expect(parameters.changePenalty(for: .usual) == 6)
        #expect(parameters.changePenalty(for: .moreThanUsual) == 2)
        #expect(parameters.changePenalty(for: .more) == 0.75)
    }

    @Test
    func changePenalty_missingSensitivity_isZero() {
        let parameters = KeyDetector.Parameters(changePenalties: [.usual: 5],
                                                minimumSpan: 1,
                                                modeMargin: 0)

        #expect(parameters.changePenalty(for: .usual) == 5)
        #expect(parameters.changePenalty(for: .more) == 0)
    }

    @Test
    func default_values() {
        let parameters = KeyDetector.Parameters.default

        #expect(parameters.minimumSpan == 4)
        #expect(parameters.modeMargin == 0)
        #expect(parameters.changePenalties.count == KeyDetector.Sensitivity.allCases.count)
    }

    @Test
    func equality() {
        var parameters = KeyDetector.Parameters.default

        #expect(parameters == .default)

        parameters.minimumSpan = 2

        #expect(parameters != .default)
    }

    @Test
    func init_storesValues() {
        let parameters = KeyDetector.Parameters(changePenalties: [.fewer: 1],
                                                minimumSpan: 3,
                                                modeMargin: 0.5)

        #expect(parameters.changePenalties == [.fewer: 1])
        #expect(parameters.minimumSpan == 3)
        #expect(parameters.modeMargin == 0.5)
    }
}
