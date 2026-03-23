import SwiftUI
import AVFoundation

class AudioEngineDrone: ObservableObject {
    public var player: AVAudioPlayer?
    public let soundNames = ["A", "B♭", "B", "C", "C♯", "D", "E♭","E", "F", "F♯", "G", "A♭"]
    
    func playSound(named soundName: String) {
        guard let asset = NSDataAsset(name: soundName) else {
            print("Failed to load sound named \(soundName).")
            return
        }
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, options: [.defaultToSpeaker]) // Use defaultToSpeaker option
            try session.setActive(true, options: [.notifyOthersOnDeactivation])
            
            player = try AVAudioPlayer(data: asset.data, fileTypeHint: "aif")
            player?.numberOfLoops = -1 // Loop indefinitely
            player?.prepareToPlay()
            player?.play()
        } catch let error as NSError {
            print(error.localizedDescription)
        }
    }
    
    func stop() {
        player?.stop()
        player = nil
    }
}

struct TuningDrone: View {
    @ObservedObject var audioEngine = AudioEngineDrone()
    @State private var isPlaying: Bool = false
    @State private var selectedSoundIndex: Int = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 5) {
                ForEach(0..<audioEngine.soundNames.count, id: \.self) { index in
                    Button(action: {
                        if isPlaying && selectedSoundIndex == index {
                            audioEngine.player?.stop()
                            isPlaying = false
                        } else {
                            let soundName = audioEngine.soundNames[index]
                            audioEngine.playSound(named: soundName)
                            selectedSoundIndex = index
                            isPlaying = true
                        }
                    }) {
                        HStack {
                            Text(audioEngine.soundNames[index])
                                .font(.title)
                                .padding(.leading)
                            
                            Spacer()
                            
                            Image(systemName: isPlaying && selectedSoundIndex == index ? "stop.fill" : "play.fill")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .padding(.trailing)
                                .foregroundColor(.gray)
                        }
                    }
                    Divider() // Add a line between rows
                }
                Spacer()
            }
            .navigationTitle("Tuning Drone")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onDisappear {
            audioEngine.stop()
        }
    }
}

struct TuningDrone_Previews: PreviewProvider {
    static var previews: some View {
        TuningDrone()
    }
}




/*List(0..<audioEngine.soundNames.count, id: \.self) { index in
    HStack {
        Text(audioEngine.soundNames[index])
        
        Spacer()
        
        HStack {
            if isPlaying && selectedSoundIndex == index {
                Button(action: stopSound) {
                    Image(systemName: "stop.fill")
                        .resizable()
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                Button(action: {
                    playSound(index: index) // Pass the index to play the correct sound
                }) {
                    Image(systemName: "play.fill")
                        .resizable()
                        .frame(width: 20, height: 20)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}
.frame(maxWidth: .infinity, maxHeight: .infinity)*/


// Make sharp and flat the actual sharp and flat b and #


// A at the top and the Ab at the bottom

// add the plus for sharp instead of having nothing
