//
//  SoapNoteViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

class SoapNoteViewModel: ObservableObject {
    @Published var note: SoapNote
    @Published var sharePDF: URL?
    @Published var isSubjectiveExpanded: Bool = true
    @Published var isObjectiveExpanded: Bool = false
    @Published var isAssessmentExpanded: Bool = false
    @Published var isPlanExpanded: Bool = false
    @Published var showShareSheet: Bool = false

    init() {
        self.note = SoapNote(
            title: "SOAP Notes #1",
            date: Date(),
            patient: Patient(name: "John Doe", age: 28, gender: "Male"),
            subjective: SubjectiveSection(
                chiefComplaint: "Abdominal pain",
                historyOfPresentIllness: "Onset: ~Jul 18 2025, Location: Right upper quadrant (RUQ), Duration: 1 week, Sensation: Dull, Time pattern: Intermittent, Severity: 4/10",
                reviewOfSystems: [
                    "Constitutional: Mild fatigue, mild disruption due to discomfort, no significant change in appetite",
                    "GI: Abdominal pain, worsened by greasy foods. Nausea and light-coloured stools. Denies vomiting, diarrhoea, or constipation",
                    "MSK: Occasional back pain (self-managed with ibuprofen). No joint pain or swelling",
                    "Immuno: Allergy to shellfish"
                ], pastMedicalHistory: ["Appendectomy (2010)"],
                medications: ["Multivitamin Once daily (OD)", "Ibuprofen As needed (PRN)"],
                allergies: ["Shellfish – hives and throat tightness"],
                socialHistory: [
                    "Occupation": "-",
                    "Smoking": "Non-smoker",
                    "Alcohol use": "Social (approximately 2–3 alcoholic beverages on weekends)",
                    "Drug use": "Denies use"
                ],
                familyHistory: ["Mother: Gallstones in her 40s", "Father: High cholesterol"],
                additionalComments: [
                    "Lorem ipsum dolor sit amet consectetur",
                    "Lorem ipsum dolor sit amet consectetur",
                    "Lorem ipsum dolor sit amet consectetur"
                ]
            ),
            objective: ObjectiveSection(
                vitals: [
                    "BP": "118/76 mmHg",
                    "HR": "72 bpm",
                    "Temp": "37°C",
                    "Weight": "95 kg (no changes)"
                ],
                labResults: [
                    "JohnDoe_Result_1234567890 - Jul 20, 2025",
                    "ALT: 72 U/L (↑) - Liver enzyme is high, indicating some liver irritation or damage",
                    "AST: 66 U/L (↑) - Another liver enzyme is high, also pointing to liver stress or injury",
                    "ALP: 220 U/L (↑) - This is quite high and often linked to issues with bile flow or the bile ducts",
                    "Total bilirubin: 1.6 mg/dL (↑) - Slightly elevated; may cause yellowing of the skin or eyes (jaundice), often due to liver or bile duct problems",
                    "WBC: 9.4 x10⁹/L - Normal; no signs of major infection",
                    "Hgb: 14.1 g/dL - Normal; oxygen-carrying blood levels are fine",
                    "Lipase - Normal; pancreas is not inflamed",
                    "CRP: Slightly elevated - There may be mild inflammation somewhere in the body"
                ],
                imaging: [
                    "JohnDoe_USAbdomen12345_12345_67890 - Jul 20, 2025",
                    "Gallbladder: Mild wall thickening, small gallstones noted",
                    "Common bile duct: Normal diameter",
                    "No liver masses or free fluid"
                ]
            ),
            assessment: AssessmentSection(
                summary: [
                    "34-year-old male with RUQ abdominal pain, worse after fatty meals, with mild nausea and pale stools",
                    "Labs show elevated liver enzymes and bilirubin",
                    "Abdominal ultrasound shows cholelithiasis (gallstones) with mild gallbladder wall thickening"
                ],
                differentialDiagnoses: [
                    "Acute cholecystitis – early signs present but no fever or leukocytosis",
                    "Choledocholithiasis – less likely (normal common bile duct on ultrasound)",
                    "Hepatitis – possible but no history of viral symptoms or risk factors",
                    "Non-alcoholic fatty liver disease (NAFLD) – potential contributing factor due to overweight status and mild LFT elevation"
                ],
                primaryDiagnosis: "Symptomatic cholelithiasis (gallstones) – likely biliary colic, possibly early cholecystitis"
            ),
            plan: PlanSection(
                referrals: [
                    "Gastroenterologist or General Surgeon: For evaluation of gallstones and surgical planning (elective cholecystectomy may be indicated)",
                    "Liver specialist (if LFTs remain elevated): Consider further liver workup if enzymes don't normalize post-treatment"
                ],
                interventions: [
                    "Low-fat diet: Avoid greasy, fried, and fatty foods to reduce gallbladder stimulation",
                    "Hydration and regular meals to support digestion",
                    "Monitor for worsening symptoms (pain severity, fever, vomiting)"
                ],
                education: [
                    "Gallbladder pain, also known as biliary colic, typically occurs in the right upper quadrant of the abdomen, often after eating fatty meals",
                    "The pain is caused by the gallbladder contracting against a blockage, most commonly a gallstone temporarily obstructing the bile ducts",
                    "Gallstones are common and may be asymptomatic, but they can lead to pain, nausea, vomiting, or changes in stool or urine colour when they impair bile flow",
                    "Light-colored or pale stools may indicate reduced bile entering the digestive tract, which can occur with gallbladder or liver-related conditions"
                ],
                safety: [
                    "If you develop severe abdominal pain, fever (>38°C), vomiting, yellowing of the eyes or skin, or dark urine, you should seek immediate medical attention, as they may indicate serious or potentially life-threatening conditions"
                ]
            ),
        )
    }
}
