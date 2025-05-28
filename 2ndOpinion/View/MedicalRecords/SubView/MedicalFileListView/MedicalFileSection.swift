//
//  MedicalFileSection.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//


import SwiftUI

struct MedicalFileSection: Identifiable {
    let id = UUID()
    let title: String
    let fileCount: Int
}

struct MedicalFileListView: View {
    let sections: [MedicalFileSection] = [
        .init(title: "Medical Visits", fileCount: 3),
        .init(title: "Test Results", fileCount: 1),
        .init(title: "Scan Reports", fileCount: 2),
        .init(title: "Procedures", fileCount: 1),
        .init(title: "Medical Background", fileCount: 0),
        .init(title: "Other", fileCount: 3)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                VStack(spacing: 0) {
                    Button(action: {
                        print("Tapped on \(section.title)")
                    }) {
                        HStack {
                            Text(section.title)
                                .customFont(style: TypographyStyle.bodyLRegular)
                                .foregroundColor(.gray)
                            Spacer()
                            if section.fileCount > 0 {
                                Text("\(section.fileCount) file\(section.fileCount > 1 ? "s" : "")")
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                    .foregroundColor(.gray)
                            }
                            Image(.arrowRightGray)
                        }
                        .padding(.horizontal)
                        .frame(height: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())

                    if index < sections.count - 1 {
                        Divider()
                            .background(Color.gray.opacity(0.5))
                            .frame(height: 1)
                    }
                }
            }
        }
        .background(Color.white)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .padding(.top)
    }
}

#Preview {
    MedicalFileListView()
}
