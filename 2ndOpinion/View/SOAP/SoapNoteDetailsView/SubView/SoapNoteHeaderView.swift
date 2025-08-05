//
//  SoapNoteHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNoteHeaderView: View {
    let note: SoapNote

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(note.title)
                .customFont(style: TypographyStyle.h3Semi)
            
            LabelValueView(label: "Date: ", value: note.date.formatted(date: .abbreviated, time: .omitted))
                .padding(.bottom)
            
            LabelValueView(label: "Name: ", value: note.patient.name)
            LabelValueView(label: "Age: ", value: "\(note.patient.age)")
            LabelValueView(label: "Gender: ", value: note.patient.gender)
            LabelValueView(label: "End day: ", value: note.date.formatted(date: .abbreviated, time: .omitted))
        }
        .padding(.bottom)
    }
}
