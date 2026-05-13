//
//  ChildBirthdayPickerView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.10.2025.
//

import SwiftUI

struct ChildBirthdayPickerView: View {
    @Binding var birthday: String?
    @Binding var isPickerVisible: Bool
    var alwaysShowImage: Bool = true
    var leadingImage: ImageResource? = nil

    @State private var originalBirthday: String?

    // MARK: - Static Formatters (created once, not per render)

    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        formatter.locale = .current
        return formatter
    }()

    // MARK: - Computed Date Range

    private var sixteenYearsAgo: Date {
        Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
    }

    private var today: Date { Date() }

    // MARK: - Derived State

    private var hasBirthdayChanged: Bool {
        originalBirthday != birthday
    }

    private var selectedDate: Date {
        if let birthday, let date = Self.dateFormatter.date(from: birthday) {
            return date
        }
        return today
    }

    // MARK: - Body

    var body: some View {
        VStack {
            UserDetailRowView(
                label: "DateOfBirth".localized,
                value: birthday ?? "Not set".localized,
                valueColor: birthday == nil ? .gray : Color.black.opacity(0.56),
                rowBackgroundColor: .white,
                alwaysShowImage: alwaysShowImage,
                isNavigatable: false,
                leadingImage: leadingImage,
                onRowTap: {
                    originalBirthday = birthday
                    isPickerVisible.toggle()
                }
            )
            .frame(height: 44)

            if isPickerVisible {
                VStack(spacing: 12) {
                    Button {
                        isPickerVisible = false
                    } label: {
                        Text(hasBirthdayChanged ? "Done".localized : "Close".localized)
                            .foregroundColor(.blue43)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.grey242))
                            .cornerRadius(14)
                    }
                    .buttonStyle(.borderless)

                    DatePicker(
                        "",
                        selection: Binding(
                            get: { selectedDate },
                            set: { birthday = Self.dateFormatter.string(from: $0) }
                        ),
                        in: sixteenYearsAgo...today,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                }
            }
        }
    }
}
