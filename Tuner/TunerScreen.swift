/**
 The MIT License (MIT)

 Copyright (c) 2021 JP Simard.

 Permission is hereby granted, free of charge, to any person obtaining a copy
 of this software and associated documentation files (the "Software"), to deal
 in the Software without restriction, including without limitation the rights
 to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 copies of the Software, and to permit persons to whom the Software is
 furnished to do so, subject to the following conditions:

 The above copyright notice and this permission notice shall be included in all
 copies or substantial portions of the Software.

 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 SOFTWARE.
 */

import MicrophonePitchDetector
import SwiftUI

struct TunerScreen: View {
    @ObservedObject private var pitchDetector = MicrophonePitchDetector()
    @AppStorage("modifierPreference") private var modifierPreference = ModifierPreference.preferSharps
    @AppStorage("selectedTransposition") private var selectedTransposition = 0

    var body: some View {
        NavigationView {
            TunerView(
                tunerData: TunerData(pitch: pitchDetector.pitch),
                modifierPreference: modifierPreference,
                selectedTransposition: selectedTransposition
            )
            //.opacity(pitchDetector.didReceiveAudio ? 1 : 0.5)
            .animation(.easeInOut, value: pitchDetector.didReceiveAudio)
            .task {
                do {
                    try await pitchDetector.activate()
                } catch {
                    // TODO: Handle error
                    print(error)
                }
            }
            .alert(isPresented: $pitchDetector.showMicrophoneAccessAlert) {
                MicrophoneAccessAlert()
            }
            .navigationTitle("Tuner")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct TunerScreen_Previews: PreviewProvider {
    static var previews: some View {
        TunerScreen()
    }
}

// F#, C#, Bb, Eb, Ab, Db
