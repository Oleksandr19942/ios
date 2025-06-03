//
//  MedicalRecordFilterView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.05.2025.
//

import SwiftUI

struct MedicalRecordFilterView: View {
    @Binding var isPresented: Bool
    @State private var sortBy: SortOption? = nil
    
    enum SortOption: String, CaseIterable {
        case recordDate = "Record date"
        case recordTitle = "Record title"
    }
    
    var body: some View {
        VStack() {
            Text("Sort & Filter")
                .customFont(style: TypographyStyle.h5Bold)
                .padding(.top)
            
            VStack() {
                Text("Sort by")
                    .customFont(style: TypographyStyle.bodyLMedium)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
                
                ForEach(SortOption.allCases, id: \.self) { option in
                    Button {
                        if sortBy == option {
                            sortBy = nil
                        } else {
                            sortBy = option
                        }
                    } label: {
                        HStack {
                            Text(option.rawValue)
                                .customFont(style: TypographyStyle.bodyLRegular)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: sortBy == option ? "largecircle.fill.circle" : "circle")
                                .foregroundColor(sortBy == option ? .blue43 : .gray)
                        }
                        .frame(height: 44)
                    }
                    
                    if option == SortOption.allCases.last {
                        Divider()
                            .background(Color(.grey242))
                    }
                }
            }
            
            VStack() {
                NavigationLink(destination: Text("Attachments Filter")) {
                    rowLabel("Attachments")
                }
                Divider()
                    .background(Color(.grey242))
                
                NavigationLink(destination: Text("Notes Filter")) {
                    rowLabel("Notes")
                }
                Divider()
                    .background(Color(.grey242))
                
                NavigationLink(destination: Text("Select Date")) {
                    rowLabel("Select Date")
                }
            }
            Spacer()
            Button(action: {
                isPresented = false
            }) {
                Text("Apply")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(sortBy != nil ? .white : .gray)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(sortBy != nil ? Color.blue43 : Color.grey224)
                    .cornerRadius(8)
            }
            .padding(.bottom, 8)
            .disabled(sortBy == nil)
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
        .cornerRadius(20)
    }
    
    private func rowLabel(_ text: String) -> some View {
        HStack {
            Text(text)
                .customFont(style: TypographyStyle.bodyLMedium)
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .frame(height: 44)
    }
}

#Preview {
    MedicalRecordFilterView(isPresented: .constant(true))
}
