//
//  TimeBuddyTheme.swift
//  TimeBuddy
//
//  Dark-mode–aware semantic colors for consistent UI in light and dark mode.
//

import SwiftUI

// MARK: - Adaptive Colors
extension Color {
    /// Page gradient end color — use instead of hardcoded white in gradients.
    /// Resolves to system background (e.g. dark gray/black in dark mode).
    static var tbPageBackground: Color {
        Color(.systemBackground)
    }
    
    /// Card shadow color — subtle in both modes.
    static var tbCardShadow: Color {
        Color.primary.opacity(0.06)
    }
    
    /// Secondary fill for buttons (e.g. “Continue with Google”) — adapts to appearance.
    static var tbSecondaryFill: Color {
        Color(.secondarySystemFill)
    }
    
    /// Grouped background for list-style screens (e.g. Profile).
    static var tbGroupedBackground: Color {
        Color(.systemGroupedBackground)
    }
}
