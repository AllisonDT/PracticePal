import SwiftUI
import AVFoundation

enum Subdivision: Int {
    case quarter = 1
    case eighth = 2
    case sixteenth = 4
    case triplet = 3
}

enum Sound {
    case bloop
    case blop
    case bleep
}

// bleep bloop blop

class Metronome: ObservableObject {
    var isMuted = false
    @Published var currentBeat: Int = 0
    var selectedBeatsPerMeasure: Int = 0
    var audioEngine = AVAudioEngine()
    var oscillator = AVAudioUnitSampler()
    @Published var isPlaying = false
    var timer: Timer?
    var subdivision: Subdivision = .quarter
    var selectedSound: Sound = .bleep
    @Published var beatsPerMeasure: Int = 0
    var attackTime: TimeInterval = 0.01
    var decayTime: TimeInterval = 0.1
    var sustainLevel: UInt32 = 1
    var releaseTime: TimeInterval = 0.2
    private var isNoteOn = false
    private var beatCount = 0
    public var subdivisionCount = 0
    var selectedBeatGrouping: String?

    init() {
        AudioEngineSetup.setupAudioSession()
        AudioEngineSetup.setupAudioEngine(audioEngine: audioEngine, oscillator: oscillator)
    }

    func start(tempo: Int, subdivision: Subdivision, beatsPerMeasure: Int, selectedGrouping: String?, selectedBeatsPerMeasure: Int) {
        self.selectedBeatsPerMeasure = selectedBeatsPerMeasure
        self.selectedBeatGrouping = selectedGrouping

        guard !isPlaying else { return }
        isPlaying = true
        self.subdivision = subdivision
        self.beatsPerMeasure = beatsPerMeasure
        // Start the metronome with selectedGrouping
        timer = Timer.scheduledTimer(withTimeInterval: 60.0 / Double(tempo) / Double(subdivision.rawValue), repeats: true) { _ in
            self.playBeat(tempo: tempo)
        }
        timer?.fire()
    }

    func stop() {
        timer?.invalidate()
        beatCount = 0
        subdivisionCount = 0
        isPlaying = false
        currentBeat = 0
    }

