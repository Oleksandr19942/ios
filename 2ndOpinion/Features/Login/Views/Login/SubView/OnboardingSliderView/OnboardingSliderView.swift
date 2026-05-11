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
    let image: String
    let subImage: String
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
                .padding(.top, 16)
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
                            .background(Constants.FillsFillsPrimary)
                            .cornerRadius(9999)
                        
                        Capsule()
                            .background(Constants.AccentsBrand)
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
        VStack(spacing: 8) {
            Image(slide.image)
                .resizable()
                .scaledToFit()
                .frame(width: 342, height: 318)
            
            HStack(spacing: 4) {
                Image(slide.subImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                
                Text(slide.title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(red: 0.04, green: 0.04, blue: 0.04).opacity(0.04))
            .cornerRadius(12)
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(slide.subtitle)
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
                .kerning(0.5)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
