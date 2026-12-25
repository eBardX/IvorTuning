// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTuning
import Testing
import XestiNumbers
import XestiTools

typealias IntervalResult = (interval: Interval, direction: PitchDirection)
typealias RatioResult = (interval: Ratio, direction: PitchDirection)

// Major-scale steps above the tonic, in semitones.
let majorScaleSteps = [0, 2, 4, 5, 7, 9, 11]

// Weights for a seven-note scale: the tonic weighs most, then the fifth, then the third.
let majorScaleWeights: [Double] = [3, 1, 2, 1, 2.5, 1, 1]

// Harmonic-minor steps above the tonic, in semitones.
let minorScaleSteps = [0, 2, 3, 5, 7, 8, 11]

// A directed interval ascending by the given interval.
func ascending<I: IntervalProtocol>(_ interval: I) -> DirectedInterval<I> {
    DirectedInterval(interval: interval,
                     direction: .ascending)
}

// The given key formatted with ASCII accidentals.
func asciiFormatted(_ key: Key?) -> String? {
    key.map { String($0.formatted(Key.FormatStyle(ascii: true)).characters) }
}

func assertEqual(_ freq1: Frequency?,
                 _ freq2: Frequency,
                 sourceLocation: SourceLocation = #_sourceLocation) {
    if let rv1 = freq1?.numberValue {
        let rv2 = freq2.numberValue

        if abs(rv1 - rv2) > epsilon {
            Issue.record("\(rv1) is not equal to \(rv2)",
                         sourceLocation: sourceLocation)
        }
    } else {
        #expect(freq1 == freq2,
                sourceLocation: sourceLocation)
    }
}

func assertEqual(_ result1: DirectedInterval<Interval>?,
                 _ result2: IntervalResult,
                 sourceLocation: SourceLocation = #_sourceLocation) {
    #expect(result1?.interval == result2.interval,
            sourceLocation: sourceLocation)

    #expect(result1?.direction == result2.direction,
            sourceLocation: sourceLocation)
}

func assertEqual(_ ratio1: Ratio?,
                 _ ratio2: Ratio,
                 sourceLocation: SourceLocation = #_sourceLocation) {
    if let rv1 = ratio1?.numberValue {
        let rv2 = ratio2.numberValue

        if abs(rv1 - rv2) > epsilon {
            Issue.record("\(rv1) is not equal to \(rv2)",
                         sourceLocation: sourceLocation)
        }
    } else {
        #expect(ratio1 == ratio2,
                sourceLocation: sourceLocation)
    }
}

func assertEqual(_ result1: DirectedInterval<Ratio>?,
                 _ result2: RatioResult,
                 sourceLocation: SourceLocation = #_sourceLocation) {
    assertEqual(result1?.interval,
                result2.interval,
                sourceLocation: sourceLocation)

    #expect(result1?.direction == result2.direction,
            sourceLocation: sourceLocation)
}

func assertEqual(_ real1: Number?,
                 _ real2: Number?,
                 sourceLocation: SourceLocation = #_sourceLocation) {
    if let rv1 = real1,
       let rv2 = real2 {
        if abs(rv1 - rv2) > epsilon {
            Issue.record("\(rv1) is not equal to \(rv2)",
                         sourceLocation: sourceLocation)
        }
    } else {
        #expect(real1 == real2,
                sourceLocation: sourceLocation)
    }
}

// The frequency of Bohlen-Pierce degree 1 in the given layout’s tuning: the geometric mean of its
// keys for degrees 0 (key 60) and 2 (key 62).
func bohlenPierceDegree1(on layout: KeyboardLayout) throws -> Frequency {
    let toFrequency = try KeyboardToAbsolutePitchConverter(keyboardLayout: layout,
                                                           tuningSystem: EqualTemperament.bohlenPierce)
    let degree0 = try #require(toFrequency.convert(60)).numberValue
    let degree2 = try #require(toFrequency.convert(62)).numberValue

    return Frequency(sqrt(degree0 * degree2))
}

func circleCloses(_ wt: WellTemperament) -> Bool {
    guard let pure = Ratio(numberValue: Number(3) / Number(2))
    else {
        return false
    }

    let product = Fixtures.wellTemperamentFifths
        .map { wt.fifths[$0] ?? pure }
        .map(\.numberValue)
        .reduce(Number(1), *)

    return abs(product.doubleValue - 128) < 1e-6
}

