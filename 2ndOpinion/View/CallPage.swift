//
//  CallPage.swift
//  2ndOpinion
//
//  Created by Nikandr on 24.07.2024.
//

import SwiftUI
import SwiftData
import SiriWaveView
//import SwiftUI_NotificationBanner

struct CallPage: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.modelContext) private var viewContext
    @EnvironmentObject var notificationHandler: DYNotificationHandler
    
    @ObservedObject var viewModel = _ndOpinionApp().viewModel
    
    @State var isSymbolAnimating = false
    @Binding var forceUpdate: Bool
    
    private var callBanner: DYNotification {
        return DYNotification(
            title: "",
            message: viewModel.counter.toTimeString(),
            displayDuration: .infinity,
            dismissOnTap: true,
            displayEdge: .top,
            tapHandler: {
                viewModel.showCallpage = true
                notificationHandler.isSleeping = false
            }
        )
    }
    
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
                    
                    Text(viewModel.counter.toTimeString())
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
                                    .frame(width: 72, height: 72)
                                Text("speaker")
                                    .foregroundColor(.white)
                            }
                        }
                        
                        Button(action: {
                            viewModel.isPlaying.toggle()
                        }) {
                            VStack {
                                Image(viewModel.isPlaying ? "pause_call" : "play")
                                    .frame(width: 72, height: 72)
                                Text(viewModel.isPlaying ? "pause" : "play")
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(.horizontal, 40)
                        
                        Button(action: {
                            onClose()
                        }) {
                            VStack {
                                Image("end_call")
                                    .frame(width: 72, height: 72)
                                Text("end")
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.bottom, 16)
                }
            }
            .navigationBarItems(leading: HStack {
                Button(action: {
                    notificationHandler.isSleeping = true
                    notificationHandler.show(notification: callBanner)
                    viewModel.showCallpage = false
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
            viewModel.isPlaying = true
            viewModel.startCaptureAudio() //Need for the first capture (try to fix later)
            forceUpdate = false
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
                    isSymbolAnimating = true
                }
                .onDisappear {
                    isSymbolAnimating = false
                }
        default: EmptyView()
        }
    }
    
    private func onClose() {
        viewModel.endCall()
        forceUpdate = true
        presentationMode.wrappedValue.dismiss()
        viewModel.showCallpage = false
        notificationHandler.currentNotification = nil
    }
}

#Preview {
    CallPage(forceUpdate: .constant(false))
}
