import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showPrivacyPolicy = false
    @State private var showTermsOfService = false
    
    private let primaryColor = Color(hex: "667eea")
    private let secondaryColor = Color(hex: "764ba2")
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient Background
                LinearGradient(
                    colors: [
                        Color(hex: "667eea").opacity(0.05),
                        Color(hex: "764ba2").opacity(0.05),
                        Color.tbPageBackground
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // App Icon and Name
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [primaryColor, secondaryColor],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                    .shadow(color: primaryColor.opacity(0.3), radius: 20, x: 0, y: 10)
                                
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                            }
                            
                            Text("TimeBuddy")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [primaryColor, secondaryColor],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Master Your Time, Master Your Life")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 40)
                        
                        // Version Info
                        VStack(spacing: 12) {
                            Text("Version 1.0.0")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("Build 1")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(20)
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
                        .padding(.horizontal, 20)
                        
                        // About Text
                        VStack(alignment: .leading, spacing: 16) {
                            Text("About TimeBuddy")
                                .font(.system(size: 22, weight: .bold))
                            
                            Text("TimeBuddy is a comprehensive productivity app designed to help you manage your tasks, track your time, and boost your productivity. With intuitive features like task scheduling, focus sessions, and detailed analytics, TimeBuddy empowers you to take control of your time and achieve your goals.")
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                                .lineSpacing(4)
                            
                            Text("Features")
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top, 8)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                FeatureRow(icon: "checklist", text: "Smart Task Management")
                                FeatureRow(icon: "calendar", text: "Calendar Integration")
                                FeatureRow(icon: "timer", text: "Focus Mode Sessions")
                                FeatureRow(icon: "chart.bar.fill", text: "Productivity Analytics")
                                FeatureRow(icon: "icloud.fill", text: "Cloud Synchronization")
                            }
                        }
                        .padding(20)
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.tbCardShadow, radius: 12, x: 0, y: 4)
                        .padding(.horizontal, 20)
                        
                        // Links Section
                        VStack(spacing: 16) {
                            LinkButton(
                                icon: "doc.text.fill",
                                title: "Privacy Policy",
                                color: primaryColor
                            ) {
                                showPrivacyPolicy = true
                            }
                            
                            LinkButton(
                                icon: "doc.text.fill",
                                title: "Terms of Service",
                                color: secondaryColor
                            ) {
                                showTermsOfService = true
                            }
                            
                            LinkButton(
                                icon: "envelope.fill",
                                title: "Contact Us",
                                color: Color.blue
                            ) {
                                if let url = URL(string: "mailto:support@timebuddy.app") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showTermsOfService) {
                TermsOfServiceView()
            }
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Color(hex: "667eea"))
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Link Button
struct LinkButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
        }
    }
}

#Preview {
    AboutView()
}

