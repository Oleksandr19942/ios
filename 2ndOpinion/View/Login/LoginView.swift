//
//  LoginView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI
import SwiftData
import Amplify
import AWSPluginsCore

struct LoginView: View {
    @Environment(\.modelContext) private var viewContext
    @EnvironmentObject var userViewModel: UserViewModel
    @StateObject var healthKitManager = HealthKitManager.shared
    @State private var isHealthDataAuthorized = false
    
    @State private var showTermsAndConditions = false
    @State private var navigateToAccountInformation = false
    @State private var authType: AuthType = .google
    
    var body: some View {
        VStack {
            Spacer()
            
            Image("smallLogo")
                .frame(width: 56, height: 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            GifImageView("2nd")
                .frame(width: 328, height: 320)
                .scaleEffect(0.8)
                .scaledToFit()
            
            Text("Your Personal\n Virtual Doctor AI")
                .font(.system(size: 38))
                .bold()
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, alignment: .center)
            
            Spacer().frame(height: 100)
            
            VStack() {
                Button(action: {
                    authType = .google
                    showTermsAndConditions = true
                }) {
                    HStack {
                        Image("googleLogo")
                            .padding(.leading, 60)
                            .frame(width: 20, height: 23)
                        Spacer()
                        Text("Continue with Google")
                            .foregroundColor(.black)
                            .bold()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(.white)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.grey224), lineWidth: 1)
                )
                
                Spacer().frame(height: 16)
                
                Button(action: {
                    authType = .apple
                    showTermsAndConditions = true
                }) {
                    HStack {
                        Image("apple_white")
                            .padding(.leading, 60)
                            .frame(width: 23, height: 23)
                        Spacer()
                        Text("Continue with Apple")
                            .foregroundColor(.white)
                            .bold()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(.black)
                    .cornerRadius(12)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.grey224), lineWidth: 1)
                )
            }
            
            Spacer().frame(height: 16)
            
            HStack {
                Button(action: {
                    guard let url = URL(string: Constants.terms) else { return }
                    UIApplication.shared.open(url)
                }) {
                    Text("Terms of Service")
                        .font(.system(size: 16))
                        .fontWeight(.regular)
                        .frame(height: 24)
                        .underline()
                        .foregroundColor(.black)
                }
                
                Text("|")
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .frame(height: 24)
                
                Button(action: {
                    guard let url = URL(string: Constants.privacy) else { return }
                    UIApplication.shared.open(url)
                }) {
                    Text("Privacy Policy")
                        .font(.system(size: 16))
                        .fontWeight(.regular)
                        .frame(height: 24)
                        .underline()
                        .foregroundColor(.black)
                }
            }
            .padding(.bottom, 24)
        }
        .fullScreenCover(isPresented: $navigateToAccountInformation, onDismiss: {
            isHealthDataAuthorized = healthKitManager.isHealthDataAuthorized()
            HealthKitSyncManager.shared.updateAllFromHealthKit(
                healthKitWeight: Double(healthKitManager.weight),
                healthKitHeight: Double(healthKitManager.height),
                healthKitDateOfBirth: healthKitManager.dateOfBirth,
                healthKitGender: healthKitManager.biologicalSex,
                healthKitAlcoholConsumption: healthKitManager.alcoholConsumptionType.rawValue,
                healthKitActivityLevel: healthKitManager.activityLevel.rawValue,
                isHealthDataAuthorized: healthKitManager.isHealthDataAuthorized(),
                userViewModel: userViewModel
            )
        }) {
            SyncAppleHealthView()
        }
        .sheet(isPresented: $showTermsAndConditions) {
            TermsConditionView { isAccepted in
                guard isAccepted else { return }
                continueWith(authType)
            }
        }
        .padding(.horizontal, 24)
    }
    
    private func continueWith(_ authType: AuthType) {
        switch authType {
        case .google:
            AuthManager().signInWith(.google) { user in
                if let user = user {
//                    viewContext.insert(user)
                    Task {
//                        await userViewModel.createUser(user: user)
                        await userViewModel.profile()
                        navigateToAccountInformation = true
                    }
         
                    print("Login with Google")
                } else {
                    // Handle the case where the user is nil, possibly due to a sign-in failure
                    print("Failed to sign in with Google, user is nil")
                }
            }
        case .apple:
            AuthManager().signInWith(.apple) { user in
                if let user = user {
//
                    Task {
//                        await userViewModel.createUser(user: user)
                        await userViewModel.profile()
                        navigateToAccountInformation = true
                    }
                    print("Login with Apple")
                } else {
                    // Handle the case where the user is nil, possibly due to a sign-in failure
                    print("Failed to sign in with Apple, user is nil")
                }
            }
        }
    }
}

#Preview {
    LoginView()
}

import SwiftUI
import WebKit


struct GifImageView: UIViewRepresentable {
    private let name: String
    init(_ name: String) {
        self.name = name
    }
func makeUIView(context: Context) -> WKWebView {
        let webview = WKWebView()
        let url = Bundle.main.url(forResource: name, withExtension: "gif")!
        let data = try! Data(contentsOf: url)
        webview.load(data, mimeType: "image/gif", characterEncodingName: "UTF-8", baseURL: url.deletingLastPathComponent())
        webview.scrollView.isScrollEnabled = false
        return webview
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {
        uiView.reload()
    }
}

