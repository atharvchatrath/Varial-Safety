import SwiftUI

struct ContentView: View {
    @ObservedObject var safetyManager = SafetyManager.shared
    @ObservedObject var sessionManager = PhoneWatchSessionManager.shared
    
    var body: some View {
        ZStack {
            // Main Dashboard
            NavigationView {
                VStack(spacing: 30) {
                    
                    // Connection Status
                    HStack {
                        Image(systemName: sessionManager.isWatchConnected ? "applewatch.watchface" : "applewatch.slash")
                            .foregroundColor(sessionManager.isWatchConnected ? .green : .red)
                        Text(sessionManager.isWatchConnected ? "Watch Connected" : "Watch Disconnected")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // Panic Button
                    Button(action: {
                        safetyManager.triggerPanic()
                    }) {
                        VStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 40))
                            Text("PANIC")
                                .font(.title2)
                                .bold()
                        }
                        .foregroundColor(.white)
                        .frame(width: 200, height: 200)
                        .background(Color.red)
                        .clipShape(Circle())
                        .shadow(color: .red.opacity(0.5), radius: 10, x: 0, y: 10)
                    }
                    
                    // Fake Call Button
                    Button(action: {
                        safetyManager.triggerFakeCall()
                    }) {
                        HStack {
                            Image(systemName: "phone.fill")
                            Text("Fake Call")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(Color.blue)
                        .cornerRadius(25)
                    }
                    
                    Spacer()
                    
                    // AI Companion Stub Section
                    VStack(alignment: .leading, spacing: 10) {
                        Text("NOVA AI Companion")
                            .font(.headline)
                        Text("Active Monitoring: Running in background")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                .navigationTitle("Varial Safety")
            }
            
            // Full Screen Overlays
            if safetyManager.isFakeCallActive {
                FakeCallView()
                    .transition(.opacity)
                    .zIndex(1)
            }
            
            if safetyManager.isPanicActive {
                PanicOverlayView()
                    .transition(.scale)
                    .zIndex(2)
            }
        }
        .animation(.easeInOut, value: safetyManager.isFakeCallActive)
        .animation(.easeInOut, value: safetyManager.isPanicActive)
    }
}

struct PanicOverlayView: View {
    @ObservedObject var safetyManager = SafetyManager.shared
    
    var body: some View {
        ZStack {
            Color.red.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 30) {
                Image(systemName: "light.beacon.max.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
                
                Text("EMERGENCY ALERT")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)
                
                Text(safetyManager.panicReason)
                    .font(.headline)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Button(action: {
                    safetyManager.cancelPanic()
                }) {
                    Text("Cancel Alert")
                        .font(.title3)
                        .bold()
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 40)
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
