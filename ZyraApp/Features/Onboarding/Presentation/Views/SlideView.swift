import SwiftUI
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

struct SlideView: View {
    let slide: OnboardingSlide
    
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                // Background Gradient
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [slide.gradientTop, slide.gradientBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size.width, height: size.height)
                    .ignoresSafeArea()
                
                // Grain Overlay
                OnboardingGrainOverlay()
                    .frame(width: size.width, height: size.height)
                    .blendMode(.overlay)
                
                // Content
                VStack(alignment: .leading) {
                    // Title
                    Text(slide.title)
                        .foregroundColor(.white)
                        .font(.system(size: 32, weight: .bold))
                        .padding(.top, 60)
                        .padding(.leading, 24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer()
                    
                    // Image
                    HStack {
                        if slide.robotAlignLeft {
                            Image(slide.imageName)
                                .resizable()
                                .scaledToFit()
                                .rotationEffect(.degrees(slide.robotRotationDegrees))
                                .frame(maxHeight: size.height * 0.4)
                                .padding(.leading, 24)
                            Spacer()
                        } else {
                            Spacer()
                            Image(slide.imageName)
                                .resizable()
                                .scaledToFit()
                                .rotationEffect(.degrees(slide.robotRotationDegrees))
                                .frame(maxHeight: size.height * 0.4)
                                .padding(.trailing, 24)
                        }
                    }
                    
                    Spacer()
                    
                    // Description
                    Text(slide.description)
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                        .multilineTextAlignment(.trailing)
                        .padding(.trailing, 24)
                        .padding(.bottom, 60)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .frame(width: size.width, height: size.height)
            }
            .ignoresSafeArea()
        }
    }
}

// Grain overlay effect
struct OnboardingGrainOverlay: View {
    var body: some View {
        Image(uiImage: Self.noise)
            .resizable()
            .scaledToFill()
            .blendMode(.overlay)
            .opacity(0.08)
    }
    
    static var noise: UIImage {
        let size = CGSize(width: 1024, height: 2048)
        let filter = CIFilter.randomGenerator()
        guard let output = filter.outputImage else { return UIImage() }
        
        let context = CIContext(options: nil)
        let rect = CGRect(origin: .zero, size: size)
        let cropped = output.cropped(to: rect)
        
        guard let cgImage = context.createCGImage(cropped, from: rect) else { 
            return UIImage() 
        }
        
        return UIImage(cgImage: cgImage)
    }
}

#Preview("First Slide") {
    SlideView(slide: OnboardingSlide.slides[0])
}
