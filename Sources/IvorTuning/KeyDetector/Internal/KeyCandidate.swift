// © 2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

// One of the 25 keys a `KeyDetector` chooses among: the 24 major and minor keys, each by its
// signature within −5…+6 fifths, and atonal.
internal enum KeyCandidate {
    case atonal
    case tonal(fifths: Int, mode: Key.Mode)
}

// MARK: -

extension KeyCandidate {

    // MARK: Internal Type Properties

    internal static let all: [Self] = [.major, .minor].flatMap { mode in
        (-5...6).map { .tonal(fifths: $0, mode: mode) }
    } + [.atonal]

    // MARK: Internal Instance Properties

    // The key this candidate stands for; at six fifths, the sharp side.
    internal var key: Key {
        switch self {
        case .atonal:
            .atonal

        case let .tonal(fifths, mode):
            .diatonic(Key.Diatonic(fifths: fifths,
                                   mode: mode).require())
        }
    }

    // The relative major or minor, sharing this candidate’s signature.
    internal var relative: Self {
        switch self {
        case .atonal:
            .atonal

        case let .tonal(fifths, mode):
            .tonal(fifths: fifths,
                   mode: mode == .major ? .minor : .major)
        }
    }
}

// MARK: - Equatable

extension KeyCandidate: Equatable {
}

// MARK: - Hashable

extension KeyCandidate: Hashable {
}

// MARK: - Sendable

extension KeyCandidate: Sendable {
}
