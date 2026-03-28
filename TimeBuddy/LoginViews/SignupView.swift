import SwiftUI
import GoogleSignIn

struct SignupView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthManager
    
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showPassword: Bool = false
    @State private var showConfirmPassword: Bool = false
    @State private var agreeToTerms: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var showError: Bool = false
    
    // Password validation states
    @State private var hasMinLength: Bool = false
    @State private var hasUppercase: Bool = false
    @State private var hasNumber: Bool = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "667eea"), Color(hex: "764ba2")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 0) {
                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "person.crop.circle.badge.plus")
                                .font(.system(size: 60))
                                .foregroundColor(.white)
                                .padding(.top, 40)
                            
                            Text("Create Account")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Join Timebuddy to start managing your time")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                                .padding(.bottom, 30)
                        }
                        
                        // Sign Up Form Card
                        VStack(alignment: .leading, spacing: 18) {
                            // Error Message
                            if showError, let error = errorMessage {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(error)
                                        .font(.system(size: 13))
                                        .foregroundColor(.red)
                                }
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            // Full Name Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Full Name")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.gray)
                                        .frame(width: 20)
                                    
                                    TextField("John Doe", text: $fullName)
                                        .textContentType(.name)
                                        .autocapitalization(.words)
                                        .disabled(isLoading)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                            
                            // Email Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(.gray)
                                        .frame(width: 20)
                                    
                                    TextField("student@university.edu", text: $email)
                                        .textContentType(.emailAddress)
                                        .keyboardType(.emailAddress)
                                        .autocapitalization(.none)
                                        .autocorrectionDisabled()
                                        .disabled(isLoading)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                            
                            // Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(.gray)
                                        .frame(width: 20)
                                    
                                    if showPassword {
                                        TextField("Create a password", text: $password)
                                            .textContentType(.newPassword)
                                            .disabled(isLoading)
                                            .onChange(of: password) { newValue in
                                                validatePassword(newValue)
                                            }
                                    } else {
                                        SecureField("Create a password", text: $password)
                                            .textContentType(.newPassword)
                                            .disabled(isLoading)
                                            .onChange(of: password) { newValue in
                                                validatePassword(newValue)
                                            }
                                    }
                                    
                                    Button(action: {
                                        showPassword.toggle()
                                    }) {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                    .disabled(isLoading)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                
                                // Password Requirements
                                if !password.isEmpty {
                                    VStack(alignment: .leading, spacing: 6) {
                                        PasswordRequirement(text: "At least 8 characters", isMet: hasMinLength)
                                        PasswordRequirement(text: "One uppercase letter", isMet: hasUppercase)
                                        PasswordRequirement(text: "One number", isMet: hasNumber)
                                    }
                                    .padding(.top, 5)
                                }
                            }
                            
                            // Confirm Password Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(.gray)
                                        .frame(width: 20)
                                    
                                    if showConfirmPassword {
                                        TextField("Confirm your password", text: $confirmPassword)
                                            .textContentType(.newPassword)
                                            .disabled(isLoading)
                                    } else {
                                        SecureField("Confirm your password", text: $confirmPassword)
                                            .textContentType(.newPassword)
                                            .disabled(isLoading)
                                    }
                                    
                                    Button(action: {
                                        showConfirmPassword.toggle()
                                    }) {
                                        Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                    .disabled(isLoading)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                
                                // Password match indicator
                                if !confirmPassword.isEmpty && !password.isEmpty {
                                    HStack(spacing: 5) {
                                        Image(systemName: password == confirmPassword ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundColor(password == confirmPassword ? .green : .red)
                                            .font(.system(size: 12))
                                        Text(password == confirmPassword ? "Passwords match" : "Passwords don't match")
                                            .font(.system(size: 12))
                                            .foregroundColor(password == confirmPassword ? .green : .red)
                                    }
                                    .padding(.top, 5)
                                }
                            }
                            
                            // Terms and Conditions
                            Button(action: {
                                agreeToTerms.toggle()
                            }) {
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: agreeToTerms ? "checkmark.square.fill" : "square")
                                        .foregroundColor(agreeToTerms ? Color(hex: "667eea") : .gray)
                                        .font(.system(size: 20))
                                    
                                    Text("I agree to the Terms of Service and Privacy Policy")
                                        .font(.system(size: 13))
                                        .foregroundColor(.primary)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .disabled(isLoading)
                            .padding(.vertical, 5)
                            
                            // Sign Up Button
                            Button(action: signUp) {
                                HStack {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Sign Up")
                                            .font(.system(size: 18, weight: .semibold))
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(hex: "667eea"), Color(hex: "764ba2")]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: Color(hex: "667eea").opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                            .disabled(!isFormValid || isLoading)
                            .opacity((!isFormValid || isLoading) ? 0.6 : 1.0)
                            .padding(.top, 10)
                            
                            // Divider
                            HStack {
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(.gray.opacity(0.3))
                                Text("OR")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.gray)
                                    .padding(.horizontal, 10)
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(.gray.opacity(0.3))
                            }
                            .padding(.vertical, 10)
                            
                            // Google Sign Up Button
                            Button(action: signUpWithGoogle) {
                                HStack {
                                    Image(systemName: "globe")
                                        .font(.system(size: 20, weight: .semibold))
                                    Text("Continue with Google")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.tbSecondaryFill)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(.separator).opacity(0.5), lineWidth: 1)
                                )
                            }
                            .disabled(isLoading)
                            
                            // Already have account
                            HStack {
                                Spacer()
                                Text("Already have an account?")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                                Button(action: {
                                    dismiss()
                                }) {
                                    Text("Log In")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(Color(hex: "667eea"))
                                }
                                .disabled(isLoading)
                                Spacer()
                            }
                            .padding(.top, 10)
                            .padding(.bottom, 20)
                        }
                        .padding(30)
                        .background(Color(.systemBackground))
                        .cornerRadius(30)
                        .shadow(color: Color.tbCardShadow, radius: 20, x: 0, y: -5)
                    }
                }
            }
            .navigationBarItems(leading: Button(action: {
                dismiss()
            }) {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .foregroundColor(.white)
            })
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Computed Properties
    var isFormValid: Bool {
        return !fullName.isEmpty &&
               !email.isEmpty &&
               isValidEmail(email) &&
               hasMinLength &&
               hasUppercase &&
               hasNumber &&
               password == confirmPassword &&
               agreeToTerms
    }
    
    // MARK: - Functions
    func validatePassword(_ password: String) {
        hasMinLength = password.count >= 8
        hasUppercase = password.range(of: "[A-Z]", options: .regularExpression) != nil
        hasNumber = password.range(of: "[0-9]", options: .regularExpression) != nil
    }
    
    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    func signUp() {
        isLoading = true
        showError = false
        
        authManager.signUp(fullName: fullName, email: email, password: password) { success, error in
            isLoading = false
            if success {
                dismiss()
            } else {
                errorMessage = error ?? "Failed to create account"
                showError = true
            }
        }
    }
    
    func signUpWithGoogle() {
        isLoading = true
        showError = false
        
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }),
              let rootViewController = window.rootViewController else {
            errorMessage = "Unable to present Google Sign-In"
            showError = true
            isLoading = false
            return
        }
        
        authManager.signInWithGoogle(presenting: rootViewController) { success, error in
            isLoading = false
            if success {
                dismiss()
            } else {
                errorMessage = error ?? "Google Sign-In failed"
                showError = true
            }
        }
    }
}

// MARK: - Password Requirement Component
struct PasswordRequirement: View {
    let text: String
    let isMet: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isMet ? .green : .gray)
                .font(.system(size: 12))
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(isMet ? .green : .secondary)
        }
    }
}

//// Color Extension
//extension Color {
//    init(hex: String) {
//        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
//        var int: UInt64 = 0
//        Scanner(string: hex).scanHexInt64(&int)
//        let a, r, g, b: UInt64
//        switch hex.count {
//        case 3:
//            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
//        case 6:
//            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
//        case 8:
//            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
//        default:
//            (a, r, g, b) = (255, 0, 0, 0)
//        }
//        self.init(
//            .sRGB,
//            red: Double(r) / 255,
//            green: Double(g) / 255,
//            blue:  Double(b) / 255,
//            opacity: Double(a) / 255
//        )
//    }
//}

#Preview {
    SignupView()
        .environmentObject(AuthManager())
}
