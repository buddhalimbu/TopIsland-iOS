import SwiftUI

/// Original wallpaper: layered mountains at dusk, like the samples.
struct Wallpaper: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                LinearGradient(colors: [Color(red: 0.11, green: 0.09, blue: 0.31),
                                        Color(red: 0.59, green: 0.2, blue: 0.55),
                                        Color(red: 1, green: 0.55, blue: 0.36)],
                               startPoint: .top, endPoint: .bottom)
                RadialGradient(colors: [Color(red: 1, green: 0.8, blue: 0.55).opacity(0.7), .clear],
                               center: UnitPoint(x: 0.68, y: 0.56), startRadius: 4, endRadius: w * 0.5)
                ridge(w: w, h: h, base: 0.56, seed: 1).fill(Color(red: 0.46, green: 0.24, blue: 0.55))
                ridge(w: w, h: h, base: 0.63, seed: 2).fill(Color(red: 0.34, green: 0.16, blue: 0.44))
                ridge(w: w, h: h, base: 0.71, seed: 3).fill(Color(red: 0.23, green: 0.11, blue: 0.34))
                ridge(w: w, h: h, base: 0.8, seed: 4).fill(Color(red: 0.13, green: 0.07, blue: 0.23))
                ridge(w: w, h: h, base: 0.9, seed: 5).fill(Color(red: 0.07, green: 0.04, blue: 0.13))
            }
        }
        .ignoresSafeArea()
    }

    private func ridge(w: CGFloat, h: CGFloat, base: CGFloat, seed: Int) -> Path {
        var p = Path()
        let n = 8 + seed * 2
        p.move(to: CGPoint(x: 0, y: h))
        for i in 0...n {
            let x = w * CGFloat(i) / CGFloat(n)
            let wave = sin(Double(i) * 1.7 + Double(seed) * 2.1) * 0.5 + sin(Double(i) * 0.9 + Double(seed)) * 0.5
            let y = h * (base - 0.06 * CGFloat(abs(wave)))
            p.addLine(to: CGPoint(x: x, y: y))
        }
        p.addLine(to: CGPoint(x: w, y: h))
        p.closeSubpath()
        return p
    }
}

/// A simple racing scene for trying the landscape popup.
struct GameScene: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                LinearGradient(colors: [Color(red: 0.35, green: 0.67, blue: 1), Color(red: 1, green: 0.78, blue: 0.59)],
                               startPoint: .top, endPoint: .bottom)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.6)); p.addLine(to: CGPoint(x: w * 0.2, y: h * 0.4))
                    p.addLine(to: CGPoint(x: w * 0.36, y: h * 0.55)); p.addLine(to: CGPoint(x: w * 0.56, y: h * 0.34))
                    p.addLine(to: CGPoint(x: w * 0.76, y: h * 0.52)); p.addLine(to: CGPoint(x: w, y: h * 0.36))
                    p.addLine(to: CGPoint(x: w, y: h)); p.addLine(to: CGPoint(x: 0, y: h)); p.closeSubpath()
                }.fill(Color(red: 0.27, green: 0.59, blue: 0.43))
                Path { p in
                    p.move(to: CGPoint(x: w * 0.4, y: h * 0.64)); p.addLine(to: CGPoint(x: w * 0.6, y: h * 0.64))
                    p.addLine(to: CGPoint(x: w * 0.9, y: h)); p.addLine(to: CGPoint(x: w * 0.1, y: h)); p.closeSubpath()
                }.fill(Color(red: 0.24, green: 0.24, blue: 0.28))
                RoundedRectangle(cornerRadius: 12).fill(Color(red: 0.9, green: 0.2, blue: 0.27))
                    .frame(width: w * 0.12, height: h * 0.13).position(x: w * 0.5, y: h * 0.84)
                VStack(alignment: .trailing) {
                    Text("12,480").font(.system(size: 22, weight: .bold))
                    Text("LAP 2/3").font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Text("186 km/h").font(.system(size: 26, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(24)
            }
        }
        .ignoresSafeArea()
    }
}
