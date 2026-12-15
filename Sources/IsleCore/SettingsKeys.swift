import Foundation

/// UserDefaults keys and their defaults, in one place.
public enum SettingsKey {
    public static let mediaSource = "mediaSource"                 // MediaSourceSetting, default system
    public static let lyricsEnabled = "lyricsEnabled"             // default false (opt-in)
    public static let lockScreenEnabled = "lockScreenEnabled"     // default false
    public static let lockScreenLyrics = "lockScreenLyrics"       // default true (only matters when both above are on)
    public static let expandTrigger = "expandTrigger"             // ExpandTrigger, default hover
    public static let hoverDelay = "hoverDelay"                   // seconds
    public static let showCalendar = "showCalendar"               // default true
    public static let hiddenCalendarIDs = "hiddenCalendarIDs"     // [String]
    public static let popupBluetooth = "popupBluetooth"           // default true
    public static let popupPower = "popupPower"                   // default true
    public static let popupExternal = "popupExternal"             // pop-ups from Glance 2 / KwikBattery, default true
    public static let batteryInHeader = "batteryInHeader"         // default true
    public static let displayChoice = "displayChoice"             // "cursor", "main", or a display UUID
    public static let animationSpeed = "animationSpeed"           // 0.5 ... 2.0, default 1
    public static let shelfAutoClearDays = "shelfAutoClearDays"   // 0 = never
    public static let agentsEnabled = "agentsEnabled"             // default false
    public static let agentsHidden = "agentsHidden"               // [AgentKind.rawValue] switched off
    public static let agentNoticeEnabled = "agentNoticeEnabled"   // default true
    public static let agentNoticeMinutes = "agentNoticeMinutes"   // default 1
    public static let claudeUsage = "claudeUsage"                 // fetch Claude plan usage from Anthropic, default true
    public static let agentHeaderChip = "agentHeaderChip"         // default false
    public static let animationPreset = "animationPreset"         // Motion.Preset, default smooth
    public static let animationsEnabled = "animationsEnabled"     // master switch, default true
    public static let animationsOff = "animationsOff"             // [Motion.Category.rawValue] switched off
    public static let lockWidgets = "lockWidgets"                 // status widgets on the lock screen, default false
    public static let lockWidgetWeather = "lockWidgetWeather"
    public static let lockWidgetCharging = "lockWidgetCharging"
    public static let lockWidgetBluetooth = "lockWidgetBluetooth"
    public static let weatherEnabled = "weatherEnabled"           // opt-in, default false
    public static let weatherCity = "weatherCity"
    public static let weatherUseLocation = "weatherUseLocation"   // use this Mac's location (default true)
    public static let weatherLastLat = "weatherLastLat"           // last known coordinates, kept as a fallback
    public static let weatherLastLon = "weatherLastLon"
    public static let weatherLastName = "weatherLastName"
    public static let weatherUnit = "weatherUnit"                 // TemperatureUnit, default by locale
    public static let downloadsIndicator = "downloadsIndicator"   // watch ~/Downloads for browser downloads, default true
    public static let theme = "theme"                             // IslandTheme, default classic
    public static let chargingIndicator = "chargingIndicator"     // ChargingIndicatorMode, default whileCharging
    public static let privacyIndicator = "privacyIndicator"       // mic / camera / screen recording dots, default true
    public static let liveWings = "liveWings"                     // widen the notch for live items (cover, charging, ...), default false
    public static let idlePill = "idlePill"                       // draw the pill while idle on displays without a notch, default false
    public static let liveActivity = "liveActivity"               // cover + equalizer beside the notch while playing, default true
    public static let songBanner = "songBanner"                   // default true
    public static let hiddenDisplays = "hiddenDisplays"           // comma-separated display UUIDs the island is hidden on
    public static let externalDisplays = "externalDisplays"       // show the island on external displays, default false
    public static let hudReplacement = "hudReplacement"           // keyboard backlight indicator in the island (needs Accessibility), default false
    public static let hudStepPercent = "hudStepPercent"           // percentage points per keyboard backlight key press, default 6
    public static let calendarTabEnabled = "calendarTabEnabled"   // Calendar tab (month grid and day agenda), default false
    public static let mirrorEnabled = "mirrorEnabled"             // Mirror (camera) tab, default false
    public static let scriptsEnabled = "scriptsEnabled"           // Scripts tab, default false
    public static let shelfEnabled = "shelfEnabled"               // Shelf & AirDrop tab, default true
    public static let tabOrder = "tabOrder"                       // [IslandTab.rawValue], empty = built-in order
    public static let scripts = "scripts"                         // [[name, command]] saved shell commands
    public static let hudMicrophone = "hudMicrophone"             // show the microphone level when it changes, default true
    public static let parallaxHover = "parallaxHover"             // content shifts slightly with the cursor, default false
    public static let autoUpdateCheck = "autoUpdateCheck"         // ask GitHub for a newer release once a day, default false
    public static let onboardingDone = "onboardingDone"           // first-run welcome shown
    public static let showReminders = "showReminders"             // open reminders on the Home tab (asks for Reminders access), default true
    public static let toolsEnabled = "toolsEnabled"               // Tools tab (Keep Awake), default false
    public static let clipboardEnabled = "clipboardEnabled"       // Clipboard tab, memory only, default false
    public static let statsEnabled = "statsEnabled"               // System tab (CPU, memory, network, disk), default false
    public static let shortcutsEnabled = "shortcutsEnabled"       // global hotkeys, default false
    public static let lyricsContact = "lyricsContact"             // optional contact appended to the User-Agent

