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
    @Published private var slideStartDate = Date()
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
    
    func progress(for index: Int, at date: Date, slideDuration: TimeInterval) -> CGFloat {
        if index < selectedSlideIndex { return 1 }
        if index == selectedSlideIndex {
            let elapsed = date.timeIntervalSince(slideStartDate)
            return min(max(CGFloat(elapsed / slideDuration), 0), 1)
        }
        return 0
    }
    
    private func resetProgress() {
        slideStartDate = Date()
    }
}
