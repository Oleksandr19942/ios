//
//  ConditionDetailSheetView.swift
//  2ndOpinion
//

import SwiftUI

private struct ConditionDetailSection: Identifiable, Hashable {
    let id: String
    let title: String
}

private struct ConditionDetailSectionOffsetKey: PreferenceKey {
    static var defaultValue: [String: CGFloat] = [:]

    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

private enum ConditionDetailSheetLayout {
    static let horizontalPadding: CGFloat = 16
    static let headerToContentSpacing: CGFloat = 16
    static let sectionHeaderVerticalPadding: CGFloat = 4
    static let sectionTransitionRange: CGFloat = 44
}

struct ConditionDetailSheetView: View {
    @Environment(\.dismiss) private var dismiss

    let detail: ConditionDetail

    @State private var sectionOffsets: [String: CGFloat] = [:]

    private var sections: [ConditionDetailSection] {
        [
            ConditionDetailSection(id: "overview", title: "summary.condition_detail.overview".localized),
            ConditionDetailSection(id: "symptoms", title: "summary.condition_detail.symptoms".localized),
            ConditionDetailSection(id: "diagnosis", title: "summary.condition_detail.diagnosis".localized),
            ConditionDetailSection(id: "treatment", title: "summary.condition_detail.treatment".localized),
            ConditionDetailSection(id: "prognosis", title: "summary.condition_detail.prognosis".localized)
        ]
    }

    private var pinnedSectionID: String? {
        var pinned: String?

        for section in sections {
            guard let minY = sectionOffsets[section.id], minY <= 1 else { continue }
            pinned = section.id
        }

        return pinned
    }

    var body: some View {
        scrollContent
            .safeAreaInset(edge: .top, spacing: 0) {
                topChrome
            }
            .background(Color(.secondarySystemBackground))
    }

    // MARK: - Scroll

    private var scrollContent: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                heroTitle

