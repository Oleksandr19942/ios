//
//  TermsConditionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI

struct TermsConditionView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var isOver16 = false
    @State private var acceptedTerms = false
    @State private var agreedToHealthInfo = false
    
    var onDismiss: (Bool) -> Void
    
    var body: some View {
        VStack {
            ScrollView {
                
                Text("Consent")
                    .font(.title)
                    .multilineTextAlignment(.center)
                    .padding(.top, 26)
                    .bold()
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Before using the checkup, please read\nthe Terms of Service and remember the\nfollowing:")
                        .padding(.bottom, 8)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text("•")
                            Text("Checkup isn't a diagnosis. It's only\nfor your information and not a\nqualified medical opinion.")
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("Checkup isn't for emergencies. Call\nyour local emergency number right\naway if there's a health emergency.")
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("Your data is safe. The information\nyou provide won't be shared or used\nto identify you.")
                        }
                    }.padding(.leading, 8)
                    
                    Spacer().frame(height: 24)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            CheckboxView(isChecked: $isOver16)
                            Text("I’m over 16.")
                        }
                        HStack {
                            CheckboxView(isChecked: $acceptedTerms)
                            Text("I have read and accept the ")
                            + Text("[Terms of\nService](https://www.2ndopinions.ai/terms)")
                                .foregroundColor(.blue)
                                .underline()
                        }
                        HStack(alignment: .top) {
                            CheckboxView(isChecked: $agreedToHealthInfo)
                            VStack(alignment: .leading) {
                                Text("I agree to have my health information\nused for the interview. More information\ncan be found in the ")
                                + Text("[Privacy Policy](https://www.2ndopinions.ai/privacy)")
                                    .foregroundColor(.blue)
                                    .underline()
                            }
                        }
                    }
                }
                .padding()
            }
            
            Button(action: {
                onDismiss(true)
                presentationMode.wrappedValue.dismiss()
            }) {
                Text("Continue")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isOver16 && acceptedTerms && agreedToHealthInfo ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .disabled(!(isOver16 && acceptedTerms && agreedToHealthInfo))
            .padding()
        }
    }
}

struct CheckboxView: View {
    @Binding var isChecked: Bool

    var body: some View {
        Button(action: {
            self.isChecked.toggle()
        }) {
            Image(isChecked ? "checkmark_filled" : "checkmark")
                .foregroundColor(isChecked ? .blue : .gray)
                .font(.system(size: 20))
        }
    }
}

#Preview {
    TermsConditionView { _ in }
}
