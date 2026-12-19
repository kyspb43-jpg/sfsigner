# SF Signer – builds on GitHub Actions, no Mac needed

For signing apps you own, with your own certificate and provisioning profile.

## 1. Build from Windows
1. Create a GitHub repo and push this folder.
2. Open the **Actions** tab → "Build IPA" runs on every push (or click *Run workflow*).
3. Download the `SFSigner-unsigned` artifact (an unsigned .ipa).

## 2. Install it
The build is unsigned, so sign it once with your own Apple ID or developer cert
(for example with Sideloadly on Windows) and install it on your iPhone.

## 3. Add the signing core (next step)
`SignerService.sign` is a stub. To finish it:
- Add zsign (github.com/zhlynn/zsign) and OpenSSL as sources or a prebuilt xcframework.
- Write an Objective-C++ bridge (`ZSignBridge.mm` + bridging header) exposing one function that
  takes ipa, p12, password, profile, bundle ID and name, and returns the signed IPA path.
- Add those files to `SFSigner/` and call the bridge from `SignerService.sign`.
- Have the workflow check out or fetch the zsign/OpenSSL sources before the build step.
