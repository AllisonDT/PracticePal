import SwiftUI

struct BPMDisplay: View {
    var tempo: Int
    var subdivision: Subdivision
    var beatsPerMeasure: Int
    var selectedGrouping: String
    var isPlaying: Bool
    @ObservedObject var metronome: Metronome

    var body: some View {
        VStack {
            /*Text("Tempo: \(tempo)")
                .font(.title)
                .foregroundColor(.accentColor)

            if isPlaying {
                Text("Playing")
                    .font(.headline)
                    .foregroundColor(.green)
            } else {
                Text("Not Playing")
                    .font(.headline)
                    .foregroundColor(.red)
            }*/

            switch beatsPerMeasure {
            case 1, 2:
                self.basicDots()
            case 3:
                self.three()
            case 4:
                self.four()
            case 5:
                if selectedGrouping == "2+3" {
                    self.five23()
                } else {
                    self.five32()
                }
            case 6:
                self.six()
            case 7:
                if selectedGrouping == "2+2+3" {
                    self.seven223()
                } else if selectedGrouping == "3+2+2" {
                    self.seven322()
                } else {
                    self.seven232()
                }
            case 8:
                if selectedGrouping == "4+4" {
                    self.eight44()
                } else if selectedGrouping == "3+2+3" {
                    self.eight323()
                } else if selectedGrouping == "2+3+3" {
                    self.eight233()
                } else {
                    self.eight332()
                }
            case 9:
                if selectedGrouping == "2+2+2+3" {
                    self.nine2223()
                } else if selectedGrouping == "3+2+2+2" {
                    self.nine3222()
                } else if selectedGrouping == "2+2+3+2" {
                    self.nine2232()
                } else if selectedGrouping == "2+3+2+2" {
                    self.nine2322()
                } else {
                    self.nine333()
                }
            case 10:
                if selectedGrouping == "2+2+3+3" {
                    self.ten2233()
                } else if selectedGrouping == "2+3+2+3" {
                    self.ten2323()
                } else if selectedGrouping == "3+3+2+2" {
                    self.ten3322()
                } else if selectedGrouping == "3+2+3+2" {
                    self.ten3232()
                } else if selectedGrouping == "2+3+3+2" {
                    self.ten2332()
                } else {
                    self.ten3223()
                }
            case 11:
                if selectedGrouping == "2+3+3+3" {
                    self.eleven2333()
                } else if selectedGrouping == "3+2+3+3" {
                    self.eleven3233()
                } else if selectedGrouping == "3+3+2+3" {
                    self.eleven3323()
                } else if selectedGrouping == "3+3+3+2" {
                    self.eleven3332()
                } else if selectedGrouping == "2+2+2+2+3" {
                    self.eleven22223()
                } else if selectedGrouping == "2+2+2+3+2" {
                    self.eleven22232()
                } else if selectedGrouping == "2+2+3+2+2" {
                    self.eleven22322()
                } else if selectedGrouping == "2+3+2+2+2" {
                    self.eleven23222()
                } else {
                    self.eleven32222()
                }
            case 12:
                if selectedGrouping == "3+3+3+3" {
                    self.twelve3333()
                } else {
                    self.twelve444()
                }
            case 13, 14, 15, 16:
                circularDots()
            default:
                EmptyView()  // Placeholder for other cases
            }
            
        }
        .padding()
    }
    
    func circularDots() -> some View {
        let circleRadius: CGFloat = 70.0  // Adjust the radius as needed
        let angleStep = 2 * .pi / Double(beatsPerMeasure)
        
        return GeometryReader { geometry in
            ZStack {
                if subdivision != .quarter {
                    ForEach(0..<beatsPerMeasure, id: \.self) { beatIndex in
                        let angle = Double(beatIndex) * angleStep - .pi / 2
                        let x = (geometry.size.width / 2) + circleRadius * CGFloat(cos(angle))
                        let y = (geometry.size.height / 2) + circleRadius * CGFloat(sin(angle))
                        
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            )
                            .font(.system(size: 12))
                            .position(x: x, y: y)
                    }
                } else {
                    ForEach(0...beatsPerMeasure, id: \.self) { beatIndex in
                        let angle = Double(beatIndex - 1) * angleStep - .pi / 2
                        let x = (geometry.size.width / 2) + circleRadius * CGFloat(cos(angle))
                        let y = (geometry.size.height / 2) + circleRadius * CGFloat(sin(angle))
                        
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure && metronome.currentBeat == 0) || (beatIndex == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex)")
                                    .foregroundColor(.white)
                                    .bold()
                            )
                            .font(.system(size: 12))
                            .position(x: x, y: y)
                    }
                }
            }
        }
    }
    
    func basicDots() -> some View {
        if subdivision != .quarter {
            return HStack {
                ForEach(0..<beatsPerMeasure, id: \.self) { beatIndex in
                    Circle()
                        .frame(width: 20, height: 20)
                        .foregroundColor(
                            metronome.isPlaying && beatIndex == metronome.currentBeat
                            ? .accentColor
                            : .gray
                        )
                        .overlay(
                            Text("\(beatIndex + 1)")
                                .foregroundColor(.white)
                                .bold()
                        ).font(.system(size: 12))
                }
            }
        } else {
            return HStack {
                ForEach(0..<beatsPerMeasure, id: \.self) { beatIndex in
                    Circle()
                        .frame(width: 20, height: 20)
                        .foregroundColor(
                            metronome.isPlaying &&
                            ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                            ? .accentColor
                            : .gray
                        )
                        .overlay(
                            Text("\(beatIndex + 1)")
                                .foregroundColor(.white)
                                .bold()
                        ).font(.system(size: 12))
                }
            }
        }
    }
    
    func three() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<1, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(1..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<1, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(1..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func four() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func five32() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            )
                            .font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            )
                            .font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            )
                            .font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            )
                            .font(.system(size: 12)) 
                    }
                }
            }
        }
    }
    
    func five23() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func six() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func seven223() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func seven232() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func seven322() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eight323() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eight332() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eight233() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eight44() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func nine333() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func nine2223() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func nine2232() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func nine2322() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func nine3222() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func ten3223() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func ten3232() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func ten3322() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func ten2233() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func ten2323() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func ten2332() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<10, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func twelve444() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<12, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<12, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func twelve3333() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<12, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<12, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven2333() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven3332() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven3323() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven3233() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven22223() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<8, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(8..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven22232() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<6, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(6..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven22322() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<4, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(4..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven23222() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<2, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(2..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
    
    func eleven32222() -> some View {
        if subdivision != .quarter {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying && beatIndex == metronome.currentBeat
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        } else {
            return VStack {
                HStack {
                    ForEach(0..<3, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(3..<5, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(5..<7, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(7..<9, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
                HStack {
                    ForEach(9..<11, id: \.self) { beatIndex in
                        Circle()
                            .frame(width: 20, height: 20)
                            .foregroundColor(
                                metronome.isPlaying &&
                                ((beatIndex == beatsPerMeasure - 1 && metronome.currentBeat == 0) || (beatIndex + 1 == metronome.currentBeat))
                                ? .accentColor
                                : .gray
                            )
                            .overlay(
                                Text("\(beatIndex + 1)")
                                    .foregroundColor(.white)
                                    .bold()
                            ).font(.system(size: 12))
                    }
                }
            }
        }
    }
}

struct BPMDisplay_Previews: PreviewProvider {
    static var previews: some View {
        BPMDisplay(tempo: 120, subdivision: .quarter, beatsPerMeasure: 5, selectedGrouping: "3+2", isPlaying: false, metronome: Metronome()) // Pass the value for numBeats
    }
}


