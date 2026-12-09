import AppKit

/// The Tugboat folder (~/Tugboat). Anything saved here while you're live sails into your feed with its
/// full contents, so pages show as pages. Claude can save copies here for you (see the Tugboat skill),
/// or you can drop files in yourself. Only text files are sent; nothing is sent while you're not live.
final class Dock {
  static let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Tugboat", isDirectory: true)
  static let aboutName = "About this folder.txt"
  static let maxBytes = 200_000
  static let kinds: Set<String> = [
    "html", "htm", "md", "markdown", "txt", "css", "js", "mjs", "jsx", "ts", "tsx", "json", "svg", "py", "swift",
    "csv", "tsv", "yml", "yaml", "toml", "sh", "sql", "go", "rs", "rb", "java", "kt", "c", "h", "cpp", "hpp", "cs",
    "php", "lua", "r", "xml", "ini", "mermaid", "mmd", "tex",
  ]

  /// What was there (and when it last changed) the last time we looked.
  private var seen: [String: Date] = [:]
  private var primed = false

  /// Make the folder if it isn't there yet. True if it was just made.
  @discardableResult
  static func ensure() -> Bool {
    let fm = FileManager.default
    var isDir: ObjCBool = false
    if fm.fileExists(atPath: folder.path, isDirectory: &isDir), isDir.boolValue { return false }
    do {
      try fm.createDirectory(at: folder, withIntermediateDirectories: true)
      let about = """
      This is your Tugboat folder.

      While you're live on Tugboat, anything saved here (web pages, Markdown, code, other text files) shows up
      in your feed as an artifact, with a ship sized by its lines. Viewers see pages as pages.

      Claude can save copies here for you when it makes artifacts. Or drag files in yourself.
      Nothing is sent while you're not live, and only text files are sent (up to 200 KB each).
      """
      try about.write(to: folder.appendingPathComponent(aboutName), atomically: true, encoding: .utf8)
      return true
    } catch {
      Log.note("couldn't make the Tugboat folder: \(error.localizedDescription)")
      return false
    }
  }

  /// Every text file in the folder (a few levels down), with when it last changed. Hidden files are skipped.
  private func files() -> [(rel: String, url: URL, changed: Date)] {
    let fm = FileManager.default
    guard let walker = fm.enumerator(at: Self.folder, includingPropertiesForKeys: [.contentModificationDateKey, .isRegularFileKey, .fileSizeKey],
                                     options: [.skipsHiddenFiles, .skipsPackageDescendants]) else { return [] }
    var out: [(String, URL, Date)] = []
    let base = Self.folder.standardizedFileURL.path + "/"
    for case let url as URL in walker {
      if walker.level > 4 { walker.skipDescendants(); continue }
      guard let v = try? url.resourceValues(forKeys: [.contentModificationDateKey, .isRegularFileKey, .fileSizeKey]),
            v.isRegularFile == true, let changed = v.contentModificationDate else { continue }
      let path = url.standardizedFileURL.path
      guard path.hasPrefix(base) else { continue }
      let rel = String(path.dropFirst(base.count))
      if rel == Self.aboutName || !Self.kinds.contains(url.pathExtension.lowercased()) { continue }
      if (v.fileSize ?? 0) > Self.maxBytes { continue }
      out.append((rel, url, changed))
      if out.count >= 500 { break }
    }
    return out
  }

  /// Call every couple of seconds. While live, sends files that are new or changed since the last look.
  /// Going live starts fresh: files already sitting there aren't sent, only what's saved from then on.
  func check(live: Bool, send: (_ path: String, _ content: String) -> Void) {
    guard live else { primed = false; return }
    let now = files()
    if !primed {
      seen = Dictionary(now.map { ($0.rel, $0.changed) }, uniquingKeysWith: { a, _ in a })
      primed = true
      return
    }
    for f in now where seen[f.rel] != f.changed {
      // Wait until it's been still for a moment, so a file mid-save isn't sent half-written.
      if Date().timeIntervalSince(f.changed) < 1.5 { continue }
      seen[f.rel] = f.changed
      guard let text = try? String(contentsOf: f.url, encoding: .utf8), !text.isEmpty else { continue }
      send(f.rel, text)
    }
  }
}
