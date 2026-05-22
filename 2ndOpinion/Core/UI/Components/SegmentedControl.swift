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
    var playsSelectionPulse: Bool = true
    var selectionAlignmentGeneration: Int = 0
    var syncSelectionFromBinding: Bool = true

    private var controlHeight: CGFloat {
        max(36, height)
    }

    var body: some View {
        SegmentedControlRepresentable(
            items: items,
            selectedIndex: $selectedIndex,
            height: controlHeight,
            playsSelectionPulse: playsSelectionPulse,
            selectionAlignmentGeneration: selectionAlignmentGeneration,
            syncSelectionFromBinding: syncSelectionFromBinding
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
    let playsSelectionPulse: Bool
    let selectionAlignmentGeneration: Int
    let syncSelectionFromBinding: Bool
    private let horizontalSegmentPadding: CGFloat = 24
    private let userInteractionCooldown: TimeInterval = 0.32

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: items)
        context.coordinator.configure(control)
        updateSegments(for: control, forceTitles: true)
        context.coordinator.applySelectedIndex(selectedIndex, to: control, animated: false)
        return control
    }

    func updateUIView(_ uiView: UISegmentedControl, context: Context) {
        context.coordinator.parent = self

        if !context.coordinator.isUserInteracting {
            updateSegments(for: uiView, forceTitles: false)
        }

        guard syncSelectionFromBinding else { return }

        if context.coordinator.lastAlignmentGeneration != selectionAlignmentGeneration {
            context.coordinator.lastAlignmentGeneration = selectionAlignmentGeneration
            context.coordinator.isUserInteracting = false
            context.coordinator.applySelectedIndex(selectedIndex, to: uiView, animated: false)
        } else if uiView.selectedSegmentIndex != selectedIndex {
            let animated = !context.coordinator.isUserInteracting
            context.coordinator.applySelectedIndex(selectedIndex, to: uiView, animated: animated)
        }
    }

    static func dismantleUIView(_ uiView: UISegmentedControl, coordinator: Coordinator) {
        coordinator.isUserInteracting = false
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

        control.selectedSegmentTintColor = UIColor(Color.black.opacity(0.06))
    }

    final class Coordinator: NSObject {
        var parent: SegmentedControlRepresentable
        var previousSelectedIndex: Int?
        var isUserInteracting = false
        var lastAlignmentGeneration = -1
        var isApplyingSelectionProgrammatically = false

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
                self.hideDuplicateSegmentBackgrounds(for: control)
            }
        }

        func applySelectedIndex(_ index: Int, to control: UISegmentedControl, animated: Bool) {
            guard control.selectedSegmentIndex != index else {
                previousSelectedIndex = index
                return
            }

            isApplyingSelectionProgrammatically = true
            control.removeTarget(self, action: #selector(tabSelected(_:)), for: .valueChanged)

            let updates = {
                control.selectedSegmentIndex = index
                self.previousSelectedIndex = index
            }

            if animated {
                updates()
            } else {
                UIView.performWithoutAnimation(updates)
            }

            control.addTarget(self, action: #selector(tabSelected(_:)), for: .valueChanged)
            isApplyingSelectionProgrammatically = false

            DispatchQueue.main.async {
                self.hideDuplicateSegmentBackgrounds(for: control)
            }
        }

        @objc
        func tabSelected(_ control: UISegmentedControl) {
            guard !isApplyingSelectionProgrammatically else { return }
            let index = control.selectedSegmentIndex
            guard parent.items.indices.contains(index) else { return }
            let shouldAnimatePulse = parent.playsSelectionPulse && previousSelectedIndex != index

            isUserInteracting = true
            previousSelectedIndex = index
            parent.selectedIndex = index

            DispatchQueue.main.asyncAfter(deadline: .now() + parent.userInteractionCooldown) { [weak self, weak control] in
                guard let self, let control else { return }
                self.isUserInteracting = false
                self.hideDuplicateSegmentBackgrounds(for: control)

                guard shouldAnimatePulse, !control.isTracking else { return }
                TabSelectionPulseAnimation.apply(to: control.layer)
            }
        }

        func hideDuplicateSegmentBackgrounds(for control: UISegmentedControl) {
            guard #available(iOS 26.0, *) else { return }

            let selectionView = control.subviews.last
            for subview in control.subviews where subview is UIImageView {
                guard subview !== selectionView else { continue }
                if subview.alpha != 0 {
                    subview.alpha = 0
                }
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
