//
//  CalendarFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.06.2025.
//

import SwiftUI
import CalendarDatePicker

struct CalendarFilterView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var isPresented: Bool
    @Binding var startDate: Date?
    @Binding var endDate: Date?

    @State private var calendarID = UUID()

    var isPeriodSelected: Bool {
        if let start = startDate, let end = endDate {
            return start <= end
        }
        return false
    }

    var body: some View {
        VStack {
            CalendarDatePicker(
                color: .blue43,
                mode: .range,
                startDate: $startDate,
                endDate: $endDate
            )
            .id(calendarID)
            .padding()

            ApplyButton(isEnabled: isPeriodSelected) {
                presentationMode.wrappedValue.dismiss()
            }
        }
        .padding(.horizontal)
        .navigationTitle("Select Date".localized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(.arrowLeft)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
            }

            if isPeriodSelected {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reset".localized) {
                        startDate = nil
                        endDate = nil
                        calendarID = UUID()
                    }
                    .foregroundColor(.blue43)
                }
            }
        }
    }
}

#Preview {
    CalendarFilterView(isPresented: .constant(true), startDate: .constant(Date()), endDate: .constant(Date()))
}
