
import SwiftUI

struct AnalyticsGraphView: View {
    let movements: [Movement]
    @State private var selectedIndex: Int? = nil
    @State private var dragLocation: CGPoint = .zero
    
   
    private var dataPoints: [Double] {
       
        if movements.isEmpty {
            return [50, 80, 40, 90, 60, 100, 70]
        }
       
        let sorted = movements.sorted(by: { $0.date < $1.date })
        let suffix = sorted.suffix(10)
        return suffix.map { $0.amount }
    }
    
  
    private var normalizedData: [Double] {
        guard let max = dataPoints.max(), let min = dataPoints.min(), max > min else {
            return Array(repeating: 0.5, count: dataPoints.count)
        }

        let range = max - min
        return dataPoints.map { ($0 - min) / range }
    }
    
    var body: some View {
        GeometryReader { outerGeometry in
            let totalWidth = outerGeometry.size.width
            
            VStack {
                
                ZStack {
                    if let index = selectedIndex, index < dataPoints.count {
                        TooltipView(amount: dataPoints[index])
                             // Position relative to the view's center. 
                             // Tooltip is in a ZStack. ZStack centers content.
                             // We want to offset it to match the point.
                             // Point X is index * stepX.
                             // Offset = Point X - (Width / 2).
                             // We need stepX here too.
                             .offset(x: getTooltipOffset(for: index, totalWidth: totalWidth), y: -10)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(height: 50)
                .zIndex(1)
                
                
                ZStack {
                   
                    LinearGradient(
                        colors: [
                            Color(hex: "#5B259F").opacity(0.3),
                            Color(hex: "#5B259F").opacity(0.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .mask(
                        CurveShape(data: normalizedData)
                    )
                    .clipShape(CurveFillShape(data: normalizedData))
                    
                    
                    CurveShape(data: normalizedData)
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "#C69BFF"), Color(hex: "#5B259F")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                        )
                        .shadow(color: Color(hex: "#5B259F").opacity(0.3), radius: 5, x: 0, y: 5)
                    
                    
                    Color.white.opacity(0.001)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let location = value.location
                                    let stepX = totalWidth / CGFloat(max(dataPoints.count - 1, 1))
                                    self.dragLocation = location
                                    let index = Int(round(location.x / stepX))
                                    if index >= 0 && index < dataPoints.count {
                                        withAnimation(.spring()) {
                                            self.selectedIndex = index
                                        }
                                    }
                                }
                                .onEnded { _ in
                                    withAnimation(.spring()) {
                                        self.selectedIndex = nil
                                    }
                                }
                        )
                    
                    
                    if let index = selectedIndex {
                        let stepX = totalWidth / CGFloat(max(dataPoints.count - 1, 1))
                        let xPos = CGFloat(index) * stepX
                        let yPos = 150 * (1 - CGFloat(normalizedData[index]))
                        
                        Circle()
                            .fill(Color(hex: "#5B259F"))
                            .frame(width: 12, height: 12)
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 16, height: 16)
                            )
                            .position(x: xPos, y: yPos)
                            .shadow(radius: 2)
                    }
                }
                .frame(height: 150)
                
               
                HStack {
                    Text("Oct")
                    Spacer()
                    Text("Nov")
                    Spacer()
                    Text("Dec")
                    Spacer()
                    Text("Jan")
                    Spacer()
                    Text("Feb")
                }
                .font(.system(size: 12))
                .foregroundColor(.gray.opacity(0.5))
                .padding(.top, 10)
            }
        }
        .frame(height: 250)
        .padding(.horizontal)
    }
    
    private func getTooltipOffset(for index: Int, totalWidth: CGFloat) -> CGFloat {
        let stepX = totalWidth / CGFloat(max(dataPoints.count - 1, 1))
        let xPos = CGFloat(index) * stepX
        return xPos - (totalWidth / 2)
    }
}


struct TooltipView: View {
    let amount: Double
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "#8B4FD9"))
                    .frame(width: 80, height: 40)
                
                Text(String(format: "$%.0f", amount))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Triangle()
                .fill(Color(hex: "#8B4FD9"))
                .frame(width: 15, height: 10)
                .offset(y: -2)
        }
        .shadow(color: Color(hex: "#8B4FD9").opacity(0.4), radius: 5, x: 0, y: 3)
    }
}


struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}


struct CurveShape: Shape {
    var data: [Double]
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard data.count > 1 else { return path }
        
        let width = rect.width
        let height = rect.height
        let stepX = width / CGFloat(data.count - 1)
        
        let p1 = CGPoint(x: 0, y: height * (1 - CGFloat(data[0])))
        path.move(to: p1)
        
        for i in 1..<data.count {
            let p2 = CGPoint(x: stepX * CGFloat(i), y: height * (1 - CGFloat(data[i])))
            // let midPoint = CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2) 
            
           
            let control1 = CGPoint(x: (p1.x + p2.x) / 2, y: p1.y)
            let control2 = CGPoint(x: (p1.x + p2.x) / 2, y: p2.y)
            
           
            path.addCurve(to: p2, control1: control1, control2: control2)
        }
        
        return path
    }
}


struct CurveFillShape: Shape {
    var data: [Double]
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard data.count > 1 else { return path }
        
        let width = rect.width
        let height = rect.height
        let stepX = width / CGFloat(data.count - 1)
        
        
        path.move(to: CGPoint(x: 0, y: height))
        
       
        let p1 = CGPoint(x: 0, y: height * (1 - CGFloat(data[0])))
        path.addLine(to: p1)
        
        for i in 1..<data.count {
            let pNext = CGPoint(x: stepX * CGFloat(i), y: height * (1 - CGFloat(data[i])))
            let pPrev = CGPoint(x: stepX * CGFloat(i-1), y: height * (1 - CGFloat(data[i-1])))
            
            let control1 = CGPoint(x: (pPrev.x + pNext.x) / 2, y: pPrev.y)
            let control2 = CGPoint(x: (pPrev.x + pNext.x) / 2, y: pNext.y)
            
            path.addCurve(to: pNext, control1: control1, control2: control2)
        }
        
        
        path.addLine(to: CGPoint(x: width, y: height))
        
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
}

//#Preview {
//    AnalyticsGraphView(movements: [])
//}
