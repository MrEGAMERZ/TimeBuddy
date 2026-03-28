import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss
    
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
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Privacy Policy")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [primaryColor, secondaryColor],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Last updated: November 2025")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        // Content Sections
                        PolicySection(
                            title: "1. Information We Collect",
                            content: """
                            TimeBuddy collects the following information to provide you with the best experience:
                            
                            • Account Information: Name, email address, and authentication credentials
                            • Task Data: Tasks, schedules, priorities, and completion status
                            • Usage Data: App usage patterns and preferences
                            • Device Information: Device type and operating system version
                            """
                        )
                        
                        PolicySection(
                            title: "2. How We Use Your Information",
                            content: """
                            We use your information to:
                            
                            • Provide and improve our services
                            • Personalize your experience
                            • Send important updates and notifications
                            • Analyze app usage to enhance features
                            • Ensure security and prevent fraud
                            """
                        )
                        
                        PolicySection(
                            title: "3. Data Storage and Security",
                            content: """
                            Your data security is our priority:
                            
                            • All data is encrypted in transit and at rest
                            • We use Firebase for secure cloud storage
                            • Your personal information is never shared with third parties
                            • You can delete your account and data at any time
                            """
                        )
                        
                        PolicySection(
                            title: "4. Your Rights",
                            content: """
                            You have the right to:
                            
                            • Access your personal data
                            • Request data deletion
                            • Update or correct your information
                            • Export your data
                            • Opt-out of non-essential communications
                            """
                        )
                        
                        PolicySection(
                            title: "5. Third-Party Services",
                            content: """
                            TimeBuddy uses the following third-party services:
                            
                            • Firebase Authentication for secure login
                            • Firebase Firestore for data storage
                            • Google Sign-In (optional) for authentication
                            
                            These services have their own privacy policies.
                            """
                        )
                        
                        PolicySection(
                            title: "6. Children's Privacy",
                            content: """
                            TimeBuddy is not intended for users under the age of 13. We do not knowingly collect personal information from children under 13. If you believe we have collected information from a child under 13, please contact us immediately.
                            """
                        )
                        
                        PolicySection(
                            title: "7. Changes to This Policy",
                            content: """
                            We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last updated" date.
                            """
                        )
                        
                        PolicySection(
                            title: "8. Contact Us",
                            content: """
                            If you have any questions about this Privacy Policy, please contact us at:
                            
                            Email: privacy@timebuddy.app
                            """
                        )
                    }
                    .padding(.bottom, 40)
                }
            }
#if os(iOS)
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
#elseif os(macOS)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle")
                    }
                    .help("Close")
                }
            }
#endif
        }
    }
}

// MARK: - Policy Section Component
struct PolicySection: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            Text(content)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
        .padding(20)
#if os(iOS)
        .background(Color(uiColor: .systemBackground))
#elseif os(macOS)
        .background(Color(nsColor: .windowBackgroundColor))
#else
        .background(Color.tbPageBackground)
#endif
        .cornerRadius(16)
        .shadow(color: Color.tbCardShadow, radius: 8, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
}

#Preview {
    PrivacyPolicyView()
}
