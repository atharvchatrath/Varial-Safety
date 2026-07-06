import Foundation
import HealthKit

class HealthKitManager: NSObject {
    static let shared = HealthKitManager()
    
    private let healthStore = HKHealthStore()
    private var anchor: HKQueryAnchor?
    private var hrQuery: HKAnchoredObjectQuery?
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    
    private var previousBPM: Double?
    private let spikeThreshold: Double = 40.0
    
    private override init() {
        super.init()
    }
    
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false, nil) // Health data not available
            return
        }
        
        guard let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            completion(false, nil)
            return
        }
        
        healthStore.requestAuthorization(toShare: nil, read: [heartRateType]) { success, error in
            completion(success, error)
        }
    }
    
    // Start a workout session to keep the app running in the background for continuous heart rate reading
    func startMonitoring() {
        // Configuration for a generic background monitoring session
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .other
        configuration.locationType = .unknown
        
        do {
            workoutSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            
            let startDate = Date()
            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate, completion: { [weak self] success, error in
                guard success else {
                    print("Error beginning collection: \(String(describing: error))")
                    return
                }
                self?.startHeartRateQuery()
            })
            
        } catch {
            print("Failed to start workout session: \(error.localizedDescription)")
        }
    }
    
    func stopMonitoring() {
        workoutSession?.end()
        if let query = hrQuery {
            healthStore.stop(query)
        }
    }
    
    private func startHeartRateQuery() {
        guard let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        
        let predicate = HKQuery.predicateForSamples(withStart: Date(), end: nil, options: .strictStartDate)
        
        hrQuery = HKAnchoredObjectQuery(type: heartRateType, predicate: predicate, anchor: anchor, limit: HKObjectQueryNoLimit) { [weak self] (query, addedObjects, deletedObjects, newAnchor, error) in
            self?.anchor = newAnchor
            self?.processHeartRateSamples(addedObjects)
        }
        
        hrQuery?.updateHandler = { [weak self] (query, addedObjects, deletedObjects, newAnchor, error) in
            self?.anchor = newAnchor
            self?.processHeartRateSamples(addedObjects)
        }
        
        if let query = hrQuery {
            healthStore.execute(query)
        }
    }
    
    private func processHeartRateSamples(_ samples: [HKSample]?) {
        guard let quantitySamples = samples as? [HKQuantitySample] else { return }
        
        for sample in quantitySamples {
            let bpmUnit = HKUnit.count().unitDivided(by: HKUnit.minute())
            let bpmValue = sample.quantity.doubleValue(for: bpmUnit)
            
            print("Read BPM: \(bpmValue)")
            
            if let previous = previousBPM {
                let diff = bpmValue - previous
                if diff >= spikeThreshold {
                    print("🚨 HEART RATE SPIKE DETECTED! Previous: \(previous), Current: \(bpmValue)")
                    WatchSessionManager.shared.sendSpikeAlert(bpm: bpmValue, increase: diff)
                }
            }
            
            // Update previous BPM for the next comparison
            previousBPM = bpmValue
        }
    }
}
