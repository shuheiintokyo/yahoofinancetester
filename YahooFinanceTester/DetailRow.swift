import SwiftUI

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .fontWeight(.semibold)
                .foregroundColor(.black)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DetailRow(label: "Current Price", value: "$150.25")
}
