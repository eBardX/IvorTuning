// © 2026 John Gary Pusey (see LICENSE.md)

extension KeyDetector {

    // MARK: Public Nested Types

    /// How readily a ``KeyDetector`` changes key, or keeps a key when simplifying.
    ///
    /// More sensitivity finds shorter excursions to other keys.
    public enum Sensitivity {

        /// The fewest changes.
        case fewer

        /// Fewer changes than usual.
        case fewerThanUsual

        /// The usual number of changes.
        case usual

        /// More changes than usual.
        case moreThanUsual

        /// The most changes.
        case more
    }
}

// MARK: - CaseIterable

extension KeyDetector.Sensitivity: CaseIterable {
}

// MARK: - Equatable

extension KeyDetector.Sensitivity: Equatable {
}

// MARK: - Hashable

extension KeyDetector.Sensitivity: Hashable {
}

// MARK: - Sendable

extension KeyDetector.Sensitivity: Sendable {
}
