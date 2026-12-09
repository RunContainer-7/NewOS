import Foundation
import UIKit

/// Everything NewOS reports about itself. Some values are simulated
/// (the OS version) and some are read from the real device.
enum SystemInfo {
    static let osName = "NewOS"
    static let version = "27.0"
    static let build = "27A351"
    static let codename = "Liquid Backport"
    static let aboutLine = "iOS 27.0 — Running on Legacy Hardware"
    static let shellName = "newsh 3.2"

    /// Real values from the phone that runs NewOS.
    static var chip: String { DeviceInfo.machineName }
    static var hostName: String { DeviceInfo.deviceName }
    static var storage: String { DeviceInfo.storage.total }
    static var memory: String {
        let gb = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824
        return String(format: "%.0f GB", gb)
    }

    static var deviceModel: String {
        UIDevice.current.model
    }

    static var realSystemVersion: String {
        UIDevice.current.systemVersion
    }

    static var screenSize: String {
        let size = UIScreen.main.bounds.size
        return "\(Int(size.width)) x \(Int(size.height)) pt"
    }

    /// Time since boot, in the "1 day, 3:14" style used by neofetch.
    static var uptime: String {
        let total = Int(ProcessInfo.processInfo.systemUptime)
        let days = total / 86400
        let hours = (total % 86400) / 3600
        let minutes = (total % 3600) / 60
        if days > 0 {
            return "\(days) day\(days == 1 ? "" : "s"), \(hours):\(String(format: "%02d", minutes))"
        }
        return "\(hours):\(String(format: "%02d", minutes))"
    }

    static var neofetchLines: [String] {
        [
            "        ▄▄▄▄▄▄▄        \(hostName)@newos",
            "      ██  ██  ██       -----------------",
            "      ██  ██  ██       OS: \(osName) \(version) (build \(build))",
            "        ▀▀▀▀▀▀▀        Kernel: Darwin (iOS \(realSystemVersion))",
            "      ██  ██  ██       Shell: \(shellName)",
            "      ██  ██  ██       WM: LiquidGlass",
            "        ▀▀▀▀▀▀▀        Model: \(chip)",
            "                       Memory: \(memory)",
            "                       Disk: \(DeviceInfo.storage.used) / \(storage)",
            "                       Host: \(deviceModel) (iOS \(realSystemVersion))",
            "                       Display: \(screenSize)",
            "                       Uptime: \(uptime)",
            "                       Codename: \(codename)"
        ]
    }
}
