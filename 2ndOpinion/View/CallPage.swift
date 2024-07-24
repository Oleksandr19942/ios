//
//  CallPage.swift
//  2ndOpinion
//
//  Created by Nikandr on 24.07.2024.
//

import SwiftUI
import SiriWaveView

struct CallPage: View {
    @Environment(\.presentationMode) var presentationMode
    @State var viewModel = ViewModel()
    @State var isSymbolAnimating = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.blue
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    Spacer()
                    
                    SiriWaveView(power: $viewModel.audioPower)
                        .opacity(viewModel.siriWaveFormOpacity)
                        .frame(height: 256)
                        .overlay { overlayView }
                    
                    Text("Doctor AI")
                        .font(.title)
                        .foregroundColor(.white)
                    
                    Text("00:00")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.bottom, 80)
                    
                    Text("Tap to interupt")
                        .font(.body)
                        .foregroundColor(.white)
                        .padding(.bottom, 116)
                    
                    HStack {
                        Button(action: {
                            // Action for speaker button
                        }) {
                            VStack {
                                Image("speaker")
                                Text("speaker")
                                    .foregroundColor(.white)
                            }
                        }
                        
                        Button(action: {
                            viewModel.cancelRecording()
                        }) {
                            VStack {
                                Image("play")
                                Text("play")
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        Button(action: {
                            // Action for end button
                        }) {
                            VStack {
                                Image("end_call")
                                Text("end")
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.bottom, 16)
                    .padding(.horizontal, 38)
                }
            }
            .navigationBarItems(leading: HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image("arrow_white")
                        Text("Back")
                    }
                }
                .foregroundColor(.white)
            })
        }
        .onAppear {
            viewModel.startCaptureAudio()
        }
    }
    
    @ViewBuilder
    var overlayView: some View {
        switch viewModel.state {
        case .idle, .error:
            startCaptureButton
        case .processingSpeech:
            Image(systemName: "brain")
                .symbolEffect(.bounce.up.byLayer, options: .repeating, value: isSymbolAnimating)
                .font(.system(size: 128))
                .onAppear { isSymbolAnimating = true }
                .onDisappear { isSymbolAnimating = false }
        default: EmptyView()
        }
    }
    
    var startCaptureButton: some View {
        Button {
            viewModel.startCaptureAudio()
        } label: {
            Image(systemName: "mic.circle")
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 128))
        }.buttonStyle(.borderless)
    }
}

#Preview {
    CallPage()
}
