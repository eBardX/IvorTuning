// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct StepwiseLinesTests {
}

// MARK: -

extension StepwiseLinesTests {
    @Test
    func previous_afterALongRest_isNil() {
        #expect(previous([note(60, 0), note(62, 0.375)]) == [nil, 0])
        #expect(previous([note(60, 0), note(62, 0.5)]) == [nil, nil])
    }

    @Test
    func previous_chordSpread_countsAsOneAttack() {
        // A rolled C–D♭ is a chord, not a step.
        #expect(previous([note(60, 0), note(61, 0.01)]) == [nil, nil])
    }

    @Test
    func previous_empty() {
        #expect(previous([]).isEmpty)
    }

    @Test
    func previous_laterAttack_doesNotWin() {
        // C moves to D, the next attack, though D♭ follows soon after and is nearer.
        #expect(previous([note(60, 0), note(62, 0.25), note(61, 0.3)]) == [nil, 0, 1])
    }

    @Test
    func previous_leap_isNil() {
        #expect(previous([note(60, 0), note(63, 0.25)]) == [nil, nil])
        #expect(previous([note(60, 0), note(60, 0.25)]) == [nil, nil])
    }

    @Test
    func previous_nearestNoteWins() {
        // B and C both move to D♭, and C is nearer.
        #expect(previous([note(59, 0), note(60, 0), note(61, 0.25)]) == [nil, nil, 1])
        #expect(previous([note(60, 0), note(59, 0), note(61, 0.25)]) == [nil, nil, 0])
        // C can move to D♭ or D in the next chord, and D♭ is nearer.
        #expect(previous([note(60, 0), note(61, 0.25), note(62, 0.25)]) == [nil, 0, nil])
    }

    @Test
    func previous_otherPart_isNil() {
        #expect(previous([note(60, 0), note(61, 0.25, part: 1)]) == [nil, nil])
    }

    @Test
    func previous_sustainedNote_passesOverMovingNotes() {
        // C is held while E and F move above it, then steps to D♭.
        #expect(previous([note(60, 0, 0.5), note(64, 0), note(65, 0.25), note(61, 0.5)]) == [nil, nil, 1, 0])
    }
}