    private func playBeat(tempo: Int) {
        if !isMuted {
            print(currentBeat)
            /*
             quarterNoteDuration is the time it takes for one quarter note to play, and it serves as a baseline for timing in music. It's calculated by dividing 60 (seconds in a minute) by the tempo in beats per minute (BPM). So, if the tempo is 120 BPM, quarterNoteDuration would be 0.5 seconds.
             */
            let quarterNoteDuration = 60.0 / Double(tempo)
            
            /// attack time is how quickly the sound reaches its maximum volume when a note is played.
            /// decay time is how quickly the sound volume decreases after reaching its peak.
            /// sustain level  is the volume that the sound maintains while a note is held.
            /// release time is how quickly the sound fades out after a note is released.
            
            /*
             log10(Double(tempo)) computes the logarithm of the tempo (in BPM) with base 10. If the tempo is 100 BPM, log10(100) is 2 because 10^2 = 100.
             0.005 * log10(Double(tempo)) scales the logarithmic value calculated in the previous step
             pow = 10 to the power of ...
             has to be a power with a log because when the tempo changes the ADSR values need to change
             */
            attackTime = quarterNoteDuration * pow(10, -1 + 0.005 * log10(Double(tempo)))
            decayTime = quarterNoteDuration * pow(10, -2 + 0.005 * log10(Double(tempo)))
            sustainLevel = UInt32(quarterNoteDuration * pow(10, 1 + 0.005 * log10(Double(tempo))))
            releaseTime = quarterNoteDuration * pow(10, -1 + 0.005 * log10(Double(tempo)))
            
            let noteCommandOn: UInt32 = 0x90 | 0
            let noteCommandOff: UInt32 = 0x80 | 0
            var velocity: UInt32 = 80
            
            let noteOnCommand = UInt8(noteCommandOn)
            let noteOffCommand = UInt8(noteCommandOff)
            
            let noteNumber: UInt32
            let pitchBendValue: UInt32
            
            switch selectedSound {
            case .bloop:
                if beatCount == 0 && subdivisionCount == 0 {
                    noteNumber = 86 // Highest pitch for the first beat
                } else if (selectedBeatsPerMeasure == 5 && (selectedBeatGrouping == "2+3" && beatCount == 2 || selectedBeatGrouping == "3+2" && beatCount == 3)) || (selectedBeatsPerMeasure == 7 && (selectedBeatGrouping == "2+2+3" && (beatCount == 2 || beatCount == 4) || selectedBeatGrouping == "2+3+2" && (beatCount == 2 || beatCount == 5) || selectedBeatGrouping == "3+2+2" && (beatCount == 3 || beatCount == 5))) || (selectedBeatsPerMeasure == 8 && (selectedBeatGrouping == "4+4" && beatCount == 4 || selectedBeatGrouping == "2+3+3" && (beatCount == 2 || beatCount == 5) || selectedBeatGrouping == "3+3+2" && (beatCount == 3 || beatCount == 6) || selectedBeatGrouping == "3+2+3" && (beatCount == 3 || beatCount == 5))) || (selectedBeatsPerMeasure == 9 && (selectedBeatGrouping == "3+3+3" && (beatCount == 3 || beatCount == 6) || selectedBeatGrouping == "3+2+2+2" && (beatCount == 3 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+2+2+3" && (beatCount == 2 || beatCount == 4 || beatCount == 6) || selectedBeatGrouping == "2+2+3+2" && (beatCount == 2 || beatCount == 4 || beatCount == 7) || selectedBeatGrouping == "2+3+2+2" && (beatCount == 2 || beatCount == 5 || beatCount == 7))) || (selectedBeatsPerMeasure == 10 && (selectedBeatGrouping == "3+3+2+2" && (beatCount == 3 || beatCount == 6 || beatCount == 8) || selectedBeatGrouping == "3+2+3+2" && (beatCount == 3 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "3+2+2+3" && (beatCount == 3 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+3+3+2" && (beatCount == 2 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "2+3+2+3" && (beatCount == 2 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+2+3+3" && (beatCount == 2 || beatCount == 4 || beatCount == 7))) || (selectedBeatsPerMeasure == 12 && (selectedBeatGrouping == "4+4+4" && (beatCount == 4 || beatCount == 8) || selectedBeatGrouping == "3+3+3+3" && (beatCount == 3 || beatCount == 6 || beatCount == 9))) || (selectedBeatsPerMeasure == 11 && (selectedBeatGrouping == "3+3+3+2" && (beatCount == 3 || beatCount == 6 || beatCount == 9) || selectedBeatGrouping == "3+3+2+3" && (beatCount == 3 || beatCount == 6 || beatCount == 8) || selectedBeatGrouping == "3+2+3+3" && (beatCount == 3 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "2+3+3+3" && (beatCount == 2 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "3+2+2+2+2" && (beatCount == 3 || beatCount == 5 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+3+2+2+2" && (beatCount == 2 || beatCount == 5 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+2+3+2+2" && (beatCount == 2 || beatCount == 4 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+2+2+3+2" && (beatCount == 2 || beatCount == 4 || beatCount == 6 || beatCount == 9) || selectedBeatGrouping == "2+2+2+2+3" && (beatCount == 2 || beatCount == 4 || beatCount == 6 || beatCount == 8))) {
                    if subdivisionCount == 0 {
                        noteNumber = 84 // grouping beats
                        velocity = 80
                    } else {
                        noteNumber = 80 // regular beats
                        velocity = 80
                    }
                } else if subdivisionCount > 0 {
                    noteNumber = 80
                    velocity = 50
                } else {
                    noteNumber = 82
                    velocity = 80
                }
                pitchBendValue = 0
            case .blop:
                if beatCount == 0 && subdivisionCount == 0 {
                    noteNumber = 78 // Highest pitch for the first beat
                } else if (selectedBeatsPerMeasure == 5 && (selectedBeatGrouping == "2+3" && beatCount == 2 || selectedBeatGrouping == "3+2" && beatCount == 3)) || (selectedBeatsPerMeasure == 7 && (selectedBeatGrouping == "2+2+3" && (beatCount == 2 || beatCount == 4) || selectedBeatGrouping == "2+3+2" && (beatCount == 2 || beatCount == 5) || selectedBeatGrouping == "3+2+2" && (beatCount == 3 || beatCount == 5))) || (selectedBeatsPerMeasure == 8 && (selectedBeatGrouping == "4+4" && beatCount == 4 || selectedBeatGrouping == "2+3+3" && (beatCount == 2 || beatCount == 5) || selectedBeatGrouping == "3+3+2" && (beatCount == 3 || beatCount == 6) || selectedBeatGrouping == "3+2+3" && (beatCount == 3 || beatCount == 5))) || (selectedBeatsPerMeasure == 9 && (selectedBeatGrouping == "3+3+3" && (beatCount == 3 || beatCount == 6) || selectedBeatGrouping == "3+2+2+2" && (beatCount == 3 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+2+2+3" && (beatCount == 2 || beatCount == 4 || beatCount == 6) || selectedBeatGrouping == "2+2+3+2" && (beatCount == 2 || beatCount == 4 || beatCount == 7) || selectedBeatGrouping == "2+3+2+2" && (beatCount == 2 || beatCount == 5 || beatCount == 7))) || (selectedBeatsPerMeasure == 10 && (selectedBeatGrouping == "3+3+2+2" && (beatCount == 3 || beatCount == 6 || beatCount == 8) || selectedBeatGrouping == "3+2+3+2" && (beatCount == 3 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "3+2+2+3" && (beatCount == 3 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+3+3+2" && (beatCount == 2 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "2+3+2+3" && (beatCount == 2 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+2+3+3" && (beatCount == 2 || beatCount == 4 || beatCount == 7))) || (selectedBeatsPerMeasure == 12 && (selectedBeatGrouping == "4+4+4" && (beatCount == 4 || beatCount == 8) || selectedBeatGrouping == "3+3+3+3" && (beatCount == 3 || beatCount == 6 || beatCount == 9))) || (selectedBeatsPerMeasure == 11 && (selectedBeatGrouping == "3+3+3+2" && (beatCount == 3 || beatCount == 6 || beatCount == 9) || selectedBeatGrouping == "3+3+2+3" && (beatCount == 3 || beatCount == 6 || beatCount == 8) || selectedBeatGrouping == "3+2+3+3" && (beatCount == 3 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "2+3+3+3" && (beatCount == 2 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "3+2+2+2+2" && (beatCount == 3 || beatCount == 5 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+3+2+2+2" && (beatCount == 2 || beatCount == 5 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+2+3+2+2" && (beatCount == 2 || beatCount == 4 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+2+2+3+2" && (beatCount == 2 || beatCount == 4 || beatCount == 6 || beatCount == 9) || selectedBeatGrouping == "2+2+2+2+3" && (beatCount == 2 || beatCount == 4 || beatCount == 6 || beatCount == 8))) {
                    if subdivisionCount == 0 {
                        noteNumber = 76 // grouping beats
                        velocity = 80
                    } else {
                        noteNumber = 74 // regular beats
                        velocity = 80
                    }
                } else if subdivisionCount > 0 {
                    noteNumber = 74
                    velocity = 50
                } else {
                    noteNumber = 72
                    velocity = 80
                }
                pitchBendValue = 0x20000
            case .bleep:
                if beatCount == 0 && subdivisionCount == 0 {
                    noteNumber = 86 // Highest pitch for the first beat
                } else if (selectedBeatsPerMeasure == 5 && (selectedBeatGrouping == "2+3" && beatCount == 2 || selectedBeatGrouping == "3+2" && beatCount == 3)) || (selectedBeatsPerMeasure == 7 && (selectedBeatGrouping == "2+2+3" && (beatCount == 2 || beatCount == 4) || selectedBeatGrouping == "2+3+2" && (beatCount == 2 || beatCount == 5) || selectedBeatGrouping == "3+2+2" && (beatCount == 3 || beatCount == 5))) || (selectedBeatsPerMeasure == 8 && (selectedBeatGrouping == "4+4" && beatCount == 4 || selectedBeatGrouping == "2+3+3" && (beatCount == 2 || beatCount == 5) || selectedBeatGrouping == "3+3+2" && (beatCount == 3 || beatCount == 6) || selectedBeatGrouping == "3+2+3" && (beatCount == 3 || beatCount == 5))) || (selectedBeatsPerMeasure == 9 && (selectedBeatGrouping == "3+3+3" && (beatCount == 3 || beatCount == 6) || selectedBeatGrouping == "3+2+2+2" && (beatCount == 3 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+2+2+3" && (beatCount == 2 || beatCount == 4 || beatCount == 6) || selectedBeatGrouping == "2+2+3+2" && (beatCount == 2 || beatCount == 4 || beatCount == 7) || selectedBeatGrouping == "2+3+2+2" && (beatCount == 2 || beatCount == 5 || beatCount == 7))) || (selectedBeatsPerMeasure == 10 && (selectedBeatGrouping == "3+3+2+2" && (beatCount == 3 || beatCount == 6 || beatCount == 8) || selectedBeatGrouping == "3+2+3+2" && (beatCount == 3 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "3+2+2+3" && (beatCount == 3 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+3+3+2" && (beatCount == 2 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "2+3+2+3" && (beatCount == 2 || beatCount == 5 || beatCount == 7) || selectedBeatGrouping == "2+2+3+3" && (beatCount == 2 || beatCount == 4 || beatCount == 7))) || (selectedBeatsPerMeasure == 12 && (selectedBeatGrouping == "4+4+4" && (beatCount == 4 || beatCount == 8) || selectedBeatGrouping == "3+3+3+3" && (beatCount == 3 || beatCount == 6 || beatCount == 9))) || (selectedBeatsPerMeasure == 11 && (selectedBeatGrouping == "3+3+3+2" && (beatCount == 3 || beatCount == 6 || beatCount == 9) || selectedBeatGrouping == "3+3+2+3" && (beatCount == 3 || beatCount == 6 || beatCount == 8) || selectedBeatGrouping == "3+2+3+3" && (beatCount == 3 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "2+3+3+3" && (beatCount == 2 || beatCount == 5 || beatCount == 8) || selectedBeatGrouping == "3+2+2+2+2" && (beatCount == 3 || beatCount == 5 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+3+2+2+2" && (beatCount == 2 || beatCount == 5 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+2+3+2+2" && (beatCount == 2 || beatCount == 4 || beatCount == 7 || beatCount == 9) || selectedBeatGrouping == "2+2+2+3+2" && (beatCount == 2 || beatCount == 4 || beatCount == 6 || beatCount == 9) || selectedBeatGrouping == "2+2+2+2+3" && (beatCount == 2 || beatCount == 4 || beatCount == 6 || beatCount == 8))) {
                    if subdivisionCount == 0 {
                        noteNumber = 84 // grouping beats
                        velocity = 80
                    } else {
                        noteNumber = 80 // regular beats
                        velocity = 80
                    }
                } else if subdivisionCount > 0 {
                    noteNumber = 80
                    velocity = 50
                } else {
                    noteNumber = 82
                    velocity = 80
                }
                pitchBendValue = 0x5000
            }
            
            oscillator.sendMIDIEvent(noteOnCommand, data1: UInt8(noteNumber), data2: UInt8(velocity))
            
            oscillator.sendMIDIEvent(0xE0, data1: UInt8(pitchBendValue & 0x7F), data2: UInt8((pitchBendValue >> 7) & 0x7F))
            
            DispatchQueue.main.asyncAfter(deadline: .now() + attackTime) {
                if self.isNoteOn {
                    self.oscillator.sendMIDIEvent(noteOffCommand, data1: UInt8(noteNumber), data2: 0)
                }
                self.isNoteOn = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + attackTime + decayTime) {
                self.oscillator.sendMIDIEvent(noteOnCommand, data1: UInt8(noteNumber), data2: UInt8(self.sustainLevel))
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + attackTime + decayTime + releaseTime) {
                self.oscillator.sendMIDIEvent(noteOffCommand, data1: UInt8(noteNumber), data2: 0)
                self.isNoteOn = false
            }
        }
            
        subdivisionCount += 1
        if subdivisionCount >= subdivision.rawValue {
            subdivisionCount = 0
            beatCount += 1
            if beatCount >= beatsPerMeasure {
                beatCount = 0
                beatsPerMeasure = selectedBeatsPerMeasure // Update beatsPerMeasure
            }
        }
        
        if subdivisionCount == 0 {
            if currentBeat >= beatsPerMeasure - 1 {
                currentBeat = 0
            } else {
                currentBeat += 1
            }
        }
        
    }
}
