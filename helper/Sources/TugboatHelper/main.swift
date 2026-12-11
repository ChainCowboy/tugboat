// Tugboat Helper: streams what you do in the Claude app (or claude.ai in your browser) to Tugboat.
//
// It reads the Claude window with macOS's Accessibility permission (the same one screen readers use):
// the message box while you type, and the conversation as Claude replies. It reads nothing outside
// Claude, sends nothing unless you're live (from its ferry menu, ⌃⌥L, or the site), and everything it sends is:
//   - scrubbed on this Mac by the same filter as the rest of Tugboat, with half-typed secrets masked,
//   - hidden entirely while you're "dark" (⌃⌥D), and never shown live when you paste.
import AppKit
import ApplicationServices
import Carbon.HIToolbox
import JavaScriptCore

// MARK: - Settings

// No added delay: privacy comes from masking, not waiting. A word that could be the start of a key or
// password is hidden until it is complete and scrubbed; pastes never stream; everything is scrubbed here
// before it is sent. Raise DELAY to add a cushion on top.
let DELAY: TimeInterval = 0.0             // extra time viewers are kept behind
let TICK: TimeInterval = 0.1              // how often the Claude window is read
let SNAPSHOT_EVERY: TimeInterval = 0.1    // how often a typing snapshot is taken
let REPLY_READ_EVERY: TimeInterval = 0.3  // how often the conversation is read while Claude replies
let REPLY_SEND_EVERY: TimeInterval = 0.2  // most often a partial reply is sent
let REPLY_DONE_AFTER: TimeInterval = 2.5  // reply unchanged this long (and Claude not busy) = finished
let REPLY_DONE_FAST: TimeInterval = 0.7   // ...or this long, once we've seen Claude's busy signs come and go
let LANE_DEPTH = 3                        // live frames in flight at once per lane (viewers drop late ones by seq)
let DRAFT_HEARTBEAT: TimeInterval = 1.5   // resend the current draft this often, so people who just arrived see it
let CONFIRM_WITHIN: TimeInterval = 45.0   // a sent prompt must show up in the conversation within this (long enough to switch away and back)
let PASTE_JUMP = 8                        // more characters than this at once = pasted, not typed
let CLAUDE_APP_IDS: Set<String> = ["com.anthropic.claudefordesktop"]
let BROWSER_IDS: Set<String> = [
  "com.google.Chrome", "com.google.Chrome.beta", "company.thebrowser.Browser",
  "com.brave.Browser", "com.microsoft.edgemac", "com.apple.Safari",
]
let TUG_DIR = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".tugboat")
// Where this Tugboat lives. Pairing only ever talks to this address, so a link from some other website
// can't point the helper at a server that isn't yours.
let DEFAULT_INGEST = URL(string: "https://fvgyrguqeclcaqfkfjkx.supabase.co/functions/v1/ingest")!
let DEFAULT_SITE = URL(string: "https://tugboat-topaz.vercel.app")!

// MARK: - Config (shared with the Claude Code hook: ~/.tugboat/config.json)

struct Config {
  let url: URL
  let key: String
  let site: URL?
}

func loadConfig() -> Config? {
  guard let data = try? Data(contentsOf: TUG_DIR.appendingPathComponent("config.json")),
        let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
        let u = obj["url"] as? String, let url = URL(string: u),
        let key = obj["key"] as? String, key.hasPrefix("tug_")
  else { return nil }
  let site = (obj["site"] as? String).flatMap { URL(string: $0) } ?? (url == DEFAULT_INGEST ? DEFAULT_SITE : nil)
  return Config(url: url, key: key, site: site)
}

/// Saves the key from pairing, keeping anything else in the file (the Claude Code hook's settings).
func saveConfig(url: URL, key: String, site: URL) {
  let file = TUG_DIR.appendingPathComponent("config.json")
  var obj = (try? Data(contentsOf: file)).flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
  obj["url"] = url.absoluteString
  obj["key"] = key
  obj["site"] = site.absoluteString
  obj["paused"] = false
  try? FileManager.default.createDirectory(at: TUG_DIR, withIntermediateDirectories: true)
  if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted]) {
    FileManager.default.createFile(atPath: file.path, contents: data, attributes: [.posixPermissions: 0o600])
    try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
  }
}

/// A request without a key (pairing).
func postJSON(_ url: URL, _ body: [String: Any], key: String? = nil, done: @escaping ([String: Any]?) -> Void) {
  var req = URLRequest(url: url, timeoutInterval: 10)
  req.httpMethod = "POST"
  req.setValue("application/json", forHTTPHeaderField: "Content-Type")
  if let key = key { req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization") }
  req.httpBody = try? JSONSerialization.data(withJSONObject: body)
  URLSession.shared.dataTask(with: req) { data, _, _ in
    let obj = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
    DispatchQueue.main.async { done(obj) }
  }.resume()
}

// MARK: - Privacy filter (same JavaScript as the hook, server and site; see FilterJS.swift)

final class Filter {
  private let ctx: JSContext

  init() {
    ctx = JSContext()!
    ctx.evaluateScript(FILTER_JS)
  }

  private func call(_ fn: String, _ s: String) -> JSValue? {
    guard let tf = ctx.objectForKeyedSubscript("TugFilter"), !tf.isUndefined,
          let f = tf.objectForKeyedSubscript(fn), !f.isUndefined
    else { return nil }
    return f.call(withArguments: [s])
  }

  /// Finished text. If the filter can't run, nothing is shown (hold).
  func scrub(_ s: String) -> (text: String, hold: Bool) {
    guard let r = call("scrub", s), let t = r.objectForKeyedSubscript("text"), t.isString else { return ("", true) }
    return (t.toString(), r.objectForKeyedSubscript("hold")?.toBool() ?? false)
  }

  /// Text still being typed or written: also masks a trailing fragment that could start a secret.
  func live(_ s: String) -> String {
    guard let r = call("liveText", s), r.isString else { return "" }
    return r.toString()
  }
}

// MARK: - Sending

final class Sender {
  var cfg: Config?
  private var inFlight: [String: Int] = [:]
  private var seq = 0

  /// `lane`: live frames (typing, partial replies, activity). Up to LANE_DEPTH go out at once, each stamped with
  /// a sequence number and the time, so viewers can drop any that arrive late. Returns false when the lane is
  /// full, so the caller keeps the newest text and tries again on the next tick.
  @discardableResult
  func post(_ body: [String: Any], lane: String? = nil, done: (([String: Any]?) -> Void)? = nil) -> Bool {
    var body = body
    if let lane = lane {
      if (inFlight[lane] ?? 0) >= LANE_DEPTH { return false }
      seq += 1
      body["seq"] = seq
      body["t"] = Int(Date().timeIntervalSince1970 * 1000)
    }
    guard let cfg = cfg, let data = try? JSONSerialization.data(withJSONObject: body) else { done?(nil); return false }
    if let lane = lane { inFlight[lane, default: 0] += 1 }
    var req = URLRequest(url: cfg.url, timeoutInterval: 8)
    req.httpMethod = "POST"
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    req.setValue("Bearer \(cfg.key)", forHTTPHeaderField: "Authorization")
    req.httpBody = data
    URLSession.shared.dataTask(with: req) { data, _, _ in
      let obj = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
      DispatchQueue.main.async {
        if let lane = lane { self.inFlight[lane] = max(0, (self.inFlight[lane] ?? 1) - 1) }
        done?(obj)
      }
    }.resume()
    return true
  }
}

// MARK: - Accessibility helpers

func ax(_ el: AXUIElement, _ name: String) -> AnyObject? {
  var v: CFTypeRef?
  guard AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success, let value = v else { return nil }
  return value
}

func axString(_ el: AXUIElement, _ name: String) -> String? { ax(el, name) as? String }

func axElement(_ el: AXUIElement, _ name: String) -> AXUIElement? {
  guard let v = ax(el, name), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
  return (v as! AXUIElement)
}

func axChildren(_ el: AXUIElement) -> [AXUIElement] {
  guard let arr = ax(el, kAXChildrenAttribute as String) as? [AnyObject] else { return [] }
  return arr.compactMap { CFGetTypeID($0) == AXUIElementGetTypeID() ? ($0 as! AXUIElement) : nil }
}

func axRole(_ el: AXUIElement) -> String { axString(el, kAXRoleAttribute as String) ?? "" }

/// Lowercase, no whitespace: for "does the conversation contain this prompt" checks.
func squash(_ s: String) -> String { String(s.lowercased().filter { !$0.isWhitespace }) }

/// A prompt as it looks once Claude shows it: Markdown marks and list numbers/bullets gone, squashed.
/// ("beautiful:\n1. Yes" shows as "beautiful:" then a list item "Yes", its "1." drawn by the page, not text.)
let LINE_MARK = try! NSRegularExpression(pattern: "(?m)^\\s*(?:\\d+[.)]|[-*+•>]|#{1,6})\\s+")
func plainSquash(_ s: String) -> String {
  let r = NSRange(s.startIndex..., in: s)
  let noMarks = LINE_MARK.stringByReplacingMatches(in: s, range: r, withTemplate: "")
  return squash(noMarks).filter { !"*_`~".contains($0) }
}
/// The start of a prompt, for finding it in the conversation.
func promptMarker(_ s: String) -> String { String(plainSquash(s).prefix(30)) }
/// A run of text that is only a list number or bullet (some pages expose these as text).
let MARK_ONLY = try! NSRegularExpression(pattern: "^\\s*(\\d+[.)]|[-*+•◦▪])\\s*$")

// MARK: - Diagnostic log (~/.tugboat/helper.log): what happened, never what was said

enum Log {
  static let file = TUG_DIR.appendingPathComponent("helper.log")
  private static var lastLine = ""

  static func note(_ line: String) {
    guard line != lastLine else { return } // the same reading every second is noise
    lastLine = line
    let stamp = ISO8601DateFormatter().string(from: Date())
    let text = "\(stamp)  \(line)\n"
    try? FileManager.default.createDirectory(at: TUG_DIR, withIntermediateDirectories: true)
    if let h = try? FileHandle(forWritingTo: file) {
      h.seekToEndOfFile()
      h.write(text.data(using: .utf8)!)
      try? h.close()
    } else {
      try? text.write(to: file, atomically: true, encoding: .utf8)
    }
    // Keep it small: start over past ~1 MB.
    if let size = (try? FileManager.default.attributesOfItem(atPath: file.path))?[.size] as? Int, size > 1_000_000 {
      try? text.write(to: file, atomically: true, encoding: .utf8)
    }
  }
}

// MARK: - Finding Claude

enum Source: String {
  case app = "claude-app"
  case web = "claude-web"
}

struct Target {
  let app: AXUIElement
  let window: AXUIElement
  let web: AXUIElement
  let source: Source
}

final class Finder {
  private var enabled = Set<pid_t>()
  private var cachedWindow: AXUIElement?
  private var cachedWeb: AXUIElement?
  private var cachedAt = Date.distantPast
  private var lastPick = ""

  /// The front Claude window and the web page inside it, or nil when Claude isn't in front.
  func current() -> Target? {
    guard let front = NSWorkspace.shared.frontmostApplication, let bid = front.bundleIdentifier else { return nil }
    let isApp = CLAUDE_APP_IDS.contains(bid)
    guard isApp || BROWSER_IDS.contains(bid) else { return nil }
    let pid = front.processIdentifier
    let app = AXUIElementCreateApplication(pid)
    if !enabled.contains(pid) {
      // Ask Electron (Claude app) or Chromium browsers to expose the page's contents.
      AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
      if !isApp { AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue) }
      enabled.insert(pid)
    }
    guard let win = axElement(app, kAXFocusedWindowAttribute as String) else { return nil }
    let web: AXUIElement
    // Strongest signal: the page you're typing in, if it's the claude.ai chat.
    if let typing = pageWithFocus(app), Finder.isChat(Finder.url(typing)) {
      if cachedWeb == nil || !CFEqual(cachedWeb!, typing) {
        cachedWindow = win; cachedWeb = typing; cachedAt = Date()
        let note = "reading the page you're typing in (" + (URL(string: Finder.url(typing))?.host ?? "?") + ")"
        if note != lastPick { lastPick = note; Log.note("window: " + note) }
      }
    }
    // Re-check which page is the chat every few seconds: panels (an artifact preview, a browser pane)
    // open and close beside it, and the chat page can be replaced when the app reloads.
    if let w = cachedWindow, CFEqual(w, win), let cw = cachedWeb, axRole(cw) == "AXWebArea", Date().timeIntervalSince(cachedAt) < 5 {
      web = cw
    } else {
      guard let found = findChatArea(win) else { return nil }
      cachedWindow = win
      cachedWeb = found
      cachedAt = Date()
      web = found
    }
    if !isApp {
      // In a browser, only claude.ai counts.
      let url = (ax(web, "AXURL") as? URL)?.absoluteString ?? axString(web, "AXDocument") ?? ""
      guard url.contains("claude.ai") else { return nil }
    }
    return Target(app: app, window: win, web: web, source: isApp ? .app : .web)
  }

  /// Every web page in the window (the chat, and any panels beside it). Doesn't look inside a page.
  private func webAreas(_ root: AXUIElement) -> [AXUIElement] {
    var queue = [root]
    var found: [AXUIElement] = []
    var seen = 0
    while !queue.isEmpty && seen < 1500 && found.count < 8 {
      let el = queue.removeFirst()
      seen += 1
      if axRole(el) == "AXWebArea" { found.append(el); continue }
      queue.append(contentsOf: axChildren(el))
    }
    return found
  }

  static func url(_ el: AXUIElement) -> String { ((ax(el, "AXURL") as? URL)?.absoluteString ?? axString(el, "AXDocument") ?? "").lowercased() }
  /// A Claude page with a conversation in it. An artifact opened beside the chat changes the address
  /// (claude.ai/code/artifact/…, claude.ai/chat/…/artifact/…) but the chat is still there, so only the
  /// full-page artifact views (claude.ai/artifact/…, /public/artifacts/…) are left out.
  static func isChat(_ u: String) -> Bool {
    guard let url = URL(string: u), let host = url.host else { return false }
    guard host == "claude.ai" || host.hasSuffix(".claude.ai") else { return false }
    let path = url.path
    return !path.hasPrefix("/artifact") && !path.hasPrefix("/public/artifacts")
  }

  /// The web page holding the focused element (where you're typing), if any.
  private func pageWithFocus(_ app: AXUIElement) -> AXUIElement? {
    guard var el = axElement(app, kAXFocusedUIElementAttribute as String) else { return nil }
    for _ in 0..<80 {
      if axRole(el) == "AXWebArea" { return el }
      guard let up = axElement(el, kAXParentAttribute as String) else { return nil }
      el = up
    }
    return nil
  }

  /// The chat page: claude.ai itself, not an artifact preview (claudeusercontent / claude.site) or a browser pane.
  /// If several qualify, the biggest one.
  private func findChatArea(_ root: AXUIElement) -> AXUIElement? {
    let areas = webAreas(root)
    let url = Finder.url, isChat = Finder.isChat
    func size(_ el: AXUIElement) -> CGFloat { axFrame(el).map { $0.width * $0.height } ?? 0 }
    let chats = areas.filter { isChat(url($0)) }
    // No address to go by (some app builds hide it): the biggest page that isn't an artifact or another site.
    let pick = (chats.isEmpty ? areas.filter { let u = url($0); return u.isEmpty || isChat(u) } : chats).max { size($0) < size($1) }
    let note = "\(areas.count) page(s) in the window; reading " + (pick.map { (URL(string: url($0))?.host ?? "a page with no address") } ?? "none")
    if note != lastPick { lastPick = note; Log.note("window: " + note) }
    return pick
  }
}

