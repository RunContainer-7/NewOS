import UIKit
import AVFoundation

/// Real information about the phone that runs NewOS.
enum DeviceInfo {

    static var machineName: String {
        var info = utsname()
        uname(&info)
        return withUnsafeBytes(of: &info.machine) { raw in
            let bytes = raw.bindMemory(to: CChar.self)
            guard let base = bytes.baseAddress else { return "iPhone" }
            return String(cString: base)
        }
    }

    static var deviceName: String { UIDevice.current.name }

    static var systemName: String { "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)" }

    static var model: String { UIDevice.current.model }

    /// The models that have an Action Button instead of a mute switch.
    static var hasActionButton: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        let buttonModels = ["iPhone16,1", "iPhone16,2", "iPhone17,1",
                            "iPhone17,2", "iPhone17,5"]
        return buttonModels.contains(machineName) || machineName.hasPrefix("iPhone18,")
        #endif
    }

    static var identifier: String { UIDevice.current.identifierForVendor?.uuidString ?? "Unknown" }

    static var storage: (used: String, total: String, fraction: Double) {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        let keys: Set<URLResourceKey> = [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        guard let values = try? url.resourceValues(forKeys: keys),
              let total = values.volumeTotalCapacity,
              let free = values.volumeAvailableCapacityForImportantUsage else {
            return ("—", "—", 0)
        }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .decimal
        let totalBytes = Double(total)
        let usedBytes = max(0, totalBytes - Double(free))
        return (formatter.string(fromByteCount: Int64(usedBytes)),
                formatter.string(fromByteCount: Int64(total)),
                totalBytes > 0 ? usedBytes / totalBytes : 0)
    }

    static var batteryPercent: Int {
        let level = UIDevice.current.batteryLevel
        guard level >= 0 else { return 0 }
        return Int((level * 100).rounded())
    }

    /// The real battery value, or a dash when the device gives none.
    static var batteryText: String {
        let level = UIDevice.current.batteryLevel
        guard level >= 0 else { return "—" }
        return "\(Int((level * 100).rounded()))%"
    }

    static var isCharging: Bool {
        UIDevice.current.batteryState == .charging || UIDevice.current.batteryState == .full
    }

    static var uptimeText: String {
        let seconds = Int(ProcessInfo.processInfo.systemUptime)
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        if days > 0 { return "\(days) d \(hours) h" }
        return "\(hours) h"
    }

    static var screenSize: String {
        let bounds = UIScreen.main.bounds
        return "\(Int(bounds.width)) × \(Int(bounds.height)) pt"
    }
}

/// Controls the real camera torch, so the Lock Screen flashlight is not fake.
enum Torch {
    static func set(_ on: Bool) {
        guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            if on {
                try device.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
            } else {
                device.torchMode = .off
            }
            device.unlockForConfiguration()
        } catch {
            // Nothing to do. The device may be in use.
        }
    }
}
