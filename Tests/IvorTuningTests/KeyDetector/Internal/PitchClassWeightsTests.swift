// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTuning
import Testing
import XestiTools

struct PitchClassWeightsTests {
}

// MARK: -

extension PitchClassWeightsTests {
    @Test
    func read_frequencies_fitTheirGrid() {
        // 432 Hz is A4 about 32 cents flat; the whole passage is, so A stays A.
        var segment = KeyDetector.Segment<Frequency>()

        for semitones in [0.0, 3, 7] {
            segment.add(Frequency(uintValue: UInt(432_000_000 * pow(2, semitones / 12))).require(),
                        weight: 1)
        }

        let values = PitchClassWeights.read([segment])[0].values

        #expect(values[9] == 1)
        #expect(values[0] == 1)
        #expect(values[4] == 1)
    }

    @Test
    func read_noteNumbers() {
        var segment = KeyDetector.Segment<NoteNumber>()

        segment.add(NoteNumber(uintValue: 61).require(), weight: 2)
        segment.add(NoteNumber(uintValue: 73).require(), weight: 0.5)

        let weights = PitchClassWeights.read([segment])[0]

        #expect(weights.values[1] == 2.5)
        #expect(weights.total == 2.5)
        #expect(weights.fifthsWeight == 0)
    }

    @Test
    func read_pitches_keepSpelling() {
        var segment = KeyDetector.Segment<Pitch>()

        segment.add("B#3", weight: 1)
        segment.add("Gb4", weight: 3)

        let weights = PitchClassWeights.read([segment])[0]

        #expect(weights.values[0] == 1)
        #expect(weights.values[6] == 3)
        #expect(weights.fifthsWeight == 4)
        #expect(weights.fifthsSum == 12 - 18)
    }

    @Test
    func read_spans_splitBack() {
        let segment = KeyDetector.Segment<NoteNumber>()
        let spans = PitchClassWeights.read([[segment, segment], [], [segment]])

        #expect(spans.map(\.count) == [2, 0, 1])
    }
}
