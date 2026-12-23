import Foundation

public enum WindowPreferences {
    public static let minOpacity: Double = 0.2
    public static let maxOpacity: Double = 1.0
    public static let defaultOpacity: Double = 1.0

    public static let opacityKey = "windowOpacity"
    public static let pinnedKey = "windowAlwaysOnTop"

    public static func clampOpacity(_ value: Double) -> Double {
        guard value.isFinite else { return defaultOpacity }
        return min(max(value, minOpacity), maxOpacity)
    }

    public static func loadOpacity(from defaults: UserDefaults = .standard) -> Double {
        guard defaults.object(forKey: opacityKey) != nil else { return defaultOpacity }
        return clampOpacity(defaults.double(forKey: opacityKey))
    }

    @discardableResult
    public static func saveOpacity(_ value: Double, to defaults: UserDefaults = .standard) -> Double {
        let clamped = clampOpacity(value)
        defaults.set(clamped, forKey: opacityKey)
        return clamped
    }

    public static func loadPinned(from defaults: UserDefaults = .standard) -> Bool {
        guard defaults.object(forKey: pinnedKey) != nil else { return true }
        return defaults.bool(forKey: pinnedKey)
    }

    public static func savePinned(_ pinned: Bool, to defaults: UserDefaults = .standard) {
        defaults.set(pinned, forKey: pinnedKey)
    }
}
