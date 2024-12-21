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
            Capsule()
                .fill(Color.gray.opacity(0.5))
                .frame(width: 36, height: 5)
                .padding(.top, 8)
            ScrollView {
                
                Spacer().frame(height: 8)
                
                Text("Consent")
                    .font(.system(size: 18, weight: .semibold))
                
                Spacer().frame(height: 16)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Before we start, please read the Terms of Service and note the following:")
                        .foregroundStyle(Color("black51"))
                        .padding(.bottom, 8)
                        .padding(.horizontal, 16)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text("•")
                            Text("This app is not a substitute for professional medical advice, diagnosis, or treatment.")
                                .foregroundStyle(Color("black51"))
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("Always seek the advice of a qualified medical professional for any medical concerns or before making decisions based on the app recommendations.")
                                .foregroundStyle(Color("black51"))
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("Your data is safe. The information you provide won't be shared or used to identify you.")
                                .foregroundStyle(Color("black51"))
                        }
                        HStack(alignment: .top) {
                            Text("•")
                            Text("In case of an emergency, call your local emergency number immediately. 2ndOpinion is not equipped to handle medical emergencies.")
                                .foregroundStyle(Color("black51"))
                        }
                    }
                    .padding(.horizontal, 24)
                }
            }
            
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Toggle(isOn: $isOver16) {
                        Text("I’m over 16.")
                            .foregroundStyle(Color("black51"))
                    }
                    .toggleStyle(CheckboxToggleStyle())
                }
                HStack(alignment: .top) {
                    Toggle(isOn: $acceptedTerms) {
                        Text("I have read and agree to the ")
                            .foregroundStyle(Color("black51"))
                        + Text("[Terms of Service](https://www.2ndopinions.ai/terms)")
                            .foregroundColor(Color(hex: "#098BFF"))
                        + Text(" and ")
                            .foregroundStyle(Color("black51"))
                        + Text("[Privacy Policy](https://www.2ndopinions.ai/privacy)")
                            .foregroundColor(Color(hex: "#098BFF"))
                    }
                    .toggleStyle(CheckboxToggleStyle())
                    .environment(\.openURL, OpenURLAction { url in
                        UIApplication.shared.open(url) // Open the link in the browser
                        return .handled
                    })
                }
            }
            .padding(.horizontal, 24)
            
            Spacer().frame(height: 24)
            
            Button(action: {
                onDismiss(true)
                presentationMode.wrappedValue.dismiss()
            }) {
                Text("Continue")
                    .frame(height: 48)
                    .frame(maxWidth: .infinity)
                    .background(isOver16 && acceptedTerms ? Color("blue43") : Color("grey242"))
                    .foregroundColor(isOver16 && acceptedTerms ? .white : Color("grey153"))
                    .cornerRadius(10)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 26)
            }
            .disabled(!(isOver16 && acceptedTerms))
        }
    }
}

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            HStack {
                Image(configuration.isOn ? "checkmark_filled" : "checkmark")
                    .foregroundColor(configuration.isOn ? .blue : .gray)
                    .font(.system(size: 20))
                configuration.label
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    TermsConditionView { _ in }
}
