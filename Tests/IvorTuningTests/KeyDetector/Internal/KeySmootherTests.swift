// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct KeySmootherTests {
    // Two states; state 1 is cheaper in segments 4 and 5 only.
    private let costs: [[Double]] = (0..<10).map { (4...5) ~= $0 ? [1, 0] : [0, 1] }
}

// MARK: -

extension KeySmootherTests {
    @Test
    func smooth_cheapChange_isTaken() {
        let smoother = KeySmoother(changePenalty: 0.5,
                                   minimumSpan: 1)

        #expect(smoother.smooth(costs) == [0, 0, 0, 0, 1, 1, 0, 0, 0, 0])
    }

    @Test
    func smooth_costlyChange_isNot() {
        let smoother = KeySmoother(changePenalty: 1.5,
                                   minimumSpan: 1)

        #expect(smoother.smooth(costs) == Array(repeating: 0, count: 10))
    }

    @Test
    func smooth_empty() {
        #expect(KeySmoother(changePenalty: 1, minimumSpan: 4).smooth([]).isEmpty)
    }

    @Test
    func smooth_shorterThanMinimumSpan_keepsOneRun() {
        let smoother = KeySmoother(changePenalty: 0.5,
                                   minimumSpan: 4)

        #expect(smoother.smooth([[1, 0], [1, 0]]) == [1, 1])
    }

    @Test
    func smooth_shortFinalRun_merges() {
        let costs: [[Double]] = (0..<10).map { $0 >= 8 ? [1, 0] : [0, 1] }
        let smoother = KeySmoother(changePenalty: 0.1,
                                   minimumSpan: 4)

        #expect(smoother.smooth(costs) == Array(repeating: 0, count: 10))
    }

    @Test
    func smooth_shortFirstRun_merges() {
        let costs: [[Double]] = (0..<10).map { $0 < 2 ? [1, 0] : [0, 1] }
        let smoother = KeySmoother(changePenalty: 0.1,
                                   minimumSpan: 4)

        #expect(smoother.smooth(costs) == Array(repeating: 0, count: 10))
    }

    @Test
    func smooth_shortRun_merges() {
        let smoother = KeySmoother(changePenalty: 0.5,
                                   minimumSpan: 4)

        #expect(smoother.smooth(costs) == Array(repeating: 0, count: 10))
    }

    @Test
    func smooth_shortRun_mergesIntoCheaperNeighbor() {
        // States 0, 2, 1 in runs of 4, 2 and 4; the middle run costs less as state 1.
        let costs: [[Double]] = (0..<10).map { index in
            switch index {
            case 0..<4:
                [0, 1, 1]

            case 4..<6:
                [1, 0.5, 0]

            default:
                [1, 0, 1]
            }
        }
        let smoother = KeySmoother(changePenalty: 0.1,
                                   minimumSpan: 4)

        #expect(smoother.smooth(costs) == [0, 0, 0, 0, 1, 1, 1, 1, 1, 1])
    }
}
