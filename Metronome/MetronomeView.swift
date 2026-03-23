import SwiftUI

struct MetronomeView: View {
    @State private var timer: Timer?
    @State private var tempo: Int = 120
    @State private var selectedSubdivision = Subdivision.quarter
    @State private var selectedSound = Sound.bleep
    @State private var selectedBeatsPerMeasure = 4
    @State private var selectedGrouping: String = ""
    @State private var tempoChange: Int? = nil
    @State private var isDecreasingTempo = false
    @State private var isIncreasingTempo = false
    let metronome = Metronome()
    @State private var isMuted = false
    @State private var tapTimes: [Date] = []
    @State private var tapCount = 4
    @State private var tapText = "Tap"
    @State private var text = "Start"
    // A computed property to calculate the average tempo from the tap times
    private var averageTempo: Double {
        guard tapTimes.count >= 2 else {
            return Double(tempo) // Return the current tempo if there are not enough tap times
        }

        var sumInterval: TimeInterval = 0
        for i in 1..<tapTimes.count {
            let time1 = tapTimes[i - 1]
            let time2 = tapTimes[i]
            let interval = time2.timeIntervalSince(time1)
            sumInterval += interval
        }

        let averageInterval = sumInterval / Double(tapTimes.count - 1)
        return 60.0 / averageInterval
    }
    
