import Foundation

enum FlowCategoryState: String, CaseIterable {
    case nonMedical = "non_medical"
    case emergency = "emergency"
    case educational = "educational"
    case clinicalTriageProfileCheck = "clinical_triage_profile_check"
    case clinicalTriageNoProfile = "clinical_triage_no_profile"
    case clinicalTriageSwitchProfile = "clinical_triage_switch_profile"
    case unclearInput = "unclear_input"
    case categoryPhysicalSymptoms = "category_physical_symptoms"
    case categoryInjury = "category_injury"
    case categoryMentalHealth = "category_mental_health"
    case categoryChronicCondition = "category_chronic_condition"
    case categoryGeneralWellness = "category_general_wellness"
    case categoryMultiple = "category_multiple"
    case contextQuestions = "context_questions"
    case createSummary = "create_summary"
    case endOfTriage = "end_of_triage"

    init?(backendValue: String) {
        let normalized = backendValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        self.init(rawValue: normalized)
    }
}
