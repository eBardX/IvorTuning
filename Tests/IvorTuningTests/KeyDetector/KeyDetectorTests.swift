// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorTuning
import Testing
import XestiTools

struct KeyDetectorTests {
    private let detector = KeyDetector()
}

// MARK: -

extension KeyDetectorTests {
    @Test
    func init_defaults() {
        #expect(detector.changes == .none)
        #expect(detector.finder == ProfileKeyFinder())
        #expect(detector.parameters == .default)
    }

    @Test
    func keptKeys_churchModesAndCustomKeys() {
        // D dorian’s collection is C major’s; a custom key with F♯ but no C♯ fits G major’s
        // collection. Each fits its own music well enough to be kept.
        let custom = Key(accidentals: [PitchClass(letter: .f, accidental: .sharp),
                                       PitchClass(letter: .b, accidental: .flat)]).require()
        let keys = [Key.diatonic(fifths: 0, mode: .dorian).require(), custom]
        let whiteKeys = noteSegment([0, 2, 4, 5, 7, 9, 11].map { ($0, 1) })
        let customKeys = noteSegment([0, 2, 4, 6, 7, 9, 10].map { ($0, 1) })
        let spans = [Array(repeating: whiteKeys, count: 8), Array(repeating: customKeys, count: 8)]

        #expect(detector.keptKeys(keys, spans: spans, sensitivity: .more) == [true, true])
    }

    @Test
    func keptKeys_dropsBriefAndRepeatedKeys() {
        let cMajor = noteSegment(scaleEntries(tonic: 0, .major))
        let gMajor = noteSegment(scaleEntries(tonic: 7, .major))
        let keys = [knownDiatonicKey(0, .major),
                    knownDiatonicKey(1, .major),
                    knownDiatonicKey(0, .major),
                    knownDiatonicKey(0, .major),
                    knownDiatonicKey(1, .major)]
        let spans = [Array(repeating: cMajor, count: 8),
                     [gMajor],
                     Array(repeating: cMajor, count: 4),
                     Array(repeating: cMajor, count: 4),
                     Array(repeating: gMajor, count: 24)]

        #expect(detector.keptKeys(keys, spans: spans, sensitivity: .usual) == [true, false, false, false, true])
    }

    @Test
    func keptKeys_empty() {
        #expect(detector.keptKeys([], spans: [[KeyDetector.Segment<NoteNumber>]](), sensitivity: .usual).isEmpty)
    }

    @Test
    func keptKeys_fewerKeepsFewest() {
        let cMajor = noteSegment(scaleEntries(tonic: 0, .major))
        let gMajor = noteSegment(scaleEntries(tonic: 7, .major))
        let keys = [knownDiatonicKey(0, .major), knownDiatonicKey(1, .major), knownDiatonicKey(0, .major)]
        let spans = [Array(repeating: cMajor, count: 4), Array(repeating: gMajor, count: 8), Array(repeating: cMajor, count: 4)]

        #expect(detector.keptKeys(keys, spans: spans, sensitivity: .more) == [true, true, true])
        #expect(detector.keptKeys(keys, spans: spans, sensitivity: .fewer) == [true, false, false])
    }

