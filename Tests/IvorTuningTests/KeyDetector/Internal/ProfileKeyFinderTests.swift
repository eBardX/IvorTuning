// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing
import XestiTools

struct ProfileKeyFinderTests {
    private let finder = ProfileKeyFinder()
}

// MARK: -

extension ProfileKeyFinderTests {
    @Test
    func correlation_noVariance_isZero() {
        let flat = Array(repeating: 1.0, count: 12)

        #expect(ProfileKeyFinder.correlation(flat, flat, rotation: 0) == 0)
    }

    @Test
    func correlation_rotated_isOne() {
        let profile = ProfileKeyFinder.Profile.krumhanslKessler.values(for: .major)
        let rotated = (0..<12).map { profile[($0 - 5 + 12) % 12] }

        #expect(abs(ProfileKeyFinder.correlation(rotated, profile, rotation: 5) - 1) < 1e-12)
    }

    @Test
    func cost_atonal() {
        #expect(finder.cost(of: .atonal, for: uniformWeights([0, 4, 7])) == finder.atonalCost)
    }

    @Test
    func cost_churchMode_byMembership() {
        let dorian = Key.diatonic(fifths: 0, mode: .dorian).require()

        #expect(abs(finder.cost(of: dorian, for: uniformWeights([0, 2, 4, 5, 7, 9, 11]))) < 1e-12)
    }

    @Test
    func cost_custom_byMembership() {
        let custom = Key(accidentals: [PitchClass(letter: .f, accidental: .sharp),
                                       PitchClass(letter: .b, accidental: .flat)]).require()

        #expect(abs(finder.cost(of: custom, for: uniformWeights([0, 2, 4, 6, 7, 9, 10]))) < 1e-12)
    }

    @Test
    func cost_emptySegment_isZeroForEveryKey() {
        let empty = PitchClassWeights()

        for candidate in KeyCandidate.all {
            #expect(finder.cost(of: candidate.key, for: empty) == 0)
        }
    }

    @Test
    func cost_modeless_isCheaperOfRelatives() {
        let segment = uniformWeights([9, 0, 4, 9, 11])
        let major = finder.cost(of: Key.diatonic(fifths: 0, mode: .major).require(), for: segment)
        let minor = finder.cost(of: Key.diatonic(fifths: 0, mode: .minor).require(), for: segment)

        #expect(finder.cost(of: Key.diatonic(fifths: 0, mode: nil).require(), for: segment) == min(major, minor))
    }

    @Test(arguments: ProfileKeyFinder.Profile.allCases)
    func profile_tonicTriad_prefersItsKey(_ profile: ProfileKeyFinder.Profile) {
        let finder = ProfileKeyFinder(profile: profile)
        let segment = uniformWeights([0, 0, 4, 7, 7, 2, 5, 11])
        let best = KeyCandidate.all.min { finder.cost(of: $0.key, for: segment) < finder.cost(of: $1.key, for: segment) }

        #expect(best == .tonal(fifths: 0, mode: .major))
    }
}
