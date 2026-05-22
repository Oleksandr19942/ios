// swiftlint:disable all
import Amplify
import Foundation

public enum GetFlowCategoryPromptFlowState: String, EnumPersistable {
  case nonMedical = "non_medical"
  case emergency
  case educational
  case clinicalTriageProfileCheck = "clinical_triage_profile_check"
  case clinicalTriageActionNeeded = "clinical_triage_action_needed"
  case categoryPhysicalSymptoms = "category_physical_symptoms"
  case categoryInjury = "category_injury"
  case categoryMentalHealth = "category_mental_health"
  case categoryChronicCondition = "category_chronic_condition"
  case categoryGeneralWellness = "category_general_wellness"
  case categoryMultiple = "category_multiple"
  case contextQuestions = "context_questions"
  case createSummary = "create_summary"
  case endOfTriage = "end_of_triage"
}