// © 2026 John Gary Pusey (see LICENSE.md)

private import Foundation

// A segment read as pitch classes: the total weight of each of the 12 pitch classes (C = 0), and,
// for spelled pitches, the weighted sum of their places on the line of fifths.
internal struct PitchClassWeights {

    // MARK: Internal Initializers

    internal init() {
        self.fifthsSum = 0
        self.fifthsWeight = 0
        self.total = 0
        self.values = Array(repeating: 0,
                            count: 12)
    }

    // MARK: Internal Instance Properties

    // The weighted sum of the spelled pitches’ places on the line of fifths (C at 0).
    internal private(set) var fifthsSum: Double

    // The total weight of the spelled pitches; 0 for key numbers and frequencies.
    internal private(set) var fifthsWeight: Double

    internal private(set) var total: Double

    // Indexed by semitone above C.
    internal private(set) var values: [Double]
}

// MARK: -

extension PitchClassWeights {

    // MARK: Internal Type Methods

    internal static func read(_ segments: [KeyDetector.Segment<Pitch>]) -> [Self] {
        segments.map { segment in
            var result = Self()

            for (pitch, weight) in zip(segment.pitches, segment.weights) {
                result._add(semitone: pitch.pitchClass.semitone,
                            weight: weight)

                result.fifthsSum += Double(pitch.pitchClass.fifthChainPosition) * weight
                result.fifthsWeight += weight
            }

            return result
        }
    }

    internal static func read(_ segments: [KeyDetector.Segment<NoteNumber>]) -> [Self] {
        segments.map { segment in
            var result = Self()

            for (noteNumber, weight) in zip(segment.pitches, segment.weights) {
                result._add(semitone: Int(noteNumber.uintValue % 12),
                            weight: weight)
            }

            return result
        }
    }

    // Each frequency is read as the nearest note of a 12-TET grid whose offset from A4 = 440 Hz
    // is the weighted circular mean of every frequency’s offset in cents, modulo 100.
    internal static func read(_ segments: [KeyDetector.Segment<Frequency>]) -> [Self] {
        let cents = segments.map { $0.pitches.map { 1_200 * log2($0.doubleValue / 440) } }
        var sineSum = 0.0
        var cosineSum = 0.0

        for (segment, segmentCents) in zip(segments, cents) {
            for (value, weight) in zip(segmentCents, segment.weights) {
                let angle = 2 * Double.pi * value / 100

                sineSum += weight * sin(angle)
                cosineSum += weight * cos(angle)
            }
        }

        let offset = (abs(sineSum) + abs(cosineSum)) < 1e-12 ? 0 : atan2(sineSum, cosineSum) * 100 / (2 * Double.pi)

        return zip(segments, cents).map { segment, segmentCents in
            var result = Self()

            for (value, weight) in zip(segmentCents, segment.weights) {
                let steps = Int(((value - offset) / 100).rounded())

                result._add(semitone: ((steps + 9) % 12 + 12) % 12,   // A is 9
                            weight: weight)
            }

            return result
        }
    }

    // Reads every span’s segments together, so that frequencies share one grid.
    internal static func read(_ spans: [[KeyDetector.Segment<Frequency>]]) -> [[Self]] {
        _split(read(spans.flatMap(\.self)),
               like: spans)
    }

    internal static func read(_ spans: [[KeyDetector.Segment<NoteNumber>]]) -> [[Self]] {
        _split(read(spans.flatMap(\.self)),
               like: spans)
    }

    internal static func read(_ spans: [[KeyDetector.Segment<Pitch>]]) -> [[Self]] {
        _split(read(spans.flatMap(\.self)),
               like: spans)
    }

    // MARK: Internal Instance Properties

    internal var isEmpty: Bool {
        total <= 0
    }

    // MARK: Private Type Methods

    // Cuts `weights` into runs as long as the spans.
    private static func _split(_ weights: [Self],
                               like spans: [[some Any]]) -> [[Self]] {
        var result: [[Self]] = []
        var start = 0

        for span in spans {
            result.append(Array(weights[start..<(start + span.count)]))

            start += span.count
        }

        return result
    }

    // MARK: Private Instance Methods

    private mutating func _add(semitone: Int,
                               weight: Double) {
        values[semitone] += weight
        total += weight
    }
}

// MARK: - Equatable

extension PitchClassWeights: Equatable {
}

// MARK: - Sendable

extension PitchClassWeights: Sendable {
}
