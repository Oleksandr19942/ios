//
//  SoapNotesListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNotesView: View {
    var openSideBar: () -> Void
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Button(action: {
                        openSideBar()
                    }) {
                        Image(.menu)
                            .resizable()
                            .frame(width: 36, height: 36)
                    }
                    Spacer()
                }
                .padding(.top, 8)
                .overlay(
                    Text("Summaries")
                        .customFont(style: TypographyStyle.buttonL),
                    alignment: .center
                )
                NavigationLink(destination: SoapNoteDetailsView(viewModel: SoapNoteViewModel())) {
                    VStack(alignment: .leading) {
                        Text("SOAP Note #1")
                            .customFont(style: TypographyStyle.h3Semi)
                            .foregroundColor(.black)

                        Text(Date().formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                Spacer()
            }
            .navigationBarHidden(true)
        }
    }
}
