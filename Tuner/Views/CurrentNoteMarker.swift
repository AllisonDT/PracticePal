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

import SwiftUI

struct CurrentNoteMarker: View {
    let frequency: Frequency
    let distance: Frequency.MusicalDistance
    //let showFrequencyText: Bool

    var body: some View {
        GeometryReader { geometry in
            VStack(alignment: .center) {
                Rectangle()
                    .frame(width: 4, height: NoteTickSize.large.height)
                    .cornerRadius(4)
                    .foregroundColor(getMarkerColor())
                /*if showFrequencyText {
                    Text(String(format: "%.1f", distance.cents)) // Display cents value here with one decimal
                        .font(.caption)
                        .foregroundColor(.secondary)
                }*/
            }
            .frame(width: geometry.size.width)
            .offset(
                x: (geometry.size.width / 100) * CGFloat(distance.cents) // Adjusted the offset calculation
            )
            .animation(.easeInOut(duration: 1.0), value: distance.cents)
        }
    }

    private func getMarkerColor() -> Color {
        let tolerance: Double = 5.0 // 5 cents tolerance
        if abs(Double(distance.cents)) <= tolerance {
            return .green
        } else if distance.isSharp {
            return .sharpMusicalDistance
        } else if distance.isFlat {
            return .flatMusicalDistance
        } else {
            return .imperceptibleMusicalDistance
        }
    }
}

struct CurrentNoteMarker_Previews: PreviewProvider {
    static var previews: some View {
        CurrentNoteMarker(frequency: 440.0, distance: 0/*, showFrequencyText: true*/)
            .previewLayout(.fixed(width: 300, height: 200))
    }
}
