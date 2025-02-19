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
                Text(type.rawValue)
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.top, 16)
                
                Text("Information about your \(description) will help Dr. AI provide better recommendations")
                    .font(.body)
                    .foregroundColor(.gray)
                
                TextField(type.rawValue, text: $value, axis: .vertical)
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
            .navigationTitle("Edit \(type.rawValue)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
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
                description = "medical conditions"
            case .medications:
                value = user.medications ?? ""
                description = "medications"
            case .allergies:
                value = user.allergies ?? ""
                description = "allergies"
            }
        }
    }
}
