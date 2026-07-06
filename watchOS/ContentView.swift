import SwiftUI

struct ContentView: View {
    @State private var isMonitoring = false
    @State private var hasPermission = false
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.system(size: 40))
                .foregroundColor(isMonitoring ? .red : .gray)
                .scaleEffect(isMonitoring ? 1.1 : 1.0)
                .animation(isMonitoring ? Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true) : .default, value: isMonitoring)
            
            Text(isMonitoring ? "Monitoring..." : "Ready")
                .font(.headline)
                .multilineTextAlignment(.center)
            
            Button(action: {
                toggleMonitoring()
            }) {
                Text(isMonitoring ? "Stop" : "Start")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isMonitoring ? Color.red : Color.green)
                    .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(!hasPermission)
        }
        .padding()
        .onAppear {
            requestPermissions()
        }
    }
    
    private func requestPermissions() {
        HealthKitManager.shared.requestAuthorization { success, error in
            DispatchQueue.main.async {
                self.hasPermission = success
                if !success {
                    print("HealthKit authorization failed: \(String(describing: error))")
                }
            }
        }
    }
    
    private func toggleMonitoring() {
        if isMonitoring {
            HealthKitManager.shared.stopMonitoring()
        } else {
            HealthKitManager.shared.startMonitoring()
        }
        isMonitoring.toggle()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
