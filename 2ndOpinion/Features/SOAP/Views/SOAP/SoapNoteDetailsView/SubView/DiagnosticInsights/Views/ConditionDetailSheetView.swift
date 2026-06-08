//
//  ConditionDetailSheetView.swift
//  2ndOpinion
//

import SwiftUI

struct ConditionDetailSheetView: View {
    @Environment(\.dismiss) private var dismiss

    let detail: ConditionDetail

    var body: some View {
        VStack(spacing: 0) {
            toolbar

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    textSection(title: "Overview", body: detail.overview)
                    textSection(title: "Symptoms", body: detail.symptoms)
                    diagnosisSection
                    textSection(title: "Treatment", body: detail.treatment)
                    textSection(title: "Prognosis", body: detail.prognosis)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 34)
            }
        }
        .background(Color(.secondarySystemBackground))
    }

    private var toolbar: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                UniversalCircleButton(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.primary)
                }
                Spacer()
            }

            Text(detail.conditionName)
                .font(.system(size: 32, weight: .bold))
                .tracking(0.5)
                .foregroundStyle(Color.black)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private func textSection(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.black)

            ConditionDetailTextCard(text: body)
        }
    }

    private var diagnosisSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Diagnosis")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.black)

            VStack(spacing: 0) {
                Text(detail.diagnosisIntro)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)

                Divider()
                    .overlay(Color.black.opacity(0.08))

                VStack(alignment: .leading, spacing: 0) {
                    Text("COMMON ASSESSMENTS & TESTS")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.black.opacity(0.32))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 4)

                    VStack(spacing: 12) {
                        ForEach(detail.assessments) { item in
                            assessmentRow(item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .cardStyle()
        }
    }

    private func assessmentRow(_ item: ConditionAssessmentItem) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color.black)
                .frame(width: 6, height: 6)
                .padding(.top, 9)

            VStack(alignment: .leading, spacing: 0) {
                Text(item.title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(item.subtitle)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.black.opacity(0.56))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 4)
        }
    }
}

private struct ConditionDetailTextCard: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 17, weight: .regular))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .cardStyle()
    }
}

#Preview {
    ConditionDetailSheetView(detail: DiagnosticInsightsMockData.preview.detail(for: DiagnosticInsightsMockData.preview.primaryCondition.id)!)
}
