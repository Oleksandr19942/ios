//
//  ProfileSnapshot.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.04.2026.
//

import SwiftUI

struct ProfileSnapshot: Equatable {
    let avatar: String?
    let displayName: String?
    let birthday: String?
    let gender: String?
    let bloodType: String?
    let height: String?
    let weight: String?
    let ethnicity: String?
    let smoking: String?
    let alcohol: String?
    let sleep: String?
    let activity: String?
    let conditions: String?
    let medications: String?
    let allergies: String?

    init(user: UserDataModel?) {
        avatar = user?.avatar
        displayName = user?.displayableName
        birthday = user?.birthday
        gender = user?.gender
        bloodType = user?.bloodType
        height = user?.height
        weight = user?.weight
        ethnicity = user?.ethnicity
        smoking = user?.smoking
        alcohol = user?.alcohol
        sleep = user?.sleep
        activity = user?.activity
        conditions = user?.medicalConditions
        medications = user?.medications
        allergies = user?.allergies
    }
}
