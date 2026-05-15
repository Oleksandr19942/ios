//
//  ToastView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.03.2025.
//

import SwiftUI

enum ToastType {
    case copy
    case saved
    case feedback
    case feedbackNegative
    case mute
    case remove
    case maxFiles
    case addNewRecords
    
    var iconName: String? {
        switch self {
        case .copy:
            return "ic_copy"
        case .saved:
            return "ic_bookmark"
        case .feedback:
            return "ic_like"
        case .feedbackNegative:
            return "ic_dislike"
        case .mute:
            return nil
        case .remove:
            return nil
        case .maxFiles:
            return "ic_share"
        case .addNewRecords:
            return "add_new_records"
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .copy, .saved, .feedback, .feedbackNegative, .mute, .remove, .maxFiles, .addNewRecords:
            return Color.black.opacity(0.72)
        }
    }
}

struct Toast: Identifiable {
    let id = UUID()
    var message: String
    var type: ToastType
    var isShowing: Bool = false
}

struct ToastView: View {
    @EnvironmentObject var navigationManager: NavigationService
    
    let toast: Toast
    @Binding var isShowing: Bool
    /// Preferred path from chat (matches `ChatView.switchMainSection(to: .notes)`). Falls back to `navigate(to: .savedMessages)` when nil.
    var onViewNotesTap: (() -> Void)? = nil
    
    var body: some View {
        VStack {
            if isShowing {
                HStack {
                    if let iconName = toast.type.iconName {
                        Image(iconName)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundColor(.white)
                    }
                    
                    Text(toast.message)
                        .customFont(style: .bodyLMedium)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    if toast.type == .saved {
                        Button {
                            withAnimation {
                                isShowing = false
                            }
                            if let onViewNotesTap {
                                onViewNotesTap()
                            } else {
                                navigationManager.navigate(to: .savedMessages)
                            }
                        } label: {
                            Text("View notes".localized)
                                .customFont(style: .bodyMMedium)
                                .foregroundColor(.white)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
                .background(toast.type.backgroundColor)
                .cornerRadius(16)
                .padding(.horizontal, 20)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: toast.type == .mute ? .bottom : .topTrailing)
    }
}

#Preview {
    ToastView(toast: .init(message: "Save message removed", type: .remove), isShowing: .constant(true))
}
