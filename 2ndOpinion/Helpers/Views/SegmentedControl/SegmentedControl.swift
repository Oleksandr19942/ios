//
//  SegmentedControl.swift
//  2ndOpinion
//
//  Created by Codex on 20.04.2026.
//

import SwiftUI
import UIKit

struct SegmentedControl: View {
    let items: [String]
    @Binding var selectedIndex: Int
    var height: CGFloat = 48

    private var controlHeight: CGFloat {
        max(36, height)
    }

    var body: some View {
        SegmentedControlRepresentable(
            items: items,
            selectedIndex: $selectedIndex,
            height: controlHeight
        )
        .frame(height: controlHeight)
        .fixedSize(horizontal: true, vertical: false)
        .modifier(SegmentedControlGlassModifier(cornerRadius: controlHeight / 2))
    }
}

private struct SegmentedControlRepresentable: UIViewRepresentable {
    let items: [String]
    @Binding var selectedIndex: Int
    let height: CGFloat
    private let horizontalSegmentPadding: CGFloat = 24

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: items)
        context.coordinator.configure(control)
        updateSegments(for: control, forceTitles: true)
        return control
    }

    func updateUIView(_ uiView: UISegmentedControl, context: Context) {
        context.coordinator.parent = self
        updateSegments(for: uiView, forceTitles: false)
        if uiView.selectedSegmentIndex != selectedIndex {
            uiView.selectedSegmentIndex = selectedIndex
        }
        context.coordinator.refreshSystemBackground(for: uiView)
        context.coordinator.previousSelectedIndex = selectedIndex
    }

    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: UISegmentedControl,
        context: Context
    ) -> CGSize? {
        let intrinsicWidth = uiView.intrinsicContentSize.width
        return CGSize(width: intrinsicWidth, height: height)
    }

    private func updateSegments(for control: UISegmentedControl, forceTitles: Bool) {
        if forceTitles || control.numberOfSegments != items.count {
            control.removeAllSegments()
            for (index, title) in items.enumerated() {
                control.insertSegment(withTitle: title, at: index, animated: false)
            }
        }

        let titleFont = UIFont.systemFont(ofSize: max(14, height * 0.32), weight: .semibold)
        let attributes: [NSAttributedString.Key: Any] = [.font: titleFont]
        for (index, title) in items.enumerated() {
            let titleWidth = (title as NSString).size(withAttributes: attributes).width
            control.setWidth(ceil(titleWidth + horizontalSegmentPadding), forSegmentAt: index)
        }

        let safeIndex = min(max(0, selectedIndex), max(0, items.count - 1))
        control.selectedSegmentIndex = safeIndex
        control.selectedSegmentTintColor = UIColor(Color.black.opacity(0.06))
    }

    final class Coordinator: NSObject {
        var parent: SegmentedControlRepresentable
        /// Kept in sync from ``updateUIView`` so programmatic `selectedIndex` changes don’t skew pulse logic.
        var previousSelectedIndex: Int?

        init(parent: SegmentedControlRepresentable) {
            self.parent = parent
        }

        func configure(_ control: UISegmentedControl) {
            control.selectedSegmentIndex = parent.selectedIndex
            previousSelectedIndex = parent.selectedIndex
            control.backgroundColor = .white
            control.selectedSegmentTintColor = UIColor(Color.black.opacity(0.06))
            control.apportionsSegmentWidthsByContent = true

            let clearDivider = UIImage()
            control.setDividerImage(clearDivider, forLeftSegmentState: .normal, rightSegmentState: .normal, barMetrics: .default)
            control.setDividerImage(clearDivider, forLeftSegmentState: .selected, rightSegmentState: .normal, barMetrics: .default)
            control.setDividerImage(clearDivider, forLeftSegmentState: .normal, rightSegmentState: .selected, barMetrics: .default)

            let normalTitle: [NSAttributedString.Key: Any] = [
                .foregroundColor: UIColor(Color.black.opacity(0.68)),
                .font: UIFont.systemFont(ofSize: max(14, parent.height * 0.32), weight: .semibold)
            ]

            let selectedTitle: [NSAttributedString.Key: Any] = [
                .foregroundColor: UIColor.label,
                .font: UIFont.systemFont(ofSize: max(14, parent.height * 0.32), weight: .semibold)
            ]

            control.setTitleTextAttributes(normalTitle, for: .normal)
            control.setTitleTextAttributes(selectedTitle, for: .selected)
            control.addTarget(self, action: #selector(tabSelected(_:)), for: .valueChanged)

            DispatchQueue.main.async {
                self.refreshSystemBackground(for: control)
            }
        }

        @objc
        func tabSelected(_ control: UISegmentedControl) {
            let index = control.selectedSegmentIndex
            guard parent.items.indices.contains(index) else { return }
            let shouldAnimatePulse = previousSelectedIndex != index
            previousSelectedIndex = index
            parent.selectedIndex = index
            refreshSystemBackground(for: control)

            guard shouldAnimatePulse else { return }
            DispatchQueue.main.async { [weak control] in
                guard let control, !control.isTracking else { return }
                TabSelectionPulseAnimation.apply(to: control.layer)
            }
        }

        func refreshSystemBackground(for control: UISegmentedControl) {
            guard #available(iOS 26.0, *) else {
                return
            }
            let selectionView = control.subviews.last
            for subview in control.subviews where subview is UIImageView {
                subview.alpha = subview == selectionView ? 1 : 0
            }
        }
    }
}

private struct SegmentedControlGlassModifier: ViewModifier {
    let cornerRadius: CGFloat

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    @ViewBuilder
    private var backgroundView: some View {
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(in: shape)
        } else {
            shape
                .fill(.white)
                .overlay {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.85),
                                .white.opacity(0.55),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                }
        }
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        content
            .background(backgroundView)
            .clipShape(shape)
            .shadow(color: .black.opacity(0.08), radius: 10, y: 6)
    }
}

#Preview("Default / Tall") {
    struct PreviewContainer: View {
        @State private var compactSelection = 0
        @State private var tallSelection = 1

        var body: some View {
            VStack(spacing: 24) {
                SegmentedControl(
                    items: ["Chat", "Note"],
                    selectedIndex: $compactSelection,
                    height: 44
                )
                .padding(.horizontal)

                SegmentedControl(
                    items: ["Chat", "Note"],
                    selectedIndex: $tallSelection,
                    height: 80
                )
                .padding(.horizontal)
            }
            .padding()
        }
    }

    return PreviewContainer()
}
