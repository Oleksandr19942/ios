//
//  SyncAppleHealth.swift
//  2ndOpinion
//
//  Created by work on 04.07.2024.
//

import SwiftUI

struct SyncAppleHealthView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject var healthKitManager = HealthKitManager.shared
    @State private var navigateToChat = false
    var isFromProfile: Bool = false
    
    var body: some View {
        VStack {
            Spacer()
            
            HStack {
                Image("apple_health_logo")
                    .frame(width: 64, height: 64)
                    .padding(.leading, 8)
                Spacer()
            }
            
            Spacer().frame(height: 12)
            
            VStack {
                Text("Automatically sync\nApple Health.")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Spacer().frame(height: 24)
                
                Text("Access to Apple Health would\nimprove the recommendations and\ndiagnosis provided by 2ND Opinion.")
                    .font(.body)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
            }.padding(.leading, 8)
            
            Spacer().frame(height: 140)
            
            VStack {
                Button(action: authorizeAppleHealth) {
                    Text("Sync Health Data")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("blue43"))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                Spacer().frame(height: 24)
                
                Button(action: {
                    skipAction()
                }) {
                    Text("Skip for Now")
                        .font(.headline)
                        .foregroundColor(.black)
                }
            }
            .padding(.horizontal, 8)
            
            Spacer().frame(height: 24)
        }
        .fullScreenCover(isPresented: $navigateToChat) {
            if let user = userViewModel.user {
                AccountProfileView(user: user)
            }
        }
        .padding()
    }
    
    private func authorizeAppleHealth() {
        healthKitManager.requestAuthorization(completion: {
            if !isFromProfile {
                navigateToChat = true
            } else {
                dismiss()
            }
        })
    }
    
    private func skipAction() {
        if isFromProfile {
            dismiss()
        } else {
            navigateToChat = true
        }
    }
}

#Preview {
    SyncAppleHealthView()
}
