import AppKit
import CoreAudio

/// Reads and writes the keyboard backlight and reads the microphone input level.
/// Every call reports failure instead of guessing, so the tap never swallows a key it cannot act on.
enum SystemLevels {
    // MARK: Keyboard backlight (private CoreBrightness KeyboardBrightnessClient, found at run time)

    private static let keyboardClient: NSObject? = {
        dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness", RTLD_LAZY)
        return (NSClassFromString("KeyboardBrightnessClient") as? NSObject.Type)?.init()
    }()

    private static var keyboardID: UInt64 {
        let sel = NSSelectorFromString("copyKeyboardBacklightIDs")
        guard let c = keyboardClient, c.responds(to: sel),
              let ids = c.perform(sel)?.takeRetainedValue() as? [NSNumber], let first = ids.first else { return 1 }
        return first.uint64Value
    }

    static var keyboardBacklightAvailable: Bool {
        guard let c = keyboardClient else { return false }
        return c.responds(to: NSSelectorFromString("brightnessForKeyboard:")) && c.responds(to: NSSelectorFromString("setBrightness:forKeyboard:"))
    }

    static func keyboardBacklight() -> Double? {
        guard keyboardBacklightAvailable, let c = keyboardClient else { return nil }
        let sel = NSSelectorFromString("brightnessForKeyboard:")
        typealias Fn = @convention(c) (AnyObject, Selector, UInt64) -> Float
        return Double(unsafeBitCast(c.method(for: sel), to: Fn.self)(c, sel, keyboardID))
    }

    @discardableResult
    static func setKeyboardBacklight(_ level: Double) -> Bool {
        guard keyboardBacklightAvailable, let c = keyboardClient else { return false }
        let sel = NSSelectorFromString("setBrightness:forKeyboard:")
        typealias Fn = @convention(c) (AnyObject, Selector, Float, UInt64) -> Bool
        return unsafeBitCast(c.method(for: sel), to: Fn.self)(c, sel, Float(min(1, max(0, level))), keyboardID)
    }

    // MARK: Microphone input level (CoreAudio, public API)

    private static func inputDevice() -> AudioDeviceID? {
        var id = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        var addr = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultInputDevice,
                                              mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
        guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &id) == noErr, id != 0 else { return nil }
        return id
    }

    /// The first element (main, then channel 1) that carries an input volume.
    private static func inputVolumeAddress(_ dev: AudioDeviceID) -> AudioObjectPropertyAddress? {
        for element in [kAudioObjectPropertyElementMain, 1] {
            var addr = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyVolumeScalar, mScope: kAudioDevicePropertyScopeInput, mElement: element)
            if AudioObjectHasProperty(dev, &addr) { return addr }
        }
        return nil
    }

    static func inputVolume() -> Double? {
        guard let dev = inputDevice(), var addr = inputVolumeAddress(dev) else { return nil }
        var v = Float32(0)
        var size = UInt32(MemoryLayout<Float32>.size)
        return AudioObjectGetPropertyData(dev, &addr, 0, nil, &size, &v) == noErr ? Double(v) : nil
    }

    /// Calls `onChange` (on the main queue) when the default input device's volume changes. Returns a cancel closure.
    static func observeInputVolume(_ onChange: @escaping () -> Void) -> () -> Void {
        guard let dev = inputDevice(), var addr = inputVolumeAddress(dev) else { return {} }
        let block: AudioObjectPropertyListenerBlock = { _, _ in onChange() }
        AudioObjectAddPropertyListenerBlock(dev, &addr, .main, block)
        return { var a = addr; AudioObjectRemovePropertyListenerBlock(dev, &a, .main, block) }
    }
}
