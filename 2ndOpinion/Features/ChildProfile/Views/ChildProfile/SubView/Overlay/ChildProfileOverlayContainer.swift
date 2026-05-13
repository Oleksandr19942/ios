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
        BottomOverlaySheet(
            isPresented: viewModel.activeSheet != nil,
            onDismiss: { viewModel.dismissSheet() }
        ) {
            switch viewModel.activeSheet {
            case .birthday:
                ChildBirthdayPickerSheet(viewModel: viewModel)
            case .gender:
                ChildGenderPickerSheet(viewModel: viewModel, currentGender: viewModel.gender)
            case nil:
                EmptyView()
            }
        }
    }

    private var loadingOverlay: some View {
        Color.black.opacity(0.4)
            .ignoresSafeArea()
            .overlay { CustomProgressView() }
    }
}
