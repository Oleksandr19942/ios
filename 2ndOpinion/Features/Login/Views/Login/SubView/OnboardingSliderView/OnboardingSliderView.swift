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
    private enum GestureConfig {
        static let tapTranslationThreshold: CGFloat = 10
    }

    let slides: [OnboardingSlide]
    @Binding var selectedSlideIndex: Int
    let progressForIndex: (Int, Date) -> CGFloat
    let onSlideChanged: (Int, Int) -> Void
    let onPreviousTap: () -> Void
    let onNextTap: () -> Void
    
    var body: some View {
        GeometryReader { geometry in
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
                .padding(.top, 16)
                .tabViewStyle(.page(indexDisplayMode: .never))
                .onChange(of: selectedSlideIndex) { oldValue, newValue in
                    onSlideChanged(oldValue, newValue)
                }
            }
            .contentShape(Rectangle())
            .simultaneousGesture(
                DragGesture(minimumDistance: 0).onEnded { value in
                    let isTap = abs(value.translation.width) < GestureConfig.tapTranslationThreshold &&
                        abs(value.translation.height) < GestureConfig.tapTranslationThreshold

                    guard isTap else { return }

                    if value.startLocation.x < geometry.size.width / 2 {
                        onPreviousTap()
                    } else {
                        onNextTap()
                    }
                }
            )
        }
    }
}

private struct SlideIndicatorView: View {
    let slidesCount: Int
    let progressForIndex: (Int, Date) -> CGFloat
    
    var body: some View {
        TimelineView(.animation) { timeline in
            HStack(spacing: 8) {
                ForEach(0..<slidesCount, id: \.self) { index in
                    GeometryReader { geometry in
                        let clampedProgress = min(max(progressForIndex(index, timeline.date), 0), 1)

                        ZStack(alignment: .leading) {
                            Rectangle()
                                .foregroundColor(.clear)
                                .frame(maxWidth: .infinity, minHeight: 3, maxHeight: 3)
                                .background(Constants.FillsFillsPrimary)
                                .cornerRadius(9999)

                            Capsule()
                                .fill(Constants.AccentsBrand)
                                .frame(width: geometry.size.width * clampedProgress)
                        }
                    }
                    .frame(height: 3)
                }
            }
            .frame(height: 3)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct SlideCardView: View {
    let slide: OnboardingSlide

    var body: some View {
        VStack(spacing: 8) {
            Image(slide.image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(maxHeight: 318)
            
            SlideTextContentView(
                title: slide.title,
                subtitle: slide.subtitle,
                image: slide.subImage
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct SlideTextContentView: View {
    let title: String
    let subtitle: String
    let image: String

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)

                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(red: 0.04, green: 0.04, blue: 0.04).opacity(0.04))
            .cornerRadius(12)
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(subtitle)
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(Constants.ForegroundForegroundPrimary)
                .kerning(0.5)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 24)
    }
}
