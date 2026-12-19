import Foundation

struct SigningRequest {
    var ipa: URL
    var p12: URL
    var p12Password: String
    var profile: URL
    var bundleID: String?
    var displayName: String?
}

enum SignerError: LocalizedError {
    case missingFile(String)
    case coreNotLinked

    var errorDescription: String? {
        switch self {
        case .missingFile(let n): return "Missing file: \(n)"
        case .coreNotLinked:
            return "Signing core (zsign + OpenSSL) is not linked yet. See README, step 3."
        }
    }
}

enum SignerService {
    /// Returns the URL of the signed IPA.
    static func sign(_ r: SigningRequest) async throws -> URL {
        for (name, url) in [("IPA", r.ipa), ("certificate (.p12)", r.p12), ("provisioning profile", r.profile)] {
            guard FileManager.default.fileExists(atPath: url.path) else {
                throw SignerError.missingFile(name)
            }
        }
        // TODO: call the zsign bridge here (see README). Expected shape:
        // let out = try ZSignBridge.sign(ipa:p12:password:profile:bundleID:name:)
        throw SignerError.coreNotLinked
    }
}
