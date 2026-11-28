import AVFoundation
import TuckawayCore

/// Low-latency sound effects (pre-decoded buffers on an AVAudioEngine voice pool) plus
/// crossfading music and ambience loops. Uses the `.ambient` session category so the
/// ring/silent switch is respected and the player's own music keeps playing.
@MainActor
final class AudioService {
    private let engine = AVAudioEngine()
    private var voices: [AVAudioPlayerNode] = []
    private var nextVoice = 0
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var music: AVAudioPlayer?
    private var ambience: AVAudioPlayer?
    private var started = false
    private var lastPlayed: [String: CFTimeInterval] = [:]

    var effectsVolume: Float = 0.8 { didSet { engine.mainMixerNode.outputVolume = silent ? 0 : effectsVolume } }
    var musicVolume: Float = 0.6 { didSet { music?.volume = silent ? 0 : musicVolume } }
    var silent = false {
        didSet {
            engine.mainMixerNode.outputVolume = silent ? 0 : effectsVolume
            music?.volume = silent ? 0 : musicVolume
            ambience?.volume = silent || !ambienceOn ? 0 : 0.35 * musicVolume
        }
    }
    var ambienceOn = true { didSet { ambience?.volume = silent || !ambienceOn ? 0 : 0.35 * musicVolume } }

    static let effectNames: [String] = {
        var n = ["tray_in", "tray_out", "container_complete", "container_arrive", "drawer_open", "cabinet_open", "box_open",
                 "wipe", "scrub", "sparkle", "win", "lose", "tap", "coin", "star", "undo", "hint", "refuse", "magnet",
                 "extra_slot", "level_up"]
        for m in ["glass", "metal", "plastic", "wood", "ceramic", "fabric", "paper", "packaging", "rubber", "soft"] {
            n += ["pick_\(m)_1", "pick_\(m)_2", "place_\(m)"]
        }
        return n
    }()

    func start() {
        guard !started else { return }
        started = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        for name in Self.effectNames {
            guard let url = Bundle.main.url(forResource: name, withExtension: "caf"),
                  let file = try? AVAudioFile(forReading: url),
                  let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)) else { continue }
            try? file.read(into: buffer)
            buffers[name] = buffer
        }
        let format = buffers.values.first?.format
        for _ in 0..<12 {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            voices.append(node)
        }
        engine.mainMixerNode.outputVolume = silent ? 0 : effectsVolume
        try? engine.start()
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.restartIfNeeded() }
        }
    }

    func restartIfNeeded() {
        if !engine.isRunning { try? engine.start() }
    }

    /// Plays an effect. `pitch` varies playback slightly so repeated sounds never feel robotic.
    func play(_ name: String, volume: Float = 1.0) {
        guard started, !silent, let buffer = buffers[name] else { return }
        let now = CACurrentMediaTime()
        if let last = lastPlayed[name], now - last < 0.035 { return } // avoid phasing when many fire at once
        lastPlayed[name] = now
        restartIfNeeded()
        let node = voices[nextVoice]
        nextVoice = (nextVoice + 1) % voices.count
        node.stop()
        node.volume = volume
        node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        node.play()
    }

    /// Material-specific pick-up sound (two variations alternate).
    func pick(kind: String) {
        let family = Catalog.shared.material(Catalog.shared.kind(kind)?.material ?? "")?.sound ?? "soft"
        play("pick_\(family)_\(Int.random(in: 1...2))", volume: 0.9)
    }

    func place(kind: String) {
        let family = Catalog.shared.material(Catalog.shared.kind(kind)?.material ?? "")?.sound ?? "soft"
        play("place_\(family)", volume: 0.8)
    }

    func playMusic(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a") else { return }
        if music?.url == url { return }
        let old = music
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.numberOfLoops = -1
        player?.volume = 0
        player?.play()
        player?.setVolume(silent ? 0 : musicVolume, fadeDuration: 1.5)
        old?.setVolume(0, fadeDuration: 1.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { old?.stop() }
        music = player
    }

    func playAmbience(_ name: String?) {
        ambience?.setVolume(0, fadeDuration: 1.0)
        let old = ambience
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { old?.stop() }
        ambience = nil
        guard let name, let url = Bundle.main.url(forResource: name, withExtension: "m4a"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return }
        player.numberOfLoops = -1
        player.volume = 0
        player.play()
        player.setVolume(silent || !ambienceOn ? 0 : 0.35 * musicVolume, fadeDuration: 2.0)
        ambience = player
    }

    /// Picks a music loop by local time of day.
    static func musicForNow(_ date: Date = Date()) -> String {
        let h = Calendar.current.component(.hour, from: date)
        return h < 12 ? "music_morning" : (h < 18 ? "music_afternoon" : "music_evening")
    }

    static func ambience(for environment: String) -> String? {
        switch environment {
        case "camping_cabin", "holiday_room", "vacation_home", "library": return "ambience_fireplace"
        case "cozy_bedroom", "coffee_shop", "music_studio", "art_studio": return "ambience_rain"
        default: return nil
        }
    }
}
