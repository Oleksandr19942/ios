//
//  MedicationsHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct MedicationsHeaderView: View {
    let title: String
    let showDone: Bool
    let onBack: () -> Void
    var onDone: (() -> Void)? = nil
    var onAdd: (() -> Void)? = nil
    var onMenu: (() -> Void)? = nil
    var menuContent: (() -> AnyView)? = nil
    var isFormValid: Bool = false
    
    var body: some View {
        VStack {
            HStack {
                UniversalCircleButton(action: onBack) {
                    Image(.arrowLeft)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
                Spacer()
                
                if let onAdd = onAdd {
                    UniversalCircleButton(action: onAdd) {
                        Image(.addMedicalRecordBlue)
                            .foregroundColor(.blue43)
                    }
                }

                if let menuContent = menuContent {
                    Menu {
                        menuContent()
                    } label: {
                        UniversalCircleButton(action: {}) {
                            Image(.addNewVisits)
                                .frame(width: 24, height: 24)
                        }
                    }
                } else if let onMenu = onMenu {
                    UniversalCircleButton(action: onMenu) {
                        Image(.addNewVisits)
                            .frame(width: 24, height: 24)
                    }
                }
                
                if showDone, let onDone = onDone {
                    UniversalWidthCircleButton(action: onDone) {
                        Text("Done".localized)
                            .customFont(style: .bodyLRegular)
                            .foregroundColor(isFormValid ? .blue43 : .gray)
                    }
                    .disabled(!isFormValid)
                }
            }
            .padding(.horizontal)
            .overlay(
                Text(title)
                    .customFont(style: .buttonL)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top)
            )
        }
    }
}

#Preview {
    MedicationsHeaderView(title: "TEST", showDone: false, onBack: {}, onDone: {}, onAdd: {}, onMenu: {})
}
