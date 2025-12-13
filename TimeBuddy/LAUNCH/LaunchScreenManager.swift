import SwiftUI
import FirebaseCore
import FirebaseAuth

class LaunchScreenManager: ObservableObject {
    @Published var isLoading: Bool = true
    @Published var loadingProgress: Double = 0.0
    
    private var loadingSteps: [String] = []
    private var currentStep: Int = 0
    
    init() {
        startLoading()
    }
    
    func startLoading() {
        isLoading = true
        loadingProgress = 0.0
        currentStep = 0
        
        // Initialize loading steps
        loadingSteps = [
            "Initializing Firebase...",
            "Checking authentication...",
            "Loading user data...",
            "Preparing app..."
        ]
        
        // Start loading sequence
        loadNextStep()
    }
    
    private func loadNextStep() {
        guard currentStep < loadingSteps.count else {
            // All steps complete, finish loading
            finishLoading()
            return
        }
        
        let stepProgress = Double(currentStep + 1) / Double(loadingSteps.count)
        
        // Animate progress
        withAnimation(.easeInOut(duration: 0.5)) {
            loadingProgress = stepProgress
        }
        
        // Simulate step completion
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.currentStep += 1
            self?.loadNextStep()
        }
    }
    
    func finishLoading() {
        // Ensure minimum display time for smooth UX
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            withAnimation(.easeOut(duration: 0.3)) {
                self?.isLoading = false
            }
        }
    }
    
    func checkServicesReady(authManager: AuthManager, taskManager: TaskManager) -> Bool {
        // Check if Firebase is configured
        guard FirebaseApp.app() != nil else {
            return false
        }
        
        // Firebase is ready, services can proceed
        // AuthManager and TaskManager will handle their own initialization
        return true
    }
}

