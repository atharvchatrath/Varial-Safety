import SwiftUI

struct FakeCallView: View {
    @ObservedObject var safetyManager = SafetyManager.shared
    @State private var timeElapsed = 0
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Background blur typical of a call screen
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack {
                Spacer().frame(height: 50)
                
                Text("Mom")
                    .font(.system(size: 36, weight: .light))
                    .foregroundColor(.white)
                
                Text(timeString(from: timeElapsed))
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.top, 4)
                
                Spacer()
                
                // End Call Button
                Button(action: {
                    safetyManager.endFakeCall()
                }) {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.white)
                        .frame(width: 75, height: 75)
                        .background(Color.red)
                        .clipShape(Circle())
                }
                .padding(.bottom, 60)
            }
        }
        .onReceive(timer) { _ in
            timeElapsed += 1
        }
    }
    
    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

struct FakeCallView_Previews: PreviewProvider {
    static var previews: some View {
        FakeCallView()
    }
}
