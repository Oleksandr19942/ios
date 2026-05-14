//
//  LoginView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI

struct LoginView: View {
    private enum SliderConfig {
        static let tickNanoseconds: UInt64 = 30_000_000
        static let progressStep: CGFloat = 0.01
    }
    
    private enum Layout {
        static let authBlockVerticalOffset: CGFloat = 16
    }
    
    @EnvironmentObject var userViewModel: UserViewModel
    @StateObject private var viewModel: LoginViewModel
    @State private var selectedWebsiteURL: URL?
    @State private var isShowingWebsiteSheet = false
    
    let onFinish: (OnboardingStep) -> Void
    
    private let slides: [OnboardingSlide] = [
        OnboardingSlide(
            title: "onboarding.slide.chat.title".localized,
            subtitle: "onboarding.slide.chat.subtitle".localized,
            image: "onboarding1",
            subImage: "onboardingChat"
        ),
        OnboardingSlide(
            title: "onboarding.slide.medical_records.title".localized,
            subtitle: "onboarding.slide.medical_records.subtitle".localized,
            image: "onboarding2",
            subImage: "onboardingMR"
        ),
        OnboardingSlide(
            title: "onboarding.slide.summaries.title".localized,
            subtitle: "onboarding.slide.summaries.subtitle".localized,
            image: "onboarding1",
            subImage: "onboardingSummary"
        )
    ]
    
    @MainActor
    init(
        onFinish: @escaping (OnboardingStep) -> Void,
        viewModel: LoginViewModel
    ) {
        self.onFinish = onFinish
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    @MainActor
    init(onFinish: @escaping (OnboardingStep) -> Void) {
        self.init(onFinish: onFinish, viewModel: LoginViewModel())
    }
    
    var body: some View {
        ZStack {
            VStack {
                OnboardingSliderView(
                    slides: slides,
                    selectedSlideIndex: $viewModel.selectedSlideIndex,
                    progressForIndex: { index in
                        viewModel.progress(for: index)
                    },
                    onSlideChanged: { oldValue, newValue in
                        viewModel.handleSelectedSlideChange(oldValue: oldValue, newValue: newValue)
                    },
                    onPreviousTap: {
                        viewModel.goToPreviousSlide(totalSlides: slides.count)
                    },
                    onNextTap: {
                        viewModel.goToNextSlide(totalSlides: slides.count)
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                
                VStack {
                    AuthButtonView(
                        imageName: "appleLogo",
                        title: "continue_with_apple",
                        authType: .apple,
                        backgroundColor: Constants.AuthAppleButtonBackground,
                        titleColor: .white,
                        action: continueWith
                    )
                    
                    Spacer().frame(height: 12)
                    
                    AuthButtonView(
                        imageName: "googleLogo",
                        title: "continue_with_google",
                        authType: .google,
                        action: continueWith
                    )
                    
                    Spacer().frame(height: 16)
                    
                    LoginConsentView(
                        onLinkTap: { url in
                            selectedWebsiteURL = url
                            isShowingWebsiteSheet = true
                        }
                    )
                }
                .padding(.horizontal, 24)
                .offset(y: Layout.authBlockVerticalOffset)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .disabled(viewModel.isLoading)
            
            if viewModel.isLoading {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                CustomProgressView()
            }
        }
        .background(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 0, green: 0.57, blue: 0.72).opacity(0.08), location: 0.00),
                    Gradient.Stop(color: Color(red: 0, green: 0.57, blue: 0.72).opacity(0), location: 0.40),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
        )
        .background(Constants.BackgroundBackgroundSecondary)
        .task(id: viewModel.selectedSlideIndex) {
            while !Task.isCancelled && viewModel.slideProgress < 1 {
                try? await Task.sleep(nanoseconds: SliderConfig.tickNanoseconds)
                await viewModel.tickAutoSlide(
                    totalSlides: slides.count,
                    progressStep: SliderConfig.progressStep
                )
            }
        }
        .alert(
            "Something went wrong".localized,
            isPresented: Binding(
                get: { viewModel.error != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.dismissError()
                    }
                }
            ),
            actions: {
                Button("OK".localized, role: .cancel) {
                    viewModel.dismissError()
                }
            },
            message: {
                Text(viewModel.error?.message ?? "")
            }
        )
        .sheet(isPresented: $isShowingWebsiteSheet) {
            if let url = selectedWebsiteURL {
                SafariSheetView(url: url)
            }
        }
    }
    
    private func continueWith(_ authType: AuthType) {
        Task {
            do {
                try await viewModel.signIn(with: authType)
                await userViewModel.profile()
                onFinish(.login)
            } catch {
            }
        }
    }
    
    private func openWebsite(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        selectedWebsiteURL = url
        isShowingWebsiteSheet = true
    }
}

#Preview {
    LoginView(onFinish: {_ in })
}
