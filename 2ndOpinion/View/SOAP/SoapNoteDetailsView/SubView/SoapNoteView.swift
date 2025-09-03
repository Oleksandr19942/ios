//
//  SoapNoteView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteView: View {
    var summeryViewModel: SummeryViewModel
    let summery: SummeryInChat

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(summery.title ?? "" /*?? "SoapNoteFileName".localized*/)
                .customFont(style: .h3Semi)
                .padding(.bottom)
            
//            LabelValueView(
//                label: "Date: ".localized,
//                value: summeryViewModel.formattedDate(summery.from)
//            )
//            .padding(.bottom)
            LabelValueView(label: "Name: ".localized, value: summery.patientName ?? "")
            LabelValueView(label: "Age: ".localized, value: summery.patientAge.map { "\($0) \("years".localized)" } ?? "")
            LabelValueView(label: "Gender: ".localized, value: summery.patientGender ?? "")
            LabelValueView(label: "End day: ".localized, value: summeryViewModel.formattedDate(summery.to))
                .padding(.bottom)
        }
        .padding(.top)
    }
}
