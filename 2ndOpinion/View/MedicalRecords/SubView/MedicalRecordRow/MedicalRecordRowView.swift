//
//  MedicalRecordRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftUI

struct MedicalRecordRowView: View {
    let record: MedicalRecord
    @Binding var isMenuVisible: Bool
    @Binding var selectedRecord: MedicalRecord?
    
    var body: some View {
        HStack {
            Image(systemName: record.icon)
                .resizable()
                .frame(width: 40, height: 40)
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(record.title)
                    .font(.body)
                    .foregroundColor(.black)
                
                Text("\(record.category) • \(record.date)")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedRecord = record
                    isMenuVisible.toggle()
                }
            }) {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            print("Tapped on row for \(record.title)")
        }
    }
}

#Preview {
    @Previewable @State var isMenuVisible = false
    @Previewable @State var selectedRecord: MedicalRecord? = nil
    MedicalRecordRowView(
        record: MedicalRecord(
            icon: "sample_icon",
            title: "Sample Record",
            category: "Health",
            date: "17 Sep 2021"
        ),
        isMenuVisible: $isMenuVisible,
        selectedRecord: $selectedRecord
    )
}
