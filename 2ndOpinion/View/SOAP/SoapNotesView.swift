//
//  SoapNotesListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.08.2025.
//

import SwiftUI

struct SoapNotesView: View {
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    var openSideBar: () -> Void
    
    var body: some View {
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
            
            if summeryViewModel.isLoading {
                CustomProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                List(summeryViewModel.allSummaries, id: \.id) { summary in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("SOAP Note #\(summeryViewModel.noteNumber(for: summary))")
                                .customFont(style: TypographyStyle.bodyMMedium)
                                .foregroundColor(.black)
                            Text(summeryViewModel.formattedDate(summary.from))
                                .customFont(style: TypographyStyle.bodyLRegular)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        NavigationLink("", destination: SoapNoteDetailsView(summery: summary)
                        )
                            .opacity(0)
                    }
                    .contentShape(Rectangle()) 
                }
                .listStyle(PlainListStyle())
            }
            Spacer()
        }
        .navigationBarHidden(true)
    }
}
