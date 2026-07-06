import Foundation
import WatchConnectivity
import Combine

class PhoneWatchSessionManager: NSObject, WCSessionDelegate, ObservableObject {
    static let shared = PhoneWatchSessionManager()
    private let session: WCSession = .default
    
    @Published var isWatchConnected: Bool = false
    
    private override init() {
        super.init()
    }
    
    func startSession() {
        if WCSession.isSupported() {
            session.delegate = self
            session.activate()
        }
    }
    
    // MARK: - WCSessionDelegate Methods
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isWatchConnected = (activationState == .activated && session.isPaired && session.isWatchAppInstalled)
            if let error = error {
                print("Phone WCSession activation failed: \(error.localizedDescription)")
            } else {
                print("Phone WCSession activated. State: \(activationState.rawValue)")
            }
        }
    }
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchConnected = false
        }
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        // Required to reactivate if the user switches to a new Apple Watch
        session.activate()
    }
    
    func sessionWatchStateDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isWatchConnected = session.isPaired && session.isWatchAppInstalled
        }
    }
    
    // MARK: - Receiving Messages
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        processMessage(message)
        replyHandler(["status": "received"])
    }
    
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String : Any] = [:]) {
        processMessage(userInfo)
    }
    
    private func processMessage(_ payload: [String: Any]) {
        if let alertType = payload["alertType"] as? String, alertType == "HeartRateSpike" {
            let bpm = payload["bpm"] as? Double ?? 0
            let increase = payload["increase"] as? Double ?? 0
            
            print("Received Heart Rate Spike Alert from Watch! BPM: \(bpm), Increase: \(increase)")
            
            DispatchQueue.main.async {
                SafetyManager.shared.triggerPanic(reason: "Apple Watch detected a heart rate spike (+\(Int(increase)) BPM)")
            }
        }
    }
}
