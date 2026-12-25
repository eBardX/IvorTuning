// © 2026 John Gary Pusey (see LICENSE.md)

extension KeyDetector {

    // MARK: Public Nested Types

    /// The readiness with which a ``KeyDetector`` changes key, or keeps a key when simplifying.
    ///
    /// More sensitivity finds shorter excursions to other keys.
    public enum Sensitivity {

        /// The fewest changes.
        case fewer

        /// Fewer changes than usual.
        case fewerThanUsual

        /// The most changes.
        case more

        /// More changes than usual.
        case moreThanUsual

        /// The usual number of changes.
        case usual
    }
}

// MARK: - CaseIterable

extension KeyDetector.Sensitivity: CaseIterable {

    // MARK: Public Type Properties

    /// All sensitivities, from the fewest changes to the most.
    public static let allCases: [Self] = [.fewer,
                                          .fewerThanUsual,
                                          .usual,
                                          .moreThanUsual,
                                          .more]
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
