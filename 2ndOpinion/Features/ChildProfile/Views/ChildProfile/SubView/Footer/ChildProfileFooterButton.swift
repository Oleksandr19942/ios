//
//  ChildProfileFooterButton.swift
//  2ndOpinion
//

import SwiftUI

struct ChildProfileFooterButton: View {
    @ObservedObject var viewModel: ChildProfileViewModel

    private let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)

    var body: some View {
        Button {
            Task { await viewModel.save() }
        } label: {
            Text("save".localized)
                .fontWeight(.semibold)
                .frame(height: 48)
                .frame(maxWidth: .infinity)
                .background(viewModel.isFormValid ? Color(.blue43) : Color.grey224)
                .foregroundColor(.white)
                .clipShape(shape)
        }
        .buttonStyle(
            InteractiveGlassStyle(
                shape: shape,
                tintOpacity: 1,
                scale: 1.02,
                width: nil,
                height: nil
            )
        )
        .disabled(!viewModel.isFormValid)
        .padding(.horizontal, 24)
        .padding(.bottom, 26)
    }
}
