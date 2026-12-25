// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
import IvorTuning
import Testing

struct PitchNotationTests {
}

// MARK: -

extension PitchNotationTests {
    @Test
    func codable() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        for value in [PitchNotation.absolute, .keyboard, .standard] {
            let data = try encoder.encode(value)
            let decoded = try decoder.decode(PitchNotation.self, from: data)

            #expect(decoded == value)
        }
    }

    @Test
    func codable_invalid() {
        for json in [#""""#, #""midi""#, #""Absolute""#, "1"] {
            #expect(throws: DecodingError.self, "\(json)") {
                try JSONDecoder().decode(PitchNotation.self, from: Data(json.utf8))
            }
        }
    }

    @Test
    func comparable() {
        #expect([PitchNotation.standard, .absolute, .keyboard].sorted() == [.absolute, .keyboard, .standard])
    }

    @Test
    func description() {
        #expect(PitchNotation.absolute.description == "absolute")
        #expect(PitchNotation.keyboard.description == "keyboard")
        #expect(PitchNotation.standard.description == "standard")
    }

    @Test
    func init_invalid() {
        #expect(throws: ParseError.self) { try PitchNotation(stringValue: "") }
        #expect(throws: ParseError.self) { try PitchNotation(stringValue: "midi") }
        #expect(throws: ParseError.self) { try PitchNotation(stringValue: "Absolute") }
    }

    @Test
    func init_valid() throws {
        #expect(try PitchNotation(stringValue: "absolute") == .absolute)
        #expect(try PitchNotation(stringValue: "keyboard") == .keyboard)
        #expect(try PitchNotation(stringValue: "standard") == .standard)
    }

    @Test(arguments: [(PitchNotation.absolute, PitchNotation.keyboard),
                      (.absolute, .standard),
                      (.keyboard, .absolute),
                      (.keyboard, .standard),
                      (.standard, .absolute),
                      (.standard, .keyboard)])
    func isConversionSupported_differentNotations_isSupported(source: PitchNotation,
                                                              target: PitchNotation) {
        #expect(source.isConversionSupported(to: target))
    }

    @Test
    func isConversionSupported_sameNotation_isUnsupported() {
        for notation in [PitchNotation.absolute, .keyboard, .standard] {
            #expect(!notation.isConversionSupported(to: notation))
        }
    }
}
