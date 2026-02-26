import SwiftUI
import UIKit

enum DS {
    enum Colors {
        static let background = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.08, green: 0.09, blue: 0.10, alpha: 1) : UIColor(red: 0.96, green: 0.95, blue: 0.93, alpha: 1)
        })
        static let primary = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.38, green: 0.84, blue: 0.80, alpha: 1) : UIColor(red: 0.06, green: 0.44, blue: 0.41, alpha: 1)
        })
        static let secondary = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.78, green: 0.82, blue: 0.82, alpha: 1) : UIColor(red: 0.17, green: 0.23, blue: 0.23, alpha: 1)
        })
        static let accent = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.95, green: 0.61, blue: 0.56, alpha: 1) : UIColor(red: 0.91, green: 0.56, blue: 0.48, alpha: 1)
        })
        static let card = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.13, green: 0.14, blue: 0.15, alpha: 1) : UIColor.white
        })
        static let textPrimary = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.93, green: 0.94, blue: 0.94, alpha: 1) : UIColor(red: 0.14, green: 0.19, blue: 0.19, alpha: 1)
        })
        static let textSecondary = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.68, green: 0.71, blue: 0.71, alpha: 1) : UIColor(red: 0.29, green: 0.35, blue: 0.35, alpha: 1)
        })
        static let border = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor.white.withAlphaComponent(0.08) : UIColor.black.withAlphaComponent(0.08)
        })
        static let glow = Color(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(red: 0.18, green: 0.36, blue: 0.35, alpha: 0.6) : UIColor(red: 0.15, green: 0.45, blue: 0.43, alpha: 0.2)
        })
    }

    enum Spacing {
        static let xs: CGFloat = 6
        static let s: CGFloat = 10
        static let m: CGFloat = 16
        static let l: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let s: CGFloat = 10
        static let m: CGFloat = 16
        static let l: CGFloat = 24
    }

    enum Shadow {
        static let card = ShadowStyle(color: .black.opacity(0.12), radius: 14, x: 0, y: 8)
        static let button = ShadowStyle(color: .black.opacity(0.18), radius: 12, x: 0, y: 6)
    }
}

struct ShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

extension View {
    func cardShadow(_ style: ShadowStyle = DS.Shadow.card) -> some View {
        shadow(color: style.color, radius: style.radius, x: style.x, y: style.y)
    }
}

extension Font {
    static func dsTitle() -> Font { .custom("Avenir Next", size: 26).weight(.semibold) }
    static func dsHeadline() -> Font { .custom("Avenir Next", size: 20).weight(.semibold) }
    static func dsBody() -> Font { .system(size: 16, weight: .regular, design: .default) }
    static func dsCaption() -> Font { .system(size: 13, weight: .regular, design: .default) }
}
