import SwiftUI

struct Cents: View {
    let distance: Frequency.MusicalDistance

    var body: some View {
        let centsValue = String(format: "%.1f", distance.cents)
        let formattedValue = distance.cents > 0 ? "+\(centsValue)" : centsValue

        return Text(formattedValue)
            .font(.system(size: 50, weight: .bold))
            .foregroundColor(.accentColor)
    }
}

struct Cents_Previews: PreviewProvider {
    static var previews: some View {
        Cents(distance: 2.5)
            .previewLayout(.sizeThatFits)
    }
}
