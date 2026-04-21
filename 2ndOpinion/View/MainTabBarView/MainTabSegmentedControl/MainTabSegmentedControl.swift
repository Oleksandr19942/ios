//
//  MainTabSegmentedControl.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.04.2026.
//

import SwiftUI
import QuartzCore

struct MainTabSegmentedControl: UIViewRepresentable {
    let size: CGSize
    @Binding var activeTab: MainTab
    var onTabSelected: (MainTab) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UISegmentedControl {
        let control = UISegmentedControl(items: MainTab.allCases.map(\.title))
        context.coordinator.configure(control)
        updateSegments(for: control, forceRefreshImages: true)
        return control
    }

    func updateUIView(_ uiView: UISegmentedControl, context: Context) {
        context.coordinator.parent = self
        updateSegments(for: uiView, forceRefreshImages: false)
        let selectedIndex = activeTab.index
        if uiView.selectedSegmentIndex != selectedIndex {
            uiView.selectedSegmentIndex = selectedIndex
        }
    }

    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: UISegmentedControl,
        context: Context
    ) -> CGSize? {
        size
    }

    private func updateSegments(for control: UISegmentedControl, forceRefreshImages: Bool) {
        let segmentWidth = size.width / CGFloat(MainTab.allCases.count)
        let shouldRefreshImages = forceRefreshImages || control.tag != activeTab.index

        for (index, tab) in MainTab.allCases.enumerated() {
            if shouldRefreshImages {
                let renderer = ImageRenderer(content: tabItemView(for: tab))
                renderer.scale = UIScreen.main.scale
                control.setImage(renderer.uiImage?.withRenderingMode(.alwaysOriginal), forSegmentAt: index)
            }
            control.setWidth(segmentWidth, forSegmentAt: index)
        }

        control.tag = activeTab.index
        control.selectedSegmentIndex = activeTab.index
        control.selectedSegmentTintColor = UIColor(Color.black.opacity(0.06))
    }

    private func tabItemView(for tab: MainTab) -> some View {
        VStack(spacing: 6) {
            Image(tab.icon)
                .renderingMode(.template)
                .foregroundStyle(activeTab == tab ? tab.accentColor : Color.black.opacity(0.72))

            Text(tab.title)
                .font(.system(size: 10, weight: activeTab == tab ? .semibold : .medium))
                .foregroundStyle(activeTab == tab ? tab.accentColor : Color.black.opacity(0.72))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .frame(height: size.height)
    }

    final class Coordinator: NSObject {
        var parent: MainTabSegmentedControl
        private var previousSelectedIndex: Int?

        init(parent: MainTabSegmentedControl) {
            self.parent = parent
        }

        func configure(_ control: UISegmentedControl) {
            control.selectedSegmentIndex = parent.activeTab.index
            control.backgroundColor = .clear
            control.selectedSegmentTintColor = UIColor(Color.black.opacity(0.06))
            control.apportionsSegmentWidthsByContent = false
            control.layer.cornerRadius = parent.size.height / 2
            control.clipsToBounds = false

            let clearText = [
                NSAttributedString.Key.foregroundColor: UIColor.clear
            ]
            control.setTitleTextAttributes(clearText, for: .normal)
            control.setTitleTextAttributes(clearText, for: .selected)
            control.addTarget(self, action: #selector(tabSelected(_:)), for: .valueChanged)
            previousSelectedIndex = parent.activeTab.index
            DispatchQueue.main.async {
                for subview in control.subviews where subview is UIImageView && subview != control.subviews.last {
                    subview.alpha = 0
                }
            }
        }

        @objc
        func tabSelected(_ control: UISegmentedControl) {
            let selectedIndex = control.selectedSegmentIndex
            guard MainTab.allCases.indices.contains(selectedIndex) else { return }
            let shouldAnimatePulse = previousSelectedIndex != selectedIndex
            let selectedTab = MainTab.allCases[selectedIndex]
            previousSelectedIndex = selectedIndex
            parent.onTabSelected(selectedTab)

            guard shouldAnimatePulse else { return }
            DispatchQueue.main.async { [weak control] in
                guard let control, !control.isTracking else { return }
                self.animateSelectionPulse(on: control)
            }
        }

        private func animateSelectionPulse(on control: UISegmentedControl) {
            control.layer.removeAnimation(forKey: "tabSelectionPulse")

            let pulse = CAKeyframeAnimation(keyPath: "transform.scale")
            pulse.values = [1.0, 1.055, 1.0]
            pulse.keyTimes = [0.0, 0.32, 1.0]
            pulse.duration = 0.30
            pulse.timingFunctions = [
                CAMediaTimingFunction(name: .easeOut),
                CAMediaTimingFunction(name: .easeInEaseOut)
            ]
            pulse.isRemovedOnCompletion = true
            control.layer.add(pulse, forKey: "tabSelectionPulse")
        }
    }
}
