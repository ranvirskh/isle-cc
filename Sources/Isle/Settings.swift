import AppKit
import Combine
import IsleCore
import ServiceManagement

/// Typed, observable wrapper over UserDefaults. Every value has its default registered in SettingsKey.defaults.
final class Settings: ObservableObject {
    static let shared = Settings()
    private let d = UserDefaults.standard

    private init() {
        d.register(defaults: SettingsKey.defaults)
        applyMotion()
    }

    func applyMotion() {
        Motion.speed = animationSpeed
        Motion.preset = animationPreset
        Motion.animationsEnabled = animationsEnabled
        Motion.disabledCategories = animationsOff
    }

    private func set(_ value: Any?, _ key: String) {
        objectWillChange.send()
        d.set(value, forKey: key)
        applyMotion()
        NotificationCenter.default.post(name: .settingsChanged, object: key)
    }

    var mediaSource: MediaSourceSetting {
        get { MediaSourceSetting(rawValue: d.string(forKey: SettingsKey.mediaSource) ?? "") ?? .system }
        set { set(newValue.rawValue, SettingsKey.mediaSource) }
    }
    var lyricsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.lyricsEnabled) }
        set { set(newValue, SettingsKey.lyricsEnabled) }
    }
    var lockScreenEnabled: Bool {
        get { d.bool(forKey: SettingsKey.lockScreenEnabled) }
        set { set(newValue, SettingsKey.lockScreenEnabled) }
    }
    var lockScreenLyrics: Bool {
        get { d.bool(forKey: SettingsKey.lockScreenLyrics) }
        set { set(newValue, SettingsKey.lockScreenLyrics) }
    }
    var expandTrigger: ExpandTrigger {
        get { ExpandTrigger(rawValue: d.string(forKey: SettingsKey.expandTrigger) ?? "") ?? .hover }
        set { set(newValue.rawValue, SettingsKey.expandTrigger) }
    }
    var hoverDelay: Double {
        get { d.double(forKey: SettingsKey.hoverDelay) }
        set { set(newValue, SettingsKey.hoverDelay) }
    }
    var showCalendar: Bool {
        get { d.bool(forKey: SettingsKey.showCalendar) }
        set { set(newValue, SettingsKey.showCalendar) }
    }
    var hiddenCalendarIDs: Set<String> {
        get { Set(d.stringArray(forKey: SettingsKey.hiddenCalendarIDs) ?? []) }
        set { set(Array(newValue).sorted(), SettingsKey.hiddenCalendarIDs) }
    }
    var popupBluetooth: Bool {
        get { d.bool(forKey: SettingsKey.popupBluetooth) }
        set { set(newValue, SettingsKey.popupBluetooth) }
    }
    var popupPower: Bool {
        get { d.bool(forKey: SettingsKey.popupPower) }
        set { set(newValue, SettingsKey.popupPower) }
    }
    var popupExternal: Bool {
        get { d.bool(forKey: SettingsKey.popupExternal) }
        set { set(newValue, SettingsKey.popupExternal) }
    }
    var batteryInHeader: Bool {
        get { d.bool(forKey: SettingsKey.batteryInHeader) }
        set { set(newValue, SettingsKey.batteryInHeader) }
    }
    var displayChoice: String {
        get { d.string(forKey: SettingsKey.displayChoice) ?? "cursor" }
        set { set(newValue, SettingsKey.displayChoice) }
    }
    var animationSpeed: Double {
        get { min(2, max(0.5, d.double(forKey: SettingsKey.animationSpeed))) }
        set { set(newValue, SettingsKey.animationSpeed) }
    }
    var shelfAutoClearDays: Int {
        get { d.integer(forKey: SettingsKey.shelfAutoClearDays) }
        set { set(newValue, SettingsKey.shelfAutoClearDays) }
    }
    var agentsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.agentsEnabled) }
        set { set(newValue, SettingsKey.agentsEnabled) }
    }
    var agentsHidden: Set<AgentKind> {
        get { Set((d.stringArray(forKey: SettingsKey.agentsHidden) ?? []).compactMap(AgentKind.init(rawValue:))) }
        set { set(newValue.map(\.rawValue).sorted(), SettingsKey.agentsHidden) }
    }
    var agentNoticeEnabled: Bool {
        get { d.bool(forKey: SettingsKey.agentNoticeEnabled) }
        set { set(newValue, SettingsKey.agentNoticeEnabled) }
    }
    var agentNoticeMinutes: Double {
        get { max(0.5, d.double(forKey: SettingsKey.agentNoticeMinutes)) }
        set { set(newValue, SettingsKey.agentNoticeMinutes) }
    }
    var claudeUsage: Bool {
        get { d.bool(forKey: SettingsKey.claudeUsage) }
        set { set(newValue, SettingsKey.claudeUsage) }
    }
    var agentHeaderChip: Bool {
        get { d.bool(forKey: SettingsKey.agentHeaderChip) }
        set { set(newValue, SettingsKey.agentHeaderChip) }
    }
    var animationPreset: Motion.Preset {
        get { Motion.Preset(rawValue: d.string(forKey: SettingsKey.animationPreset) ?? "") ?? .smooth }
        set { set(newValue.rawValue, SettingsKey.animationPreset) }
    }
    var animationsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.animationsEnabled) }
        set { set(newValue, SettingsKey.animationsEnabled) }
    }
    var animationsOff: Set<Motion.Category> {
        get { Set((d.stringArray(forKey: SettingsKey.animationsOff) ?? []).compactMap(Motion.Category.init(rawValue:))) }
        set { set(newValue.map(\.rawValue).sorted(), SettingsKey.animationsOff) }
    }
    var lockWidgets: Bool {
        get { d.bool(forKey: SettingsKey.lockWidgets) }
        set { set(newValue, SettingsKey.lockWidgets) }
    }
    var lockWidgetWeather: Bool {
        get { d.bool(forKey: SettingsKey.lockWidgetWeather) }
        set { set(newValue, SettingsKey.lockWidgetWeather) }
    }
    var lockWidgetCharging: Bool {
        get { d.bool(forKey: SettingsKey.lockWidgetCharging) }
        set { set(newValue, SettingsKey.lockWidgetCharging) }
    }
    var lockWidgetBluetooth: Bool {
        get { d.bool(forKey: SettingsKey.lockWidgetBluetooth) }
        set { set(newValue, SettingsKey.lockWidgetBluetooth) }
    }
    var weatherEnabled: Bool {
        get { d.bool(forKey: SettingsKey.weatherEnabled) }
        set { set(newValue, SettingsKey.weatherEnabled) }
    }
    var weatherUseLocation: Bool {
        get { d.bool(forKey: SettingsKey.weatherUseLocation) }
        set { set(newValue, SettingsKey.weatherUseLocation) }
    }
    var weatherCity: String {
        get { d.string(forKey: SettingsKey.weatherCity) ?? "" }
        set { set(newValue, SettingsKey.weatherCity) }
    }
    var weatherUnit: TemperatureUnit {
        get { TemperatureUnit(rawValue: d.string(forKey: SettingsKey.weatherUnit) ?? "") ?? .localeDefault() }
        set { set(newValue.rawValue, SettingsKey.weatherUnit) }
    }
    var downloadsIndicator: Bool {
        get { d.bool(forKey: SettingsKey.downloadsIndicator) }
        set { set(newValue, SettingsKey.downloadsIndicator) }
    }
    var theme: IslandTheme {
        get { IslandTheme(rawValue: d.string(forKey: SettingsKey.theme) ?? "") ?? .classic }
        set { set(newValue.rawValue, SettingsKey.theme) }
    }
    /// UUIDs of displays the island is switched off on.
    var hiddenDisplays: Set<String> {
        get { Set((d.string(forKey: SettingsKey.hiddenDisplays) ?? "").split(separator: ",").map(String.init)) }
        set { set(newValue.sorted().joined(separator: ","), SettingsKey.hiddenDisplays) }
    }
    var externalDisplays: Bool {
        get { d.bool(forKey: SettingsKey.externalDisplays) }
        set { set(newValue, SettingsKey.externalDisplays) }
    }
    var hudReplacement: Bool {
        get { d.bool(forKey: SettingsKey.hudReplacement) }
        set { set(newValue, SettingsKey.hudReplacement) }
    }
    var hudStepPercent: Double {
        get { min(HUDStep.percentRange.upperBound, max(HUDStep.percentRange.lowerBound, d.double(forKey: SettingsKey.hudStepPercent))) }
        set { set(newValue, SettingsKey.hudStepPercent) }
    }
    var hudMicrophone: Bool {
        get { d.bool(forKey: SettingsKey.hudMicrophone) }
        set { set(newValue, SettingsKey.hudMicrophone) }
    }
    var parallaxHover: Bool {
        get { d.bool(forKey: SettingsKey.parallaxHover) }
        set { set(newValue, SettingsKey.parallaxHover) }
    }
    var autoUpdateCheck: Bool {
        get { d.bool(forKey: SettingsKey.autoUpdateCheck) }
        set { set(newValue, SettingsKey.autoUpdateCheck) }
    }
    var onboardingDone: Bool {
        get { d.bool(forKey: SettingsKey.onboardingDone) }
        set { set(newValue, SettingsKey.onboardingDone) }
    }
    var scripts: [[String]] {
        get { (d.array(forKey: SettingsKey.scripts) as? [[String]]) ?? [] }
        set { set(newValue, SettingsKey.scripts) }
    }
    var showReminders: Bool {
        get { d.bool(forKey: SettingsKey.showReminders) }
        set { set(newValue, SettingsKey.showReminders) }
    }
    var toolsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.toolsEnabled) }
        set { set(newValue, SettingsKey.toolsEnabled) }
    }
    var clipboardEnabled: Bool {
        get { d.bool(forKey: SettingsKey.clipboardEnabled) }
        set { set(newValue, SettingsKey.clipboardEnabled) }
    }
    var statsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.statsEnabled) }
        set { set(newValue, SettingsKey.statsEnabled) }
    }
    var shortcutsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.shortcutsEnabled) }
        set { set(newValue, SettingsKey.shortcutsEnabled) }
    }
    var calendarTabEnabled: Bool {
        get { d.bool(forKey: SettingsKey.calendarTabEnabled) }
        set { set(newValue, SettingsKey.calendarTabEnabled) }
    }
    var mirrorEnabled: Bool {
        get { d.bool(forKey: SettingsKey.mirrorEnabled) }
        set { set(newValue, SettingsKey.mirrorEnabled) }
    }
    var scriptsEnabled: Bool {
        get { d.bool(forKey: SettingsKey.scriptsEnabled) }
        set { set(newValue, SettingsKey.scriptsEnabled) }
    }
    var shelfEnabled: Bool {
        get { d.bool(forKey: SettingsKey.shelfEnabled) }
        set { set(newValue, SettingsKey.shelfEnabled) }
    }
    var tabOrder: [IslandTab] {
        get { (d.stringArray(forKey: SettingsKey.tabOrder) ?? []).compactMap(IslandTab.init(rawValue:)) }
        set { set(newValue.map(\.rawValue), SettingsKey.tabOrder) }
    }
    var enabledTabs: Set<IslandTab> {
        var s: Set<IslandTab> = [.home]
        if shelfEnabled { s.insert(.shelf) }
        if toolsEnabled { s.insert(.tools) }
        if clipboardEnabled { s.insert(.clipboard) }
        if statsEnabled { s.insert(.stats) }
        if calendarTabEnabled { s.insert(.calendar) }
        if mirrorEnabled { s.insert(.mirror) }
        if scriptsEnabled { s.insert(.scripts) }
        if agentsEnabled { s.insert(.agents) }
        return s
    }
    var visibleTabs: [IslandTab] { IslandTab.visible(enabled: enabledTabs, order: tabOrder) }
    var chargingIndicator: ChargingIndicatorMode {
        get { ChargingIndicatorMode(rawValue: d.string(forKey: SettingsKey.chargingIndicator) ?? "") ?? .whileCharging }
        set { set(newValue.rawValue, SettingsKey.chargingIndicator) }
    }
    var privacyIndicator: Bool {
        get { d.bool(forKey: SettingsKey.privacyIndicator) }
        set { set(newValue, SettingsKey.privacyIndicator) }
    }
    var idlePill: Bool {
        get { d.bool(forKey: SettingsKey.idlePill) }
        set { set(newValue, SettingsKey.idlePill) }
    }
    var liveWings: Bool {
        get { d.bool(forKey: SettingsKey.liveWings) }
        set { set(newValue, SettingsKey.liveWings) }
    }
    var liveActivity: Bool {
        get { d.bool(forKey: SettingsKey.liveActivity) }
        set { set(newValue, SettingsKey.liveActivity) }
    }
    var songBanner: Bool {
        get { d.bool(forKey: SettingsKey.songBanner) }
        set { set(newValue, SettingsKey.songBanner) }
    }
    var lyricsContact: String {
        get { d.string(forKey: SettingsKey.lyricsContact) ?? "" }
        set { set(newValue, SettingsKey.lyricsContact) }
    }

    // Launch at login lives in the system, not in UserDefaults.
    var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            objectWillChange.send()
            do {
                if newValue { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                Log.write("launch at login: \(error.localizedDescription)")
            }
        }
    }
}

extension Notification.Name {
    static let settingsChanged = Notification.Name("IsleSettingsChanged")
}

/// Tiny file + stderr logger. Never receives prompt text or media content beyond what the user sees on the island.
enum Log {
    static let url: URL = {
        let dir = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0].appendingPathComponent("Logs/Isle")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("isle.log")
    }()
    private static let queue = DispatchQueue(label: "isle.log")
    static func write(_ message: String) {
        let line = "\(ISO8601DateFormatter().string(from: Date())) \(message)\n"
        queue.async {
            if let data = line.data(using: .utf8) {
                // Private to the user, and kept small: one older copy is kept when the log passes 1 MB.
                if let size = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int) ?? nil, size > 1_000_000 {
                    let old = url.appendingPathExtension("1")
                    try? FileManager.default.removeItem(at: old)
                    try? FileManager.default.moveItem(at: url, to: old)
                }
                if let h = try? FileHandle(forWritingTo: url) {
                    h.seekToEndOfFile(); h.write(data); try? h.close()
                } else {
                    FileManager.default.createFile(atPath: url.path, contents: data, attributes: [.posixPermissions: 0o600])
                }
            }
        }
    }
}

enum Paths {
    static let support: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Isle")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()
}