/// The message box's text, if the focused element is a text box inside the Claude page.
func readDraft(_ t: Target) -> String? {
  guard let focused = axElement(t.app, kAXFocusedUIElementAttribute as String) else { return nil }
  let role = axRole(focused)
  guard role == "AXTextArea" || role == "AXTextField" else { return nil }
  // Must sit inside the page: never the browser's address bar or other apps' fields.
  var el: AXUIElement? = focused
  var hops = 0
  while let cur = el, hops < 60 {
    if CFEqual(cur, t.web) {
      let value = axString(focused, kAXValueAttribute as String) ?? ""
      // An "empty" message box can still hold a stray line break, or report its placeholder as its value.
      if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "" }
      if let ph = axString(focused, kAXPlaceholderValueAttribute as String), !ph.isEmpty, value == ph { return "" }
      return value
    }
    el = axElement(cur, kAXParentAttribute as String)
    hops += 1
  }
  return nil
}

/// Text at the end of the conversation, read backwards until the start of the prompt (`marker`).
/// Claude often shows one message in several pieces (a file name or code gets its own formatting),
/// so the pieces read so far are joined before looking for it.
/// Returns the texts in reading order, starting at the prompt; nil if it wasn't found.
/// One run of text as the Claude window draws it: where it sits on screen, and what it's part of.
struct Piece {
  var text: String
  var frame: CGRect?
  var heading: Int?      // the heading it's in (an id), if any
  var marker = false     // a list marker the page shows ("1.", "•")
  var code: Int?         // the code element it's in, if any
  var row: Int?          // table row
  var cell: Int?         // table cell
  var para: Int?         // the block it's in (paragraph, list item, cell…): runs in one block join up
  var item: Int?         // the list item it starts or is in
  var depth = 0          // how deeply nested in lists
  var style = ""         // "**", "*", "~~" (or a mix) when the run is bold, italic or struck through
  var cols: Int?         // columns in the table it's in
  var url: String?       // the link it's part of, if any
}

func axFrame(_ el: AXUIElement) -> CGRect? {
  var p = CGPoint.zero, z = CGSize.zero
  guard let pv = ax(el, kAXPositionAttribute as String), let sv = ax(el, kAXSizeAttribute as String),
        CFGetTypeID(pv) == AXValueGetTypeID(), CFGetTypeID(sv) == AXValueGetTypeID(),
        AXValueGetValue(pv as! AXValue, .cgPoint, &p), AXValueGetValue(sv as! AXValue, .cgSize, &z) else { return nil }
  return CGRect(origin: p, size: z)
}

/// Reads the conversation from the bottom up until it reaches the prompt (marker), keeping each text run's
/// layout and structure so the reply can be put back together as it looks: paragraphs, headings, lists, code, tables.
func readTailPieces(_ web: AXUIElement, marker: String, budget: Int = 25000) -> [Piece]? {
  var out: [Piece] = []
  var joined = ""   // squashed text of the pieces read so far, newest last, capped
  var count = 0
  var found = false
  struct Ctx { var heading: Int?; var marker = false; var code: Int?; var row: Int?; var cell: Int?; var cols: Int?
               var para: Int?; var item: Int?; var depth = 0; var inList = false; var inline = false; var url: String? }
  func piece(_ text: String, _ el: AXUIElement, _ c: Ctx, style: String = "") -> Piece {
    // Off-screen runs report a squashed, made-up frame (all at the top edge, 1pt tall): treat as unknown.
    var f = axFrame(el)
    if let r = f, r.height < 4 { f = nil }
    return Piece(text: text, frame: f, heading: c.heading, marker: c.marker, code: c.code, row: c.row, cell: c.cell,
                 para: c.para, item: c.item, depth: c.depth, style: style, cols: c.cols, url: c.url)
  }
  func walk(_ el: AXUIElement, _ depth: Int, _ ctx: Ctx, _ knownRole: String? = nil) -> Bool {
    count += 1
    if count > budget { return true }
    if depth > 120 { return false }
    let role = knownRole ?? axRole(el)
    // A page inside the chat (an artifact preview, an embedded site) isn't the conversation.
    if role == "AXWebArea" && depth > 0 { return false }
    // The message box is what you're typing now, never part of the conversation.
    if role == "AXTextArea" || role == "AXTextField" { return false }
    if role == "AXStaticText" {
      if let v = axString(el, kAXValueAttribute as String), !v.isEmpty {
        let style = (ctx.code == nil && ctx.heading == nil) ? axStyle(el, v.utf16.count) : ""
        out.append(piece(v, el, ctx, style: style))
        let sv = matches(MARK_ONLY, v) ? "" : plainSquash(v)
        joined = sv + joined
        if joined.count > 4000 { joined = String(joined.prefix(4000)) }
        // Your message starts with the prompt. (Anywhere else, say Claude quoting your words back in its
        // answer, isn't your message: matching there would read the turns after it as the answer.)
        var own = sv
        if own.hasPrefix("yousaid:") { own.removeFirst(8) }
        if !sv.isEmpty, joined.hasPrefix(marker) || own.hasPrefix(marker) { found = true; return true }
      }
      return false
    }
    if role == "AXCheckBox" {
      // A task-list box (its tick is its value). Outside a list it's a button, like thumbs up/down.
      if ctx.item != nil {
        let on = (ax(el, kAXValueAttribute as String) as? NSNumber)?.intValue ?? 0
        out.append(piece(on != 0 ? "[x] " : "[ ] ", el, ctx))
      }
      return false
    }
    var c = ctx
    let id = count // unique for this read
    let codeStyle = axString(el, kAXSubroleAttribute as String) == "AXCodeStyleGroup"
    // Children of a list are its items. Anything that isn't styling inside a line of text is a block.
    if ctx.inList { c.item = id; c.inList = false }
    if !ctx.inline && role != "AXLink" && !codeStyle { c.para = id }
    switch role {
    case "AXHeading": c.heading = id
    case "AXLink":
      if let u = (ax(el, kAXURLAttribute as String) as? NSURL)?.absoluteString, u.hasPrefix("https://") || u.hasPrefix("http://") {
        c.url = String(u.prefix(500))
      }
    case "AXList": c.depth += 1; c.inList = true
    case "AXListMarker": c.marker = true
    case "AXTable": c.cols = (ax(el, kAXColumnsAttribute as String) as? [AnyObject])?.count
    case "AXRow": c.row = id
    case "AXCell": c.cell = id
    default: break
    }
    if c.code == nil, codeStyle { c.code = id }
    var kids = axChildren(el)
    var roles = kids.map(axRole)
    if role == "AXTable" {
      // A table is also listed by column and by header: read it once, row by row.
      let keep = roles.indices.filter { roles[$0] == "AXRow" }
      if !keep.isEmpty { kids = keep.map { kids[$0] }; roles = keep.map { roles[$0] } }
    }
    // Text sitting directly in here makes this a line of text: groups beside it are bold, italic, links…
    c.inline = roles.contains("AXStaticText")
    for k in kids.indices.reversed() where walk(kids[k], depth + 1, c, roles[k]) { return true }
    return false
  }
  _ = walk(web, 0, Ctx())
  Log.note("read conversation: \(count) elements, \(out.count) texts, prompt \(found ? "found" : "not found")")
  return found ? Array(out.reversed()) : nil
}

