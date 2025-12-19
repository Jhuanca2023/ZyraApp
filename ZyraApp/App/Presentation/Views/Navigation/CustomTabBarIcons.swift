import SwiftUI


struct WalletIcon: View {
    var body: some View {
        Canvas { context, size in
           
            context.fill(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.9167, y: size.height * 0.4566))
                    path.addLine(to: CGPoint(x: size.width * 0.9167, y: size.height * 0.5434))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.875, y: size.height * 0.5856),
                        control1: CGPoint(x: size.width * 0.9167, y: size.height * 0.5655),
                        control2: CGPoint(x: size.width * 0.8976, y: size.height * 0.5844)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.7905, y: size.height * 0.5856))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.7048, y: size.height * 0.5075),
                        control1: CGPoint(x: size.width * 0.7483, y: size.height * 0.5525),
                        control2: CGPoint(x: size.width * 0.7048, y: size.height * 0.5314)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.7262, y: size.height * 0.4396),
                        control1: CGPoint(x: size.width * 0.7024, y: size.height * 0.4821),
                        control2: CGPoint(x: size.width * 0.7095, y: size.height * 0.458)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.7405, y: size.height * 0.4122),
                        control1: CGPoint(x: size.width * 0.7357, y: 0.4303 * size.height),
                        control2: CGPoint(x: size.width * 0.7405, y: size.height * 0.4208)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.875, y: size.height * 0.4122))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.9167, y: size.height * 0.4566),
                        control1: CGPoint(x: size.width * 0.8976, y: size.height * 0.4133),
                        control2: CGPoint(x: size.width * 0.9167, y: size.height * 0.4333)
                    )
                    path.closeSubpath()
                },
                with: .color(.white)
            )
            
           
            context.fill(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.8529, y: size.height * 0.6479))
                    path.addLine(to: CGPoint(x: size.width * 0.7905, y: size.height * 0.6479))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.7131, y: size.height * 0.5125),
                        control1: CGPoint(x: size.width * 0.7131, y: size.height * 0.5884),
                        control2: CGPoint(x: size.width * 0.6417, y: size.height * 0.5312)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.6369, y: size.height * 0.4865),
                        control1: CGPoint(x: size.width * 0.6584, y: size.height * 0.4705),
                        control2: CGPoint(x: size.width * 0.6869, y: size.height * 0.4615)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.6857, y: size.height * 0.3957),
                        control1: CGPoint(x: size.width * 0.6488, y: size.height * 0.4615),
                        control2: CGPoint(x: size.width * 0.6655, y: size.height * 0.4312)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.6976, y: size.height * 0.1484),
                        control1: CGPoint(x: size.width * 0.7214, y: size.height * 0.3313),
                        control2: CGPoint(x: size.width * 0.7881, y: size.height * 0.2288)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.6667, y: size.height * 0.1458),
                        control1: CGPoint(x: size.width * 0.6881, y: size.height * 0.1318),
                        control2: CGPoint(x: size.width * 0.6786, y: size.height * 0.1316)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.2917, y: size.height * 0.1458))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.2583, y: size.height * 0.1484),
                        control1: CGPoint(x: size.width * 0.2798, y: size.height * 0.1459),
                        control2: CGPoint(x: size.width * 0.2688, y: size.height * 0.1464)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.0833, y: size.height * 0.3547),
                        control1: CGPoint(x: size.width * 0.1517, y: size.height * 0.1883),
                        control2: CGPoint(x: size.width * 0.0833, y: size.height * 0.2405)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.0833, y: size.height * 0.6458))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.2917, y: size.height * 0.8542),
                        control1: CGPoint(x: size.width * 0.0833, y: size.height * 0.7608),
                        control2: CGPoint(x: size.width * 0.1767, y: size.height * 0.8542)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.6667, y: size.height * 0.8542))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.875, y: size.height * 0.6708),
                        control1: CGPoint(x: size.width * 0.7833, y: size.height * 0.8542),
                        control2: CGPoint(x: size.width * 0.8565, y: size.height * 0.7813)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.8529, y: size.height * 0.6479),
                        control1: CGPoint(x: size.width * 0.875, y: size.height * 0.6622),
                        control2: CGPoint(x: size.width * 0.8655, y: size.height * 0.6479)
                    )
                    path.closeSubpath()
                    
                    path.move(to: CGPoint(x: size.width * 0.5417, y: size.height * 0.4062))
                    path.addLine(to: CGPoint(x: size.width * 0.2917, y: size.height * 0.4062))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.2604, y: size.height * 0.375),
                        control1: CGPoint(x: size.width * 0.2745, y: size.height * 0.4062),
                        control2: CGPoint(x: size.width * 0.2604, y: size.height * 0.3921)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.2917, y: size.height * 0.3437),
                        control1: CGPoint(x: size.width * 0.2604, y: size.height * 0.3578),
                        control2: CGPoint(x: size.width * 0.2745, y: size.height * 0.3437)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.5417, y: size.height * 0.3437))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.5729, y: size.height * 0.375),
                        control1: CGPoint(x: size.width * 0.5588, y: size.height * 0.3437),
                        control2: CGPoint(x: size.width * 0.5729, y: size.height * 0.3578)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.5417, y: size.height * 0.4062),
                        control1: CGPoint(x: size.width * 0.5729, y: size.height * 0.3921),
                        control2: CGPoint(x: size.width * 0.5588, y: size.height * 0.4062)
                    )
                    path.closeSubpath()
                },
                with: .color(.white)
            )
        }
        .frame(width: 28, height: 28)
    }
}


