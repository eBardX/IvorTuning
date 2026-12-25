// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct KeyDetectorDetectingTests {
    private let detector = KeyDetector()
}

// MARK: -

extension KeyDetectorDetectingTests {
    @Test
    func keptKeys_weightedSpans_countMismatch_traps() async {
        await #expect(processExitsWith: .failure) {
            _ = KeyDetector().keptKeys([.atonal],
                                       weightedSpans: [],
                                       sensitivity: .usual)
        }
    }

    @Test
    func keptKeys_weightedSpans_dropsRepeatedKey() {
        let cMajor = uniformWeights(majorScaleSteps)
        let keys = [knownDiatonicKey(0, .major), knownDiatonicKey(0, .major)]

        #expect(detector.keptKeys(keys,
                                  weightedSpans: [[cMajor], [cMajor]],
                                  sensitivity: .more) == [true, false])
    }

    @Test
    func keptKeys_weightedSpans_empty() {
        #expect(detector.keptKeys([],
                                  weightedSpans: [],
                                  sensitivity: .usual).isEmpty)
    }

    @Test
    func keptKeys_weightedSpans_firstAlwaysKept() {
        let gMajor = uniformWeights(majorScaleSteps.map { $0 + 7 })

        #expect(detector.keptKeys([knownDiatonicKey(-3, .major)],
                                  weightedSpans: [[gMajor]],
                                  sensitivity: .fewer) == [true])
    }

    @Test
    func keptKeys_weightedSpans_matchesSegmentOverload() {
        let cMajor = noteSegment(scaleEntries(tonic: 0, .major))
        let gMajor = noteSegment(scaleEntries(tonic: 7, .major))
        let keys = [knownDiatonicKey(0, .major), knownDiatonicKey(1, .major), knownDiatonicKey(0, .major)]
        let spans = [Array(repeating: cMajor, count: 4),
                     Array(repeating: gMajor, count: 8),
                     Array(repeating: cMajor, count: 4)]

        #expect(detector.keptKeys(keys,
                                  weightedSpans: PitchClassWeights.read(spans),
                                  sensitivity: .fewer) == detector.keptKeys(keys,
                                                                            spans: spans,
                                                                            sensitivity: .fewer))
    }

    @Test
    func keys_forWeights_allEmpty_isAtonal() {
        let weights = Array(repeating: PitchClassWeights(),
                            count: 4)

        #expect(detector.keys(forWeights: weights) == Array(repeating: .atonal, count: 4))
    }

    @Test
    func keys_forWeights_empty() {
        #expect(detector.keys(forWeights: []).isEmpty)
    }

    @Test
    func keys_forWeights_matchesSegmentOverload() {
        let segments = Array(repeating: noteSegment(scaleEntries(tonic: 2, .minor)), count: 3)

        #expect(detector.keys(forWeights: PitchClassWeights.read(segments)) == detector.keys(for: segments))
    }

    @Test
    func keys_forWeights_sixFifths_withoutSpelling() {
        // Key numbers carry no spelling, so a six-fifths run falls back on F♯ major and E♭ minor.
        let fSharpMajor = PitchClassWeights.read([noteSegment(scaleEntries(tonic: 6, .major))])
        let eFlatMinor = PitchClassWeights.read([noteSegment(scaleEntries(tonic: 3, .minor))])

        #expect(detector.keys(forWeights: fSharpMajor) == [knownDiatonicKey(6, .major)])
        #expect(detector.keys(forWeights: eFlatMinor) == [knownDiatonicKey(-6, .minor)])
    }
}