/// Bold, italic or struck through, from the run's own text attributes (as Markdown markers).
func axStyle(_ el: AXUIElement, _ length: Int) -> String {
  guard length > 0 else { return "" }
  var range = CFRange(location: 0, length: length)
  guard let rv = AXValueCreate(.cfRange, &range) else { return "" }
  var out: CFTypeRef?
  guard AXUIElementCopyParameterizedAttributeValue(el, kAXAttributedStringForRangeParameterizedAttribute as CFString, rv, &out) == .success,
        let a = out as? NSAttributedString, a.length > 0 else { return "" }
  let at = a.attributes(at: 0, effectiveRange: nil)
  var style = ""
  if let f = at[NSAttributedString.Key("AXFont")] as? [String: Any], let raw = f["AXFontName"] as? String {
    let name = raw.lowercased()
    if ["bold", "semibold", "heavy", "black"].contains(where: { name.contains($0) }) { style += "**" }
    if name.contains("italic") || name.contains("oblique") { style += "*" }
  }
  if let st = at[NSAttributedString.Key("AXStrikethrough")] as? NSNumber, st.boolValue { style = "~~" + style }
  return style
}

/// The run's text with its style markers around the words (spaces stay outside).
func styled(_ p: Piece) -> String {
  guard !p.style.isEmpty else { return p.text }
  let core = p.text.trimmingCharacters(in: .whitespaces)
  guard !core.isEmpty else { return p.text }
  let lead = String(p.text.prefix(while: { $0 == " " }))
  let trail = String(p.text.reversed().prefix(while: { $0 == " " }))
  return lead + p.style + core + String(p.style.reversed()) + trail
}

func readTail(_ web: AXUIElement, marker: String, budget: Int = 25000) -> [String]? {
  readTailPieces(web, marker: marker, budget: budget)?.map(\.text)
}

/// Puts the reply back together as Markdown, the way it looks on screen: runs on the same line (or a wrapped
/// continuation) join up; a gap starts a new paragraph; headings, bullets, code blocks and tables keep their shape.
func assemble(_ pieces: [Piece]) -> String {
  var md = ""
  var i = 0
  var prev: Piece?
  func breakLine(_ blank: Bool) {
    while md.hasSuffix(" ") { md.removeLast() }
    if md.isEmpty { return }
    if blank { if !md.hasSuffix("\n\n") { md += md.hasSuffix("\n") ? "\n" : "\n\n" } }
    else if !md.hasSuffix("\n") { md += "\n" }
  }
  while i < pieces.count {
    let p = pieces[i]
    // Code: every run inside one code element, joined exactly. Multi-line → a fenced block; else `inline`.
    if let cid = p.code {
      var body = ""
      var j = i
      while j < pieces.count, pieces[j].code == cid { body += pieces[j].text; j += 1 }
      if body.contains("\n") {
        // The code block's label ("typescript", "swift") sits just above it: use it as the language.
        var lang = ""
        if let a = prev, a.code == nil, a.text.range(of: "^[A-Za-z0-9+#._-]{1,16}$", options: .regularExpression) != nil,
           md.hasSuffix(a.text) {
          md.removeLast(a.text.count); lang = a.text.lowercased()
        }
        breakLine(true)
        md += "```" + lang + "\n" + body.trimmingCharacters(in: .newlines) + "\n```\n\n"
      } else {
        md += "`" + body + "`"
      }
      prev = pieces[j - 1]; i = j; continue
    }
    // Tables: rows of cells.
    if let rid = p.row {
      breakLine(true)
      var rows: [[String]] = []
      var j = i
      while j < pieces.count, let r = pieces[j].row {
        var cells: [String] = []
        var lastCell: Int? = nil
        while j < pieces.count, pieces[j].row == r {
          if pieces[j].cell != lastCell || cells.isEmpty { cells.append(""); lastCell = pieces[j].cell }
          cells[cells.count - 1] += pieces[j].text.replacingOccurrences(of: "|", with: "\\|").replacingOccurrences(of: "\n", with: " ")
          j += 1
        }
        rows.append(cells.map { $0.trimmingCharacters(in: .whitespaces) })
        _ = rid
      }
      // If the page didn't mark rows, every cell came out as its own row: regroup by the table's width.
      if let n = p.cols, n > 1, rows.count >= n, rows.allSatisfy({ $0.count == 1 }) {
        let cells = rows.map { $0[0] }
        rows = stride(from: 0, to: cells.count, by: n).map { Array(cells[$0..<min($0 + n, cells.count)]) }
      }
      if let head = rows.first {
        md += "| " + head.joined(separator: " | ") + " |\n|" + String(repeating: " --- |", count: head.count) + "\n"
        for row in rows.dropFirst() { md += "| " + row.joined(separator: " | ") + " |\n" }
        md += "\n"
      }
      prev = pieces[j - 1]; i = j; continue
    }
    // Headings: all runs of one heading on one line.
    if let hid = p.heading {
      breakLine(true)
      var t = ""
      var j = i
      while j < pieces.count, pieces[j].heading == hid, pieces[j].code == nil { t += pieces[j].text; j += 1 }
      md += "## " + t.trimmingCharacters(in: .whitespacesAndNewlines) + "\n\n"
      prev = pieces[j - 1]; i = j; continue
    }
    if p.marker {
      breakLine(false)
      let m = p.text.trimmingCharacters(in: .whitespaces)
      md += (m.first?.isNumber == true ? m : "-") + " "
      prev = p; i += 1; continue
    }
    // The first run of a list item: start a bullet, indented by how deep the list is.
    if let it = p.item, p.depth > 0, prev?.item != it {
      breakLine(prev?.item == nil)
      if prev?.marker != true {
        md += String(repeating: "  ", count: max(p.depth - 1, 0)) + "- "
      }
      var first = p; first.text = String(p.text.drop(while: { $0 == " " }))
      if let u = p.url, prev?.url != u { md += "[" }
      md += styled(first)
      if let u = p.url, i + 1 >= pieces.count || pieces[i + 1].url != u { md += "](\(u))" }
      prev = p; i += 1; continue
    }
    // Ordinary text: decide how it meets the run before it.
    if let a = prev, !md.isEmpty, !a.marker, let pa = a.para, let pb = p.para, pa == pb {
      // Same paragraph: one stretch of text. A soft line break (as in a quote) still needs a space.
      if let fa = a.frame, let fb = p.frame, fb.minY >= fa.maxY - 2, !md.hasSuffix(" "), !p.text.hasPrefix(" ") { md += " " }
    } else if let a = prev, let it = p.item, a.item == it, a.frame == nil || p.frame == nil {
      if !md.hasSuffix(" ") && !p.text.hasPrefix(" ") { md += " " } // more of the same list item, off screen
    } else if let a = prev, a.item != nil, p.item == nil, !md.isEmpty {
      breakLine(true) // leaving a list
    } else if let a = prev, !md.isEmpty, !a.marker {
      if let fa = a.frame, let fb = p.frame, fa.height > 0, fb.height > 0 {
        let lineH = min(fa.height, fb.height, 40)
        let sameLine = abs(fb.minY - fa.minY) < lineH * 0.5 || (fb.minY < fa.maxY - 2 && fb.minX >= fa.minX)
        let gap = fb.minY - fa.maxY
        if sameLine { /* inline: join as is */ }
        else if gap < lineH * 0.35 { if !md.hasSuffix(" ") && !p.text.hasPrefix(" ") { md += " " } } // wrapped onto the next line
        else { breakLine(gap > lineH * 0.6) }
      } else {
        // Off screen, so no layout: a new block is a new paragraph.
        breakLine(a.para != nil && p.para != nil)
      }
    }
    if let u = p.url, prev?.url != u { md += "[" }
    md += styled(p)
    if let u = p.url, i + 1 >= pieces.count || pieces[i + 1].url != u { md += "](\(u))" }
    prev = p; i += 1
  }
  return md.replacingOccurrences(of: "\n{3,}", with: "\n\n", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
}

let CHROME = try! NSRegularExpression(pattern:
  "^(copy|retry|edit|share|reply|stop|send|send message|add files|tools|search|research|web search|extended thinking|thinking…?|" +
  "reply to claude.*|how can i help you today\\??|claude can make mistakes.*|claude is ai and can make mistakes.*|please double-check responses\\.?|" +
  "low|medium|high|max|extra high|effort|claude is responding…?\\.{0,3}|responding…?\\.{0,3}|stop response|stop generating|.{0,2})$",
  options: [.caseInsensitive])
/// Signs that Claude is still working on the reply (so a quiet moment isn't the end of it).
let BUSY = try! NSRegularExpression(pattern:
  "^(claude is responding|responding|thinking|working|stop|stop response|stop generating)…?\\.{0,3}$", options: [.caseInsensitive])
/// The timer Claude shows beside its status line while working: "11s", "1m 4s", "2m".
let ELAPSED = try! NSRegularExpression(pattern: "^\\d+\\s?s$|^\\d+\\s?m(\\s?\\d+\\s?s)?$", options: [.caseInsensitive])
let MODEL_LINE = try! NSRegularExpression(pattern:
  "^(claude\\s+)?(opus|sonnet|haiku|fable|mythos)\\s+\\d+(\\.\\d+)?$", options: [.caseInsensitive])

func matches(_ re: NSRegularExpression, _ s: String) -> Bool {
  re.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil
}

/// Claude's reply after the prompt, without the app's buttons and labels; plus the model, if shown,
/// and the status line Claude shows while working ("Reviewing why replies aren't reaching the feed · 11s").
/// Where Claude's answer ends: the timestamp and rating under it, the message box, the screen-reader status line.
let REPLY_END = try! NSRegularExpression(pattern:
  "^(just now|a few seconds ago|\\d+\\s+(second|minute|hour|day)s?\\s+ago|yesterday|how is claude doing this session\\??|" +
  "claude finished the response\\.?|claude is ai and can make mistakes.*|claude can make mistakes.*|" +
  "reply to claude.*|how can i help you today\\??)$", options: [.caseInsensitive])
/// Screen-reader labels on each turn ("Claude responded: …", "You said: …"): not part of the answer.
let TURN_LABEL = try! NSRegularExpression(pattern: "^(claude responded|claude said|you said)\\s*:", options: [.caseInsensitive])
let YOU_SAID = try! NSRegularExpression(pattern: "^you said\\s*:", options: [.caseInsensitive])

/// Links to artifacts made on claude.ai (the card Claude shows under its answer).
let ARTIFACT_LINK = try! NSRegularExpression(pattern: "^https://(claude\\.ai/(public/)?artifacts?/|claude\\.site/)", options: [.caseInsensitive])

func extractReply(_ pieces: [Piece], prompt: String) -> (text: String, model: String?, activity: String?, busy: Bool, artifacts: [(title: String, url: String)]) {
  let p = plainSquash(prompt)
  var i = 0
  // Skip the prompt itself (it may span several paragraphs).
  while i < pieces.count, p.contains(plainSquash(pieces[i].text)) || matches(MARK_ONLY, pieces[i].text) || plainSquash(pieces[i].text).contains(String(p.prefix(40))) { i += 1 }
  // Windows that label each turn ("Claude responded: …") mark exactly where the answer starts:
  // jump there, past any of your message the matching above didn't catch.
  if i < pieces.count, let k = pieces[i...].firstIndex(where: {
    let t = $0.text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    return t.hasPrefix("claude responded:") || t.hasPrefix("claude said:")
  }) { i = k }
  // The prompt's bubble tells us where the conversation column is (side panels sit to its right).
  let promptRight = pieces[..<min(i, pieces.count)].compactMap { $0.frame }.filter { $0.height >= 4 }.map(\.maxX).max()
  var model: String?
  var activity: String?
  var busy = false
  var laterTurn = false
  // Status anywhere on screen (the screen-reader line sits at the very end): is Claude still working?
  for piece in pieces[i...] where piece.code == nil {
    let s = piece.text.trimmingCharacters(in: .whitespacesAndNewlines)
    if matches(BUSY, s) || matches(ELAPSED, s) { busy = true }
    if matches(MODEL_LINE, s) { model = s }
    if matches(YOU_SAID, s) { laterTurn = true }
  }
  // A message of yours below this answer means the answer is over, whatever timers are still on screen.
  if laterTurn { busy = false }
  var kept: [Piece] = []
  var afterLabel = false
  var columnRight: CGFloat? = promptRight
  for piece in pieces[i...] {
    let s = piece.text.trimmingCharacters(in: .whitespacesAndNewlines)
    if piece.code == nil {
      if matches(REPLY_END, s) { break } // everything after this is the window around the answer
      // "You said:" after the prompt is your next message: the reply ended before it. (Without this, a message
      // sent while the tug wasn't watching the box would be read as part of Claude's answer.)
      if matches(YOU_SAID, s) { break }
      if matches(TURN_LABEL, s) { afterLabel = true; continue }
      if matches(MODEL_LINE, s) || matches(BUSY, s) { continue }
      if matches(ELAPSED, s) {
        // The run just before the timer is Claude's status line, not part of the reply.
        if let last = kept.last, last.text.count <= 160, last.code == nil {
          activity = last.text.trimmingCharacters(in: .whitespacesAndNewlines) + " · " + s
          kept.removeLast()
        }
        continue
      }
      // Short runs ("," "." ")") are usually punctuation between styled words: keep them, unless they're an icon.
      if s.count <= 2, !s.isEmpty, s.unicodeScalars.allSatisfy({ (0xE000...0xF8FF).contains($0.value) || (0xF0000...0x10FFFF).contains($0.value) }) { continue }
      if s.count > 2 && matches(CHROME, s) && !piece.marker && piece.row == nil && piece.heading == nil { continue }
      // Side panels (a browser, an artifact preview) sit to the right of the conversation.
      if let right = columnRight, let f = piece.frame, f.height >= 4, f.minX > right + 30 { continue }
      // Right after "Claude responded:", a short line with no ending punctuation is Claude's summary of
      // what it's doing ("Checking which text the screen shows"), shown above the answer, not part of it.
      if afterLabel, piece.heading == nil, kept.allSatisfy({ $0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }), !s.isEmpty {
        afterLabel = false
        if s.count < 90, let last = s.last, !".!?:)\"”’`".contains(last) {
          if busy { activity = s }
          continue
        }
      }
    }
    if let f = piece.frame, f.height >= 4, !piece.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      columnRight = max(columnRight ?? f.maxX, f.maxX)
    }
    kept.append(piece)
  }
  // Artifact cards: each link to an artifact, titled by its text.
  var artifacts: [(title: String, url: String)] = []
  for p in kept {
    guard let u = p.url, matches(ARTIFACT_LINK, u) else { continue }
    let t = p.text.trimmingCharacters(in: .whitespacesAndNewlines)
    if let k = artifacts.firstIndex(where: { $0.url == u }) {
      if !t.isEmpty, artifacts[k].title.count < 120 { artifacts[k].title += (artifacts[k].title.isEmpty ? "" : " ") + t }
    } else {
      artifacts.append((title: t, url: u))
    }
  }
  return (assemble(kept), model, activity, busy, artifacts)
}