    let beatGroupings: [Int: [String]] = [
        5: ["2+3", "3+2"],
        7: ["3+2+2", "2+2+3", "2+3+2"],
        9: ["3+3+3", "2+2+2+3", "2+2+3+2", "2+3+2+2", "3+2+2+2"],
        8: ["4+4", "2+3+3", "3+2+3", "3+3+2"],
        10: ["3+3+2+2", "3+2+3+2", "3+2+2+3", "2+3+3+2", "2+3+2+3", "2+2+3+3"],
        12: ["3+3+3+3", "4+4+4"],
        11: ["3+3+3+2", "3+3+2+3", "3+2+3+3", "2+3+3+3", "3+2+2+2+2", "2+3+2+2+2", "2+2+3+2+2", "2+2+2+3+2", "2+2+2+2+3"]
    ]

    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    Picker("Beats Per Measure", selection: $selectedBeatsPerMeasure) {
                        ForEach(1...16, id: \.self) { beats in
                            Text("\(beats) beats").tag(beats)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .disabled(metronome.isPlaying)
                    .onChange(of: selectedBeatsPerMeasure) { newValue in
                        selectedGrouping = beatGroupings[newValue]?.first ?? ""
                    }
                    
                    Picker("Sound", selection: $selectedSound) {
                        Text("bleep").tag(Sound.bleep)
                        Text("bloop").tag(Sound.bloop)
                        Text("blop").tag(Sound.blop)
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    /*.onChange(of: selectedSound) { newValue in
                        metronome.selectedSound = newValue
                    }*/
                    .disabled(metronome.isPlaying)
                }
                
                HStack {
                    Picker("Subdivision", selection: $selectedSubdivision) {
                        Text("quarter").tag(Subdivision.quarter)
                        Text("eighth").tag(Subdivision.eighth)
                        Text("triplet").tag(Subdivision.triplet)
                        Text("sixteenth").tag(Subdivision.sixteenth)
                    }
                    .pickerStyle(MenuPickerStyle())
                    .disabled(metronome.isPlaying)
                    
                    if let groupings = beatGroupings[selectedBeatsPerMeasure] {
                        Picker("Beat Grouping", selection: $selectedGrouping) {
                            ForEach(groupings, id: \.self) {
                                Text($0).tag($0)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .disabled(metronome.isPlaying)
                    } else {
                        Picker("Beat Grouping", selection: .constant("N/A")) {
                            Text("N/A").tag("N/A")
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .disabled(metronome.isPlaying)
                    }
                }
                
                Spacer()
                
                GeometryReader { geometry in
                    BPMDisplay(
                        tempo: tempo,
                        subdivision: selectedSubdivision,
                        beatsPerMeasure: selectedBeatsPerMeasure,
                        selectedGrouping: selectedGrouping,
                        isPlaying: metronome.isPlaying,
                        metronome: metronome
                    )
                    .scaleEffect(2.3)
                    .frame(width: geometry.size.width, height: geometry.size.height * 0.8)
                }.padding(.top, 50)
                
                Spacer()
                
                // make lowest tempo 30
                HStack {
                    Button(action: {
                        self.tempo = max(self.tempo - 1, 30)
                    }) {
                        Image(systemName: "minus")
                            .font(.system(.largeTitle, design: .rounded))
                            .frame(maxWidth: .infinity, maxHeight: 40, alignment: .center)
                    }
                    .buttonStyle(.borderless)
                    .onLongPressGesture(minimumDuration: 3.0, pressing: { isPressing in
                        if isPressing {
                            self.timer = Timer.scheduledTimer(withTimeInterval: 0.06, repeats: true) { _ in
                                self.tempo = max(self.tempo - 1, 30)
                            }
                        } else {
                            self.timer?.invalidate()
                            self.timer = nil
                        }
                    }) {
                        // do nothing
                    }
                    .onTapGesture {
                        self.tempo = max(self.tempo - 1, 30)
                    }
                    
                    Text("\(tempo)")
                        .font(.system(.largeTitle, design: .rounded))
                        .foregroundColor(.accentColor)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, maxHeight: 40, alignment: .center)
                   
                    Button(action: {
                        self.tempo = min(self.tempo + 1, 250)
                    }) {
                        Image(systemName: "plus")
                            .font(.system(.largeTitle, design: .rounded))
                            .frame(maxWidth: .infinity, maxHeight: 40, alignment: .center)
                    }
                    .buttonStyle(.automatic)
                    .onLongPressGesture(minimumDuration: 3.0, pressing: { isPressing in
                        if isPressing {
                            self.timer = Timer.scheduledTimer(withTimeInterval: 0.06, repeats: true) { _ in
                                self.tempo = min(self.tempo + 1, 250)
                            }
                        } else {
                            self.timer?.invalidate()
                            self.timer = nil
                        }
                    }) {
                        // do nothing
                    }
                    .onTapGesture {
                        self.tempo = min(self.tempo + 1, 250)
                    }
                }
                
                HStack {
                    Button(action: {
                        let currentTime = Date()
                        tapTimes.append(currentTime)
                        
                        if tapTimes.count > 4 {
                            tapTimes.removeFirst()
                        }
                        
                        if tapCount > 0 {
                            tapCount -= 1
                        }
                        
                        if tapCount == 3 {
                            tapText = "\(tapCount) more\ntaps"
                        } else if tapCount == 2 {
                            tapText = "\(tapCount) more\ntaps"
                        } else if tapCount == 1 {
                            tapText = "\(tapCount) more\ntaps"
                        }
                        
                        if tapCount <= 0 {
                            let newTempo = Int(averageTempo)
                            tempo = min(newTempo, 250) // Limit to 208 BPM
                            tapCount = 4 // Reset tap count after setting the tempo
                            tapText = "Tap"
                        }
                    }) {
                        Text(tapText)
                            .font(.title2)
                            .foregroundColor(.accentColor)
                            .padding()
                    }
                    .disabled(metronome.isPlaying)
                    .frame(width: 150)
                    
                    Button(action: {
                        DispatchQueue.main.async {
                            if metronome.isPlaying {
                                metronome.stop()
                            } else {
                                metronome.selectedSound = selectedSound
                                metronome.start(tempo: tempo, subdivision: selectedSubdivision, beatsPerMeasure: selectedBeatsPerMeasure, selectedGrouping: selectedGrouping, selectedBeatsPerMeasure: selectedBeatsPerMeasure)
                            }
                            // Toggle the button label based on the current state
                            if metronome.isPlaying {
                                text = "Stop"
                            } else {
                                text = "Start"
                            }
                        }
                    }) {
                        Image(systemName: text == "Stop" ? "stop.fill" : "play.fill")
                            .font(.system(size: 50)) // Adjust font size to make the button bigger
                            .foregroundColor(.accentColor)
                            .padding(20) // Add more padding to increase the button size
                    }
                    .frame(width: 100)
                    
                    Button(action: {
                        isMuted.toggle()
                        // Implement logic to mute/unmute the metronome sound here
                        // You can use the "isMuted" state to control the sound in the Metronome class
                        metronome.isMuted = isMuted
                    }) {
                        Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.title)
                            .foregroundColor(.accentColor)
                            .padding()
                    }
                    .frame(width: 150)
                }
            }
            .padding()
            .navigationTitle("Metronome")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onDisappear {
            metronome.stop() // Stop the metronome when the view disappears
        }
    }
}

struct MetronomeView_Previews: PreviewProvider {
    static var previews: some View {
        MetronomeView()
    }
}
