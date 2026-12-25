// © 2026 John Gary Pusey (see LICENSE.md)

// The lines a listener would hear in a sequence of notes: for each note, the one that moves to it
// by step, if any.
//
// A note moves to the next attack in its own part, after it has ended or nearly so, that has a
// note one or two semitones away. The lines come from the sound alone, not from how the music is
// written out in voices, so they are found in a performance recorded on one track too.
internal struct StepwiseLines {

    // MARK: Internal Initializers

    // `noteNumbers` and `contexts` are index-aligned, in performance order.
    internal init(noteNumbers: [NoteNumber],
                  contexts: [NoteContext]) {
        let keys = noteNumbers.map { Int($0.uintValue) }
        var previous = [Int?](repeating: nil, count: keys.count)

        for index in keys.indices {
            guard let next = Self._next(after: index,
                                        keys: keys,
                                        contexts: contexts)
            else { continue }

            let distance = abs(keys[next] - keys[index])

            if let other = previous[next],
               abs(keys[next] - keys[other]) <= distance {
                continue
            }

            previous[next] = index
        }

        self.previous = previous
    }

    // MARK: Internal Instance Properties

    // For each note, the index of the note that moves to it, or `nil` if none does. It is always
    // an earlier note.
    internal let previous: [Int?]
}

// MARK: -

extension StepwiseLines {

    // MARK: Private Type Properties

    // Attacks this close together, in whole notes, count as one: about 30 ms.
    private static let chordSpread = 1.0 / 64

    // How long after a note ends, in whole notes, the next may come and still follow it.
    private static let longestRest = 1.0 / 8

    // MARK: Private Type Methods

    // The note that the note at `index` moves to: among the notes of the first attack with one a
    // step away, the nearest in pitch.
    private static func _next(after index: Int,
                              keys: [Int],
                              contexts: [NoteContext]) -> Int? {
        let context = contexts[index]
        let limit = context.attack + max(context.duration, chordSpread) + longestRest
        var best: Int?

        for next in keys.indices[(index + 1)...] {
            let attack = contexts[next].attack

            guard attack <= limit
            else { break }

            if let best,
               attack - contexts[best].attack > chordSpread {
                break
            }

            let distance = abs(keys[next] - keys[index])

            guard contexts[next].part == context.part,
                  attack - context.attack > chordSpread,
                  (1...2).contains(distance)
            else { continue }

            if best.map({ distance < abs(keys[$0] - keys[index]) }) ?? true {
                best = next
            }
        }

        return best
    }
}
