import SwiftUI


struct ProfileSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            
            context.stroke(
                Path { path in
                    path.addArc(
                        center: CGPoint(x: size.width * 0.5, y: size.height * 0.362),
                        radius: size.width * 0.11,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360),
                        clockwise: false
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
           
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.365, y: size.height * 0.542))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.487, y: size.height * 0.605),
                        control1: CGPoint(x: size.width * 0.337, y: size.height * 0.568),
                        control2: CGPoint(x: size.width * 0.39, y: size.height * 0.605)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.513, y: size.height * 0.605))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.635, y: size.height * 0.542),
                        control1: CGPoint(x: size.width * 0.61, y: size.height * 0.605),
                        control2: CGPoint(x: size.width * 0.663, y: size.height * 0.568)
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 44, height: 44)
    }
}


struct NotificationSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.5, y: size.height * 0.319))
                    path.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.405))
                    
                    path.move(to: CGPoint(x: size.width * 0.503, y: size.height * 0.348))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.412, y: size.height * 0.448),
                        control1: CGPoint(x: size.width * 0.453, y: size.height * 0.348),
                        control2: CGPoint(x: size.width * 0.412, y: size.height * 0.395)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.412, y: size.height * 0.495))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.394, y: size.height * 0.531),
                        control1: CGPoint(x: size.width * 0.412, y: size.height * 0.515),
                        control2: CGPoint(x: size.width * 0.405, y: size.height * 0.531)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.368, y: size.height * 0.567))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.403, y: size.height * 0.611),
                        control1: CGPoint(x: size.width * 0.348, y: size.height * 0.588),
                        control2: CGPoint(x: size.width * 0.368, y: size.height * 0.611)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.597, y: size.height * 0.611))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.632, y: size.height * 0.567),
                        control1: CGPoint(x: size.width * 0.632, y: size.height * 0.611),
                        control2: CGPoint(x: size.width * 0.652, y: size.height * 0.588)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.606, y: size.height * 0.531))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.588, y: size.height * 0.495),
                        control1: CGPoint(x: size.width * 0.595, y: size.height * 0.531),
                        control2: CGPoint(x: size.width * 0.588, y: size.height * 0.515)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.588, y: size.height * 0.448))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.503, y: size.height * 0.348),
                        control1: CGPoint(x: size.width * 0.588, y: size.height * 0.395),
                        control2: CGPoint(x: size.width * 0.547, y: size.height * 0.348)
                    )
                    path.closeSubpath()
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
            )
            
           
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.527, y: size.height * 0.334))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.473, y: size.height * 0.334),
                        control1: CGPoint(x: size.width * 0.518, y: size.height * 0.325),
                        control2: CGPoint(x: size.width * 0.497, y: size.height * 0.330)
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
           
            context.stroke(
                Path { path in
                    path.addArc(
                        center: CGPoint(x: size.width * 0.5, y: size.height * 0.617),
                        radius: size.width * 0.044,
                        startAngle: .degrees(180),
                        endAngle: .degrees(0),
                        clockwise: false
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5)
            )
        }
        .frame(width: 44, height: 44)
    }
}


struct WalletSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.427, y: size.height * 0.45))
                    path.addLine(to: CGPoint(x: size.width * 0.573, y: size.height * 0.45))
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.647, y: size.height * 0.482))
                    path.addLine(to: CGPoint(x: size.width * 0.647, y: size.height * 0.517))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.632, y: size.height * 0.526),
                        control1: CGPoint(x: size.width * 0.647, y: size.height * 0.523),
                        control2: CGPoint(x: size.width * 0.641, y: size.height * 0.526)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.606, y: size.height * 0.526))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.591, y: size.height * 0.502),
                        control1: CGPoint(x: size.width * 0.588, y: size.height * 0.526),
                        control2: CGPoint(x: size.width * 0.588, y: size.height * 0.517)
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.591, y: size.height * 0.479))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.594, y: size.height * 0.502),
                        control1: CGPoint(x: size.width * 0.588, y: size.height * 0.485),
                        control2: CGPoint(x: size.width * 0.591, y: size.height * 0.494)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.606, y: size.height * 0.526),
                        control1: CGPoint(x: size.width * 0.597, y: size.height * 0.514),
                        control2: CGPoint(x: size.width * 0.600, y: size.height * 0.526)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.632, y: size.height * 0.526))
                    path.addLine(to: CGPoint(x: size.width * 0.632, y: size.height * 0.558))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.559, y: size.height * 0.641),
                        control1: CGPoint(x: size.width * 0.632, y: size.height * 0.609),
                        control2: CGPoint(x: size.width * 0.603, y: size.height * 0.641)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.427, y: size.height * 0.641))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.353, y: size.height * 0.558),
                        control1: CGPoint(x: size.width * 0.382, y: size.height * 0.641),
                        control2: CGPoint(x: size.width * 0.353, y: size.height * 0.609)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.353, y: size.height * 0.441))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.415, y: size.height * 0.369),
                        control1: CGPoint(x: size.width * 0.353, y: size.height * 0.397),
                        control2: CGPoint(x: size.width * 0.376, y: size.height * 0.373)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.427, y: size.height * 0.359),
                        control1: CGPoint(x: size.width * 0.421, y: size.height * 0.367),
                        control2: CGPoint(x: size.width * 0.424, y: size.height * 0.359)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.559, y: size.height * 0.359))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.632, y: size.height * 0.441),
                        control1: CGPoint(x: size.width * 0.603, y: size.height * 0.359),
                        control2: CGPoint(x: size.width * 0.632, y: size.height * 0.391)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.632, y: size.height * 0.473))
                    path.addLine(to: CGPoint(x: size.width * 0.606, y: size.height * 0.473))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.591, y: size.height * 0.479),
                        control1: CGPoint(x: size.width * 0.597, y: size.height * 0.473),
                        control2: CGPoint(x: size.width * 0.594, y: size.height * 0.476)
                    )
                    path.closeSubpath()
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 44, height: 44)
    }
}


