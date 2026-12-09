import AppKit

// Listen along: talks to the Spotify app on this Mac with AppleScript (macOS asks once:
// "Tugboat Helper wants to control Spotify"). No Spotify account login, no web API.
//
// Builder: while you're live, tells Tugboat what you're playing and where you are in it.
// Viewer: while you're watching a stream on the site, plays the same song at the same spot.

struct NowPlaying {
  var track: String
  var name: String
  var artist: String
  var playing: Bool
  var position: Double // seconds
  var duration: Double // seconds
}

enum Spotify {
  static let bundleId = "com.spotify.client"
  /// True once macOS has said no to controlling Spotify (Settings → Privacy & Security → Automation).
  static var denied = false
  private static var lastError = 0

  static var running: Bool {
    NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == bundleId }
  }

  /// Only ever Spotify's own track and episode IDs go into a script.
  static func safeTrack(_ s: String) -> Bool {
    s.range(of: #"^spotify:(track|episode):[A-Za-z0-9]{10,40}$"#, options: .regularExpression) != nil
  }

  @discardableResult
  private static func run(_ src: String) -> NSAppleEventDescriptor? {
    var err: NSDictionary?
    guard let script = NSAppleScript(source: src) else { return nil }
    let r = script.executeAndReturnError(&err)
    if let e = err {
      let n = (e[NSAppleScript.errorNumber] as? Int) ?? 0
      if n == -1743 { denied = true }
      if n != lastError { Log.note("spotify script error \(n)"); lastError = n }
      return nil
    }
    denied = false
    lastError = 0
    return r
  }

  /// What this Mac's Spotify is doing, without opening Spotify if it's closed.
  static func now() -> NowPlaying? {
    guard running else { return nil }
    let src = """
    tell application id "com.spotify.client"
      set s to player state as string
      if s is "stopped" then return {"stopped"}
      set t to current track
      return {s, id of t, name of t, artist of t, player position, (duration of t) / 1000}
    end tell
    """
    guard let r = run(src), r.numberOfItems >= 6,
          let state = r.atIndex(1)?.stringValue,
          let id = r.atIndex(2)?.stringValue else { return nil }
    return NowPlaying(
      track: id,
      name: r.atIndex(3)?.stringValue ?? "",
      artist: r.atIndex(4)?.stringValue ?? "",
      playing: state == "playing",
      position: r.atIndex(5)?.doubleValue ?? 0,
      duration: r.atIndex(6)?.doubleValue ?? 0
    )
  }

  static func play(_ track: String, at seconds: Double) {
    guard safeTrack(track) else { return }
    let pos = String(format: "%.1f", max(0, seconds))
    run("""
    tell application id "com.spotify.client"
      play track "\(track)"
      delay 0.4
      set player position to \(pos)
    end tell
    """)
  }

  static func seek(_ seconds: Double) {
    run("tell application id \"com.spotify.client\" to set player position to \(String(format: "%.1f", max(0, seconds)))")
  }

  static func resume() { run("tell application id \"com.spotify.client\" to play") }
  static func pause() { run("tell application id \"com.spotify.client\" to pause") }
}

/// Builder side: report changes, plus a heartbeat so viewers stay in step.
final class MusicShare {
  private var last: NowPlaying?
  private var lastSent = Date.distantPast
  private var sentNothing = false

  /// Returns the body to send, or nil if nothing changed enough to be worth sending.
  func update() -> [String: Any]? {
    guard let np = Spotify.now(), Spotify.safeTrack(np.track) else {
      if sentNothing { return nil }
      sentNothing = true
      last = nil
      return ["event": "music", "music": NSNull()]
    }
    sentNothing = false
    let since = Date().timeIntervalSince(lastSent)
    var changed = true
    if let l = last, l.track == np.track, l.playing == np.playing {
      let expected = l.position + (l.playing ? since : 0)
      changed = abs(expected - np.position) > 3 // a seek
    }
    guard changed || since > 20 else { return nil }
    last = np
    lastSent = Date()
    return ["event": "music", "music": [
      "track": np.track, "name": np.name, "artist": np.artist,
      "playing": np.playing, "position": np.position, "duration": np.duration,
    ]]
  }

  func reset() { last = nil; lastSent = .distantPast; sentNothing = false }
}

/// Viewer side: follow the builder, but step aside if you take over your own Spotify.
final class MusicFollow {
  private(set) var following: String? // builder's name while we're following
  private var applied: (track: String, playing: Bool)?
  private var steppedAsideFor: String?

  var status: String? {
    guard let f = following else { return nil }
    return steppedAsideFor == nil ? "♪ Listening along with \(f)" : "♪ You took over Spotify; back with \(f) at their next song"
  }

  func stop() { following = nil; applied = nil; steppedAsideFor = nil }

  func apply(_ r: [String: Any], sentAt: Date) {
    guard r["session_id"] as? String != nil, let track = r["track"] as? String, Spotify.safeTrack(track) else {
      stop()
      return
    }
    following = (r["builder"] as? String) ?? "the builder"
    let playing = (r["playing"] as? Bool) ?? false
    let age = ((r["age_ms"] as? Double) ?? 0) / 1000 + Date().timeIntervalSince(sentAt) / 2
    let target = ((r["position"] as? Double) ?? 0) + (playing ? age : 0)

    if steppedAsideFor == track { return }
    steppedAsideFor = nil
    let mine = Spotify.now()

    // You changed the song or paused it yourself since we last set it: stop steering until their next song.
    if let a = applied, a.track == track, a.playing == playing, let m = mine, m.track != a.track || m.playing != a.playing {
      steppedAsideFor = track
      applied = nil
      return
    }

    if !playing {
      if mine?.playing == true { Spotify.pause() }
    } else if mine == nil || mine!.track != track {
      Spotify.play(track, at: target)
    } else {
      if !mine!.playing { Spotify.resume() }
      if abs(mine!.position - target) > 3 { Spotify.seek(target) }
    }
    applied = (track, playing)
  }
}