/// How Tugboat answered, in plain words for the log (no content).
func outcome(_ r: [String: Any]?) -> String {
  guard let r = r else { return "no answer" }
  if let e = r["error"] as? String { return "refused: \(e)" }
  if (r["live"] as? Bool) == false { return "Tugboat says you're not on deck, so it wasn't shown" }
  if (r["duplicate"] as? Bool) == true { return "already had it" }
  return "ok"
}

// MARK: - Menu bar icon: a pixel tug (template image, so macOS tints it for light and dark menu bars)

func tugIcon() -> NSImage {
  // 18×18 grid, origin bottom-left. Each pair is (x, y, w, h) in pixels.
  let px: [(Int, Int, Int, Int)] = [
    (1, 4, 16, 2), (2, 3, 14, 1), (3, 2, 12, 1),      // hull
    (5, 6, 7, 4), (6, 10, 5, 1),                       // wheelhouse
    (12, 6, 2, 6), (12, 12, 2, 1),                     // stack
    (0, 6, 2, 1), (16, 6, 2, 1),                       // fenders
  ]
  let img = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
    NSColor.black.setFill()
    for (x, y, w, h) in px { NSRect(x: x, y: y, width: w, height: h).fill() }
    NSColor.clear.setFill()
    // windows
    for x in [6, 9] { NSRect(x: x, y: 7, width: 2, height: 2).fill(using: .clear) }
    return true
  }
  img.isTemplate = true
  img.accessibilityDescription = "Tugboat"
  return img
}

// MARK: - Global hotkeys ⌃⌥D (go dark) and ⌃⌥L (go live / end). No extra permission needed.

var onHotKey: ((UInt32) -> Void)?

func installHotKey() {
  var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
  InstallEventHandler(GetApplicationEventTarget(), { (_: EventHandlerCallRef?, event: EventRef?, _: UnsafeMutableRawPointer?) -> OSStatus in
    var hk = EventHotKeyID()
    GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
                      MemoryLayout<EventHotKeyID>.size, nil, &hk)
    let which = hk.id
    DispatchQueue.main.async { onHotKey?(which) }
    return noErr
  }, 1, &spec, nil, nil)
  for (n, key) in [(UInt32(1), kVK_ANSI_D), (UInt32(2), kVK_ANSI_L)] {
    var ref: EventHotKeyRef?
    let id = EventHotKeyID(signature: OSType(0x5455_4742), id: n) // "TUGB"
    RegisterEventHotKey(UInt32(key), UInt32(controlKey | optionKey), id, GetApplicationEventTarget(), 0, &ref)
  }
}

// MARK: - The helper

final class Helper: NSObject, NSApplicationDelegate {
  let filter = Filter()
  let dock = Dock()
  let sender = Sender()
  let finder = Finder()
  var status: NSStatusItem!

  // State
  var live = false
  var sessionId: String? = nil
  var sessionTitle: String? = nil
  // Listen along (Spotify)
  let share = MusicShare()
  let follow = MusicFollow()
  var shareMusic = UserDefaults.standard.object(forKey: "shareMusic") as? Bool ?? true
  var musicOffOnSite = false
  var musicLine: String? = nil
  var musicBeat = 0
  let updater = Updater()
  var swarms: [(slug: String, name: String)] = []
  var builds: [(id: String, title: String, visibility: String)] = []
  var buildId: String? = nil
  var dark = false
  var paused = false
  var trusted = false
  var lastPing = Date.distantPast

  // Typing
  var lastDraft = ""
  var lastDraftAt = Date.distantPast
  var pasting = false
  var typedChars = 0
  var typingSeconds: TimeInterval = 0
  var lastKeyAt: Date?
  var draftQueue: [(at: Date, text: String, pasting: Bool)] = []
  var lastSnapshotAt = Date.distantPast
  var lastSentDraft: (text: String, pasting: Bool)? = nil
  var lastDraftSentAt = Date.distantPast
  var source: Source = .app
  var sawBox = false

  // Sending a prompt, then following the reply
  var pendingPrompt: (text: String, at: Date, wpm: Int?)? = nil
  var lastQueueCheck = Date.distantPast  // when we last looked for a queued prompt in the conversation
  /// Prompts sent while Claude was still answering: the Claude app holds them ("Send now") until the answer ends,
  /// so they reach the conversation minutes later. They wait here, in order, and show in the feed's lane meanwhile.
  var queuedPrompts: [(text: String, at: Date, wpm: Int?)] = []
  var replyPrompt: String? = nil
  var lastPromptForLayout: String? = nil
  var replyText = ""
  var replyModel: String? = nil
  var replyArtifacts: [(title: String, url: String)] = []
  var sentArtifacts = Set<String>()
  var replyChangedAt = Date.distantPast
  var replyBusy = false          // Claude still shows it's working (agentic sessions pause for minutes between bursts)
  var replyFinalText: String? = nil // the last reply sent as finished; later changes are sent again
  var replyStartedAt = Date.distantPast
  var replyQueue: [(at: Date, text: String)] = []
  var lastReplyRead = Date.distantPast
  var lastReplySent = Date.distantPast
  var sawBusy = false
  var promptInFlight = false   // the prompt is on its way to Tugboat: hold its answer's frames until it's there
  var activityQueue: [(at: Date, text: String)] = []
  var lastActivity = ""
  var lastSentActivity = ""