struct ConfigSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            
            context.stroke(
                Path { path in
                    let rect = CGRect(
                        x: size.width * 0.353,
                        y: size.height * 0.333,
                        width: size.width * 0.294,
                        height: size.height * 0.333
                    )
                    path.addRoundedRect(in: rect, cornerSize: CGSize(width: 3, height: 3))
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
          
            context.stroke(
                Path { path in
                    
                    path.addArc(
                        center: CGPoint(x: size.width * 0.524, y: size.height * 0.476),
                        radius: size.width * 0.059,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360),
                        clockwise: false
                    )
                    
                    
                    path.move(to: CGPoint(x: size.width * 0.479, y: size.height * 0.571))
                    path.addLine(to: CGPoint(x: size.width * 0.441, y: size.height * 0.609))
                    
                  
                    path.move(to: CGPoint(x: size.width * 0.529, y: size.height * 0.488))
                    path.addLine(to: CGPoint(x: size.width * 0.535, y: size.height * 0.488))
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
           
            context.fill(
                Path { path in
                    path.addEllipse(in: CGRect(
                        x: size.width * 0.530,
                        y: size.height * 0.485,
                        width: size.width * 0.015,
                        height: size.height * 0.015
                    ))
                },
                with: .color(color)
            )
        }
        .frame(width: 44, height: 44)
    }
}


struct ServiceSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            context.stroke(
                Path { path in
                  
                    path.move(to: CGPoint(x: size.width * 0.647, y: size.height * 0.605))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.632, y: size.height * 0.623),
                        control1: CGPoint(x: size.width * 0.647, y: size.height * 0.611),
                        control2: CGPoint(x: size.width * 0.641, y: size.height * 0.617)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.597, y: size.height * 0.641),
                        control1: CGPoint(x: size.width * 0.623, y: size.height * 0.629),
                        control2: CGPoint(x: size.width * 0.612, y: size.height * 0.635)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.580, y: size.height * 0.667),
                        control1: CGPoint(x: size.width * 0.588, y: size.height * 0.647),
                        control2: CGPoint(x: size.width * 0.582, y: size.height * 0.656)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.591, y: size.height * 0.685),
                        control1: CGPoint(x: size.width * 0.582, y: size.height * 0.673),
                        control2: CGPoint(x: size.width * 0.585, y: size.height * 0.679)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.547, y: size.height * 0.667),
                        control1: CGPoint(x: size.width * 0.579, y: size.height * 0.685),
                        control2: CGPoint(x: size.width * 0.565, y: size.height * 0.679)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.441, y: size.height * 0.591),
                        control1: CGPoint(x: size.width * 0.509, y: size.height * 0.641),
                        control2: CGPoint(x: size.width * 0.471, y: size.height * 0.617)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.365, y: size.height * 0.485),
                        control1: CGPoint(x: size.width * 0.412, y: size.height * 0.565),
                        control2: CGPoint(x: size.width * 0.388, y: size.height * 0.526)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.347, y: size.height * 0.38),
                        control1: CGPoint(x: size.width * 0.353, y: size.height * 0.453),
                        control2: CGPoint(x: size.width * 0.347, y: size.height * 0.418)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.371, y: size.height * 0.333),
                        control1: CGPoint(x: size.width * 0.347, y: size.height * 0.362),
                        control2: CGPoint(x: size.width * 0.353, y: size.height * 0.345)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.412, y: size.height * 0.321),
                        control1: CGPoint(x: size.width * 0.382, y: size.height * 0.327),
                        control2: CGPoint(x: size.width * 0.397, y: size.height * 0.323)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.435, y: size.height * 0.362),
                        control1: CGPoint(x: size.width * 0.424, y: size.height * 0.333),
                        control2: CGPoint(x: size.width * 0.432, y: size.height * 0.347)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.482, y: size.height * 0.5))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.500, y: size.height * 0.521),
                        control1: CGPoint(x: size.width * 0.488, y: size.height * 0.509),
                        control2: CGPoint(x: size.width * 0.494, y: size.height * 0.515)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.521, y: size.height * 0.503),
                        control1: CGPoint(x: size.width * 0.506, y: size.height * 0.527),
                        control2: CGPoint(x: size.width * 0.512, y: size.height * 0.521)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.559, y: size.height * 0.456))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.600, y: size.height * 0.432),
                        control1: CGPoint(x: size.width * 0.568, y: size.height * 0.444),
                        control2: CGPoint(x: size.width * 0.582, y: size.height * 0.435)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.647, y: size.height * 0.605),
                        control1: CGPoint(x: size.width * 0.635, y: size.height * 0.476),
                        control2: CGPoint(x: size.width * 0.647, y: size.height * 0.538)
                    )
                    path.closeSubpath()
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5)
            )
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.603, y: size.height * 0.45))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.559, y: size.height * 0.359),
                        control1: CGPoint(x: size.width * 0.603, y: size.height * 0.418),
                        control2: CGPoint(x: size.width * 0.585, y: size.height * 0.385)
                    )
                    
                    path.move(to: CGPoint(x: size.width * 0.647, y: size.height * 0.45))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.559, y: size.height * 0.333),
                        control1: CGPoint(x: size.width * 0.647, y: size.height * 0.397),
                        control2: CGPoint(x: size.width * 0.606, y: size.height * 0.333)
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 44, height: 44)
    }
}


