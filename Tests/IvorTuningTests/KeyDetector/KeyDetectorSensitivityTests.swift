// © 2026 John Gary Pusey (see LICENSE.md)

import IvorTuning
import Testing

struct KeyDetectorSensitivityTests {
}

// MARK: -

extension KeyDetectorSensitivityTests {
    @Test
    func allCases_order() {
        // Ordered from fewest changes to most; clients rely on this order (e.g., as slider
        // positions), so it isn’t alphabetical.
        #expect(KeyDetector.Sensitivity.allCases == [.fewer, .fewerThanUsual, .usual, .moreThanUsual, .more])
    }

    @Test
    func hashable() {
        #expect(Set(KeyDetector.Sensitivity.allCases).count == KeyDetector.Sensitivity.allCases.count)
    }

    @Test
    func inequality() {
        #expect(KeyDetector.Sensitivity.fewer != .more)
    }
}
