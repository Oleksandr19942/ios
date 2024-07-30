//
//  CallPage.swift
//  2ndOpinion
//
//  Created by Nikandr on 24.07.2024.
//

import SwiftUI
import SwiftData
import SiriWaveView

struct CallPage: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
    @Query private var users: [User]
    @Query private var historyMessages: [ChatMessage]
    @State private var counter = 0
    @State private var timer: Timer?
    @State var viewModel = ViewModel(user: nil, historyMessages: [], onSaveMessage: { _,_ in } )
    @State var isSymbolAnimating = false
    @State var isPlaying = false
    @Binding var forceUpdate: Bool
    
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
                    
                    Text(timeString)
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
                            isPlaying.toggle()
                            viewModel.startCaptureAudio()
                        }) {
                            VStack {
                                Image(isPlaying ? "pause_call" : "play")
                                Text("play")
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        Button(action: {
                            onClose()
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
                    onClose()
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
            startTimer()
            forceUpdate = false
            if let user = users.first {
                viewModel = ViewModel(user: user, historyMessages: historyMessages, onSaveMessage: { (text, isUser) in
                    MessageHelper(user: user, modelContext: viewContext).saveMessage(text, isUser: isUser)
                })
            }
            viewModel.startCaptureAudio()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    @ViewBuilder
    var overlayView: some View {
        switch viewModel.state {
        case .processingSpeech:
            Image(systemName: "brain")
                .symbolEffect(.bounce.up.byLayer, options: .repeating, value: isSymbolAnimating)
                .font(.system(size: 128))
                .onAppear {
                    isPlaying = true
                    isSymbolAnimating = true
                }
                .onDisappear {
                    isPlaying = false
                    isSymbolAnimating = false
                }
        default: EmptyView()
        }
    }
    
    private var timeString: String {
        let minutes = counter / 60
        let seconds = counter % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            counter += 1
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func onClose() {
        viewModel.cancelProcessingTask()
        forceUpdate = true
        presentationMode.wrappedValue.dismiss()
    }
}

#Preview {
    CallPage(forceUpdate: .constant(false))
}
