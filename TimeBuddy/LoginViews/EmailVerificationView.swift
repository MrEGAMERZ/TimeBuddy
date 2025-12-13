//
//  EmailVerificationView.swift
//  TimeBuddy
//
//  Created by MAIN on 12/9/25.

//  EmailVerificationView.swift
//  TimeBuddy
//

import SwiftUI

struct EmailVerificationView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var isChecking = false
    @State private var showResendSuccess = false
    @State private var showResendError = false
    @State private var errorMessage = ""
    @State private var canResend = true
    @State private var countdown = 0
    
    private let primaryColor = Color(hex: "667eea")
    private let secondaryColor = Color(hex: "764ba2")
    
    var body: some View {
        ZStack {
            // Gradient Background
            LinearGradient(
                gradient: Gradient(colors: [primaryColor, secondaryColor]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 20) {
                    // Email Icon Animation
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 140, height: 140)
                        
                        Image(systemName: "envelope.open.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 60)
                    
                    Text("Verify Your Email")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("We've sent a verification link to:")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.9))
                    
                    Text(authManager.firebaseUser?.email ?? "your email")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 40)
                }
                
                // Main Content Card
                VStack(spacing: 24) {
                    // Instructions
                    VStack(alignment: .leading, spacing: 16) {
                        InstructionRow(number: "1", text: "Check your email inbox")
                        InstructionRow(number: "2", text: "Click the verification link")
                        InstructionRow(number: "3", text: "Return here and tap 'I've Verified'")
                    }
                    .padding(.top, 20)
                    
                    // Success/Error Messages
                    if showResendSuccess {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Verification email sent!")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.green)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    if showResendError {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(errorMessage)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.red)
                        }
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    // Action Buttons
                    VStack(spacing: 16) {
                        // I've Verified Button
                        Button(action: checkVerification) {
                            HStack {
                                if isChecking {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "checkmark.seal.fill")
                                    Text("I've Verified My Email")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [primaryColor, secondaryColor]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: primaryColor.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .disabled(isChecking)
                        
                        // Resend Email Button
                        Button(action: resendEmail) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                if countdown > 0 {
                                    Text("Resend in \(countdown)s")
                                        .font(.system(size: 16, weight: .semibold))
                                } else {
                                    Text("Resend Verification Email")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .foregroundColor(canResend ? primaryColor : .gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color(.systemGray6))
                            .cornerRadius(16)
                        }
                        .disabled(!canResend || countdown > 0)
                        
                        // Sign Out Button
                        Button(action: {
                            authManager.logout()
                        }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                Text("Use Different Account")
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .foregroundColor(.secondary)
                        }
                        .padding(.top, 8)
                    }
                    
                    // Help Text
                    VStack(spacing: 8) {
                        Text("Didn't receive the email?")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        Text("Check your spam folder or try resending")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
                .padding(30)
                .background(Color(.systemBackground))
                .cornerRadius(30)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Check Verification
    private func checkVerification() {
        isChecking = true
        showResendSuccess = false
        showResendError = false
        
        authManager.checkVerificationStatus { isVerified in
            isChecking = false
            
            if !isVerified {
                errorMessage = "Email not verified yet. Please click the link in your email."
                showResendError = true
                
                // Hide error after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    showResendError = false
                }
            }
            // If verified, the auth state listener will automatically log them in
        }
    }
    
    // MARK: - Resend Email
    private func resendEmail() {
        showResendSuccess = false
        showResendError = false
        
        authManager.resendVerificationEmail { success, message in
            if success {
                showResendSuccess = true
                startCountdown()
                
                // Hide success message after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    showResendSuccess = false
                }
            } else {
                errorMessage = message ?? "Failed to resend email"
                showResendError = true
                
                // Hide error after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    showResendError = false
                }
            }
        }
    }
    
    // MARK: - Countdown Timer
    private func startCountdown() {
        canResend = false
        countdown = 60 // 60 seconds cooldown
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 0 {
                countdown -= 1
            } else {
                timer.invalidate()
                canResend = true
            }
        }
    }
}

// MARK: - Instruction Row
struct InstructionRow: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "667eea").opacity(0.2), Color(hex: "764ba2").opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                
                Text(number)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
        }
    }
}

#Preview {
    EmailVerificationView()
        .environmentObject(AuthManager())
}
