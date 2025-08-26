//
//  WheelPickerView.swift
//  NutriPal
//
//  Created by Dhruv Suhird on 7/21/25.
//


import SwiftUI

struct WheelPickerView: View {
    let title: String
    let values: [Int]
    let unit: String
    @Binding var selectedValue: Int
    
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            Text(title)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.black)
            
            Picker("", selection: $selectedValue) {
                ForEach(values, id: \.self) { value in
                    Text("\(value) \(unit)")
                        .tag(value)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(height: 120)
            .clipped()
        }
    }
}