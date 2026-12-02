// © 2026 John Gary Pusey (see LICENSE.md)

private import Foundation
private import XestiNumbers
private import XestiTools

extension TuningSystem {

    // MARK: Internal Instance Properties

    // Whether enharmonic spellings sound the same: every pair of pitch classes 12 fifths apart
    // (B♯ and C, C♯ and D♭, …) has the same frequency, modulo the octave, at any pitch standard.
    // True of 12-EDO and the well temperaments; false of the meantones, Pythagorean tuning, and
    // 19- or 31-EDO. Also false for a tuning system without standard notation.
    internal var hasEnharmonicEquivalence: Bool {
        guard let converter = try? StandardToAbsolutePitchConverter(tuningSystem: self)
        else { return false }

        let octave4 = Pitch.Octave(intValue: 4).require()
        let logOctave = Foundation.log(2.0)
        var logByPosition: [Int: Double] = [:]

        for letter in Pitch.Letter.allCases {
            for accidental in Pitch.Accidental.allCases {
                let pitchClass = PitchClass(letter: letter,
                                            accidental: accidental)

                guard let frequency = converter.convert(Pitch(pitchClass: pitchClass,
                                                              octave: octave4))
                else { return false }

                logByPosition[pitchClass.fifthChainPosition] = Foundation.log(frequency.numberValue.doubleValue)
            }
        }

        return logByPosition.allSatisfy { position, logValue in
            guard let enharmonic = logByPosition[position + 12]
            else { return true }

            let difference = (logValue - enharmonic).truncatingRemainder(dividingBy: logOctave)
            let distance = Swift.min(abs(difference), logOctave - abs(difference))

            return distance <= KeyboardMap.tolerance
        }
    }
}