    public static let defaults: [String: Any] = [
        mediaSource: MediaSourceSetting.system.rawValue,
        lyricsEnabled: false,
        lockScreenEnabled: false,
        lockScreenLyrics: true,
        expandTrigger: ExpandTrigger.hover.rawValue,
        hoverDelay: Motion.hoverExpandDelayDefault,
        showCalendar: true,
        hiddenCalendarIDs: [String](),
        popupBluetooth: true,
        popupPower: true,
        popupExternal: true,
        batteryInHeader: true,
        displayChoice: "cursor",
        animationSpeed: 1.0,
        shelfAutoClearDays: 0,
        agentsEnabled: false,
        agentsHidden: [String](),
        agentNoticeEnabled: true,
        agentNoticeMinutes: 1.0,
        claudeUsage: true,
        agentHeaderChip: false,
        animationPreset: Motion.Preset.smooth.rawValue,
        animationsEnabled: true,
        animationsOff: [String](),
        lockWidgets: false,
        lockWidgetWeather: true,
        lockWidgetCharging: true,
        lockWidgetBluetooth: true,
        weatherEnabled: false,
        weatherCity: "",
        weatherUseLocation: true,
        weatherUnit: TemperatureUnit.localeDefault().rawValue,
        downloadsIndicator: true,
        theme: IslandTheme.classic.rawValue,
        chargingIndicator: ChargingIndicatorMode.brief.rawValue,
        privacyIndicator: true,
        liveWings: false,
        idlePill: false,
        liveActivity: true,
        songBanner: true,
        externalDisplays: false,
        hiddenDisplays: "",
        hudReplacement: false,
        hudStepPercent: HUDStep.defaultPercent,
        calendarTabEnabled: false,
        mirrorEnabled: false,
        scriptsEnabled: false,
        shelfEnabled: true,
        tabOrder: [String](),
        scripts: [[String]](),
        hudMicrophone: true,
        parallaxHover: false,
        autoUpdateCheck: false,
        onboardingDone: false,
        showReminders: true,
        toolsEnabled: false,
        clipboardEnabled: false,
        statsEnabled: false,
        shortcutsEnabled: false,
        lyricsContact: "",
    ]
}

public enum IsleInfo {
    public static let version = "1.4.0"
    public static let bundleID = "local.isle.app"

    /// LRCLIB requires clients to identify themselves: name, version, and a homepage or contact.
    public static func lyricsUserAgent(contact: String) -> String {
        let trimmed = contact.trimmingCharacters(in: .whitespacesAndNewlines)
        let detail = trimmed.isEmpty ? "personal macOS notch utility; no public homepage" : trimmed
        return "Isle v\(version) (\(detail))"
    }

    public static let lyricsDisclosure =
        "When on, Isle sends the current song's title, artist, album, and duration to LRCLIB (lrclib.net) to find lyrics. "
        + "Audio is never sent. Nothing is sent while this is off."
}