struct ChartIcon: View {
    var body: some View {
        Canvas { context, size in
            
            context.stroke(
                Path { path in
                    let rect = CGRect(
                        x: size.width * 0.0833,
                        y: size.height * 0.0833,
                        width: size.width * 0.8334,
                        height: size.height * 0.8334
                    )
                    path.addRoundedRect(in: rect, cornerSize: CGSize(width: 4, height: 4))
                },
                with: .color(.white),
                lineWidth: 2
            )
            
            
            context.stroke(
                Path { path in
                    let rect = CGRect(
                        x: size.width * 0.5625,
                        y: size.height * 0.2292,
                        width: size.width * 0.1667,
                        height: size.height * 0.5416
                    )
                    path.addRoundedRect(in: rect, cornerSize: CGSize(width: 2, height: 2))
                },
                with: .color(.white),
                lineWidth: 2
            )
            
            
            context.stroke(
                Path { path in
                    let rect = CGRect(
                        x: size.width * 0.2708,
                        y: size.height * 0.4583,
                        width: size.width * 0.1667,
                        height: size.height * 0.3125
                    )
                    path.addRoundedRect(in: rect, cornerSize: CGSize(width: 2, height: 2))
                },
                with: .color(.white),
                lineWidth: 2
            )
        }
        .frame(width: 28, height: 28)
    }
}


