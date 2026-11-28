import CoreHaptics
import UIKit
import TuckawayCore

/// Material-aware haptics. Level 0 = off, 1 = light, 2 = full.
@MainActor
final class HapticsService {
    private var engine: CHHapticEngine?
    private let supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    private let fallback = UIImpactFeedbackGenerator(style: .soft)
    var level = 2

    func start() {
        guard supportsHaptics, engine == nil else { return }
        engine = try? CHHapticEngine()
        engine?.isAutoShutdownEnabled = true
        engine?.resetHandler = { [weak self] in
            Task { @MainActor in try? self?.engine?.start() }
        }
        try? engine?.start()
    }

    private var scale: Float { level == 0 ? 0 : (level == 1 ? 0.55 : 1.0) }

    private func transient(_ intensity: Float, _ sharpness: Float, at time: TimeInterval = 0) -> CHHapticEvent {
        CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity * scale),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness),
        ], relativeTime: time)
    }

    private func play(_ events: [CHHapticEvent]) {
        guard level > 0 else { return }
        guard supportsHaptics, let engine else {
            fallback.impactOccurred(intensity: CGFloat(scale) * 0.7)
            return
        }
        do {
            let player = try engine.makePlayer(with: CHHapticPattern(events: events, parameters: []))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            try? engine.start()
        }
    }

    /// Crisp for glass/metal/ceramic, soft for fabric/food, woody in between.
    func pick(kind: String) {
        let family = Catalog.shared.material(Catalog.shared.kind(kind)?.material ?? "")?.sound ?? "soft"
        switch family {
        case "glass", "metal", "ceramic": play([transient(0.55, 0.9)])
        case "wood", "plastic": play([transient(0.6, 0.55)])
        case "fabric", "soft", "paper", "packaging": play([transient(0.4, 0.15)])
        default: play([transient(0.5, 0.4)])
        }
    }

    func place() { play([transient(0.7, 0.35)]) }
    func tray() { play([transient(0.45, 0.6)]) }
    func refuse() { play([transient(0.6, 0.2), transient(0.4, 0.2, at: 0.09)]) }
    func complete() { play([transient(0.6, 0.5), transient(0.8, 0.7, at: 0.08), transient(1.0, 0.9, at: 0.16)]) }
    func open() { play([transient(0.5, 0.3), transient(0.35, 0.2, at: 0.12)]) }
    func wipe() { play((0..<4).map { transient(0.3, 0.8, at: Double($0) * 0.05) }) }
    func win() { play((0..<6).map { transient(0.4 + Float($0) * 0.1, 0.6, at: Double($0) * 0.09) }) }
    func lose() { play([transient(0.5, 0.1), transient(0.3, 0.1, at: 0.2)]) }
    func select() { play([transient(0.35, 0.7)]) }
}
