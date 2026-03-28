import SwiftUI

struct TermsOfServiceView: View {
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
                            Text("Terms of Service")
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
                            title: "1. Acceptance of Terms",
                            content: """
                            By accessing and using TimeBuddy, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to these terms, please do not use our service.
                            """
                        )
                        
                        PolicySection(
                            title: "2. Description of Service",
                            content: """
                            TimeBuddy is a productivity application that helps you manage tasks, schedules, and track your time. We provide:
                            
                            • Task management and scheduling
                            • Time tracking and focus sessions
                            • Productivity analytics
                            • Cloud synchronization across devices
                            """
                        )
                        
                        PolicySection(
                            title: "3. User Accounts",
                            content: """
                            To use TimeBuddy, you must:
                            
                            • Create an account with accurate information
                            • Maintain the security of your account
                            • Be at least 13 years old
                            • Not share your account with others
                            • Notify us immediately of any unauthorized access
                            """
                        )
                        
                        PolicySection(
                            title: "4. User Responsibilities",
                            content: """
                            You agree to:
                            
                            • Use the service only for lawful purposes
                            • Not attempt to gain unauthorized access
                            • Not interfere with the service's operation
                            • Not use the service to transmit harmful code
                            • Respect other users' privacy and rights
                            """
                        )
                        
                        PolicySection(
                            title: "5. Intellectual Property",
                            content: """
                            All content, features, and functionality of TimeBuddy are owned by us and are protected by international copyright, trademark, and other intellectual property laws. You may not reproduce, distribute, or create derivative works without our permission.
                            """
                        )
                        
                        PolicySection(
                            title: "6. Service Availability",
                            content: """
                            We strive to provide reliable service but do not guarantee:
                            
                            • Uninterrupted or error-free service
                            • That the service will meet all your requirements
                            • That defects will be corrected immediately
                            
                            We reserve the right to modify or discontinue the service at any time.
                            """
                        )
                        
                        PolicySection(
                            title: "7. Limitation of Liability",
                            content: """
                            TimeBuddy is provided "as is" without warranties. We are not liable for any indirect, incidental, or consequential damages arising from your use of the service.
                            """
                        )
                        
                        PolicySection(
                            title: "8. Termination",
                            content: """
                            We may terminate or suspend your account immediately, without prior notice, for conduct that we believe violates these Terms of Service or is harmful to other users, us, or third parties.
                            """
                        )
                        
                        PolicySection(
                            title: "9. Changes to Terms",
                            content: """
                            We reserve the right to modify these terms at any time. We will notify users of any material changes. Continued use of the service after changes constitutes acceptance of the new terms.
                            """
                        )
                        
                        PolicySection(
                            title: "10. Contact Information",
                            content: """
                            For questions about these Terms of Service, please contact us at:
                            
                            Email: support@timebuddy.app
                            """
                        )
                    }
                    .padding(.bottom, 40)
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
        }
    }
}

#Preview {
    TermsOfServiceView()
}

