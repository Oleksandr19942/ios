//
//  UserViewModel+DeviceTimezone.swift
//  2ndOpinion
//

import Foundation

@MainActor
extension UserViewModel {
    /// Persists the device IANA timezone to the active user profile when it changes.
    func syncDeviceTimezoneIfNeeded(showsLoadingIndicator: Bool = false) async {
        guard networkMonitor.isConnected else { return }
        guard let currentUser = user else { return }

        let deviceTimezone = DeviceTimezone.ianaIdentifier
        guard currentUser.timezone != deviceTimezone else { return }

        currentUser.timezone = deviceTimezone
        await updateUser(user: currentUser, showsLoadingIndicator: showsLoadingIndicator)
    }
}
