//
//  LoginViewModel.swift
//  2ndOpinion
//
//  Created by Cursor on 06.05.2026.
//

import SwiftUI

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var selectedSlideIndex = 0
    @Published var slideProgress: CGFloat = 0
    @Published var error: LoginErrorState?
    
    private let authService: AuthServicing
    
    init(authService: AuthServicing = AuthServiceAdapter()) {
        self.authService = authService
    }
    
    func signIn(with type: AuthType) async throws {
        isLoading = true
        defer { isLoading = false }

        do {
            _ = try await authService.signIn(type: type)
        } catch let authError as LoginAuthError {
            error = .auth(authError)
            throw authError
        } catch {
            let wrappedError = LoginAuthError.underlying(error)
            self.error = .auth(wrappedError)
            throw wrappedError
        }
    }
    
    func dismissError() {
        error = nil
    }
    
    func tickAutoSlide(totalSlides: Int, progressStep: CGFloat) {
        guard !isLoading else { return }
        slideProgress += progressStep
        if slideProgress >= 1 {
            goToNextSlide(totalSlides: totalSlides)
        }
    }
    
    func goToNextSlide(totalSlides: Int) {
        guard totalSlides > 0 else { return }
        let nextIndex = selectedSlideIndex + 1
        selectedSlideIndex = nextIndex >= totalSlides ? 0 : nextIndex
        resetProgress()
    }
    
    func goToPreviousSlide(totalSlides: Int) {
        guard totalSlides > 0 else { return }
        let previousIndex = selectedSlideIndex - 1
        selectedSlideIndex = max(previousIndex, 0)
        resetProgress()
    }
    
    func handleSelectedSlideChange(oldValue: Int, newValue: Int) {
        guard newValue != oldValue else { return }
        resetProgress()
    }
    
    func progress(for index: Int) -> CGFloat {
        if index < selectedSlideIndex { return 1 }
        if index == selectedSlideIndex { return min(max(slideProgress, 0), 1) }
        return 0
    }
    
    private func resetProgress() {
        slideProgress = 0
    }
}
