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
    static let chip = "A-Sim 27 Neural"
    static let memory = "6 GB"
    static let storage = "128 GB"
    static let shellName = "newsh 3.2"
    static let hostName = "legacy-iphone"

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
            "        ▀▀▀▀▀▀▀        Kernel: Darwin-LG 27.0",
            "      ██  ██  ██       Shell: \(shellName)",
            "      ██  ██  ██       WM: LiquidGlass",
            "        ▀▀▀▀▀▀▀        Chip: \(chip)",
            "                       Memory: 4096 MB / \(memory)",
            "                       Disk: 62 GB / \(storage)",
            "                       Host: \(deviceModel) (iOS \(realSystemVersion))",
            "                       Display: \(screenSize)",
            "                       Uptime: \(uptime)",
            "                       Codename: \(codename)"
        ]
    }
}