struct LogoutIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#5B259F")
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.371, y: size.height * 0.315))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.387, y: size.height * 0.104),
                        control1: CGPoint(x: size.width * 0.379, y: size.height * 0.165),
                        control2: CGPoint(x: size.width * 0.461, y: size.height * 0.104)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.635, y: size.height * 0.104))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.896, y: size.height * 0.365),
                        control1: CGPoint(x: size.width * 0.821, y: size.height * 0.104),
                        control2: CGPoint(x: size.width * 0.896, y: size.height * 0.179)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.896, y: size.height * 0.635))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.635, y: size.height * 0.896),
                        control1: CGPoint(x: size.width * 0.896, y: size.height * 0.821),
                        control2: CGPoint(x: size.width * 0.821, y: size.height * 0.896)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.387, y: size.height * 0.896))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.371, y: size.height * 0.688),
                        control1: CGPoint(x: size.width * 0.453, y: size.height * 0.896),
                        control2: CGPoint(x: size.width * 0.379, y: size.height * 0.835)
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
            
           
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.083, y: size.height * 0.5))
                    path.addLine(to: CGPoint(x: size.width * 0.62, y: size.height * 0.5))
                    
                    path.move(to: CGPoint(x: size.width * 0.527, y: size.height * 0.360))
                    path.addLine(to: CGPoint(x: size.width * 0.667, y: size.height * 0.5))
                    path.addLine(to: CGPoint(x: size.width * 0.527, y: size.height * 0.640))
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 36, height: 36)
    }
}

struct PremiumSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            context.stroke(
                Path { path in
                    
                    path.move(to: CGPoint(x: size.width * 0.25, y: size.height * 0.65))
                    path.addQuadCurve(
                        to: CGPoint(x: size.width * 0.75, y: size.height * 0.65),
                        control: CGPoint(x: size.width * 0.5, y: size.height * 0.7)
                    )
                    
                    
                    path.addLine(to: CGPoint(x: size.width * 0.85, y: size.height * 0.35))
                    
                   
                    path.addLine(to: CGPoint(x: size.width * 0.65, y: size.height * 0.5))
                    
                    
                    path.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.25))
                    
                    
                    path.addLine(to: CGPoint(x: size.width * 0.35, y: size.height * 0.5))
                    
                    
                    path.addLine(to: CGPoint(x: size.width * 0.15, y: size.height * 0.35))
                    
                    
                    path.addLine(to: CGPoint(x: size.width * 0.25, y: size.height * 0.65))
                    
                    path.closeSubpath()
                    
                    
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
            
             context.fill(
                Path { path in
                    path.addEllipse(in: CGRect(x: size.width * 0.13, y: size.height * 0.33, width: 4, height: 4))
                    path.addEllipse(in: CGRect(x: size.width * 0.48, y: size.height * 0.23, width: 4, height: 4))
                    path.addEllipse(in: CGRect(x: size.width * 0.83, y: size.height * 0.33, width: 4, height: 4))
                },
                with: .color(color)
            )
        }
        .frame(width: 44, height: 44)
    }
}

