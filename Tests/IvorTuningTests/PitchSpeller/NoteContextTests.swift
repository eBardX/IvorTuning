// © 2026 John Gary Pusey (see LICENSE.md)

import IvorTuning
import Testing

struct NoteContextTests {
}

// MARK: -

extension NoteContextTests {
    @Test
    func equatable() {
        let context = NoteContext(attack: 1, duration: 0.5, part: 2)

        #expect(context == NoteContext(attack: 1, duration: 0.5, part: 2))
        #expect(context != NoteContext(attack: 2, duration: 0.5, part: 2))
        #expect(context != NoteContext(attack: 1, duration: 0.25, part: 2))
        #expect(context != NoteContext(attack: 1, duration: 0.5, part: 3))
    }

    @Test
    func init_keepsValues() {
        let context = NoteContext(attack: 1.5, duration: 0.25, part: 3)

        #expect(context.attack == 1.5)
        #expect(context.duration == 0.25)
        #expect(context.part == 3)
    }

    @Test
    func init_partDefaultsToZero() {
        #expect(NoteContext(attack: 0, duration: 1).part == 0)
    }
}
