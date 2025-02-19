//
//  CustomMenuView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftUI

struct CustomMenuView: View {
    let record: MedicalRecord
    @Binding var isMenuVisible: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomMenuButton(
                title: "Share",
                icon: "ic_share",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    print("Share tapped for \(record.title)")
                },
                foregroundColor: .primary
            )
            
            Divider()
            
            CustomMenuButton(
                title: "Edit",
                icon: "edit_documents",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    print("Edit tapped for \(record.title)")
                },
                foregroundColor: .primary
            )
            
            Divider()
                .frame(height: 5)
                .background(Color.grey242)
            
            CustomMenuButton(
                title: "Delete",
                icon: "ic_trash_red",
                action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isMenuVisible = false
                    }
                    print("Delete tapped for \(record.title)")
                },
                foregroundColor: .red
            )
        }
        .frame(width: 200)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .shadow(radius: 5)
        .offset(x: 0, y: 40)
    }
}

#Preview {
    CustomMenuView(record: MedicalRecord(
        icon: "sample_icon",
        title: "Sample Record",
        category: "Health",
        date: "17 May 2021"
    ),
    isMenuVisible: .constant(true))
}