// Calls the sequence form of `convert(_:)` through a generic `PitchConverter`, so that dispatch
// goes through the protocol rather than the concrete type.
func convertGenerically<C: PitchConverter>(_ converter: C,
                                           _ pitches: [C.FromPitchType]) -> [C.ToPitchType?] {
    converter.convert(pitches)
}

// A directed interval descending by the given interval.
func descending<I: IntervalProtocol>(_ interval: I) -> DirectedInterval<I> {
    DirectedInterval(interval: interval,
                     direction: .descending)
}

// The diatonic key with the given number of fifths and mode, if any.
func diatonicKey(_ fifths: Int,
                 _ mode: Key.Mode? = nil) -> Key? {
    Key.diatonic(fifths: fifths,
                 mode: mode)
}

// Checks the documented contract of `ratio(forDegree:)`: degrees are `0..<count`, degree 0 is the
// unison, degrees ascend strictly within one period, and every other degree returns `nil`.
func expectDegreeContract(_ system: some TuningSystem,
                          count: Int,
                          sourceLocation: SourceLocation = #_sourceLocation) {
    #expect(system.ratio(forDegree: 0) == .unison,
            sourceLocation: sourceLocation)
    #expect(system.ratio(forDegree: -1) == nil,
            sourceLocation: sourceLocation)
    #expect(system.ratio(forDegree: count) == nil,
            sourceLocation: sourceLocation)

    var previous: Ratio?

    for degree in 0..<count {
        guard let ratio = system.ratio(forDegree: degree)
        else {
            Issue.record("degree \(degree) has no ratio",
                         sourceLocation: sourceLocation)
            return
        }

        #expect(ratio < system.equivalenceRatio,
                sourceLocation: sourceLocation)

        if let previous {
            #expect(ratio > previous,
                    "degree \(degree) does not ascend",
                    sourceLocation: sourceLocation)
        }

        previous = ratio
    }
}

// The key a `KeyDetector` gives for the given tonic (0 is C) and mode, by its choice of
// signature: within −5…+6, with E♭ minor rather than D♯ minor.
func expectedDetectedKey(tonic: Int,
                         mode: Key.Mode) -> Key {
    let majorTonic = mode == .major ? tonic : tonic + 3
    var fifths = (majorTonic * 7) % 12

    if fifths > 6 {
        fifths -= 12
    }

    if fifths == 6, mode == .minor {
        fifths = -6
    }

    return knownDiatonicKey(fifths, mode)
}

// The frequency of the given pitch class in a standard conversion anchored at A4 = 440 Hz,
// shifted by the given number of octaves.
func frequency(of pitchClass: PitchClass,
               in conversion: [PitchClass: DirectedInterval<Ratio>],
               octaveShift: Int = 0) throws -> Frequency {
    let entry = try #require(conversion[pitchClass])
    let frequency = try #require(PitchStandard.a440.frequency.transposed(by: entry))

    guard octaveShift != 0
    else { return frequency }

    let octave = DirectedInterval(interval: Ratio.octave,
                                  direction: octaveShift > 0 ? .ascending : .descending)

    return try #require(frequency.transposed(by: octave))
}

// A segment of frequencies, as (hertz, weight).
func frequencySegment(_ entries: [(Double, Double)]) -> KeyDetector.Segment<Frequency> {
    var segment = KeyDetector.Segment<Frequency>()

    for (hertz, weight) in entries {
        segment.add(Frequency(uintValue: UInt((hertz * 1_000_000).rounded())).require(),
                    weight: weight)
    }

    return segment
}

// A directed distance of the given number of key steps: ascending when positive, descending when
// negative.
func keySteps(_ count: Int) -> DirectedInterval<NoteDistance> {
    let distance = NoteDistance(uintValue: UInt(abs(count)))!     // swiftlint:disable:this force_unwrapping
    let direction: PitchDirection = switch count.signum() {
    case 1:
        .ascending

    case -1:
        .descending

    default:
        .same
    }

    return DirectedInterval(interval: distance,
                            direction: direction)
}

