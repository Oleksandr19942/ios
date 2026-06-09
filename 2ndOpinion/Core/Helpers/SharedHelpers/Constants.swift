//
//  Constants.swift
//  2ndOpinion
//
//  Created by Nikandr on 23.07.2024.
//

import SwiftUI

struct Constants {
    static let site = "https://www.2ndopinions.ai"
    static let terms = "\(site)/terms"
    static let privacy = "\(site)/privacy"
    static let helpCenter = "\(site)/help"
    
    static let apiKey = ""
    static let apiModel = "gpt-4"
    static let childAgeLimit = "This account will remain in your family until the child is at least 16. Only a parent or legal guardian can give consent."
    static let specialtiesKeys: [String] = [
        "specialty_allergy_immunology",
        "specialty_anesthesiology",
        "specialty_cardiology",
        "specialty_dermatology",
        "specialty_emergency_medicine",
        "specialty_endocrinology",
        "specialty_family_medicine",
        "specialty_gastroenterology",
        "specialty_general_surgery",
        "specialty_hematology",
        "specialty_infectious_diseases",
        "specialty_medical_genetics",
        "specialty_nephrology",
        "specialty_neurology",
        "specialty_nuclear_medicine",
        "specialty_ob_gyn",
        "specialty_oncology",
        "specialty_ophthalmology",
        "specialty_ent",
        "specialty_pathology",
        "specialty_pediatrics",
        "specialty_physical_medicine",
        "specialty_preventive_medicine",
        "specialty_psychiatry",
        "specialty_pulmonology",
        "specialty_stomatology",
        "specialty_radiology",
        "specialty_urology",
        "specialty_other"
    ]
    
    static var specialties: [String] {
        specialtiesKeys.map { $0.localized }
    }
    
    static let BackgroundBackgroundSecondary: Color = Color(red: 0.97, green: 0.97, blue: 0.97)
    static let ForegroundForegroundPrimary: Color = Color(red: 0.04, green: 0.04, blue: 0.04)
    static let ForegroundForegroundSecondary: Color = Color(red: 0.04, green: 0.04, blue: 0.04).opacity(0.56)
    static let SurfaceSurfacePrimary: Color = .white
    static let SurfaceSurfaceElevated: Color = Color(red: 0.98, green: 0.98, blue: 0.98)
    static let RadiusRadius24: CGFloat = 24
    static let RadiusRadiusFull: CGFloat = 9999
    static let AccentsBrand: Color = Color(red: 0.11, green: 0.62, blue: 0.86)
    static let AccentsRed: Color = Color(red: 1, green: 0.22, blue: 0.24)
    static let FillsFillsPrimary: Color = .black.opacity(0.06)
    static let FillsFillsPrimaryButton: Color = .black.opacity(0.12)
    static let AuthAppleButtonBackground: Color = Color(red: 38 / 255, green: 38 / 255, blue: 38 / 255)
    static let FillsFillsSecondary: Color = .black.opacity(0.04)
    static let ForegroundForegroundTertiary: Color = Color(red: 0.04, green: 0.04, blue: 0.04).opacity(0.32)
    static let BorderBorderSubtle: Color = .white.opacity(0.16)
    static let OverlayOverlayDimmed: Color = Color(red: 0.1, green: 0.1, blue: 0.1).opacity(0.2)
    static let LabelsVibrantSecondary: Color = Color(red: 0.45, green: 0.45, blue: 0.45)
}
