import AppKit
import Combine
import IsleCore

/// Everything the island views read. Controllers write it; views never mutate state machines directly.
@MainActor
final class IslandModel: ObservableObject {
    @Published var phase: IslandStateMachine.Phase = .collapsed {
        // The battery card is part of the open island: it goes whenever the island does, however the island closes.
        didSet { if phase != .expanded { showBatterySummary = false; showGlanceCard = false } }
    }
    /// The Glance 2 card (state, Unlock, recent scans) drawn inside the open island from the header's Glance chip.
    @Published var showGlanceCard = false
    /// The brief KwikBattery card (level, time left, power flow) drawn inside the open island from the header's battery chip.
    @Published var showBatterySummary = false
    @Published var tab: IslandTab = .home
    /// Cursor position over the open island, -1...1 on each axis (0 when parallax is off).
    @Published var parallax = CGSize.zero
    /// Tabs shown in the header, in the user's order. Controllers refresh it when settings change.
    @Published var visibleTabs: [IslandTab] = [.home, .shelf]
    @Published var screen: ScreenInfo
    @Published var popup: PopupItem?
    /// A drag from another app is heading for the notch: show the AirDrop / Shelf drop targets.
    @Published var externalDrag = false
    /// Latest keyboard backlight / microphone level shown by the HUD pop-up.
    @Published var hud = HUDState(kind: .keyboard, level: 0)
    /// Drives the content fade, which trails the shape on the way in and leads it on the way out.
    @Published var contentVisible = false
    /// Music is playing: the collapsed island widens to show the cover (left) and an equalizer (right).
    @Published var liveActive = false
    @Published var mediaLive = false
    @Published var privacy = PrivacyState()
    @Published var privacyLive = false
    /// How far the collapsed island extends past each side of the notch.
    var liveSide: CGFloat {
        LiveLayout.side(mediaLive: mediaLive, privacyIcons: privacyLive ? privacy.active.count : 0, chargingLive: chargingLive, downloadLive: downloadLive, usageLive: usagePercent != nil || geminiTokens != nil, usageAlert: usageAlert != nil)
    }
    /// Highest current Claude usage percentage, set only from the warning level up so the notch stays quiet otherwise.
    @Published var usagePercent: Double?
    /// 5-hour usage at 90% or more: percentage and time left move to the left of the notch.
    /// Gemini CLI tokens used today, shown while it runs in the terminal in front (Gemini reports no limit to show a percentage).
    @Published var geminiTokens: Int?
    @Published var usageAlert: ClaudeUsage.Alert?
    /// When the 5-hour window resets; the notch readout shows the hours left until then.
    @Published var usageResetsAt: Date?
    @Published var chargingLive = false
    @Published var download: DownloadSummary?
    var downloadLive: Bool { download != nil }
    @Published var battery = BatteryState(percent: nil, isCharging: false, onAC: false, hasBattery: false)

    init(screen: ScreenInfo) { self.screen = screen }

    /// Extra height the collapsed island hangs below the notch while it shows live content, so the wings feel less thin.
    /// Concave top corners on the collapsed island while it is wider than the notch, so it blends into the menu bar edge.
    var liveFlare: CGFloat { 7 }

    var liveThickness: CGFloat { screen.hasNotch ? 1 : 0 }

    var collapsedSize: CGSize { NotchGeometry.collapsedSize(screen) }

    @Published var theme: IslandTheme = .classic

    func expandedSize(for tab: IslandTab) -> CGSize {
        theme.adjust(NotchGeometry.expandedSize(screen, tab: visibleTabs.contains(tab) ? tab : .home))
    }

    var showingDropTargets: Bool { externalDrag && phase == .expanded }

    /// The collapsed island including its live wings, independent of the current phase.
    var collapsedLiveSize: CGSize {
        guard liveActive else { return collapsedSize }
        return CGSize(width: collapsedSize.width + 2 * liveSide, height: collapsedSize.height + liveThickness)
    }

    var shapeSize: CGSize {
        switch phase {
        case .collapsed:
            return liveActive ? CGSize(width: collapsedSize.width + 2 * liveSide, height: collapsedSize.height + liveThickness) : collapsedSize
        case .popup: return popup?.kind == .nowPlaying ? bannerSize : NotchGeometry.popupContentSize(screen)
        case .expanded: return showingDropTargets ? expandedSize(for: .shelf) : expandedSize(for: tab)
        }
    }

    /// Song-change banner: a small tab under the notch with a flipping cover, title and artist.
    var bannerSize: CGSize {
        CGSize(width: max(collapsedSize.width + 130, 330), height: (screen.hasNotch ? collapsedSize.height : 8) + 66)
    }

    /// Height of the strip level with the notch where the header lives.
    var headerHeight: CGFloat { screen.hasNotch ? max(collapsedSize.height, 30) : NotchGeometry.headerHeight }

    /// Largest shape the island can take on this screen; the window is sized to this once.
    var maxContentSize: CGSize {
        let tabs = visibleTabs
        var w: CGFloat = max(NotchGeometry.popupContentSize(screen).width, bannerSize.width)
        var h: CGFloat = max(NotchGeometry.popupContentSize(screen).height, bannerSize.height)
        for t in tabs {
            let s = NotchGeometry.expandedSize(screen, tab: t)
            w = max(w, s.width); h = max(h, s.height)
        }
        return CGSize(width: w, height: h)
    }


    var isNotched: Bool { screen.hasNotch }
    /// Draw the island while idle: always on a notch, on a notchless display only if the user chose the pill.
    @Published var idlePill = false
    var showsIdle: Bool { screen.hasNotch || idlePill }
}

extension ScreenInfo {
    @MainActor init(_ screen: NSScreen) {
        let left = screen.auxiliaryTopLeftArea
        let right = screen.auxiliaryTopRightArea
        self.init(frame: screen.frame, safeAreaTop: screen.safeAreaInsets.top,
                  auxiliaryTopLeft: left, auxiliaryTopRight: right,
                  menuBarHeight: screen.frame.maxY - screen.visibleFrame.maxY)
    }
}

/// All controllers, shared with the views through the environment.
@MainActor
final class AppEnv: ObservableObject {
    let media = MediaController()
    let calendar = CalendarController()
    let devices = DevicesController()
    let agents = AgentsController()
    let usage = ClaudeUsageController()
    let antigravity = AntigravityController()
    let privacy = PrivacyMonitor()
    let downloads = DownloadsController()
    let weather = WeatherController()
    let fullScreen = FullScreenMonitor()
    let shelf = ShelfController()
    let tools = ToolsController()
    let clipboard = ClipboardController()
    let stats = StatsController()
    let hotkeys = HotkeyController()
    let reminders = RemindersController()
    let mirror = MirrorController()
    let scripts = ScriptsController()
    let updates = UpdateChecker()
    let hud = HUDController()
    let kwik = KwikBatteryFeed()
    let glance = GlanceFeed()
    let settings = Settings.shared
    var island: IslandHub!
    var lock: LockController?
}
