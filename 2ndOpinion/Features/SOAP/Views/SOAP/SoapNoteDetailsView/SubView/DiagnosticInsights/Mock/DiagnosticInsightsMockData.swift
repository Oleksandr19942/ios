//
//  DiagnosticInsightsMockData.swift
//  2ndOpinion
//

import Foundation

/// Hardcoded diagnostic payload until backend integration.
enum DiagnosticInsightsMockData {
    static let preview: DiagnosticInsight = build()

    static func build() -> DiagnosticInsight {
        let hyperthyroidism = ConditionInsight(
            id: UUID(uuidString: "A1000000-0000-4000-8000-000000000001")!,
            name: "Hyperthyroidism",
            probability: 0.55,
            careTier: .seekMedicalAdvice
        )
        let ironDeficiency = ConditionInsight(
            id: UUID(uuidString: "A1000000-0000-4000-8000-000000000002")!,
            name: "Iron Deficiency",
            probability: 0.25,
            careTier: .worthCheckup
        )
        let cardiacArrhythmia = ConditionInsight(
            id: UUID(uuidString: "A1000000-0000-4000-8000-000000000003")!,
            name: "Cardiac Arrhythmia",
            probability: 0.20,
            careTier: .urgentEmergency
        )

        let details: [UUID: ConditionDetail] = [
            hyperthyroidism.id: hyperthyroidismDetail(linkedTo: hyperthyroidism.id),
            ironDeficiency.id: ironDeficiencyDetail(linkedTo: ironDeficiency.id),
            cardiacArrhythmia.id: cardiacArrhythmiaDetail(linkedTo: cardiacArrhythmia.id),
        ]

        return DiagnosticInsight(
            primaryCondition: hyperthyroidism,
            possibleConditions: [hyperthyroidism, ironDeficiency, cardiacArrhythmia],
            confidence: .moderate,
            detailsByConditionID: details
        )
    }

    // MARK: - Condition details (Figma copy)

    private static func hyperthyroidismDetail(linkedTo id: UUID) -> ConditionDetail {
        ConditionDetail(
            id: id,
            conditionName: "Hyperthyroidism",
            overview: """
            Hyperthyroidism is a condition in which the thyroid produces too much hormone, causing many body systems to work faster than normal. It is most often caused by Graves' disease, an autoimmune condition, though overactive nodules in the gland or thyroid inflammation can also be responsible. It is far more common in women than in men and usually appears between ages 20 and 50.
            """,
            symptoms: """
            Hyperthyroidism usually begins gradually over weeks to months. Early signs often include restlessness, poor sleep, a faster heartbeat, feeling hot which are easily mistaken for stress.

            As the condition develops, additional symptoms may include a rapid or pounding heartbeat, weight loss despite a normal or increased appetite, heat intolerance and sweating, hand tremors, anxiety or irritability, and muscle weakness. Some people also experience mood changes, irritability, or difficulty sleeping.
            """,
            diagnosisIntro: """
            Diagnosis usually starts with a primary care doctor, who may refer you to an endocrinologist, a specialist in hormone conditions. It is confirmed mainly through blood tests that measure thyroid hormone levels, and further tests can then help identify the underlying cause.
            """,
            assessments: [
                ConditionAssessmentItem(
                    title: "Thyroid blood tests (TSH, T4, T3)",
                    subtitle: "Measures hormone levels."
                ),
                ConditionAssessmentItem(
                    title: "Thyroid antibody blood test",
                    subtitle: "Checks for antibodies pointing to an autoimmune cause."
                ),
                ConditionAssessmentItem(
                    title: "Radioactive iodine uptake scan",
                    subtitle: "Shows gland activity and whether one nodule or the whole gland is involved."
                ),
                ConditionAssessmentItem(
                    title: "Thyroid ultrasound",
                    subtitle: "Images the gland to look for nodules or enlargement."
                ),
            ],
            treatment: """
            Treatment aims to bring thyroid hormone levels back to normal and reduce symptoms. Treatment usually begins with antithyroid medicines to reduce hormone production and beta-blockers to help control symptoms. If symptoms persist, return after treatment, or the condition is more difficult to control, radioactive iodine treatment or surgery may be considered.
            """,
            prognosis: """
            Hyperthyroidism is often highly treatable, and many people achieve normal thyroid hormone levels with appropriate treatment. Symptoms typically improve within weeks, although it may take several months to fully stabilize thyroid function. Most individuals can return to their usual daily activities once the condition is controlled, but some complications, such as Graves' eye disease, may persist. Depending on the underlying cause and treatment approach, hyperthyroidism can recur and may require ongoing monitoring or long-term management.
            """
        )
    }

    private static func ironDeficiencyDetail(linkedTo id: UUID) -> ConditionDetail {
        ConditionDetail(
            id: id,
            conditionName: "Iron Deficiency",
            overview: """
            Iron deficiency develops when the body does not have enough iron to produce healthy red blood cells. It is one of the most common nutritional deficiencies worldwide and may result from inadequate intake, blood loss, or problems absorbing iron.
            """,
            symptoms: """
            Symptoms often develop slowly and may include fatigue, weakness, pale skin, shortness of breath with activity, dizziness, cold hands and feet, brittle nails, and cravings for non-food substances such as ice.
            """,
            diagnosisIntro: """
            Diagnosis typically begins with a medical history and physical exam, followed by blood tests that measure iron stores, hemoglobin, and related markers.
            """,
            assessments: [
                ConditionAssessmentItem(
                    title: "Complete blood count (CBC)",
                    subtitle: "Checks red blood cell levels and anemia."
                ),
                ConditionAssessmentItem(
                    title: "Ferritin and iron studies",
                    subtitle: "Measures iron stores and transport in the blood."
                ),
            ],
            treatment: """
            Treatment usually includes iron supplementation and addressing the underlying cause, such as dietary changes or evaluation for sources of blood loss.
            """,
            prognosis: """
            With appropriate treatment, most people recover fully. Follow-up testing helps confirm that iron levels have returned to normal.
            """
        )
    }

    private static func cardiacArrhythmiaDetail(linkedTo id: UUID) -> ConditionDetail {
        ConditionDetail(
            id: id,
            conditionName: "Cardiac Arrhythmia",
            overview: """
            Cardiac arrhythmia refers to an irregular, too fast, or too slow heartbeat. Some arrhythmias are harmless, while others can increase the risk of stroke, heart failure, or sudden cardiac complications.
            """,
            symptoms: """
            Symptoms may include palpitations, fluttering in the chest, dizziness, shortness of breath, chest discomfort, fatigue, or fainting. Some arrhythmias cause no noticeable symptoms.
            """,
            diagnosisIntro: """
            Evaluation often includes an electrocardiogram and monitoring of heart rhythm over time. Additional testing may be needed depending on symptoms and medical history.
            """,
            assessments: [
                ConditionAssessmentItem(
                    title: "Electrocardiogram (ECG)",
                    subtitle: "Records the heart's electrical activity."
                ),
                ConditionAssessmentItem(
                    title: "Holter or event monitor",
                    subtitle: "Tracks rhythm over hours to days."
                ),
                ConditionAssessmentItem(
                    title: "Echocardiogram",
                    subtitle: "Images heart structure and function."
                ),
            ],
            treatment: """
            Treatment depends on the type and severity of arrhythmia and may include lifestyle changes, medicines, cardioversion, catheter ablation, or implanted devices.
            """,
            prognosis: """
            Prognosis varies widely. Many arrhythmias are manageable with treatment, but some require urgent medical attention and long-term follow-up.
            """
        )
    }
}
