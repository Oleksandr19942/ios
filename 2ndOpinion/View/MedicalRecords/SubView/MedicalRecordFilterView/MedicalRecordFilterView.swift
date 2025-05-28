//
//  MedicalRecordFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct MedicalRecordFilterView: View {
    @State private var selectedSection: MedicalRecordSection? = nil

    var body: some View {
        VStack(spacing: 0) {
            ForEach(MedicalRecordSection.allCases) { section in
                if section.hasTopSpacer {
                    divider8
                }

                FormRow(
                    title: section.title,
                    isSelected: selectedSection == section,
                    alwaysShowsIcon: section.alwaysShowsIcon,
                    iconName: section.iconName
                ) {
                    selectedSection = selectedSection == section ? nil : section
                    sectionActions[section]?()
                }


                if section.hasDivider {
                    divider
                }
            }
        }
        .frame(width: 250, height: 280)
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(radius: 3)
        .padding(.vertical, 12)
    }

    // MARK: - Actions
    var sectionActions: [MedicalRecordSection: () -> Void] {
        [
            .newMedicalRecord: { print("🧾 Tapped newMedicalRecord") },
            .recordDate: { print("📅 Tapped recordDate") },
            .uploadDate: { print("⏫ Tapped uploadDate") },
            .title: { print("✏️ Tapped title") },
            .format: { print("📂 Tapped format") },
            .showCalendar: { print("🗓️ Tapped showCalendar") }
        ]
    }

    private var divider: some View {
        Divider()
            .frame(height: 1)
            .background(Color.gray.opacity(0.4))
    }

    private var divider8: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(height: 8)
    }
}

#Preview {
    MedicalRecordFilterView()
}
