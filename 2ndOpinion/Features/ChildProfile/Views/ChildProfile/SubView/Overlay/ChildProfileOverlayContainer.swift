//
//  ChildProfileOverlayContainer.swift
//  2ndOpinion
//

import SwiftUI

struct ChildProfileOverlayContainer: View {
    @ObservedObject var viewModel: ChildProfileViewModel
    let isNetworkConnected: Bool

    var body: some View {
        ZStack {
            activeSheetOverlay

            if viewModel.isLoading {
                loadingOverlay
                    .zIndex(1)
            }

            if !isNetworkConnected {
                NetworkErrorLabel()
                    .zIndex(2)
            }
        }
    }

    private var activeSheetOverlay: some View {
        ZStack {
            birthdayPickerOverlay
            genderPickerOverlay
        }
    }

    private var birthdayPickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: viewModel.activeSheet == .birthday,
            onDismiss: { viewModel.dismissSheet() }
        ) {
            ChildBirthdayPickerSheet(viewModel: viewModel)
        }
    }

    private var genderPickerOverlay: some View {
        BottomOverlaySheet(
            isPresented: viewModel.activeSheet == .gender,
            onDismiss: { viewModel.dismissSheet() }
        ) {
            ChildGenderPickerSheet(viewModel: viewModel, currentGender: viewModel.gender)
        }
    }

    private var loadingOverlay: some View {
        Color.black.opacity(0.4)
            .ignoresSafeArea()
            .overlay { CustomProgressView() }
    }
}
