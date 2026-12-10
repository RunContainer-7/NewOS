import Foundation
import CoreTelephony

/// The radio technology that the phone reports. It is empty when the phone
/// reports no service, so the status bar never invents a network.
enum CellularInfo {
    private static let info = CTTelephonyNetworkInfo()

    static var technology: String {
        guard let values = info.serviceCurrentRadioAccessTechnology else { return "" }
        let list = Array(values.values)
        if list.contains(CTRadioAccessTechnologyNR) || list.contains(CTRadioAccessTechnologyNRNSA) {
            return "5G"
        }
        if list.contains(CTRadioAccessTechnologyLTE) {
            return "4G"
        }
        if list.contains(where: { $0.contains("WCDMA") || $0.contains("HSDPA") || $0.contains("HSUPA") }) {
            return "3G"
        }
        if list.contains(where: { $0.contains("GPRS") || $0.contains("EDGE") || $0.contains("CDMA") }) {
            return "E"
        }
        return ""
    }

    static var hasService: Bool { !technology.isEmpty }
}