struct BellIcon: View {
    var body: some View {
        Canvas { context, size in
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.5, y: size.height * 0.2683))
                    path.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.407))
                },
                with: .color(.white),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
            
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.5008, y: size.height * 0.0833))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.2233, y: size.height * 0.3608),
                        control1: CGPoint(x: size.width * 0.3475, y: size.height * 0.0833),
                        control2: CGPoint(x: size.width * 0.2233, y: size.height * 0.2075)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.2233, y: size.height * 0.4476))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.1971, y: size.height * 0.5434),
                        control1: CGPoint(x: size.width * 0.2233, y: size.height * 0.4809),
                        control2: CGPoint(x: size.width * 0.2119, y: size.height * 0.5167)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.1441, y: size.height * 0.6381))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.1941, y: size.height * 0.7673),
                        control1: CGPoint(x: size.width * 0.1117, y: size.height * 0.6863),
                        control2: CGPoint(x: size.width * 0.1346, y: size.height * 0.7673)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.8077, y: size.height * 0.7673),
                        control1: CGPoint(x: size.width * 0.3933, y: size.height * 0.8334),
                        control2: CGPoint(x: size.width * 0.6087, y: size.height * 0.8334)
                    )
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.8579, y: size.height * 0.6381),
                        control1: CGPoint(x: size.width * 0.8683, y: size.height * 0.7673),
                        control2: CGPoint(x: size.width * 0.8917, y: size.height * 0.6892)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.8048, y: size.height * 0.5434))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.7787, y: size.height * 0.4476),
                        control1: CGPoint(x: size.width * 0.7905, y: size.height * 0.5167),
                        control2: CGPoint(x: size.width * 0.7787, y: size.height * 0.4798)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.7787, y: size.height * 0.3608))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.5008, y: size.height * 0.0833),
                        control1: CGPoint(x: size.width * 0.7762, y: size.height * 0.2083),
                        control2: CGPoint(x: size.width * 0.6533, y: size.height * 0.0833)
                    )
                    path.closeSubpath()
                },
                with: .color(.white),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
            
          
            context.stroke(
                Path { path in
                    path.addArc(
                        center: CGPoint(x: size.width * 0.5, y: size.height * 0.7844),
                        radius: size.width * 0.1375,
                        startAngle: .degrees(180),
                        endAngle: .degrees(0),
                        clockwise: false
                    )
                },
                with: .color(.white),
                style: StrokeStyle(lineWidth: 2)
            )
        }
        .frame(width: 28, height: 28)
    }
}


struct SettingsIcon: View {
    var body: some View {
        Canvas { context, size in
            
            context.stroke(
                Path { path in
                    path.move(to: CGPoint(x: size.width * 0.125, y: size.height * 0.3796))
                    path.addLine(to: CGPoint(x: size.width * 0.125, y: size.height * 0.62))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.2083, y: size.height * 0.7645),
                        control1: CGPoint(x: size.width * 0.125, y: size.height * 0.62),
                        control2: CGPoint(x: size.width * 0.125, y: size.height * 0.7083)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.4375, y: size.height * 0.8971))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.5625, y: size.height * 0.8971),
                        control1: CGPoint(x: size.width * 0.4721, y: size.height * 0.9278),
                        control2: CGPoint(x: size.width * 0.5279, y: size.height * 0.9278)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.7917, y: size.height * 0.7645))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.875, y: size.height * 0.62),
                        control1: CGPoint(x: size.width * 0.875, y: size.height * 0.7083),
                        control2: CGPoint(x: size.width * 0.875, y: size.height * 0.62)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.875, y: size.height * 0.3796))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.7917, y: size.height * 0.2355),
                        control1: CGPoint(x: size.width * 0.875, y: size.height * 0.2917),
                        control2: CGPoint(x: size.width * 0.875, y: size.height * 0.2917)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.5625, y: size.height * 0.1029))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.4375, y: size.height * 0.1029),
                        control1: CGPoint(x: size.width * 0.5279, y: size.height * 0.0722),
                        control2: CGPoint(x: size.width * 0.4721, y: size.height * 0.0722)
                    )
                    path.addLine(to: CGPoint(x: size.width * 0.2083, y: size.height * 0.2355))
                    path.addCurve(
                        to: CGPoint(x: size.width * 0.125, y: size.height * 0.3796),
                        control1: CGPoint(x: size.width * 0.125, y: size.height * 0.2917),
                        control2: CGPoint(x: size.width * 0.125, y: size.height * 0.2917)
                    )
                    path.closeSubpath()
                },
                with: .color(.white),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
            
           
            context.stroke(
                Path { path in
                    path.addEllipse(in: CGRect(
                        x: size.width * 0.375,
                        y: size.height * 0.375,
                        width: size.width * 0.25,
                        height: size.height * 0.25
                    ))
                },
                with: .color(.white),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 28, height: 28)
    }
}