    @Test
    func keptKeys_firstAlwaysKept() {
        let gMajor = Array(repeating: noteSegment(scaleEntries(tonic: 7, .major)), count: 8)

        #expect(detector.keptKeys([knownDiatonicKey(-3, .major)], spans: [gMajor], sensitivity: .fewer) == [true])
        #expect(detector.keptKeys([knownDiatonicKey(-3, .major), knownDiatonicKey(1, .major)],
                                  spans: [[], gMajor],
                                  sensitivity: .more) == [true, true])
    }

    @Test
    func keptKeys_frequencies() {
        let cMajor = frequencySegment(zip(majorScaleSteps, majorScaleWeights).map { step, weight in
            (440 * pow(2, Double(60 + step - 69) / 12), weight)
        })

        #expect(detector.keptKeys([knownDiatonicKey(0, .major), knownDiatonicKey(0, .major)],
                                  spans: [[cMajor], [cMajor]],
                                  sensitivity: .more) == [true, false])
    }

    @Test
    func keptKeys_pitches() {
        let segment = pitchSegment(fifths: 0,
                                   mode: .major)

        #expect(detector.keptKeys([knownDiatonicKey(0, .major), knownDiatonicKey(0, .minor)],
                                  spans: [[segment], [segment]],
                                  sensitivity: .more) == [true, false])
    }

    @Test
    func keys_allEmpty_isAtonal() {
        let segments = Array(repeating: KeyDetector.Segment<NoteNumber>(),
                             count: 3)

        #expect(detector.keys(for: segments) == [.atonal, .atonal, .atonal])
    }

    @Test
    func keys_changes_chromaticSegment_keepsKey() {
        var segments = Array(repeating: noteSegment(scaleEntries(tonic: 0, .major)), count: 12)

        segments[6] = noteSegment(scaleEntries(tonic: 4, .major))

        #expect(KeyDetector(changes: .allowed(.usual)).keys(for: segments) == Array(repeating: knownDiatonicKey(0, .major), count: 12))
    }

    @Test
    func keys_changes_emptySegments_takeTheKeyAround() {
        let empty = KeyDetector.Segment<NoteNumber>()
        let cMajor = noteSegment(scaleEntries(tonic: 0, .major))
        let gMajor = noteSegment(scaleEntries(tonic: 7, .major))

        let middle = KeyDetector(changes: .allowed(.usual)).keys(for: Array(repeating: cMajor, count: 5)
                                                                     + [empty, empty]
                                                                     + Array(repeating: cMajor, count: 5))

        #expect(middle == Array(repeating: knownDiatonicKey(0, .major), count: 12))

        let leading = KeyDetector(changes: .allowed(.usual)).keys(for: [empty, empty] + Array(repeating: gMajor, count: 8))

        #expect(leading == Array(repeating: knownDiatonicKey(1, .major), count: 10))
    }

    @Test(arguments: [KeyDetector.Sensitivity.usual, .moreThanUsual, .more])
    func keys_changes_fallWhereTheMusicChanges(_ sensitivity: KeyDetector.Sensitivity) {
        let segments = Array(repeating: noteSegment(scaleEntries(tonic: 0, .major)), count: 24)
            + Array(repeating: noteSegment(scaleEntries(tonic: 7, .major)), count: 24)
        let expected = Array(repeating: knownDiatonicKey(0, .major), count: 24) + Array(repeating: knownDiatonicKey(1, .major), count: 24)

        #expect(KeyDetector(changes: .allowed(sensitivity)).keys(for: segments) == expected)
    }

    @Test
    func keys_changes_fewer_keepsOneKey() {
        // Eight bars each of C and G major: at `.fewer` the change doesn’t pay for itself.
        let segments = Array(repeating: noteSegment(scaleEntries(tonic: 0, .major)), count: 8)
            + Array(repeating: noteSegment(scaleEntries(tonic: 7, .major)), count: 8)

        #expect(Set(KeyDetector(changes: .allowed(.fewer)).keys(for: segments)).count == 1)
    }

    @Test
    func keys_changes_shortRun_merges() {
        // Two bars of E major inside C major, a change that pays for itself at `.more` but is
        // shorter than the minimum span.
        var segments = Array(repeating: noteSegment(scaleEntries(tonic: 0, .major)), count: 12)

        segments[5] = noteSegment(scaleEntries(tonic: 4, .major))
        segments[6] = segments[5]

        #expect(KeyDetector(changes: .allowed(.more)).keys(for: segments) == Array(repeating: knownDiatonicKey(0, .major), count: 12))
    }

    @Test
    func keys_chromatic_isAtonal() {
        let chromatic = noteSegment(Array(0..<12).map { ($0, 1) })

        #expect(detector.keys(for: [chromatic, chromatic]) == [.atonal, .atonal])
    }

    @Test
    func keys_documentationExample() {
        var bar = KeyDetector.Segment<Pitch>()

        bar.add("D4", weight: 2)
        bar.add("F#4", weight: 1)
        bar.add("A4", weight: 1)

        #expect(detector.keys(for: [bar]) == [knownDiatonicKey(2, .major)])
    }

    @Test
    func keys_empty() {
        #expect(detector.keys(for: [KeyDetector.Segment<Pitch>]()).isEmpty)
    }

    @Test
    func keys_frequencies_31TET() {
        // A4 is 23 of 31 steps above C4.
        let c4 = 440 * pow(2, -23.0 / 31)
        let segment = frequencySegment(zip([0, 5, 10, 13, 18, 23, 28], majorScaleWeights).map { steps, weight in
            (c4 * pow(2, Double(steps) / 31), weight)
        })

        #expect(detector.keys(for: [segment]) == [knownDiatonicKey(0, .major)])
    }

    @Test(arguments: 0..<12)
    func keys_frequencies_eachTonic(_ tonic: Int) {
        // 12-TET, 30 cents sharp.
        let segment = { (steps: [Int]) in
            frequencySegment(zip(steps, majorScaleWeights).map { step, weight in
                (440 * pow(2, (Double(60 + tonic + step - 69) + 0.3) / 12), weight)
            })
        }

        #expect(detector.keys(for: [segment(majorScaleSteps)]) == [expectedDetectedKey(tonic: tonic, mode: .major)])
        #expect(detector.keys(for: [segment(minorScaleSteps)]) == [expectedDetectedKey(tonic: tonic, mode: .minor)])
    }

    @Test
    func keys_none_givesOneKey() {
        let segments = Array(repeating: noteSegment(scaleEntries(tonic: 0, .major)), count: 8)
            + Array(repeating: noteSegment(scaleEntries(tonic: 7, .major)), count: 8)
        let keys = detector.keys(for: segments)

        #expect(Set(keys).count == 1)
    }

    @Test(arguments: 0..<12)
    func keys_noteNumbers_eachTonic(_ tonic: Int) {
        #expect(detector.keys(for: [noteSegment(scaleEntries(tonic: tonic, .major))]) == [expectedDetectedKey(tonic: tonic, mode: .major)])
        #expect(detector.keys(for: [noteSegment(scaleEntries(tonic: tonic, .minor))]) == [expectedDetectedKey(tonic: tonic, mode: .minor)])
    }

    @Test(arguments: -7...7)
    func keys_pitches_eachSignature(_ fifths: Int) {
        // C♯ major and A♯ minor come back as D♭ major and B♭ minor; C♭ major and A♭ minor as
        // B major and G♯ minor. At six, the spelling decides.
        let expected = fifths > 6 ? fifths - 12 : fifths < -6 ? fifths + 12 : fifths

        for mode in [Key.Mode.major, .minor] {
            let segment = pitchSegment(fifths: fifths,
                                       mode: mode)

            #expect(detector.keys(for: [segment]) == [knownDiatonicKey(expected, mode)])
        }
    }

    @Test
    func keys_relativeAmbiguity_hasNoMode() {
        // The white keys fit C major better than A minor, by about 0.15: with a margin wider
        // than that, no mode; by default, a mode.
        var parameters = KeyDetector.Parameters.default

        parameters.modeMargin = 0.2

        let whiteKeys = noteSegment([0, 2, 4, 5, 7, 9, 11].map { ($0, 1) })
        let detector = KeyDetector(changes: .none,
                                   finder: ProfileKeyFinder(),
                                   parameters: parameters)

        #expect(detector.keys(for: [whiteKeys]) == [knownDiatonicKey(0, nil)])
        #expect(self.detector.keys(for: [whiteKeys]).first?.mode != nil)
    }

    @Test
    func keys_sixFifths_followsSpelling() {
        let gFlat = pitchSegment(fifths: -6,
                                 mode: .major)
        let fSharpKeys = noteSegment(scaleEntries(tonic: 6, .major))

        #expect(detector.keys(for: [gFlat]) == [knownDiatonicKey(-6, .major)])
        #expect(detector.keys(for: [fSharpKeys]) == [knownDiatonicKey(6, .major)])
        #expect(detector.keys(for: [noteSegment(scaleEntries(tonic: 3, .minor))]) == [knownDiatonicKey(-6, .minor)])
    }
}
