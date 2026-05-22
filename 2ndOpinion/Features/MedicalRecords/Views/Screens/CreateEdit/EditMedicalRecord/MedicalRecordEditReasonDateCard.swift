//
//  MedicalRecordEditReasonDateCard.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.05.2026.
//

import SwiftUI

struct MedicalRecordEditReasonDateCard: View {
    let reasons: [String]
    @Binding var reason: String
    @Binding var selectedDate: Date
    let onDateTap: () -> Void

    private var displayedReason: String {
        reason.isEmpty ? "reason_not_set".localized : reason
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(.iconReason)
                    .resizable()
                    .frame(width: 20, height: 20)

                Text("reason".localized)
                    .font(.system(size: 16))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .layoutPriority(1)
                    .padding(.leading, 4)

                Menu {
                    ForEach(reasons, id: \.self) { option in
                        Button {
                            reason = option
                        } label: {
                            if option == reason {
                                Label(option, image: .checkMarkBlack)
                            } else {
                                Text(option)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Spacer(minLength: 0)
                        Text(displayedReason)
                            .font(.system(size: 16))
                            .foregroundColor(Constants.ForegroundForegroundSecondary)
                            .lineLimit(1)
                            .truncationMode(.tail)

                        Image(.iconResonSecond)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Constants.ForegroundForegroundSecondary)
                            .fixedSize()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 52)

            Rectangle()
                .fill(Color.black.opacity(0.08))
                .frame(height: 1)
                .padding(.leading, 48)
                .padding(.trailing, 16)

            Button(action: onDateTap) {
                HStack(spacing: 8) {
                    Image(.iconCalendar)
                        .resizable()
                        .frame(width: 20, height: 20)

                    Text("date_of_record".localized)
                        .font(.system(size: 16))
                        .foregroundColor(Constants.ForegroundForegroundPrimary)
                        .padding(.leading, 4)

                    Spacer()

                    HStack(spacing: 4) {
                        Text(DateFormatterHelper.formattedDateDayMonthYear(selectedDate))
                            .font(.system(size: 16))
                            .foregroundColor(Constants.ForegroundForegroundSecondary)

                        Image(.arrowRightTertiary)
                            .resizable()
                            .frame(width: 20, height: 20)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(minHeight: 52)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .background(Constants.SurfaceSurfacePrimary)
        .cornerRadius(Constants.RadiusRadius24)
        .overlay(
            RoundedRectangle(cornerRadius: Constants.RadiusRadius24)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
    }
}

#Preview {
    MedicalRecordEditReasonDateCard(
        reasons: ["A", "B"],
        reason: .constant("A"),
        selectedDate: .constant(Date()),
        onDateTap: {}
    )
    .padding()
}
