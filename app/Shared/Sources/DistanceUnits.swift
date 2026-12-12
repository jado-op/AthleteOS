import Foundation

/// Distances, paces and speeds in the athlete's units (Foundation-only, so the
/// engine and the twin can use it too). One choice for the whole app: miles
/// when weights are in pounds (Me → kg / lb, `WeightUnit`, same storage key);
/// `Measure` in DesignSystem.swift reads the same choice for lengths.
/// Stored values always stay metric (km); only what is shown or typed changes.
public enum DistanceUnits {
    /// `WeightUnit.storageKey`: the athlete's kg / lb choice.
    public static let storageKey = "weightUnit"
    public static let kmPerMile = 1.609344

    /// The app's choice: miles with pounds; without a choice, the phone's region (US = imperial).
    public static var imperial: Bool {
        if let raw = UserDefaults.standard.string(forKey: storageKey) { return raw == "lb" }
        return Locale.current.measurementSystem == .us
    }

    /// "km" / "mi".
    public static func unit(imperial: Bool = DistanceUnits.imperial) -> String { imperial ? "mi" : "km" }

    /// A stored distance in the shown unit.
    public static func value(km: Double, imperial: Bool = DistanceUnits.imperial) -> Double {
        imperial ? km / kmPerMile : km
    }

    /// What the athlete typed (in their unit), back to km.
    public static func km(fromTyped value: Double, imperial: Bool = DistanceUnits.imperial) -> Double {
        imperial ? value * kmPerMile : value
    }

    /// The number alone: one decimal under 10, whole above ("5.2", "24").
    public static func number(km: Double, imperial: Bool = DistanceUnits.imperial) -> String {
        let shown = value(km: km, imperial: imperial)
        return shown < 10 ? String(format: "%.1f", shown) : "\(Int(max(-1e9, min(1e9, shown.rounded()))))"
    }

    /// "5.2 km" / "3.2 mi".
    public static func amount(km: Double, imperial: Bool = DistanceUnits.imperial) -> String {
        "\(number(km: km, imperial: imperial)) \(unit(imperial: imperial))"
    }

    /// "5:30 min per km" / "8:51 min per mi"; nil when there's no sensible pace.
    public static func pace(km: Double, minutes: Int, imperial: Bool = DistanceUnits.imperial) -> String? {
        let shown = value(km: km, imperial: imperial)
        guard shown > 0, minutes > 0 else { return nil }
        let raw = (Double(minutes) * 60 / shown).rounded()
        guard raw.isFinite, raw < 60 * 60 else { return nil }
        let seconds = Int(raw)
        return tr("\(seconds / 60):\(String(format: "%02d", seconds % 60)) min per \(unit(imperial: imperial))")
    }

    /// "24 km/h" / "15 mph"; nil without a distance or time.
    public static func speed(km: Double, minutes: Int, imperial: Bool = DistanceUnits.imperial) -> String? {
        let shown = value(km: km, imperial: imperial)
        guard shown > 0, minutes > 0 else { return nil }
        return "\(Int(max(-1e9, min(1e9, (shown / (Double(minutes) / 60)).rounded())))) \(imperial ? "mph" : "km/h")"
    }
}
