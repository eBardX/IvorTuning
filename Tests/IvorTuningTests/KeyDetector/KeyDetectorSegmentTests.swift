// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct KeyDetectorSegmentTests {
}

// MARK: -

extension KeyDetectorSegmentTests {
    @Test
    func add_appendsPitchAndWeight() {
        var segment = KeyDetector.Segment<NoteNumber>()

        segment.add(60, weight: 2)
        segment.add(64, weight: 0.5)

        #expect(segment.pitches == [60, 64])
        #expect(segment.weights == [2, 0.5])
        #expect(!segment.isEmpty)
    }

    @Test
    func add_ignoresWeightsNotPositiveOrFinite() {
        var segment = KeyDetector.Segment<NoteNumber>()

        segment.add(60, weight: 0)
        segment.add(61, weight: -1)
        segment.add(62, weight: .infinity)
        segment.add(63, weight: .nan)

        #expect(segment.isEmpty)
        #expect(segment.weights.isEmpty)
    }

    @Test
    func equality() {
        var segment1 = KeyDetector.Segment<Pitch>()
        var segment2 = KeyDetector.Segment<Pitch>()

        segment1.add("C4", weight: 1)
        segment2.add("C4", weight: 1)

        #expect(segment1 == segment2)

        segment2.add("E4", weight: 1)

        #expect(segment1 != segment2)
    }

    @Test
    func init_isEmpty() {
        let segment = KeyDetector.Segment<Frequency>()

        #expect(segment.isEmpty)
        #expect(segment.pitches.isEmpty)
        #expect(segment.weights.isEmpty)
    }
}
