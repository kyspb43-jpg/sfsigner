import SwiftUI
import UniformTypeIdentifiers

private enum Pick { case ipa, p12, profile }

struct ContentView: View {
    @State private var ipa: URL?
    @State private var p12: URL?
    @State private var profile: URL?
    @State private var password = ""
    @State private var bundleID = ""
    @State private var displayName = ""
    @State private var picking: Pick?
    @State private var status = "Pick your files to begin."
    @State private var working = false
    @State private var output: URL?

    var body: some View {
        NavigationView {
            Form {
                Section("Files") {
                    fileRow("IPA", ipa) { picking = .ipa }
                    fileRow("Certificate (.p12)", p12) { picking = .p12 }
                    fileRow("Profile (.mobileprovision)", profile) { picking = .profile }
                    SecureField("Certificate password", text: $password)
                }
                Section("Optional overrides") {
                    TextField("Bundle ID", text: $bundleID).autocapitalization(.none)
                    TextField("App name", text: $displayName)
                }
                Section {
                    Button(working ? "Signing…" : "Sign") { Task { await run() } }
                        .disabled(working || ipa == nil || p12 == nil || profile == nil)
                    Text(status).font(.footnote).foregroundColor(.secondary)
                    if let output { ShareLink(item: output) { Label("Share signed IPA", systemImage: "square.and.arrow.up") } }
                }
            }
            .navigationTitle("SF Signer")
        }
        .navigationViewStyle(.stack)
        .fileImporter(isPresented: Binding(get: { picking != nil }, set: { if !$0 { picking = nil } }),
                      allowedContentTypes: [.data]) { result in
            guard let kind = picking, case .success(let url) = result, let local = copyLocal(url) else { return }
            switch kind { case .ipa: ipa = local; case .p12: p12 = local; case .profile: profile = local }
        }
    }

    private func fileRow(_ title: String, _ url: URL?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack { Text(title); Spacer(); Text(url?.lastPathComponent ?? "Choose…").foregroundColor(.secondary).lineLimit(1) }
        }
    }

    private func copyLocal(_ url: URL) -> URL? {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let dest = FileManager.default.temporaryDirectory.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: dest)
        do { try FileManager.default.copyItem(at: url, to: dest); return dest } catch { status = error.localizedDescription; return nil }
    }

    private func run() async {
        guard let ipa, let p12, let profile else { return }
        working = true; output = nil; status = "Signing…"
        defer { working = false }
        do {
            let req = SigningRequest(ipa: ipa, p12: p12, p12Password: password, profile: profile,
                                     bundleID: bundleID.isEmpty ? nil : bundleID,
                                     displayName: displayName.isEmpty ? nil : displayName)
            output = try await SignerService.sign(req)
            status = "Done."
        } catch { status = error.localizedDescription }
    }
}
