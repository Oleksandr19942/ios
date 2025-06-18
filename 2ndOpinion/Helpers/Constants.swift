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
    static let aboutDoctor = """
            Doctor AI is a cutting-edge virtual artificial intelligence system composed of five advanced large language models (LLMs). 

            Each agent independently interprets the user’s input and provides an output. An aggregator model then evaluates these outputs to determine the most probable outcome and responds to the user.

            Please note that Doctor AI is NOT a substitute for a visit to a human doctor. It is intended solely for obtaining a second medical opinion from an AI system. The insights provided are for informational purposes only and do not constitute a diagnosis.
            """
    static let specialties = [
        "Allergy & Immunology", "Anesthesiology", "Cardiology (Internal Medicine)", "Dermatology",
        "Emergency Medicine", "Endocrinology (Internal Medicine)", "Family Medicine",
        "Gastroenterology (Internal Medicine)", "General Surgery", "Hematology (Internal Medicine)",
        "Infectious Diseases (Internal Medicine)", "Medical Genetics", "Nephrology (Internal Medicine)",
        "Neurology", "Nuclear Medicine", "Obstetrics and Gynecology", "Oncology (Internal Medicine)",
        "Ophthalmology", "Otolaryngology (ENT)", "Pathology", "Pediatrics",
        "Physical Medicine and Rehabilitation", "Preventive Medicine", "Psychiatry",
        "Pulmonology (Internal Medicine)", "Stomatology", "Radiology", "Urology", "Other"
    ]
}
