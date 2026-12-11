import AppKit
import Security

// Keeps Tugboat Helper up to date on its own: checks GitHub for a newer build, and when you're not live,
// swaps it in and reopens. It only installs a build signed by the same permanent identity as the one
// running (so it's genuinely ours, and macOS keeps the Accessibility permission).

let RELEASE = "https://github.com/ChainCowboy/tugboat/releases/download/helper-latest/"
let SIGNER = "Tugboat Helper Signing"

final class Updater {
  var current: Int { Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0") ?? 0 }
  private(set) var available: Int? = nil
  private(set) var busy = false
  /// A build that couldn't be installed on its own; only a manual try retries it.
  private(set) var gaveUpOn: Int? = nil
  var onChange: (() -> Void)?

  /// The certificate this copy is signed with, or nil if it's signed ad hoc.
  static func leaf(of path: String) -> Data? {
    var code: SecStaticCode?
    guard SecStaticCodeCreateWithPath(URL(fileURLWithPath: path) as CFURL, [], &code) == errSecSuccess, let code = code,
          SecStaticCodeCheckValidity(code, [], nil) == errSecSuccess else { return nil }
    var info: CFDictionary?
    guard SecCodeCopySigningInformation(code, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
          let dict = info as? [String: Any], let certs = dict[kSecCodeInfoCertificates as String] as? [SecCertificate],
          let first = certs.first else { return nil }
    return SecCertificateCopyData(first) as Data
  }

  static func signerName(of path: String) -> String? {
    var code: SecStaticCode?
    guard SecStaticCodeCreateWithPath(URL(fileURLWithPath: path) as CFURL, [], &code) == errSecSuccess, let code = code else { return nil }
    var info: CFDictionary?
    guard SecCodeCopySigningInformation(code, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
          let dict = info as? [String: Any], let certs = dict[kSecCodeInfoCertificates as String] as? [SecCertificate],
          let first = certs.first else { return nil }
    return SecCertificateCopySubjectSummary(first) as String?
  }

  /// `answered(found)`, if given, hears whether a newer build is waiting (nil when GitHub couldn't be reached).
  func check(_ answered: ((Bool?) -> Void)? = nil) {
    var req = URLRequest(url: URL(string: RELEASE + "version.txt")!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
    req.httpMethod = "GET"
    URLSession.shared.dataTask(with: req) { [weak self] data, _, _ in
      guard let self = self, let s = data.flatMap({ String(data: $0, encoding: .utf8) }),
            let n = Int(s.trimmingCharacters(in: .whitespacesAndNewlines)) else {
        DispatchQueue.main.async { answered?(nil) }
        return
      }
      DispatchQueue.main.async {
        let was = self.available
        self.available = n > self.current ? n : nil
        if was != self.available { self.onChange?() }
        answered?(self.available != nil)
      }
    }.resume()
  }

  /// Download, check the signature, swap the app in place, reopen. Calls done(message) if it stops.
  func install(done: @escaping (String?) -> Void) {
    guard let n = available, !busy else { return }
    busy = true
    let fm = FileManager.default
    let work = fm.temporaryDirectory.appendingPathComponent("tugboat-update-\(n)-\(UUID().uuidString)")
    URLSession.shared.downloadTask(with: URL(string: RELEASE + "TugboatHelper.zip")!) { [weak self] file, _, _ in
      guard let self = self else { return }
      let fail = { (msg: String) in DispatchQueue.main.async { self.busy = false; self.gaveUpOn = n; Log.note("update stopped: \(msg)"); done(msg) } }
      guard let file = file else { return fail("couldn't download the update") }
      do {
        try fm.createDirectory(at: work, withIntermediateDirectories: true)
        let zip = work.appendingPathComponent("u.zip")
        try fm.moveItem(at: file, to: zip)
        let unzip = Process()
        unzip.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        unzip.arguments = ["-x", "-k", zip.path, work.path]
        try unzip.run()
        unzip.waitUntilExit()
        let fresh = work.appendingPathComponent("Tugboat Helper.app")
        guard unzip.terminationStatus == 0, fm.fileExists(atPath: fresh.path) else { return fail("the download was damaged") }

        // Only ever install a build from the same signer.
        guard let newLeaf = Updater.leaf(of: fresh.path), Updater.signerName(of: fresh.path) == SIGNER else {
          return fail("the new version isn't signed by Tugboat; install it by hand from the Build page")
        }
        if let mine = Updater.leaf(of: Bundle.main.bundlePath), mine != newLeaf {
          return fail("the new version is signed by a different key; install it by hand from the Build page")
        }

        let here = URL(fileURLWithPath: Bundle.main.bundlePath)
        let old = work.appendingPathComponent("previous.app")
        try fm.moveItem(at: here, to: old)
        do { try fm.moveItem(at: fresh, to: here) } catch {
          try? fm.moveItem(at: old, to: here) // put the old one back
          return fail("couldn't replace the app")
        }
        Log.note("updated to build \(n); reopening")
        let reopen = Process()
        reopen.executableURL = URL(fileURLWithPath: "/bin/sh")
        reopen.arguments = ["-c", "sleep 1; /usr/bin/open \"$0\"", here.path]
        try reopen.run()
        DispatchQueue.main.async { NSApp.terminate(nil) }
      } catch {
        fail("something went wrong installing it")
      }
    }.resume()
  }
}
