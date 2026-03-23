import SwiftUI
import Foundation

@available(iOS 16.0, *)
struct HomeTabs: View {
    @State private var tabSelection = 0
    
    var body: some View {
        TabView(selection: $tabSelection) {
            CalendarNoteView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)
                
            TunerScreen()
                .tabItem {
                    Image(systemName: "tuningfork")
                    Text("Tuner")
                }
                .tag(1)
            
            TuningDrone()
                .tabItem {
                    Image(systemName: "hifispeaker")
                    Text("Drone")
                }
                .tag(2)
            
            MetronomeView()
                .tabItem {
                    Image(systemName: "metronome")
                    Text("Metronome")
                }
                .tag(3)
            
            RecorderView(audioRecorder: AudioRecorder())
                .tabItem {
                    Image(systemName: "mic")
                    Text("Recorder")
                }
                .tag(4)
        }
        .id(tabSelection)
        .onChange(of: tabSelection) { _ in
            withAnimation(.easeInOut(duration: 0.1)) {
            }
        }
    }
}

@available(iOS 16.0, *)
struct HomeTabs_Previews: PreviewProvider {
    static var previews: some View {
        HomeTabs() // Preview the HomeTabs view
    }
}


// see if you can make tab switching have a color (feedback)
// metronome - just make it stop when you switch to a different tab DONE
// metronome +/- DONE
// tuner + DONW
// drone starts on A DONE
