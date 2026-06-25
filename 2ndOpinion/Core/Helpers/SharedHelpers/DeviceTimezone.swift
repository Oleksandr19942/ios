//
//  DeviceTimezone.swift
//  2ndOpinion
//

import Foundation

/// Device timezone helpers for backend scheduling (IANA identifiers, e.g. `Europe/Kyiv`).
enum DeviceTimezone {
    /// The current device timezone in IANA format (`TimeZone.current.identifier`).
    static var ianaIdentifier: String {
        TimeZone.current.identifier
    }
}
