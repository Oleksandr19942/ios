//
//  AppleHealthDetailsView.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 26.10.2024.
//

import SwiftUI

struct AppleHealthDetailsView: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var value = ""
    @State private var description = ""
    
    var user: User?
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
                
                TextField(type.rawValue, text: $value)
                    .frame(height: 44)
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
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        guard let user = user else { return }
                        switch type {
                        case .conditions:
                            Task {
                                await userViewModel.updateUser(userData: user)
                            }
                        case .medications:
                            Task {
                                await userViewModel.updateUser(userData: user)
                            }
                        case .allergies:
                            Task {
                                await userViewModel.updateUser(userData: user)
                            }
                        }
                        onEditFinished(value)
                        presentationMode.wrappedValue.dismiss()
                    }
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
        guard let user = user else { return }
        switch type {
        case .conditions:
            description = "health condition"
            value = user.medicalConditions ?? ""
        case .medications:
            description = "medications"
            value = user.medications ?? ""
        case .allergies:
            description = "allergies"
            value = user.allergies ?? ""
        }
    }
    
    private func saveUser(_ user: UserModelData) {
        do {
            viewContext.insert(user)
            try viewContext.save()
        } catch {
            fatalError("Failed to save user: \(error)")
        }
    }
}

