//
//  AppleHelthTypePage.swift
//  2ndOpinion
//
//  Created by Nikandr on 06.09.2024.
//

import SwiftUI

enum AppleHealthType: String {
    case conditions = "Conditions"
    case medications = "Medications"
    case allergies = "Allergies"
}

struct AppleHealthTypePage: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
    
    @State private var value = ""
    @State private var description = ""
    
    var user: UserModelData?
    var type = AppleHealthType.conditions
    var onEditFinished: (String) -> Void

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text(type.rawValue)
                    .font(.title2)
                    .fontWeight(.bold)
                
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
                Spacer()
            }
            .padding(.horizontal, 16)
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
                            user.update(medicalConditions: value)
                        case .medications:
                            user.update(medications: value)
                        case .allergies:
                            user.update(allergies: value)
                        }
                        saveUser(user)
                        onEditFinished(value)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .onAppear {
                switch type {
                case .conditions:
                    description = "health condition"
                    value = user?.medicalConditions ?? ""
                case .medications:
                    description = "medications"
                    value = user?.medications ?? ""
                case .allergies:
                    description = "allergies"
                    value = user?.allergies ?? ""
                }
            }
        }
    }
    
    private func saveUser(_ user: UserModelData) {
        do {
            viewContext.insert(user)
            try viewContext.save()
        } catch {
            fatalError("Faild to logout: \(error)")
        }
    }
}