  // tugboat://pair?code=ABCD-EFGH, opened by the Connect button on the Build page.
  func applicationWillFinishLaunching(_ note: Notification) {
    NSAppleEventManager.shared().setEventHandler(self, andSelector: #selector(openLink(_:reply:)),
                                                 forEventClass: AEEventClass(kInternetEventClass), andEventID: AEEventID(kAEGetURL))
  }

  @objc func openLink(_ event: NSAppleEventDescriptor, reply: NSAppleEventDescriptor) {
    guard let s = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue,
          let c = URLComponents(string: s), c.scheme == "tugboat", c.host == "pair",
          let code = c.queryItems?.first(where: { $0.name == "code" })?.value else { return }
    pair(code)
  }

  func applicationDidFinishLaunching(_ note: Notification) {
    // Only one tug at a time: two copies would both read the window and send everything twice.
    // (After an update the old copy is already quitting; give it a moment before deciding.)
    let me = ProcessInfo.processInfo.processIdentifier
    let others = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
      .filter { $0.processIdentifier != me && !$0.isTerminated }
    if !others.isEmpty {
      Thread.sleep(forTimeInterval: 2)
      if others.contains(where: { !$0.isTerminated }) {
        Log.note("another Tugboat Helper is already running; this copy quits")
        NSApp.terminate(nil)
        return
      }
    }
    status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    trusted = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    sender.cfg = loadConfig()
    onHotKey = { [weak self] which in which == 2 ? self?.toggleLive() : self?.toggleDark() }
    installHotKey()
    Timer.scheduledTimer(withTimeInterval: TICK, repeats: true) { [weak self] _ in self?.tick() }
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.music() }
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.watchDock() }
    // The Tugboat folder: made on first run, with a one-time hello.
    let madeDock = Dock.ensure()
    if madeDock || !UserDefaults.standard.bool(forKey: "dockWelcomed") {
      UserDefaults.standard.set(true, forKey: "dockWelcomed")
      DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.welcomeDock() }
    }
    // Updates: check now and every 3 hours; install on their own whenever you're not live.
    updater.onChange = { [weak self] in self?.refreshMenu(); self?.autoUpdate() }
    DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in self?.updater.check() }
    Timer.scheduledTimer(withTimeInterval: 3 * 3600, repeats: true) { [weak self] _ in self?.updater.check() }
    Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.autoUpdate() }
    ping()
    refreshMenu()
    Log.note("helper started; accessibility \(trusted ? "allowed" : "not allowed yet"); \(sender.cfg == nil ? "not set up" : "set up")")
  }

  // MARK: Live state from the server

  func ping() {
    lastPing = Date()
    sender.cfg = loadConfig()
    guard sender.cfg != nil else { live = false; refreshMenu(); return }
    var body: [String: Any] = ["event": "ping"]
    if deckAlerts, let t = alertsSince { body["since"] = t } // only ask for alerts once we know the server's clock
    sender.post(body) { [weak self] r in
      guard let self = self, let r = r else { return }
      let wasLive = self.live, wasTitle = self.sessionTitle
      self.live = (r["live"] as? Bool) ?? false
      self.sessionId = r["session_id"] as? String
      self.sessionTitle = r["title"] as? String
      self.buildId = r["build_id"] as? String
      self.swarms = ((r["swarms"] as? [[String: Any]]) ?? []).compactMap {
        guard let s = $0["slug"] as? String, let n = $0["name"] as? String else { return nil }
        return (s, n)
      }
      self.builds = ((r["builds"] as? [[String: Any]]) ?? []).compactMap {
        guard let i = $0["id"] as? String, let t = $0["title"] as? String else { return nil }
        return (i, t, ($0["visibility"] as? String) ?? "public")
      }
      self.showNudges((r["nudges"] as? [[String: Any]]) ?? [])
      self.showDeckAlerts((r["alerts"] as? [[String: Any]]) ?? [])
      if let t = r["server_time"] as? String { self.alertsSince = t }
      if wasLive != self.live { self.resetTyping() }
      if wasLive != self.live || wasTitle != self.sessionTitle { self.refreshMenu() }
    }
  }

  // MARK: Main loop

  func tick() {
    let now = Date()
    if now.timeIntervalSince(lastPing) > (live ? 5 : 15) { ping() } // faster while on deck, so nudges arrive quickly
    if !trusted {
      trusted = AXIsProcessTrusted()
      if trusted { refreshMenu() }
      return
    }
    guard live, !paused else { return }

    if let t = finder.current() {
      source = t.source
      if let draft = readDraft(t) {
        if !sawBox { sawBox = true; Log.note("message box found") }
        observeDraft(draft, now: now)
      } else if lastDraft.count >= 2 {
        // The cursor left the box with text in it: often it moves when you press Enter.
        // Only counts if that text then shows up in the conversation.
        Log.note("message box lost focus with \(lastDraft.count) characters in it")
        observeDraft("", now: now)
      }
      followPromptAndReply(t, now: now)
    }
    flushDraft(now: now)
    flushReply(now: now)
  }

  func observeDraft(_ draft: String, now: Date) {
    // The box emptied for a moment (a pasted picture, say) and your text came back: that wasn't a send.
    if let p = pendingPrompt, !draft.isEmpty, lastDraft.isEmpty, squash(draft).hasPrefix(String(squash(p.text).prefix(20))) {
      Log.note("message box refilled with the same text: not a send after all")
      pendingPrompt = nil
      sender.post(["event": "sending", "text": ""], lane: "sending")
    }
    let delta = draft.count - lastDraft.count
    if delta > PASTE_JUMP { pasting = true }
    if delta > 0 && delta <= 4 {
      if let k = lastKeyAt { typingSeconds += min(now.timeIntervalSince(k), 2.0) }
      lastKeyAt = now
      typedChars += delta
    }
    if draft.isEmpty && lastDraft.count >= 2 {
      Log.note("message box emptied (\(lastDraft.count) characters, \(String(format: "%.1f", now.timeIntervalSince(lastDraftAt))) s after last change)")
    }
    // Sent: the box went from text to empty, and wasn't just cleared long ago.
    if draft.isEmpty && lastDraft.count >= 2 && now.timeIntervalSince(lastDraftAt) < 3.0 {
      let wpm: Int? = (typedChars >= 20 && typingSeconds > 2) ? Int((Double(typedChars) / 5.0) / (typingSeconds / 60.0)) : nil
      if replyPrompt != nil && replyBusy {
        queuedPrompts.append((lastDraft, now, wpm))
        Log.note("send detected while Claude is answering: queued (\(lastDraft.count) characters, \(queuedPrompts.count) waiting)")
        let next = filter.scrub(lastDraft)
        if !next.hold { sender.post(["event": "activity", "activity": "Queued next: " + filter.live(String(next.text.prefix(400)))], lane: "activity") }
      } else {
        pendingPrompt = (lastDraft, now, wpm)
        Log.note("send detected (\(lastDraft.count) characters)")
        // Viewers see the prompt land the moment it leaves the box; the confirmed one replaces it.
        let out = filter.scrub(lastDraft)
        if !dark && !out.hold { sender.post(["event": "sending", "text": out.text], lane: "sending") }
      }
      pasting = false
      typedChars = 0
      typingSeconds = 0
      lastKeyAt = nil
    }
    if draft != lastDraft || !draft.isEmpty { lastDraftAt = now }
    lastDraft = draft
    if draft.isEmpty { pasting = false }

    // A box that just emptied (a prompt sent) always gets its snapshot, even inside the 0.1 s throttle:
    // otherwise the last text could linger in viewers' lanes after the focus moves away.
    let emptied = draft.isEmpty && (draftQueue.last.map { !$0.text.isEmpty || $0.pasting } ?? (lastSentDraft.map { !$0.text.isEmpty || $0.pasting } ?? false))
    if emptied || now.timeIntervalSince(lastSnapshotAt) >= SNAPSHOT_EVERY {
      lastSnapshotAt = now
      let shown = (dark || pasting) ? "" : filter.live(draft)
      draftQueue.append((now, shown, pasting && !dark))
    }
  }

  /// Send the newest typing snapshot that is at least DELAY old. If the last send is still on its way,
  /// keep that snapshot and try again next tick, so the final state of what you typed always arrives.
  func flushDraft(now: Date) {
    guard !dark else { draftQueue.removeAll(); return }
    var ready: (at: Date, text: String, pasting: Bool)?
    while let first = draftQueue.first, now.timeIntervalSince(first.at) >= DELAY {
      ready = draftQueue.removeFirst()
    }
    guard let r = ready else {
      // Nothing new: every so often resend what's in the box, so someone who just arrived sees it.
      // (Never once the box is empty: that would bring a just-sent prompt back into viewers' lanes.)
      if !lastDraft.isEmpty, let last = lastSentDraft, !last.text.isEmpty || last.pasting, now.timeIntervalSince(lastDraftSentAt) >= DRAFT_HEARTBEAT {
        if sender.post(["event": "draft", "draft": ["text": last.text, "pasting": last.pasting]], lane: "draft") { lastDraftSentAt = now }
      }
      return
    }
    if let last = lastSentDraft, last.text == r.text, last.pasting == r.pasting { return }
    if sender.post(["event": "draft", "draft": ["text": r.text, "pasting": r.pasting]], lane: "draft") {
      lastSentDraft = (r.text, r.pasting)
      lastDraftSentAt = now
    } else {
      draftQueue.insert(r, at: 0)
    }
  }

  func followPromptAndReply(_ t: Target, now: Date) {
    // 0. A queued prompt goes out once Claude has finished the answer before it.
    if pendingPrompt == nil, !queuedPrompts.isEmpty, replyPrompt == nil || !replyBusy {
      queuedPrompts.removeAll { now.timeIntervalSince($0.at) > 3600 }
      if !queuedPrompts.isEmpty {
        let q = queuedPrompts.removeFirst()
        pendingPrompt = (q.text, now, q.wpm) // the confirm window starts now, when it can actually appear
        Log.note("queued prompt released (\(queuedPrompts.count) still waiting)")
      }
    }
    // 0b. Claude's "still working" signs can linger after an answer is done (a step's timer, say). A queued
    // prompt that already shows up in the conversation was sent for real: release it now instead of waiting.
    if pendingPrompt == nil, let q = queuedPrompts.first, now.timeIntervalSince(lastQueueCheck) >= 1.0 {
      lastQueueCheck = now
      let marker = promptMarker(q.text)
      if !marker.isEmpty, readTail(t.web, marker: marker) != nil {
        queuedPrompts.removeFirst()
        replyBusy = false
        pendingPrompt = (q.text, now, q.wpm)
        Log.note("queued prompt is in the conversation: released (\(queuedPrompts.count) still waiting)")
      }
    }
    // 1. Confirm a sent prompt by finding it in the conversation.
    if let p = pendingPrompt {
      if now.timeIntervalSince(p.at) > CONFIRM_WITHIN {
        Log.note("prompt never showed up in the conversation; not sent to Tugboat")
        pendingPrompt = nil
        sender.post(["event": "sending", "text": ""], lane: "sending") // viewers drop the "Sending…" card
        return
      }
      guard now.timeIntervalSince(lastReplyRead) >= REPLY_READ_EVERY else { return }
      lastReplyRead = now
      let marker = promptMarker(p.text)
      guard !marker.isEmpty, readTail(t.web, marker: marker) != nil else { return }
      if replyPrompt != nil { finishReply() }
      pendingPrompt = nil
      let f = filter.scrub(p.text)
      var body: [String: Any] = ["event": "prompt", "source": source.rawValue, "prompt": f.hold ? "" : f.text, "held": f.hold]
      if let w = p.wpm, w > 5, w < 220 { body["wpm"] = w; body["wpm_source"] = "keystrokes" }
      promptInFlight = true
      sender.post(body) { [weak self] r in self?.promptInFlight = false; Log.note("prompt sent to Tugboat: \(outcome(r))") }
      replyPrompt = p.text
      lastPromptForLayout = p.text
      replyText = ""
      replyFinalText = nil
      replyBusy = false
      sawBusy = false
      replyModel = nil
      replyChangedAt = now
      replyStartedAt = now
      replyQueue.removeAll()
      return
    }
    // 2. Follow Claude's reply as it's written.
    guard let prompt = replyPrompt, now.timeIntervalSince(lastReplyRead) >= REPLY_READ_EVERY else { return }
    lastReplyRead = now
    let marker = promptMarker(prompt)
    guard let pieces = readTailPieces(t.web, marker: marker) else { return }
    let r = extractReply(pieces, prompt: prompt)
    replyBusy = r.busy
    if r.busy { sawBusy = true }
    if let m = r.model { replyModel = m }
    replyArtifacts = r.artifacts
    let act = r.activity ?? ""
    if act != lastActivity {
      lastActivity = act
      activityQueue.append((now, act))
    }
    if r.text != replyText {
      Log.note("reply growing: \(r.text.count) characters\(r.model.map { ", model " + $0 } ?? "")")
      replyText = r.text
      replyChangedAt = now
      replyQueue.append((now, r.text))
    }
  }

  /// Partial replies at least DELAY old; the final reply once Claude has stopped writing.
  func flushReply(now: Date) {
    guard replyPrompt != nil else { return }
    var act: String?
    while let first = activityQueue.first, now.timeIntervalSince(first.at) >= DELAY { act = activityQueue.removeFirst().text }
    if let a = act, a != lastSentActivity {
      if sender.post(["event": "activity", "activity": a.isEmpty ? "" : filter.live(a)], lane: "activity") {
        lastSentActivity = a
      } else {
        activityQueue.insert((now, a), at: 0)
      }
    }
    let quietFor = now.timeIntervalSince(replyChangedAt)
    // Finished: Claude's "working" signs (the stop button, the running timer) are gone and the text has held still
    // for a moment. That's usually under a second after the last word; the longer wait only applies when the
    // window gives no such signs.
    let settled = !replyText.isEmpty && !replyBusy && quietFor >= max(sawBusy ? REPLY_DONE_FAST : REPLY_DONE_AFTER, DELAY)
    if settled || now.timeIntervalSince(replyStartedAt) > 1800 {
      if replyText != replyFinalText { sendFinal() }
      // Keep watching a while in case Claude carries on (tool runs in Claude Code sessions pause for minutes);
      // stop following once it's been quiet for 20 minutes, or 30 minutes in all, or a new prompt is sent.
      if quietFor > 1200 || now.timeIntervalSince(replyStartedAt) > 1800 { finishReply() }
      return
    }
    // Once a reply has been sent as finished, further changes go out as finished again (when they settle).
    guard replyFinalText == nil else { return }
    guard !promptInFlight, now.timeIntervalSince(lastReplySent) >= REPLY_SEND_EVERY else { return }
    var ready: (at: Date, text: String)?
    while let first = replyQueue.first, now.timeIntervalSince(first.at) >= DELAY { ready = replyQueue.removeFirst() }
    guard let r = ready, !r.text.isEmpty else { return }
    var body: [String: Any] = ["event": "response", "partial": true, "response": filter.live(r.text)]
    if let m = replyModel { body["model"] = m }
    if sender.post(body, lane: "reply") { lastReplySent = now } else { replyQueue.insert(r, at: 0) }
  }

  /// Send the reply as finished (it may be sent again if Claude keeps going).
  func sendFinal() {
    replyQueue.removeAll()
    activityQueue.removeAll()
    lastActivity = ""
    if !lastSentActivity.isEmpty {
      lastSentActivity = ""
      sender.post(["event": "activity", "activity": ""])
    }
    guard !replyText.isEmpty else { return }
    replyFinalText = replyText
    let f = filter.scrub(replyText)
    var body: [String: Any] = ["event": "response", "response": f.hold ? "Reply hidden by the privacy filter." : f.text]
    if let m = replyModel { body["model"] = m }
    let n = replyText.count
    sender.post(body) { r in Log.note("reply sent as finished (\(n) characters): \(outcome(r))") }
    // Artifacts Claude made in this answer: a title and a link each (their contents stay on claude.ai).
    for a in replyArtifacts where !sentArtifacts.contains(a.url) {
      sentArtifacts.insert(a.url)
      let title = filter.scrub(String(a.title.prefix(120))).text
      sender.post(["event": "artifact", "artifact": ["link": a.url, "title": title]]) { r in Log.note("artifact link sent: \(outcome(r))") }
    }
  }

  /// Stop following this reply (a new prompt was sent, or it's been quiet a long time).
  func finishReply() {
    guard replyPrompt != nil else { return }
    if replyText != replyFinalText { sendFinal() }
    if replyText.isEmpty { Log.note("reply finished empty: nothing read after the prompt") }
    replyPrompt = nil
    replyQueue.removeAll()
  }

  func resetTyping() {
    draftQueue.removeAll()
    lastSentDraft = nil
    pendingPrompt = nil
    replyPrompt = nil
    replyQueue.removeAll()
  }

  // MARK: Controls

  @objc func toggleDark() {
    dark.toggle()
    draftQueue.removeAll()
    lastSentDraft = nil
    if live { sender.post(["event": "dark", "dark": dark]) }
    refreshMenu()
  }

  @objc func togglePause() {
    paused.toggle()
    resetTyping()
    if paused, live { sender.post(["event": "draft", "draft": ["text": "", "pasting": false]]) }
    refreshMenu()
  }

  @objc func openSite() {
    if let s = sender.cfg?.site { NSWorkspace.shared.open(s) }
  }

  @objc func openStream() {
    guard let site = sender.cfg?.site else { return }
    // Your Build room, where your crew is; otherwise your session page.
    if let b = buildId { NSWorkspace.shared.open(site.appendingPathComponent("b").appendingPathComponent(b)); return }
    NSWorkspace.shared.open(sessionId.map { site.appendingPathComponent("s").appendingPathComponent($0) } ?? site)
  }

  // MARK: Nudges from a spotter: a little flag that drops in at the top right, then sails away.

  var shownNudges = Set<String>()
  var hud: NSPanel?
  var hudLink: URL?
  // Crew going on deck
  var deckAlerts = UserDefaults.standard.object(forKey: "deckAlerts") as? Bool ?? true
  var alertsSince: String?
  var shownAlerts = Set<String>()

  func showDeckAlerts(_ list: [[String: Any]]) {
    guard deckAlerts else { return }
    for a in list {
      guard let sid = a["session_id"] as? String, !shownAlerts.contains(sid) else { continue }
      shownAlerts.insert(sid)
      let who = (a["builder"] as? String) ?? "Someone"
      let vessel = (a["vessel"] as? String) ?? "a Vessel"
      var link: URL? = nil
      if let site = sender.cfg?.site {
        if let b = a["build_id"] as? String { link = site.appendingPathComponent("v").appendingPathComponent(b) }
        else { link = site.appendingPathComponent("s").appendingPathComponent(sid) }
      }
      flag(who: "\(who) is on deck", text: "\(vessel) · click to watch", vessel: "", link: link)
      Log.note("deck alert shown")
    }
  }

  @objc func toggleDeckAlerts() {
    deckAlerts.toggle()
    UserDefaults.standard.set(deckAlerts, forKey: "deckAlerts")
    refreshMenu()
  }

  @objc func openHudLink() {
    if let l = hudLink { NSWorkspace.shared.open(l) }
    hud?.orderOut(nil)
  }

  func showNudges(_ list: [[String: Any]]) {
    let fresh = list.filter { ($0["id"] as? String).map { !shownNudges.contains($0) } ?? false }
    guard !fresh.isEmpty else { return }
    let ids = fresh.compactMap { $0["id"] as? String }
    ids.forEach { shownNudges.insert($0) }
    for (k, n) in fresh.enumerated() {
      let who = (n["from_name"] as? String) ?? "A spotter"
      let text = (n["text"] as? String) ?? ""
      let vessel = (n["vessel"] as? String) ?? ""
      DispatchQueue.main.asyncAfter(deadline: .now() + Double(k) * 7) { [weak self] in self?.flag(who: who, text: text, vessel: vessel) }
    }
    sender.post(["event": "nudges_seen", "ids": ids], lane: "nudges")
  }

  func flag(who: String, text: String, vessel: String, link: URL? = nil) {
    hud?.orderOut(nil)
    guard let screen = NSScreen.main else { return }
    let w: CGFloat = 340, h: CGFloat = 76
    let frame = NSRect(x: screen.visibleFrame.maxX - w - 16, y: screen.visibleFrame.maxY - h - 12, width: w, height: h)
    let p = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    p.level = .statusBar
    p.isOpaque = false
    p.backgroundColor = .clear
    p.hasShadow = true
    p.collectionBehavior = [.canJoinAllSpaces, .transient]
    let box = NSVisualEffectView(frame: NSRect(origin: .zero, size: frame.size))
    box.material = .popover
    box.state = .active
    box.wantsLayer = true
    box.layer?.cornerRadius = 12
    let title = NSTextField(labelWithString: vessel.isEmpty ? "⚓︎ \(who)" : "⚑ \(who) · \(vessel)")
    title.font = .boldSystemFont(ofSize: 12)
    title.textColor = .secondaryLabelColor
    title.frame = NSRect(x: 14, y: h - 28, width: w - 28, height: 16)
    let body = NSTextField(wrappingLabelWithString: text)
    body.font = .systemFont(ofSize: 14, weight: .medium)
    body.frame = NSRect(x: 14, y: 10, width: w - 28, height: h - 40)
    box.addSubview(title)
    box.addSubview(body)
    p.contentView = box
    // Click the flag to board the Vessel.
    hudLink = link ?? sender.cfg?.site
    box.addGestureRecognizer(NSClickGestureRecognizer(target: self, action: #selector(openHudLink)))
    p.orderFrontRegardless()
    hud = p
    NSSound(named: "Glass")?.play()
    Log.note("nudge shown")
    DispatchQueue.main.asyncAfter(deadline: .now() + 6.5) { [weak p] in p?.orderOut(nil) }
  }

  // MARK: Updates

  func autoUpdate() {
    guard let n = updater.available, n != updater.gaveUpOn, !live, !updater.busy else { return }
    updater.install { _ in } // quiet: if it can't, the menu still offers Install update
  }

  @objc func installUpdate() {
    guard !live else { alert("Updates install when you're not streaming. Stop streaming, or it'll update on its own later."); return }
    updater.install { [weak self] msg in if let m = msg { self?.alert("Couldn't update Tugboat Helper: \(m).") } }
  }

  @objc func checkUpdates() {
    updater.check { [weak self] found in
      guard let self = self, found != true else { return }
      self.alert(found == nil ? "Couldn't reach GitHub to check for updates. Try again in a minute."
                              : "You're up to date: Tugboat Helper build \(self.updater.current) is the newest.")
    }
  }

  /// For tuning: copies how the latest reply is laid out (roles, positions, the first few characters of each run)
  /// to the clipboard, so it can be pasted to Claude. Only when you choose it from the menu.
  @objc func copyReplyLayout() {
    guard let t = finder.current() else { alert("Click your Claude window first, then try again."); return }
    var said = lastPromptForLayout
    var found = said.flatMap { readTailPieces(t.web, marker: promptMarker($0)) }
    if found == nil, let pieces = readTailPieces(t.web, marker: "yousaid:"), let label = pieces.first {
      // No remembered prompt (say, just after an update): your latest message's label marks the spot.
      said = label.text.replacingOccurrences(of: "^\\s*you said:\\s*", with: "", options: [.regularExpression, .caseInsensitive])
      found = pieces
    }
    guard let pieces = found, let prompt = said else { alert("Couldn't find your latest message on screen. Scroll so it's visible, then try again."); return }
    var lines: [String] = ["Tugboat reply layout (\(pieces.count) runs)"]
    for p in pieces.suffix(400) {
      let f = p.frame.map { String(format: "x%.0f y%.0f w%.0f h%.0f", $0.minX, $0.minY, $0.width, $0.height) } ?? "no frame"
      var tags: [String] = []
      if p.heading != nil { tags.append("H") }
      if p.marker { tags.append("M") }
      if p.code != nil { tags.append("C") }
      if p.row != nil { tags.append("T") }
      if p.item != nil { tags.append("L\(p.depth)") }
      if let u = p.url { tags.append(matches(ARTIFACT_LINK, u) ? "A" : "U") }
      let snippet = String(p.text.prefix(24)).replacingOccurrences(of: "\n", with: "⏎")
      lines.append("\(f) [\(tags.joined())] \(p.text.count)ch \"\(snippet)\"")
    }
    lines.append("--- assembled ---")
    lines.append(extractReply(pieces, prompt: prompt).text)
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(lines.joined(separator: "\n"), forType: .string)
    alert("Copied the layout of Claude's latest reply. Paste it into your chat with Claude.")
  }

  // MARK: Listen along

  /// Every 2 seconds: if you're live, share what Spotify is playing; if you're watching someone, play along.
  func music() {
    guard sender.cfg != nil else { return }
    var line: String? = nil
    if live {
      follow.stop()
      if shareMusic && !paused, let body = share.update() {
        sender.post(body, lane: "music") { [weak self] r in
          // Switched off on the Tugboat website.
          if let r = r, (r["shared"] as? Bool) == false { self?.musicOffOnSite = true } else if r != nil { self?.musicOffOnSite = false }
        }
      }
      if shareMusic, Spotify.running {
        line = Spotify.denied ? "♪ Allow Spotify under Automation to share music"
          : musicOffOnSite ? "♪ Music is off (switched off on Tugboat)" : "♪ Sharing your Spotify with viewers"
      }
    } else {
      share.reset()
      // Check every 2s while following someone; every 6s otherwise.
      musicBeat += 1
      if follow.following == nil && musicBeat % 3 != 0 { return }
      let asked = Date()
      sender.post(["event": "listen"], lane: "listen") { [weak self] r in
        guard let self = self, let r = r else { return }
        self.follow.apply(r, sentAt: asked)
        self.setMusicLine(Spotify.denied && self.follow.following != nil ? "♪ Allow Spotify under Automation to listen along" : self.follow.status)
      }
      return
    }
    setMusicLine(line)
  }

  func setMusicLine(_ line: String?) {
    if line != musicLine { musicLine = line; refreshMenu() }
  }

  @objc func toggleShareMusic() {
    shareMusic.toggle()
    UserDefaults.standard.set(shareMusic, forKey: "shareMusic")
    share.reset()
    if !shareMusic && live { sender.post(["event": "music", "music": NSNull()], lane: "music") }
    refreshMenu()
  }

  @objc func openAutomation() {
    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation")!)
  }

  // MARK: Pairing (one-click setup)

  @objc func askForCode() {
    let a = NSAlert()
    a.messageText = "Connect to Tugboat"
    a.informativeText = "On the Tugboat site, open Build (3) and press Connect this Mac. If the button didn't open this app, type the code it shows."
    let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
    field.placeholderString = "ABCD-EFGH"
    a.accessoryView = field
    a.addButton(withTitle: "Connect")
    a.addButton(withTitle: "Cancel")
    a.window.initialFirstResponder = field
    NSApp.activate(ignoringOtherApps: true)
    if a.runModal() == .alertFirstButtonReturn { pair(field.stringValue) }
  }

  /// Ask whose code it is, confirm with the person, then trade the code for a key.
  func pair(_ raw: String) {
    let code = raw.uppercased().filter { $0.isLetter || $0.isNumber }
    guard code.count == 8 else { alert("That code doesn't look right. It's 8 letters and numbers, like ABCD-EFGH."); return }
    let url = DEFAULT_INGEST
    postJSON(url, ["event": "pair", "code": code]) { [weak self] r in
      guard let self = self else { return }
      guard let name = r?["name"] as? String else {
        self.alert((r?["error"] as? String).map { "Tugboat says: \($0). Make a new code on the Build page." } ?? "Couldn't reach Tugboat. Check your connection and try again.")
        return
      }
      let handle = (r?["handle"] as? String).map { " (@\($0))" } ?? ""
      let a = NSAlert()
      a.messageText = "Connect this Mac as \(name)\(handle)?"
      a.informativeText = "When you attach your tug, what you do in Claude streams to Tugboat under this name. If this isn't you, press Cancel."
        + (self.sender.cfg != nil ? "\n\nThis replaces the account this Mac is connected to now." : "")
      a.addButton(withTitle: "Connect")
      a.addButton(withTitle: "Cancel")
      NSApp.activate(ignoringOtherApps: true)
      guard a.runModal() == .alertFirstButtonReturn else { return }
      let label = (Host.current().localizedName ?? "Mac").prefix(60)
      postJSON(url, ["event": "pair", "code": code, "confirm": true, "label": "Mac helper: \(label)"]) { r in
        guard let key = r?["key"] as? String, key.hasPrefix("tug_") else {
          self.alert("That code expired or was already used. Make a new one on the Build page.")
          return
        }
        saveConfig(url: url, key: key, site: DEFAULT_SITE)
        Log.note("paired")
        self.ping()
        self.alert("Connected. Press ⌃⌥L (or Attach your tug in the tug menu) when you're ready."
          + (self.trusted ? "" : "\n\nOne more step: allow Tugboat Helper under Accessibility in System Settings, so it can read the Claude window."))
        if !self.trusted { self.openAccessibility() }
      }
    }
  }

  // MARK: Going live from the menu bar

  @objc func toggleLive() {
    guard sender.cfg != nil else { askForCode(); return }
    live ? endSession() : goLive()
  }

  /// The title of the Claude conversation in front, to suggest as the session title.
  func claudeTitle() -> String {
    for app in NSWorkspace.shared.runningApplications where app.bundleIdentifier.map(CLAUDE_APP_IDS.contains) == true {
      let el = AXUIElementCreateApplication(app.processIdentifier)
      if let w = axElement(el, kAXMainWindowAttribute as String), let t = axString(w, kAXTitleAttribute as String) {
        let clean = t.replacingOccurrences(of: #"\s*[-–—|]\s*Claude$"#, with: "", options: .regularExpression)
          .trimmingCharacters(in: .whitespaces)
        if !clean.isEmpty, clean != "Claude" { return filter.scrub(clean).text }
      }
    }
    return ""
  }

  @objc func goLive() {
    let a = NSAlert()
    a.messageText = "Attach your tug"
    a.informativeText = "Attach your tug to one of your Voyages, or start a New Voyage. Everyone aboard sees you on deck."
    let which = NSPopUpButton(frame: NSRect(x: 0, y: 60, width: 300, height: 26), pullsDown: false)
    which.addItem(withTitle: "Start a New Vessel")
    for b in builds { which.addItem(withTitle: "Attach your tug: \(b.title.prefix(40))\(b.visibility == "private" ? " (private)" : "")") }
    let field = NSTextField(frame: NSRect(x: 0, y: 30, width: 300, height: 24))
    field.placeholderString = "A Slack bot that summarizes our standups"
    field.stringValue = trusted ? claudeTitle() : ""
    let who = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 300, height: 26), pullsDown: false)
    who.addItem(withTitle: "Public: anyone signed in can watch")
    for s in swarms { who.addItem(withTitle: "Private: only the \(s.name) Harbor") }
    let box = NSView(frame: NSRect(x: 0, y: 0, width: 300, height: 88))
    box.addSubview(which)
    box.addSubview(field)
    box.addSubview(who)
    a.accessoryView = box
    a.addButton(withTitle: "Attach your tug")
    a.addButton(withTitle: "Cancel")
    a.window.initialFirstResponder = field
    NSApp.activate(ignoringOtherApps: true)
    guard a.runModal() == .alertFirstButtonReturn else { return }
    let title = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !title.isEmpty else { alert("Give it a title so teammates know what you're building."); return }
    var body: [String: Any] = ["event": "go_live", "title": String(title.prefix(120)), "visibility": "public"]
    let b = which.indexOfSelectedItem
    if b > 0, b - 1 < builds.count { body["build"] = builds[b - 1].id } // who can watch follows the Build
    let pick = who.indexOfSelectedItem
    if b == 0, pick > 0, pick - 1 < swarms.count {
      body["visibility"] = "private"
      body["swarm"] = swarms[pick - 1].slug
    }
    sender.post(body) { [weak self] r in
      guard let self = self else { return }
      guard (r?["live"] as? Bool) == true else {
        self.alert((r?["error"] as? String).map { "Tugboat says: \($0)" } ?? "Couldn't attach your tug. Check your connection and try again.")
        return
      }
      self.live = true
      self.sessionId = r?["session_id"] as? String
      self.sessionTitle = r?["title"] as? String
      self.buildId = r?["build_id"] as? String
      self.resetTyping()
      self.refreshMenu()
      Log.note("went live from the menu")
    }
  }

  @objc func endSession() {
    let a = NSAlert()
    a.messageText = "Stop streaming?"
    a.informativeText = "Claude keeps working as normal; Tugboat just stops showing it."
    a.addButton(withTitle: "Stop streaming")
    a.addButton(withTitle: "Keep going")
    NSApp.activate(ignoringOtherApps: true)
    guard a.runModal() == .alertFirstButtonReturn else { return }
    sender.post(["event": "end"]) { [weak self] _ in
      guard let self = self else { return }
      self.live = false
      self.sessionId = nil
      self.sessionTitle = nil
      self.resetTyping()
      self.refreshMenu()
      Log.note("ended from the menu")
    }
  }

  @objc func openAccessibility() {
    if let u = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
      NSWorkspace.shared.open(u)
    }
  }

  /// Saves the Claude window's layout (roles and button labels only; no conversation text) for troubleshooting.
  @objc func saveOutline() {
    guard trusted, let t = finder.current() else {
      alert("Bring the Claude window to the front first, then choose this from the menu bar.")
      return
    }
    var lines: [String] = []
    var count = 0
    func walk(_ el: AXUIElement, _ depth: Int) {
      count += 1
      if count > 5000 || depth > 40 { return }
      let role = axRole(el)
      var line = String(repeating: "  ", count: depth) + role
      if let sub = axString(el, kAXSubroleAttribute as String) { line += " [\(sub)]" }
      if role == "AXStaticText" || role == "AXTextArea" || role == "AXTextField" {
        line += " text(\((axString(el, kAXValueAttribute as String) ?? "").count))"
      } else if let label = axString(el, kAXTitleAttribute as String) ?? axString(el, kAXDescriptionAttribute as String), !label.isEmpty {
        line += " \"\(label.prefix(40))\""
      }
      lines.append(line)
      for c in axChildren(el) { walk(c, depth + 1) }
    }
    walk(t.window, 0)
    let file = TUG_DIR.appendingPathComponent("ax-outline.txt")
    try? FileManager.default.createDirectory(at: TUG_DIR, withIntermediateDirectories: true)
    try? lines.joined(separator: "\n").write(to: file, atomically: true, encoding: .utf8)
    NSWorkspace.shared.activateFileViewerSelecting([file])
  }

  @objc func showLog() {
    if !FileManager.default.fileExists(atPath: Log.file.path) { Log.note("log started") }
    NSWorkspace.shared.activateFileViewerSelecting([Log.file])
  }

  // MARK: The Tugboat folder

  /// While you're live (and not dark), files saved in ~/Tugboat go to your feed with their contents.
  func watchDock() {
    dock.check(live: live && !paused && sender.cfg != nil) { path, content in
      let f = filter.scrub(content)
      if f.hold { Log.note("Tugboat folder: a file was held by the privacy filter, not sent"); return }
      let size = content.count
      sender.post(["event": "artifact", "artifact": ["path": path, "content": f.text]]) { r in
        Log.note("Tugboat folder: sent a file (\(size) characters): \(outcome(r))")
      }
    }
  }

  func welcomeDock() {
    let a = NSAlert()
    a.messageText = "Your Tugboat folder is ready"
    a.informativeText = "It's in your home folder, called Tugboat. While you're live, anything saved there (web pages, notes, code) shows up in your feed, and pages show as pages.\n\nTo have Claude save copies there for you, add the Tugboat skill in Claude. The Build page on Tugboat shows how."
    a.addButton(withTitle: "Open the folder")
    a.addButton(withTitle: "OK")
    NSApp.activate(ignoringOtherApps: true)
    if a.runModal() == .alertFirstButtonReturn { openDock() }
  }

  @objc func openDock() {
    Dock.ensure()
    NSWorkspace.shared.open(Dock.folder)
  }

  func alert(_ text: String) {
    let a = NSAlert()
    a.messageText = "Tugboat Helper"
    a.informativeText = text
    NSApp.activate(ignoringOtherApps: true)
    a.runModal()
  }

  @objc func quit() {
    if live { sender.post(["event": "draft", "draft": ["text": "", "pasting": false]]) }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { NSApp.terminate(nil) }
  }

  func refreshMenu() {
    let state: String
    let badge: String
    if sender.cfg == nil { state = "Not connected to Tugboat yet"; badge = "!" }
    else if !trusted { state = "Needs Accessibility permission"; badge = "!" }
    else if !live { state = "Ashore: nothing is shown"; badge = "" }
    else if paused { state = "On deck, but paused here"; badge = "PAUSED" }
    else if dark { state = "On deck and DARK: typing hidden"; badge = "DARK" }
    else { state = "On deck: typing and replies stream as you work"; badge = "ON DECK" }

    if let b = status.button {
      b.image = tugIcon()
      b.imagePosition = .imageLeading
      b.title = badge.isEmpty ? "" : " " + badge
    }
    let m = NSMenu()
    let s = NSMenuItem(title: state, action: nil, keyEquivalent: "")
    s.isEnabled = false
    m.addItem(s)
    if live, let t = sessionTitle {
      let ti = NSMenuItem(title: "“\(t.prefix(48))”", action: nil, keyEquivalent: "")
      ti.isEnabled = false
      m.addItem(ti)
    }
    if let ml = musicLine {
      let mi = NSMenuItem(title: ml, action: Spotify.denied ? #selector(openAutomation) : nil, keyEquivalent: "")
      mi.target = self
      mi.isEnabled = Spotify.denied
      m.addItem(mi)
    }
    m.addItem(.separator())
    if sender.cfg == nil {
      let c = NSMenuItem(title: "Connect to Tugboat…", action: #selector(askForCode), keyEquivalent: "")
      c.target = self
      m.addItem(c)
    } else if live {
      let o = NSMenuItem(title: buildId != nil ? "Open my Vessel" : "Open my stream", action: #selector(openStream), keyEquivalent: "")
      o.target = self
      m.addItem(o)
      let e = NSMenuItem(title: "Stop streaming (⌃⌥L)", action: #selector(endSession), keyEquivalent: "")
      e.target = self
      m.addItem(e)
    } else {
      let g = NSMenuItem(title: "Attach your tug… (⌃⌥L)", action: #selector(goLive), keyEquivalent: "")
      g.target = self
      m.addItem(g)
    }
    m.addItem(.separator())
    let d = NSMenuItem(title: dark ? "Stop going dark (⌃⌥D)" : "Go dark (⌃⌥D)", action: #selector(toggleDark), keyEquivalent: "")
    d.target = self
    m.addItem(d)
    let p = NSMenuItem(title: paused ? "Resume streaming" : "Pause streaming", action: #selector(togglePause), keyEquivalent: "")
    p.target = self
    m.addItem(p)
    m.addItem(.separator())
    if sender.cfg?.site != nil {
      let o = NSMenuItem(title: "Open Tugboat", action: #selector(openSite), keyEquivalent: "")
      o.target = self
      m.addItem(o)
    }
    if !trusted {
      let a = NSMenuItem(title: "Grant Accessibility permission…", action: #selector(openAccessibility), keyEquivalent: "")
      a.target = self
      m.addItem(a)
    }
    let da = NSMenuItem(title: "Tell me when my crew goes on deck", action: #selector(toggleDeckAlerts), keyEquivalent: "")
    da.target = self
    da.state = deckAlerts ? .on : .off
    m.addItem(da)
    let sm = NSMenuItem(title: "Share my Spotify while on deck", action: #selector(toggleShareMusic), keyEquivalent: "")
    sm.target = self
    sm.state = shareMusic ? .on : .off
    m.addItem(sm)
    if sender.cfg != nil {
      let c = NSMenuItem(title: "Connect a different account…", action: #selector(askForCode), keyEquivalent: "")
      c.target = self
      m.addItem(c)
    }
    if let n = updater.available {
      let u = NSMenuItem(title: live ? "Update ready (installs when you stop streaming)" : "Install update (build \(n))", action: #selector(installUpdate), keyEquivalent: "")
      u.target = self
      m.addItem(u)
    } else {
      let u = NSMenuItem(title: "Check for updates (build \(updater.current))", action: #selector(checkUpdates), keyEquivalent: "")
      u.target = self
      m.addItem(u)
    }
    let dk = NSMenuItem(title: "Open the Tugboat folder", action: #selector(openDock), keyEquivalent: "")
    dk.target = self
    m.addItem(dk)
    let cl = NSMenuItem(title: "Copy reply layout (for fixing the feed)", action: #selector(copyReplyLayout), keyEquivalent: "")
    cl.target = self
    m.addItem(cl)
    let lg = NSMenuItem(title: "Show diagnostic log", action: #selector(showLog), keyEquivalent: "")
    lg.target = self
    m.addItem(lg)
    let dbg = NSMenuItem(title: "Save window layout for troubleshooting", action: #selector(saveOutline), keyEquivalent: "")
    dbg.target = self
    m.addItem(dbg)
    m.addItem(.separator())
    let q = NSMenuItem(title: "Quit Tugboat Helper", action: #selector(quit), keyEquivalent: "q")
    q.target = self
    m.addItem(q)
    status.menu = m
  }
}

let app = NSApplication.shared
let helper = Helper()
app.delegate = helper
app.setActivationPolicy(.accessory)
app.run()