                ForEach(sections) { section in
                    Section {
                        sectionContent(section)
                            .padding(.horizontal, ConditionDetailSheetLayout.horizontalPadding)
                            .padding(.bottom, 24)
                    } header: {
                        pinnedSectionHeader(section)
                    }
                }
            }
            .padding(.bottom, 34)
            .coordinateSpace(name: "conditionDetailScroll")
        }
        .onPreferenceChange(ConditionDetailSectionOffsetKey.self) { offsets in
            sectionOffsets = offsets
        }
    }

    private var heroTitle: some View {
        Text(detail.conditionName)
            .font(.system(size: 32, weight: .bold))
            .tracking(0.5)
            .foregroundStyle(Color.black)
            .lineLimit(3)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ConditionDetailSheetLayout.horizontalPadding)
            .padding(.top, ConditionDetailSheetLayout.headerToContentSpacing)
            .padding(.bottom, ConditionDetailSheetLayout.headerToContentSpacing)
    }

    private func pinnedSectionHeader(_ section: ConditionDetailSection) -> some View {
        let minY = sectionOffsets[section.id] ?? .infinity
        let isPinnedAtTop = minY <= 1

        return Text(section.title)
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(Color.black)
            .opacity(isPinnedAtTop ? 0 : 1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, ConditionDetailSheetLayout.horizontalPadding)
            .padding(.vertical, ConditionDetailSheetLayout.sectionHeaderVerticalPadding)
            .background(Color(.secondarySystemBackground))
            .background(
                GeometryReader { geometry in
                    Color.clear.preference(
                        key: ConditionDetailSectionOffsetKey.self,
                        value: [
                            section.id: geometry.frame(in: .named("conditionDetailScroll")).minY
                        ]
                    )
                }
            )
    }

    // MARK: - Top chrome

    private var topChrome: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                UniversalCircleButton(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.primary)
                }
                Spacer()
            }

            if pinnedSectionID != nil {
                toolbarTitleStack
                    .frame(height: 28, alignment: .leading)
                    .clipped()
            }
        }
        .padding(.horizontal, ConditionDetailSheetLayout.horizontalPadding)
        .padding(.top, 16)
        .padding(.bottom, pinnedSectionID == nil ? 0 : 8)
        .background(Color(.secondarySystemBackground))
        .animation(.smooth(duration: 0.2), value: pinnedSectionID)
    }

    @ViewBuilder
    private var toolbarTitleStack: some View {
        let transition = toolbarSectionTransition()

        ZStack(alignment: .leading) {
            if let current = transition.current {
                Text(current.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.black)
                    .lineLimit(1)
                    .opacity(Double(1 - transition.blend))
                    .offset(y: transition.blend * 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let next = transition.next {
                Text(next.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.black)
                    .lineLimit(1)
                    .opacity(Double(transition.blend))
                    .offset(y: (1 - transition.blend) * 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - Section content

    @ViewBuilder
    private func sectionContent(_ section: ConditionDetailSection) -> some View {
        switch section.id {
        case "overview":
            ConditionDetailTextCard(text: detail.overview)
        case "symptoms":
            ConditionDetailTextCard(text: detail.symptoms)
        case "diagnosis":
            diagnosisCard
        case "treatment":
            ConditionDetailTextCard(text: detail.treatment)
        case "prognosis":
            ConditionDetailTextCard(text: detail.prognosis)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var diagnosisCard: some View {
        if !detail.diagnosisIntro.isEmpty || !detail.assessments.isEmpty {
            VStack(spacing: 0) {
                if !detail.diagnosisIntro.isEmpty {
                    conditionDetailBodyText(detail.diagnosisIntro)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                }

                if !detail.assessments.isEmpty {
                    if !detail.diagnosisIntro.isEmpty {
                        Divider()
                            .overlay(Color.black.opacity(0.08))
                    }

                    VStack(alignment: .leading, spacing: 0) {
                        Text("summary.condition_detail.common_assessments".localized)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color.black.opacity(0.32))
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                            .padding(.bottom, 4)

                        VStack(spacing: 12) {
                            ForEach(detail.assessments) { item in
                                assessmentRow(item)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                }
            }
            .cardStyle()
        }
    }

    private func assessmentRow(_ item: ConditionAssessmentItem) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Constants.ForegroundForegroundPrimary)
                .frame(width: 6, height: 6)
                .padding(.top, 9)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if !item.subtitle.isEmpty {
                    Text(item.subtitle)
                        .customFont(style: .conditionDetailSecondary)
                        .foregroundColor(Constants.ForegroundForegroundPrimary.opacity(0.56))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    private func conditionDetailBodyText(_ text: String) -> some View {
        Text(text)
            .customFont(style: .conditionDetailBody)
            .foregroundColor(Constants.ForegroundForegroundPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Toolbar transition

    private func toolbarSectionTransition() -> (
        current: ConditionDetailSection?,
        next: ConditionDetailSection?,
        blend: CGFloat
    ) {
        guard let pinnedID = pinnedSectionID,
              let pinnedIndex = sections.firstIndex(where: { $0.id == pinnedID }) else {
            return (nil, nil, 0)
        }

        let current = sections[pinnedIndex]
        let nextIndex = pinnedIndex + 1

        guard nextIndex < sections.count else {
            return (current, nil, 0)
        }

        let next = sections[nextIndex]

        guard let nextMinY = sectionOffsets[next.id],
              nextMinY < ConditionDetailSheetLayout.sectionTransitionRange else {
            return (current, nil, 0)
        }

        let blend = 1 - max(0, nextMinY / ConditionDetailSheetLayout.sectionTransitionRange)
        guard blend > 0.001 else { return (current, nil, 0) }

        return (current, next, blend)
    }
}

private struct ConditionDetailTextCard: View {
    let text: String

    var body: some View {
        if !text.isEmpty {
            Text(text)
                .customFont(style: .conditionDetailBody)
                .foregroundColor(Constants.ForegroundForegroundPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .cardStyle()
        }
    }
}

#if DEBUG
#Preview {
    if let insight = SummeryInChat.previewDiagnosticSample.diagnosticInsight,
       let detail = insight.detail(for: insight.primaryCondition.id) {
        ConditionDetailSheetView(detail: detail)
    }
}
#endif
