// © 2025–2026 John Gary Pusey (see LICENSE.md)

private import XestiTools

/// A pitch class in standard notation, identified by a diatonic letter and an accidental.
/// There are exactly 35 pitch classes (7 letters × 5 accidentals). Enharmonically equivalent
/// pitch classes (e.g., `C♯` and `D♭`) are distinct values; tuning systems with more than 35
/// distinct pitches per octave cannot be fully represented using standard notation.
public struct PitchClass {

    // MARK: Public Type Aliases

    /// A type alias for ``Pitch/Accidental``.
    public typealias Accidental = Pitch.Accidental

    /// A type alias for ``Pitch/Letter``.
    public typealias Letter = Pitch.Letter

    // MARK: Public Initializers

    /// Creates a pitch class from a letter and accidental.
    ///
    /// - Parameter letter:     The diatonic letter name.
    /// - Parameter accidental: The accidental of the pitch class.
    public init(letter: Letter,
                accidental: Accidental) {
        self.accidental = accidental
        self.letter = letter
    }

    /// Creates a pitch class from its string representation.
    ///
    /// - Parameter stringValue:    The string representation of the pitch class (e.g., `"C♯"`).
    ///
    /// - Throws:   `ParseError` if `stringValue` cannot be parsed as a valid pitch class.
    public init(stringValue: String) throws(ParseError) {
        guard let result = Self._parse(Substring(stringValue))
        else { throw ParseError.invalidPitchClass(stringValue) }

        self.init(letter: result.letter,
                  accidental: result.accidental)
    }

    // MARK: Public Instance Properties

    /// The accidental of this pitch class.
    public let accidental: Accidental

    /// The diatonic letter name of this pitch class.
    public let letter: Letter

    // MARK: Private Type Aliases

    private typealias ParseResult = (letter: Letter, accidental: Accidental)
}

// MARK: -

extension PitchClass {

    // MARK: Public Instance Methods

    /// Returns the string representation of this pitch class.
    ///
    /// - Parameter ascii:          When `true`, the accidental is rendered using its ASCII
    ///                             representation (e.g., `"b"`, `"#"`) instead of its Unicode
    ///                             symbol (e.g., `"♭"`, `"♯"`). Defaults to `false`.
    /// - Parameter omitNatural:    When `true`, the natural accidental symbol is omitted.
    ///                             Defaults to `false`.
    ///
    /// - Returns:  The string representation of the pitch class.
    public func stringValue(ascii: Bool = false,
                            omitNatural: Bool = false) -> String {
        var result = letter.description

        if accidental != .natural || !omitNatural {
            result += accidental.stringValue(ascii: ascii)
        }

        return result
    }

    // MARK: Internal Instance Properties

    internal var fifthChainPosition: Int {
        let position: Int = switch letter {
        case .a:
            3

        case .b:
            5

        case .c:
            0

        case .d:
            2

        case .e:
            4

        case .f:
            -1

        case .g:
            1
        }

        return position + (accidental.order * 7)
    }

    // The 12-TET semitone of this pitch class above C, from 0 to 11, as on the piano: B♯ is 0,
    // C♯ and D♭ are both 1.
    internal var semitone: Int {
        ((fifthChainPosition * 7) % 12 + 12) % 12
    }

    // MARK: Private Type Methods

    private static func _parse(_ input: Substring) -> ParseResult? {
        guard let first = input.first,
              let letter = try? Letter(stringValue: String(first)),
              let accidental = try? Accidental(stringValue: String(input.dropFirst()))
        else { return nil }

        return (letter, accidental)
    }
}

// MARK: - Codable

extension PitchClass: Codable {

    // MARK: Public Initializers

    /// Creates a pitch class by decoding from the provided decoder.
    ///
    /// - Parameter decoder:    The decoder to read from.
    ///
    /// - Throws:   `DecodingError.dataCorruptedError` if the decoded value is
    ///             not a valid pitch class string.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let stringValue = try container.decode(String.self)

        guard let result = Self._parse(Substring(stringValue))
        else { throw DecodingError.dataCorruptedError(in: container,
                                                      debugDescription: "Invalid pitch class value: \(stringValue)") }

        self.init(letter: result.letter,
                  accidental: result.accidental)
    }

    // MARK: Public Instance Methods

    /// Encodes this pitch class into the provided encoder.
    ///
    /// - Parameter encoder:    The encoder to write to.
    ///
    /// - Throws:   `EncodingError` if the value cannot be encoded.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        try container.encode(description)
    }
}

// MARK: - Comparable

extension PitchClass: Comparable {

    // MARK: Public Type Methods

    /// Returns a Boolean value indicating whether the first pitch class comes before the second.
    ///
    /// Pitch classes are ordered as pitches within one octave are: by letter from C to B, then by
    /// accidental from double flat to double sharp.
    ///
    /// - Parameter lhs:    The left-hand pitch class.
    /// - Parameter rhs:    The right-hand pitch class.
    ///
    /// - Returns:  `true` if `lhs` comes before `rhs`; otherwise, `false`.
    public static func < (lhs: Self,
                          rhs: Self) -> Bool {
        (lhs.letter.order, lhs.accidental.order) < (rhs.letter.order, rhs.accidental.order)
    }
}

// MARK: - CustomStringConvertible

extension PitchClass: CustomStringConvertible {

    // MARK: Public Instance Properties

    /// The string representation of this pitch class, including the natural accidental symbol when present.
    public var description: String {
        stringValue(ascii: false)
    }
}

// MARK: - Equatable

extension PitchClass: Equatable {
}

// MARK: - Hashable

extension PitchClass: Hashable {
}

// MARK: - Sendable

extension PitchClass: Sendable {
}
