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
    
    @State private var startDate: Date? = nil
    @State private var endDate: Date? = nil
    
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
            .padding()
            ApplyButton(isEnabled: isPeriodSelected) {
                isPresented = false
            }
        }
        .padding(.horizontal)
        .navigationTitle("Select Date")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundColor(.blue43)
                }
            }
        }
    }
}

#Preview {
    CalendarFilterView(isPresented: .constant(true))
}
