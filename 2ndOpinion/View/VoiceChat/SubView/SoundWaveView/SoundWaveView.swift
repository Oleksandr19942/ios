//
//  SoundWaveView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.03.2025.
//

import SwiftUI

struct SoundWaveView: View {
    @ObservedObject var voiceChatViewModel: VoiceChatViewModel
    
    private var normalizedLevel: CGFloat {
        let level = max(0, min(1, (voiceChatViewModel.soundLevel + 60) / 60))
//        print("soundLevel: \(voiceChatViewModel.soundLevel), normalizedLevel: \(level)")
        return CGFloat(level)
    }
    var body: some View {
        ZStack {
            if voiceChatViewModel.isMicrophoneActive {
                ForEach(0..<4) { i in
                    let strokeColor = getStrokeColor(for: i)
                    let size = getCircleSize(for: i)
                    
                    Circle()
                        .stroke(strokeColor, lineWidth: 30)
                        .frame(width: size, height: size)
                        .scaleEffect(
                            voiceChatViewModel.isLoading ? 1.2 : (1.0 + normalizedLevel * 0.5)
                        )
                        .blur(radius: CGFloat(i) * 1 + 1)
                        .animation(
                            voiceChatViewModel.isLoading
                            ? .interpolatingSpring(stiffness: 50, damping: 8).repeatForever(autoreverses: true)
                            : .interpolatingSpring(stiffness: 70, damping: 10),
                            value: voiceChatViewModel.isLoading
                        )
                }
            }
        }
    }

    private func getCircleSize(for index: Int) -> CGFloat {
        switch index {
        case 0: return 135
        case 1: return 200
        case 2: return 220
        case 3: return 240
        default: return 184
        }
    }

    private func getStrokeColor(for index: Int) -> AnyShapeStyle {
        let baseColor = LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#1EA3FF"),
                Color(hex: "#12D8FA"),
                Color(hex: "#8BD3D1")
            ]),
            startPoint: .top,
            endPoint: .bottom
        )

        let opacity: Double
        switch index {
        case 0: opacity = 1.0
        case 1: opacity = 0.6
        case 2: opacity = 0.4
        default: opacity = 0.2
        }

        return AnyShapeStyle(baseColor.opacity(opacity))
    }
}

#Preview {
    SoundWaveView(voiceChatViewModel: VoiceChatViewModel())
}
