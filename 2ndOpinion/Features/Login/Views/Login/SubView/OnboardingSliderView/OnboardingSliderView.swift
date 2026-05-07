//
//  OnboardingSliderView.swift
//  2ndOpinion
//
//  Created by Cursor on 06.05.2026.
//

import SwiftUI

struct OnboardingSlide {
    let title: String
    let subtitle: String
    let systemImageName: String
}

struct OnboardingSliderView: View {
    let slides: [OnboardingSlide]
    @Binding var selectedSlideIndex: Int
    let progressForIndex: (Int) -> CGFloat
    let onSlideChanged: (Int, Int) -> Void
    let onPreviousTap: () -> Void
    let onNextTap: () -> Void
    
    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                SlideIndicatorView(
                    slidesCount: slides.count,
                    progressForIndex: progressForIndex
                )
                .padding(.top, 16)
                .padding(.horizontal, 16)
                
                TabView(selection: $selectedSlideIndex) {
                    ForEach(Array(slides.enumerated()), id: \.offset) { index, slide in
                        SlideCardView(slide: slide)
                            .tag(index)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 24)
                .tabViewStyle(.page(indexDisplayMode: .never))
                .onChange(of: selectedSlideIndex) { oldValue, newValue in
                    onSlideChanged(oldValue, newValue)
                }
            }
            
            HStack(spacing: 0) {
                Rectangle()
                    .fill(Color.black.opacity(0.001))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onPreviousTap()
                    }
                
                Rectangle()
                    .fill(Color.black.opacity(0.001))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onNextTap()
                    }
            }
        }
    }
}

private struct SlideIndicatorView: View {
    let slidesCount: Int
    let progressForIndex: (Int) -> CGFloat
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<slidesCount, id: \.self) { index in
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .foregroundColor(.clear)
                            .frame(maxWidth: .infinity, minHeight: 4, maxHeight: 4)
                            .background(Color.black.opacity(0.06))
                            .cornerRadius(9999)
                        
                        Capsule()
                            .fill(Color.black)
                            .frame(width: geometry.size.width * progressForIndex(index))
                    }
                }
                .frame(height: 4)
            }
        }
        .frame(height: 4)
        .frame(maxWidth: .infinity)
    }
}

private struct SlideCardView: View {
    let slide: OnboardingSlide
    
    var body: some View {
        ZStack(alignment: .top) {
            Image(systemName: slide.systemImageName)
                .font(.system(size: 48, weight: .semibold))
                .foregroundColor(.black.opacity(0.72))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            VStack(spacing: 8) {
                Text(slide.title)
                    .font(.system(size: 40, weight: .semibold, design: .default))
                    .kerning(0.5)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(slide.subtitle)
                    .font(.system(size: 17, weight: .regular, design: .default))
                    .foregroundColor(Color.black.opacity(0.56))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
