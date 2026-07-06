import Foundation
import WatchConnectivity

class WatchSessionManager: NSObject, WCSessionDelegate {
    static let shared = WatchSessionManager()
    private let session: WCSession = .default
    
    private override init() {
        super.init()
    }
    
    func startSession() {
        if WCSession.isSupported() {
            session.delegate = self
            session.activate()
        }
    }
    
    func sendSpikeAlert(bpm: Double, increase: Double) {
        guard session.activationState == .activated else {
            print("WCSession is not activated.")
            return
        }
        
        let payload: [String: Any] = [
            "alertType": "HeartRateSpike",
            "bpm": bpm,
            "increase": increase,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        // Use sendMessage for instant delivery (requires iOS app to be reachable)
        if session.isReachable {
            session.sendMessage(payload, replyHandler: { response in
                print("Successfully sent spike alert to iPhone: \(response)")
            }, errorHandler: { error in
                print("Error sending spike alert: \(error.localizedDescription)")
            })
        } else {
            print("iPhone is not reachable. Queuing with transferUserInfo as fallback.")
            session.transferUserInfo(payload)
        }
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("WCSession activation failed: \(error.localizedDescription)")
        } else {
            print("WCSession activated with state: \(activationState.rawValue)")
        }
    }
    
    // These methods are not required on watchOS, but included for completeness if sharing code
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif
}
