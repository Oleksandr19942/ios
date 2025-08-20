//
//  AppleHealthDetailsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

struct AppleHealthDetailsView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var value = ""
    @State private var description = ""
    
    var user: UserDataModel?
    var type: AppleHealthType
    var onEditFinished: (String) -> Void
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading) {
                Text(type.localized)
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top, 16)
                
                Text(String(format: "health_info_description".localized, description))
                    .font(.body)
                    .foregroundColor(.gray)
                
                TextField(type.localized, text: $value, axis: .vertical)
                    .padding(.vertical, 8)
                    .lineLimit(1 ... 40)
                    .frame(minHeight: 44)
                    .padding(.horizontal, 20)
                    .background(.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(lineWidth: 0)
                    )
                    .padding(.top, 16)
                Spacer()
            }
            .padding(.horizontal, 24)
            .background(Color("grey242"))
            .navigationTitle(String(format: "edit_health_detail_title".localized, type.localized))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("cancel".localized) {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .foregroundColor(Color(hex: "#2B99D2"))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                      Button("Done") {
                          guard var user = userViewModel.user else { return }
                          switch type {
                          case .conditions:
                              user.medicalConditions = value.trimmingCharacters(in: .whitespacesAndNewlines)
                          case .medications:
                              user.medications = value.trimmingCharacters(in: .whitespacesAndNewlines)
                          case .allergies:
                              user.allergies = value.trimmingCharacters(in: .whitespacesAndNewlines)
                          }
                          Task {
                              await userViewModel.updateUser(user: user)
                          }
                          onEditFinished(value)
                          presentationMode.wrappedValue.dismiss()
                      }
                      .foregroundColor(Color(hex: "#2B99D2"))
                  }
            }
            .onAppear {
                updateFields()
            }
            .onChange(of: type) { _ in
                updateFields()
            }
        }
    }
    
    private func updateFields() {
        if let user = userViewModel.user {
            switch type {
            case .conditions:
                value = user.medicalConditions ?? ""
                description = "conditions".localized
            case .medications:
                value = user.medications ?? ""
                description = "medications".localized
            case .allergies:
                value = user.allergies ?? ""
                description = "allergies".localized
            }
        }
    }
}
