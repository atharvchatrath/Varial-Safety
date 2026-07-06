import Foundation
import Combine

class SafetyManager: ObservableObject {
    static let shared = SafetyManager()
    
    @Published var isPanicActive: Bool = false
    @Published var isFakeCallActive: Bool = false
    @Published var panicReason: String = ""
    
    private init() {}
    
    func triggerPanic(reason: String = "User manually triggered panic button") {
        DispatchQueue.main.async {
            self.panicReason = reason
            self.isPanicActive = true
            print("🚨 PANIC MODE ACTIVATED: \(reason)")
            
            // In a full implementation, this would start a countdown timer.
            // If the user doesn't cancel, it would notify emergency contacts.
        }
    }
    
    func cancelPanic() {
        DispatchQueue.main.async {
            self.isPanicActive = false
            self.panicReason = ""
            print("Panic mode canceled.")
        }
    }
    
    func triggerFakeCall() {
        DispatchQueue.main.async {
            self.isFakeCallActive = true
        }
    }
    
    func endFakeCall() {
        DispatchQueue.main.async {
            self.isFakeCallActive = false
        }
    }
}
