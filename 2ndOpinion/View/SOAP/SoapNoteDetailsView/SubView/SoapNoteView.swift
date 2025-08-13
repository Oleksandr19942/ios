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
            Text("SOAP Note #\(summeryViewModel.noteNumber(for: summery))")
                .customFont(style: TypographyStyle.h3Semi)
            
            LabelValueView(
                label: "Date: ",
                value: summeryViewModel.formattedDate(summery.from)
            )
            .padding(.bottom)

            LabelValueView(label: "Name: ", value: summery.patientName ?? "")
            LabelValueView(label: "Age: ", value: summery.patientAge.map { "\($0)" } ?? "")
            LabelValueView(label: "Gender: ", value: summery.patientGender ?? "")
            LabelValueView(label: "End day: ", value: summeryViewModel.formattedDate(summery.to))
        }
        .padding(.bottom)
    }
}
