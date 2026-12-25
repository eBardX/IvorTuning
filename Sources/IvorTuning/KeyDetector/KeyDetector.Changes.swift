// © 2026 John Gary Pusey (see LICENSE.md)

extension KeyDetector {

    // MARK: Public Nested Types

    /// A setting for whether a ``KeyDetector`` lets the key change between segments.
    public enum Changes {

        /// A key that changes where the music does, as readily as the sensitivity says.
        case allowed(Sensitivity)

        /// One key for every segment.
        case none
    }
}

// MARK: - Equatable

extension KeyDetector.Changes: Equatable {
}

// MARK: - Hashable

extension KeyDetector.Changes: Hashable {
}

// MARK: - Sendable

extension KeyDetector.Changes: Sendable {
}
