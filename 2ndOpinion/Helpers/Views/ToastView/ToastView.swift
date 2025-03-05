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
    
    var iconName: String {
        switch self {
        case .copy:
            return ""
        case .saved:
            return ""
        case .feedback:
            return ""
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
                    Image(toast.type.iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundColor(.white)
                    Text(toast.message)
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: {
                        withAnimation {
                            isShowing = false
                        }
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                }
                .padding()
                .background(toast.type.backgroundColor)
                .cornerRadius(8)
                .padding(.horizontal, 20)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
        .padding(.top, 20)
    }
}

#Preview {
    ToastView(toast: .init(message: "Hello World", type: .copy), isShowing: .constant(true))
}
