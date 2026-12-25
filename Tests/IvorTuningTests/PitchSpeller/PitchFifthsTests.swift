// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct PitchFifthsTests {
}

// MARK: -

extension PitchFifthsTests {
    @Test
    func init_crossesTheOctave() {
        #expect(Pitch(key: 60, fifthChainPosition: 12) == "B#3")
        #expect(Pitch(key: 60, fifthChainPosition: 0) == "C4")
        #expect(Pitch(key: 60, fifthChainPosition: -12) == "Dbb4")
        #expect(Pitch(key: 59, fifthChainPosition: -7) == "Cb4")
    }

    @Test
    func init_outOfReach_isNil() {
        #expect(Pitch(key: 60, fifthChainPosition: 1) == nil)     // G doesn't name the key
        #expect(Pitch(key: 60, fifthChainPosition: 24) == nil)    // a triple sharp
        #expect(Pitch(key: 0, fifthChainPosition: 12) == nil)     // B♯-2
    }

    @Test
    func key_roundTrips() {
        for key in 0...127 {
            for position in -15...19 {
                if let pitch = Pitch(key: key, fifthChainPosition: position) {
                    #expect(pitch.key == key)
                    #expect(pitch.pitchClass.fifthChainPosition == position)
                }
            }
        }
    }
}
