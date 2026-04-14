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
    
    let sixteenYearsAgo = Calendar.current.date(byAdding: .year, value: -16, to: Date()) ?? Date()
    let today = Date()
    
    @State private var originalBirthday: String?
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone.current
        formatter.locale = Locale.current
        return formatter
    }()
    
    var body: some View {
        VStack {
            UserDetailRowView(
                label: "DateOfBirth".localized,
                value: birthday ?? "Not set".localized,
                valueColor: (birthday == nil || birthday?.isEmpty == true)
                       ? .gray
                       : Color.black.opacity(0.56),
                rowBackgroundColor: Color.white,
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
                    Button(action: {
                        isPickerVisible = false
                    }) {
                        Text(hasBirthdayChanged() ? "Done".localized : "Close".localized)
                            .foregroundColor(Color(hex: "#2B99D2"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.grey242))
                            .cornerRadius(14)
                    }
                    .buttonStyle(.borderless)
                    DatePicker(
                        "",
                        selection: Binding(
                            get: { determineInitialDate() },
                            set: { newValue in
                                birthday = dateFormatter.string(from: newValue)
                            }
                        ),
                        in: sixteenYearsAgo...today,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .labelsHidden()
                }
            }
        }
    }
    
    private func hasBirthdayChanged() -> Bool {
        return originalBirthday != birthday
    }
    
    private func determineInitialDate() -> Date {
        if let birthday = birthday, let date = dateFormatter.date(from: birthday) {
            return date
        }
        return today
    }
}
