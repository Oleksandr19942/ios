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
    @State private var showHealthKitAlert = false
    @State private var hasShownPrompt = false
    var isFromProfile: Bool = false
    
    var body: some View {
        VStack(alignment: .center) {
            Spacer()
            
            HStack {
                Image("apple_health_logo")
                    .frame(width: 64, height: 64)
            }
            
            Spacer().frame(height: 12)
            
            VStack {
                Text("Connect Apple Health")
                    .customFont(style: TypographyStyle.h2Bold)
                    .multilineTextAlignment(.center)
                
                Spacer().frame(height: 16)
                
                Text("Access to Apple Health would improve the recommendations and diagnosis provided by \n2ND Opinion.")
                    .foregroundColor(Color(hex: "#999999"))
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .multilineTextAlignment(.center)
            }
            
            Spacer().frame(height: 140)
            
            VStack {
                Button(action: authorizeAppleHealth) {
                    Text("Sync Health Data")
                        .customFont(style: TypographyStyle.h5Bold)
                        .frame(maxWidth: .infinity, maxHeight: 44)
                        .background(Color("blue43"))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                Spacer().frame(height: 16)
                
                Button(action: {
                    skipAction()
                }) {
                    Text("Skip for Now")
                        .foregroundColor(.black)
                        .customFont(style: TypographyStyle.h5Bold)
                        .frame(maxWidth: .infinity, maxHeight: 44)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.grey224), lineWidth: 1)
                )
            }
            .padding(.horizontal, 8)
            
            Spacer().frame(height: 24)
        }
//        .onAppear {
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
//                if healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) {
//                    print("✅ Full HealthKit access granted after settings update.")
//                    proceedAfterAuthorization()
//                } else {
//                    print("❌ Still missing some permissions.")
//                }
//            }
//        }

        .fullScreenCover(isPresented: $navigateToChat) {
            if let user = userViewModel.user {
                AccountProfileView(user: user)
            }
        }
        .alert(isPresented: $showHealthKitAlert) {
             Alert(
                 title: Text("Health Data Access"),
                 message: Text("To improve recommendations and diagnosis, we need access to your Apple Health data. Please enable it in Settings."),
                 primaryButton: .default(Text("Go to Settings")) {
                     if let url = URL(string: UIApplication.openSettingsURLString) {
                         UIApplication.shared.open(url)
                     }
                 },
                 secondaryButton: .cancel() {
                     self.hasShownPrompt = true
                 }
             )
         }
        .padding()
    }
    
    private func authorizeAppleHealth() {
        print("🔄 Checking HealthKit authorization status...")
        
        if healthKitManager.isHealthDataAuthorized(for: healthKitManager.allTypes) {
            print("✅ HealthKit access already granted.")
            proceedAfterAuthorization()
            return
        }
        
        healthKitManager.requestAuthorization { success in
            DispatchQueue.main.async {
                if success, self.healthKitManager.isHealthDataAuthorized(for: self.healthKitManager.allTypes) {
                    print("✅ Authorization successful after request.")
                    self.proceedAfterAuthorization()
                } else {
                    print("❌ Authorization denied or partial access granted.")
                    self.showHealthKitAlert = true
                }
            }
        }
    }


    private func proceedAfterAuthorization() {
        if !isFromProfile {
            navigateToChat = true
        } else {
            dismiss()
        }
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
