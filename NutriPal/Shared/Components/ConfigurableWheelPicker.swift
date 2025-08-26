//
//import SwiftUI
//
//struct ConfigurableWheelPicker: View {
//    let config: PickerConfig
//    @Binding var selectedValue: Int
//    
//    var body: some View {
//        VStack(alignment: .center, spacing: 15) {
//            Text(config.title)
//                .font(.system(size: 22, weight: .semibold))
//                .foregroundColor(.black)
//            
//            Picker("", selection: $selectedValue) {
//                ForEach(config.range, id: \.self) { value in
//                    Text("\(value) \(config.unit)")
//                        .tag(value)
//                }
//            }
//            .pickerStyle(WheelPickerStyle())
//            .frame(height: 120)
//            .clipped()
//        }
//    }
//}
//
//struct PickerConfig {
//    let title: String
//    let range: ClosedRange<Int>
//    let unit: String
//    
//    static let heightCm = PickerConfig(
//        title: "Height",
//        range: 100...230,
//        unit: "cm"
//    )
//    
//    static let weightKg = PickerConfig(
//        title: "Weight",
//        range: 30...200,
//        unit: "kg"
//    )
//    
//    static let age = PickerConfig(
//        title: "Age",
//        range: 1...120,
//        unit: "years"
//    )
//}




import SwiftUI

struct ConfigurableWheelPicker<T: Hashable>: View {
    let title: String
    let values: [T]
    let unit: String
    @Binding var selectedValue: T
    let displayFormatter: (T) -> String
    let width: CGFloat?
    
    init(title: String = "", values: [T], unit: String = "", selectedValue: Binding<T>, displayFormatter: @escaping (T) -> String = { "\($0)" }, width: CGFloat? = nil) {
        self.title = title
        self.values = values
        self.unit = unit
        self._selectedValue = selectedValue
        self.displayFormatter = displayFormatter
        self.width = width
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: title.isEmpty ? 0 : 15) {
            if !title.isEmpty {
                Text(title)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
            }
            
            Picker("", selection: $selectedValue) {
                ForEach(values, id: \.self) { value in
                    Text("\(displayFormatter(value))\(unit.isEmpty ? "" : " \(unit)")")
                        .tag(value)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(width: width, height: 120)
            .clipped()
        }
    }
}

struct PickerConfig {
    let title: String
    let range: ClosedRange<Int>
    let unit: String
    
    static let heightCm = PickerConfig(
        title: "Height",
        range: 100...230,
        unit: "cm"
    )
    
    static let weightKg = PickerConfig(
        title: "Weight",
        range: 30...200,
        unit: "kg"
    )
    
    static let age = PickerConfig(
        title: "Age",
        range: 1...120,
        unit: "years"
    )
}
