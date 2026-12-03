// © 2026 John Gary Pusey (see LICENSE.md)

import IvorTuning
import Testing

struct KeyDetectorChangesTests {
}

// MARK: -

extension KeyDetectorChangesTests {
    @Test
    func equality() {
        #expect(KeyDetector.Changes.none == .none)
        #expect(KeyDetector.Changes.allowed(.usual) == .allowed(.usual))
    }

    @Test
    func hashable() {
        let set: Set<KeyDetector.Changes> = [.none, .allowed(.usual), .allowed(.usual), .allowed(.more)]

        #expect(set.count == 3)
    }

    @Test
    func inequality() {
        #expect(KeyDetector.Changes.none != .allowed(.usual))
        #expect(KeyDetector.Changes.allowed(.fewer) != .allowed(.more))
    }
}
