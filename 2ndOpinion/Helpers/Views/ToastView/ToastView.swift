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
    
    var iconName: String {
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
            return "mute_voice"
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .copy:
            return Color.black.opacity(0.72)
        case .saved:
            return Color.black.opacity(0.72)
        case .feedback:
            return Color.black.opacity(0.72)
        case .feedbackNegative:
            return Color.black.opacity(0.72)
        case .mute:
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
    let toast: Toast
    @Binding var isShowing: Bool
    
    var body: some View {
        VStack {
            if isShowing {
                HStack {
                    if toast.type != .mute {
                        Image(toast.type.iconName)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .foregroundColor(.white)
                    }
               
                    Text(toast.message)
                        .customFont(style: TypographyStyle.bodyLRegular)
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: {
                        withAnimation {
                            isShowing = false
                        }
                    }) {
                        Image(.deleteFile)
                    }
                }
                .padding()
                .background(toast.type.backgroundColor)
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: toast.type == .mute ? .bottom : .topTrailing)
    }
}

#Preview {
    ToastView(toast: .init(message: "Hello World", type: .copy), isShowing: .constant(true))
}
