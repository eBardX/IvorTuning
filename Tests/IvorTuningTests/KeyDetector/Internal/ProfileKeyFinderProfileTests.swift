// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorTuning
import Testing

struct ProfileKeyFinderProfileTests {
}

// MARK: -

extension ProfileKeyFinderProfileTests {
    @Test
    func allCases() {
        #expect(ProfileKeyFinder.Profile.allCases == [.albrechtShanahan,
                                                      .krumhanslKessler,
                                                      .scaleMembership,
                                                      .temperleyKostkaPayne])
    }

    @Test(arguments: ProfileKeyFinder.Profile.allCases)
    func values_haveTwelve(_ profile: ProfileKeyFinder.Profile) {
        #expect(profile.values(for: .major).count == 12)
        #expect(profile.values(for: .minor).count == 12)
    }

    @Test(arguments: ProfileKeyFinder.Profile.allCases)
    func values_majorAndMinorDiffer(_ profile: ProfileKeyFinder.Profile) {
        #expect(profile.values(for: .major) != profile.values(for: .minor))
    }

    @Test(arguments: ProfileKeyFinder.Profile.allCases)
    func values_otherModes_areMajor(_ profile: ProfileKeyFinder.Profile) {
        #expect(profile.values(for: .dorian) == profile.values(for: .major))
    }

    @Test
    func values_scaleMembership() {
        #expect(ProfileKeyFinder.Profile.scaleMembership.values(for: .major) == [1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 1])
        #expect(ProfileKeyFinder.Profile.scaleMembership.values(for: .minor) == [1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 0, 1])
    }
}