struct BankAccountsSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            
            context.stroke(
                Path { path in
                   
                    path.move(to: CGPoint(x: size.width * 0.30, y: size.height * 0.65))
                    path.addLine(to: CGPoint(x: size.width * 0.30, y: size.height * 0.40))
                    path.addLine(to: CGPoint(x: size.width * 0.50, y: size.height * 0.30))
                    path.addLine(to: CGPoint(x: size.width * 0.70, y: size.height * 0.40))
                    path.addLine(to: CGPoint(x: size.width * 0.70, y: size.height * 0.65))
                    
                    
                    path.move(to: CGPoint(x: size.width * 0.38, y: size.height * 0.45))
                    path.addLine(to: CGPoint(x: size.width * 0.38, y: size.height * 0.60))
                    
                    path.move(to: CGPoint(x: size.width * 0.50, y: size.height * 0.45))
                    path.addLine(to: CGPoint(x: size.width * 0.50, y: size.height * 0.60))
                    
                    path.move(to: CGPoint(x: size.width * 0.62, y: size.height * 0.45))
                    path.addLine(to: CGPoint(x: size.width * 0.62, y: size.height * 0.60))
                    
                    
                    path.move(to: CGPoint(x: size.width * 0.25, y: size.height * 0.65))
                    path.addLine(to: CGPoint(x: size.width * 0.75, y: size.height * 0.65))
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
            
            context.stroke(
                Path { path in
                    
                    path.addArc(
                        center: CGPoint(x: size.width * 0.60, y: size.height * 0.55),
                        radius: size.width * 0.05,
                        startAngle: .degrees(-45),
                        endAngle: .degrees(135),
                        clockwise: false
                    )
                    
                   
                    path.addArc(
                        center: CGPoint(x: size.width * 0.68, y: size.height * 0.47),
                        radius: size.width * 0.05,
                        startAngle: .degrees(135),
                        endAngle: .degrees(315),
                        clockwise: false
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 44, height: 44)
    }
}

struct AIAdvisorSettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            let color = Color(hex: "#130138")
            
            
            context.stroke(
                Path { path in
                    
                    path.move(to: CGPoint(x: size.width * 0.30, y: size.height * 0.45))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.30, y: size.height * 0.65),
                        control1: CGPoint(x: size.width * 0.25, y: size.height * 0.50),
                        control2: CGPoint(x: size.width * 0.25, y: size.height * 0.60)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.50, y: size.height * 0.70),
                        control1: CGPoint(x: size.width * 0.35, y: size.height * 0.68),
                        control2: CGPoint(x: size.width * 0.42, y: size.height * 0.70)
                    )
                    
                    
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.70, y: size.height * 0.65),
                        control1: CGPoint(x: size.width * 0.58, y: size.height * 0.70),
                        control2: CGPoint(x: size.width * 0.65, y: size.height * 0.68)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.70, y: size.height * 0.45),
                        control1: CGPoint(x: size.width * 0.75, y: size.height * 0.60),
                        control2: CGPoint(x: size.width * 0.75, y: size.height * 0.50)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.50, y: size.height * 0.30),
                        control1: CGPoint(x: size.width * 0.70, y: size.height * 0.35),
                        control2: CGPoint(x: size.width * 0.60, y: size.height * 0.30)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.30, y: size.height * 0.45),
                        control1: CGPoint(x: size.width * 0.40, y: size.height * 0.30),
                        control2: CGPoint(x: size.width * 0.30, y: size.height * 0.35)
                    )
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round)
            )
            
            
            context.stroke(
                Path { path in
                    
                    path.move(to: CGPoint(x: size.width * 0.50, y: size.height * 0.38))
                    path.addLine(to: CGPoint(x: size.width * 0.50, y: size.height * 0.45))
                    
                   
                    path.move(to: CGPoint(x: size.width * 0.58, y: size.height * 0.42))
                    path.addLine(to: CGPoint(x: size.width * 0.53, y: size.height * 0.45))
                    
                    
                    path.move(to: CGPoint(x: size.width * 0.42, y: size.height * 0.42))
                    path.addLine(to: CGPoint(x: size.width * 0.47, y: size.height * 0.45))
                },
                with: .color(color),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
            )
            
           
            context.fill(
                Path { path in
                    path.addEllipse(in: CGRect(
                        x: size.width * 0.48,
                        y: size.height * 0.48,
                        width: size.width * 0.04,
                        height: size.height * 0.04
                    ))
                },
                with: .color(color)
            )
        }
        .frame(width: 44, height: 44)
    }
}
