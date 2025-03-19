//
//  SoundWaveView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 18.03.2025.
//

import SwiftUI

struct SoundWaveView: View {
    let soundLevel: Float

    private var normalizedLevel: CGFloat {
        let level = max(0, min(1, (soundLevel + 80) / 40))
        return CGFloat(level)
    }

    var body: some View {
        ZStack {
            ForEach(0..<4) { i in
                let strokeColor = getStrokeColor(for: i)
                let size = getCircleSize(for: i)

                Circle()
                    .stroke(strokeColor, lineWidth: 30)
                    .frame(width: size, height: size)
                    .scaleEffect(1.0 + normalizedLevel * 0.5)
                    .blur(radius: CGFloat(i) * 1 + 1)
                    .animation(.easeInOut(duration: 0.2), value: soundLevel)
            }
        }
    }

    private func getCircleSize(for index: Int) -> CGFloat {
        switch index {
        case 0:
            return 120
        case 1:
            return 184
        case 2:
            return 200
        case 3:
            return 220
        default:
            return 184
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
        case 0:
            opacity = 1.0
        case 1:
            opacity = 0.6
        case 2:
            opacity = 0.4
        default:
            opacity = 0.2
        }

        return AnyShapeStyle(baseColor.opacity(opacity))
    }
}

#Preview {
    SoundWaveView(soundLevel: 50)
}