// The diatonic key with the given number of fifths and mode, which must exist.
func knownDiatonicKey(_ fifths: Int,
                      _ mode: Key.Mode?) -> Key {
    Key.diatonic(fifths: fifths,
                 mode: mode).require()
}

func makeKeyboardMap(_ layout: KeyboardLayout,
                     _ tuningSystem: some TuningSystem = EqualTemperament.edo12,
                     _ pitchStandard: PitchStandard = .a440) throws -> KeyboardMap {
    try KeyboardMap(keyboardLayout: layout,
                    tuningSystem: tuningSystem,
                    pitchStandard: pitchStandard)
}

func makePitchSpelling(_ keyboardLayout: KeyboardLayout,
                       _ tuningSystem: some TuningSystem) throws -> PitchSpelling {
    let keyboardMap = try KeyboardMap(keyboardLayout: keyboardLayout,
                                      tuningSystem: tuningSystem,
                                      pitchStandard: .a440)

    return try PitchSpelling(keyboardLayout: keyboardLayout,
                             keyboardMap: keyboardMap,
                             tuningSystem: tuningSystem)
}

// The contexts of the given number of notes, one after another, a quarter note each.
func melody(_ count: Int) -> [NoteContext] {
    (0..<count).map { NoteContext(attack: Double($0) / 4, duration: 0.25) }
}

// A key and its context, for `previous(_:)`.
func note(_ key: NoteNumber,
          _ attack: Double,
          _ duration: Double = 0.25,
          part: Int = 0) -> (NoteNumber, NoteContext) {
    (key, NoteContext(attack: attack, duration: duration, part: part))
}

// A segment of key numbers from C4, as (semitone above C4, weight).
func noteSegment(_ entries: [(Int, Double)]) -> KeyDetector.Segment<NoteNumber> {
    var segment = KeyDetector.Segment<NoteNumber>()

    for (semitone, weight) in entries {
        segment.add(NoteNumber(uintValue: UInt(60 + semitone)).require(),
                    weight: weight)
    }

    return segment
}

// The scale of the given diatonic key, spelled from its tonic in octave 4 and weighted as
// `majorScaleWeights`.
func pitchSegment(fifths: Int,
                  mode: Key.Mode) -> KeyDetector.Segment<Pitch> {
    let intervals: [Interval] = mode == .major
        ? [.perfect1, .major2, .major3, .perfect4, .perfect5, .major6, .major7]
        : [.perfect1, .major2, .minor3, .perfect4, .perfect5, .minor6, .major7]
    let tonic = Pitch(pitchClass: knownDiatonicKey(fifths, mode).tonic.require(),
                      octave: Pitch.Octave(intValue: 4).require())
    var segment = KeyDetector.Segment<Pitch>()

    for (interval, weight) in zip(intervals, majorScaleWeights) {
        let pitch = interval.isUnison ? tonic : tonic.transposed(by: ascending(interval)).require()

        segment.add(pitch,
                    weight: weight)
    }

    return segment
}

// For each note, the index of the note that `StepwiseLines` has moving to it, if any.
func previous(_ notes: [(key: NoteNumber, context: NoteContext)]) -> [Int?] {
    StepwiseLines(noteNumbers: notes.map(\.key),
                  contexts: notes.map(\.context)).previous
}

// The major or harmonic-minor scale on the given tonic (semitones above C4), weighted as
// `majorScaleWeights`, ready for `noteSegment(_:)`.
func scaleEntries(tonic: Int,
                  _ mode: Key.Mode) -> [(Int, Double)] {
    zip(mode == .major ? majorScaleSteps : minorScaleSteps, majorScaleWeights).map { (tonic + $0, $1) }
}

// The JSON encoding of the given value, with sorted keys.
func sortedKeysJSON(_ value: (some Encodable)?) throws -> String? {
    let encoder = JSONEncoder()

    encoder.outputFormatting = .sortedKeys

    return try String(bytes: encoder.encode(#require(value)),
                      encoding: .utf8)
}

// Pitch-class weights with weight 1 for each listed semitone above C, repeats adding up.
func uniformWeights(_ semitones: [Int]) -> PitchClassWeights {
    PitchClassWeights.read([noteSegment(semitones.map { ($0, 1) })])[0]
}

private let epsilon = Number(0.000001)
