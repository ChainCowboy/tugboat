// Tugboat Helper: streams what you do in the Claude app (or claude.ai in your browser) to Tugboat.
//
// It reads the Claude window with macOS's Accessibility permission (the same one screen readers use):
// the message box while you type, and the conversation as Claude replies. It reads nothing outside
// Claude, sends nothing unless you're live on the Tugboat site, and everything it sends is:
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
let REPLY_READ_EVERY: TimeInterval = 0.75 // how often the conversation is read while Claude replies
let REPLY_SEND_EVERY: TimeInterval = 0.75 // most often a partial reply is sent
let REPLY_DONE_AFTER: TimeInterval = 5.0  // reply unchanged this long = Claude has finished
let CONFIRM_WITHIN: TimeInterval = 6.0    // a sent prompt must show up in the conversation within this
let PASTE_JUMP = 8                        // more characters than this at once = pasted, not typed
let CLAUDE_APP_IDS: Set<String> = ["com.anthropic.claudefordesktop"]
let BROWSER_IDS: Set<String> = [
  "com.google.Chrome", "com.google.Chrome.beta", "company.thebrowser.Browser",
  "com.brave.Browser", "com.microsoft.edgemac", "com.apple.Safari",
]
let TUG_DIR = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".tugboat")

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
  let site = (obj["site"] as? String).flatMap { URL(string: $0) }
  return Config(url: url, key: key, site: site)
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
  private var busy = Set<String>()

  /// `lane`: at most one request per lane at a time (typing, partial replies). Returns false when the lane
  /// is busy, so the caller keeps the newest text and tries again on the next tick.
  @discardableResult
  func post(_ body: [String: Any], lane: String? = nil, done: (([String: Any]?) -> Void)? = nil) -> Bool {
    guard let cfg = cfg, let data = try? JSONSerialization.data(withJSONObject: body) else { done?(nil); return false }
    if let lane = lane {
      if busy.contains(lane) { return false }
      busy.insert(lane)
    }
    var req = URLRequest(url: cfg.url, timeoutInterval: 8)
    req.httpMethod = "POST"
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    req.setValue("Bearer \(cfg.key)", forHTTPHeaderField: "Authorization")
    req.httpBody = data
    URLSession.shared.dataTask(with: req) { data, _, _ in
      let obj = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
      DispatchQueue.main.async {
        if let lane = lane { self.busy.remove(lane) }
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
    if let w = cachedWindow, CFEqual(w, win), let cw = cachedWeb, axRole(cw) == "AXWebArea" {
      web = cw
    } else {
      guard let found = findWebArea(win) else { return nil }
      cachedWindow = win
      cachedWeb = found
      web = found
    }
    if !isApp {
      // In a browser, only claude.ai counts.
      let url = (ax(web, "AXURL") as? URL)?.absoluteString ?? axString(web, "AXDocument") ?? ""
      guard url.contains("claude.ai") else { return nil }
    }
    return Target(app: app, window: win, web: web, source: isApp ? .app : .web)
  }

  private func findWebArea(_ root: AXUIElement) -> AXUIElement? {
    var queue = [root]
    var seen = 0
    while !queue.isEmpty && seen < 600 {
      let el = queue.removeFirst()
      seen += 1
      if axRole(el) == "AXWebArea" { return el }
      queue.append(contentsOf: axChildren(el))
    }
    return nil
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
func readTail(_ web: AXUIElement, marker: String, budget: Int = 25000) -> [String]? {
  var out: [String] = []
  var joined = ""   // squashed text of the pieces read so far, newest last, capped
  var count = 0
  var found = false
  func walk(_ el: AXUIElement, _ depth: Int) -> Bool {
    count += 1
    if count > budget { return true }
    if depth > 120 { return false }
    if axRole(el) == "AXStaticText" {
      if let v = axString(el, kAXValueAttribute as String), !v.isEmpty {
        out.append(v)
        joined = squash(v) + joined
        if joined.count > 4000 { joined = String(joined.prefix(4000)) }
        if joined.hasPrefix(marker) || squash(v).contains(marker) { found = true; return true }
      }
      return false
    }
    for c in axChildren(el).reversed() where walk(c, depth + 1) { return true }
    return false
  }
  _ = walk(web, 0)
  Log.note("read conversation: \(count) elements, \(out.count) texts, prompt \(found ? "found" : "not found")")
  return found ? Array(out.reversed()) : nil
}

let CHROME = try! NSRegularExpression(pattern:
  "^(copy|retry|edit|share|reply|stop|send|send message|add files|tools|search|research|web search|extended thinking|thinking…?|" +
  "reply to claude.*|how can i help you today\\??|claude can make mistakes.*|please double-check responses\\.?|.{0,2})$",
  options: [.caseInsensitive])
/// The timer Claude shows beside its status line while working: "11s", "1m 4s", "2m".
let ELAPSED = try! NSRegularExpression(pattern: "^\\d+\\s?s$|^\\d+\\s?m(\\s?\\d+\\s?s)?$", options: [.caseInsensitive])
let MODEL_LINE = try! NSRegularExpression(pattern:
  "^(claude\\s+)?(opus|sonnet|haiku|fable|mythos)\\s+\\d+(\\.\\d+)?$", options: [.caseInsensitive])

func matches(_ re: NSRegularExpression, _ s: String) -> Bool {
  re.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil
}

/// Claude's reply after the prompt, without the app's buttons and labels; plus the model, if shown,
/// and the status line Claude shows while working ("Reviewing why replies aren't reaching the feed · 11s").
func extractReply(_ texts: [String], prompt: String) -> (text: String, model: String?, activity: String?) {
  let p = squash(prompt)
  var i = 0
  // Skip the prompt itself (it may span several paragraphs).
  while i < texts.count, p.contains(squash(texts[i])) || squash(texts[i]).contains(String(p.prefix(40))) { i += 1 }
  var lines: [String] = []
  var model: String?
  var activity: String?
  for raw in texts[i...] {
    let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if matches(MODEL_LINE, s) { model = s; continue }
    if matches(ELAPSED, s) {
      // The line just before the timer is Claude's status line, not part of the reply.
      if let last = lines.last, last.count <= 160 {
        activity = last.trimmingCharacters(in: .whitespacesAndNewlines) + " · " + s
        lines.removeLast()
      }
      continue
    }
    if matches(CHROME, s) { continue }
    lines.append(raw)
  }
  return (lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines), model, activity)
}

// MARK: - Global hotkey ⌃⌥D (no extra permission needed)

var onHotKey: (() -> Void)?

func installHotKey() {
  var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
  InstallEventHandler(GetApplicationEventTarget(), { (_: EventHandlerCallRef?, _: EventRef?, _: UnsafeMutableRawPointer?) -> OSStatus in
    DispatchQueue.main.async { onHotKey?() }
    return noErr
  }, 1, &spec, nil, nil)
  var ref: EventHotKeyRef?
  let id = EventHotKeyID(signature: OSType(0x5455_4742), id: 1) // "TUGB"
  RegisterEventHotKey(UInt32(kVK_ANSI_D), UInt32(controlKey | optionKey), id, GetApplicationEventTarget(), 0, &ref)
}

// MARK: - The helper

final class Helper: NSObject, NSApplicationDelegate {
  let filter = Filter()
  let sender = Sender()
  let finder = Finder()
  var status: NSStatusItem!

  // State
  var live = false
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
  var source: Source = .app
  var sawBox = false

  // Sending a prompt, then following the reply
  var pendingPrompt: (text: String, at: Date, wpm: Int?)? = nil
  var replyPrompt: String? = nil
  var replyText = ""
  var replyModel: String? = nil
  var replyChangedAt = Date.distantPast
  var replyStartedAt = Date.distantPast
  var replyQueue: [(at: Date, text: String)] = []
  var lastReplyRead = Date.distantPast
  var lastReplySent = Date.distantPast
  var activityQueue: [(at: Date, text: String)] = []
  var lastActivity = ""
  var lastSentActivity = ""

  func applicationDidFinishLaunching(_ note: Notification) {
    status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    trusted = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    sender.cfg = loadConfig()
    onHotKey = { [weak self] in self?.toggleDark() }
    installHotKey()
    Timer.scheduledTimer(withTimeInterval: TICK, repeats: true) { [weak self] _ in self?.tick() }
    ping()
    refreshMenu()
    Log.note("helper started; accessibility \(trusted ? "allowed" : "not allowed yet"); \(sender.cfg == nil ? "not set up" : "set up")")
  }

  // MARK: Live state from the server

  func ping() {
    lastPing = Date()
    sender.cfg = loadConfig()
    guard sender.cfg != nil else { live = false; refreshMenu(); return }
    sender.post(["event": "ping"]) { [weak self] r in
      guard let self = self else { return }
      let wasLive = self.live
      self.live = (r?["live"] as? Bool) ?? false
      if wasLive != self.live { self.resetTyping(); self.refreshMenu() }
    }
  }

  // MARK: Main loop

  func tick() {
    let now = Date()
    if now.timeIntervalSince(lastPing) > 15 { ping() }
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
      pendingPrompt = (lastDraft, now, wpm)
      Log.note("send detected (\(lastDraft.count) characters)")
      pasting = false
      typedChars = 0
      typingSeconds = 0
      lastKeyAt = nil
    }
    if draft != lastDraft || !draft.isEmpty { lastDraftAt = now }
    lastDraft = draft
    if draft.isEmpty { pasting = false }

    if now.timeIntervalSince(lastSnapshotAt) >= SNAPSHOT_EVERY {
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
    guard let r = ready else { return }
    if let last = lastSentDraft, last.text == r.text, last.pasting == r.pasting { return }
    if sender.post(["event": "draft", "draft": ["text": r.text, "pasting": r.pasting]], lane: "draft") {
      lastSentDraft = (r.text, r.pasting)
    } else {
      draftQueue.insert(r, at: 0)
    }
  }

  func followPromptAndReply(_ t: Target, now: Date) {
    // 1. Confirm a sent prompt by finding it in the conversation.
    if let p = pendingPrompt {
      if now.timeIntervalSince(p.at) > CONFIRM_WITHIN {
        Log.note("prompt never showed up in the conversation; not sent to Tugboat")
        pendingPrompt = nil
        return
      }
      guard now.timeIntervalSince(lastReplyRead) >= REPLY_READ_EVERY else { return }
      lastReplyRead = now
      let marker = String(squash(p.text).prefix(30))
      guard !marker.isEmpty, readTail(t.web, marker: marker) != nil else { return }
      if replyPrompt != nil { finishReply() }
      pendingPrompt = nil
      let f = filter.scrub(p.text)
      var body: [String: Any] = ["event": "prompt", "source": source.rawValue, "prompt": f.hold ? "" : f.text, "held": f.hold]
      if let w = p.wpm, w > 5, w < 220 { body["wpm"] = w; body["wpm_source"] = "keystrokes" }
      sender.post(body) { r in Log.note("prompt sent to Tugboat: \(r?["ok"] != nil ? "ok" : "no answer") \(r?["error"] as? String ?? "")") }
      replyPrompt = p.text
      replyText = ""
      replyModel = nil
      replyChangedAt = now
      replyStartedAt = now
      replyQueue.removeAll()
      return
    }
    // 2. Follow Claude's reply as it's written.
    guard let prompt = replyPrompt, now.timeIntervalSince(lastReplyRead) >= REPLY_READ_EVERY else { return }
    lastReplyRead = now
    let marker = String(squash(prompt).prefix(30))
    guard let texts = readTail(t.web, marker: marker) else { return }
    let r = extractReply(texts, prompt: prompt)
    if let m = r.model { replyModel = m }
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
    if (!replyText.isEmpty && quietFor >= max(REPLY_DONE_AFTER, DELAY)) || now.timeIntervalSince(replyStartedAt) > 600 {
      finishReply()
      return
    }
    guard now.timeIntervalSince(lastReplySent) >= REPLY_SEND_EVERY else { return }
    var ready: (at: Date, text: String)?
    while let first = replyQueue.first, now.timeIntervalSince(first.at) >= DELAY { ready = replyQueue.removeFirst() }
    guard let r = ready, !r.text.isEmpty else { return }
    var body: [String: Any] = ["event": "response", "partial": true, "response": filter.live(r.text)]
    if let m = replyModel { body["model"] = m }
    if sender.post(body, lane: "reply") { lastReplySent = now } else { replyQueue.insert(r, at: 0) }
  }

  func finishReply() {
    guard replyPrompt != nil else { return }
    replyPrompt = nil
    replyQueue.removeAll()
    activityQueue.removeAll()
    lastActivity = ""
    if !lastSentActivity.isEmpty {
      lastSentActivity = ""
      sender.post(["event": "activity", "activity": ""])
    }
    guard !replyText.isEmpty else { Log.note("reply finished empty: nothing read after the prompt"); return }
    let f = filter.scrub(replyText)
    var body: [String: Any] = ["event": "response", "response": f.hold ? "Reply hidden by the privacy filter." : f.text]
    if let m = replyModel { body["model"] = m }
    sender.post(body) { r in Log.note("final reply sent (\(self.replyText.count) characters): \(r?["ok"] != nil ? "ok" : "no answer")") }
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
    if sender.cfg == nil { state = "Not set up: run the Tugboat setup command first"; badge = "!" }
    else if !trusted { state = "Needs Accessibility permission"; badge = "!" }
    else if !live { state = "Not live: press Go live on the Tugboat site"; badge = "" }
    else if paused { state = "Live, but paused here"; badge = "PAUSED" }
    else if dark { state = "Live and DARK: typing hidden"; badge = "DARK" }
    else { state = "Live: typing and replies stream as you work"; badge = "LIVE" }

    if let b = status.button {
      b.image = NSImage(systemSymbolName: "ferry", accessibilityDescription: "Tugboat")
      b.imagePosition = .imageLeading
      b.title = badge.isEmpty ? "" : " " + badge
    }
    let m = NSMenu()
    let s = NSMenuItem(title: state, action: nil, keyEquivalent: "")
    s.isEnabled = false
    m.addItem(s)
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
