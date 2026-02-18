//
//  SoapNoteEditableContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteEditableContentView: View {
    @ObservedObject var viewModel: SoapDetailsManager
    @AppStorage("summary_edit") private var hasSeenEditInfoPopup: Bool = false
    var onEditChiefComplaint: () -> Void
    var onEditAggravatingFactors: () -> Void
    var onEditRelievingFactors: () -> Void
    var onEditAdditionalComments: () -> Void

    private var additionalCommentsSubtitle: String {
        guard let items = viewModel.editingSummary?.additionalComments?
            .compactMap({ $0 })
            .filter({ viewModel.hasValidData($0) }),
              !items.isEmpty
        else { return "--" }
        return items.joined(separator: ", ")
    }

    var body: some View {
        if viewModel.editingSummary != nil {
            VStack(alignment: .leading) {
                if !hasSeenEditInfoPopup {
                    SummaryPopOpView(
                        style: .editSummary,
                        isShown: Binding(
                            get: { !hasSeenEditInfoPopup },
                            set: { isShown in
                                if !isShown {
                                    hasSeenEditInfoPopup = true
                                }
                            }
                        )
                    )
                    .padding(.top, 24)
                    .padding(.bottom, 8)
                }
                
                SettingsSectionHeaderView(title: "SUBJECTIVE".localized)
                
                UniversalSectionView {
                    UniversalRowView(
                        title: "Chief complaint".localized,
                        subtitle: viewModel.editingSummary?.chiefComplaint ?? "--",
                        showImage: true
                    ) {
                        onEditChiefComplaint()
                    }
                    UniversalDivider()
                    UniversalRowView(title: "Onset".localized, subtitle: viewModel.editingSummary?.from.formattedDateString() ?? "--", showImage: true) {
                        
                    }
                    UniversalDivider()
                    UniversalRowView(title: "Location".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Sensation".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Time pattern".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Severity".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(
                        title: "Aggravating factors".localized,
                        subtitle: viewModel.editingAggravatingFactors ?? "--",
                        showImage: true
                    ) {
                        onEditAggravatingFactors()
                    }
                    UniversalDivider()
                    UniversalRowView(
                        title: "Relieving factors".localized,
                        subtitle: viewModel.editingRelievingFactors ?? "--",
                        showImage: true
                    ) {
                        onEditRelievingFactors()
                    }
                    UniversalDivider()
                    UniversalRowView(title: "Associated symptoms".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(
                        title: "Additional comments".localized,
                        subtitle: additionalCommentsSubtitle,
                        showImage: true
                    ) {
                        onEditAdditionalComments()
                    }
                }
                
                SettingsSectionHeaderView(title: "OBJECTIVE".localized)
                
                UniversalSectionView {
                    UniversalRowView(title: "Blood pressure (BP)".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Heart rate (HR)".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Respiratory rate (RR)".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Body temperature".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Oxygen saturation (O2 Sat)".localized, subtitle: "--", showImage: true) {}
                    UniversalDivider()
                    UniversalRowView(title: "Weight".localized, subtitle: "--", showImage: true) {}
                }
            }
        }
    }
}
