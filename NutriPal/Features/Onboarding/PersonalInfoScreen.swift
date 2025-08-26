//
//  PersonalInfoObject.swift
//  NutriPal
//
//  Created by Dhruv Suhird on 7/23/25.
//

import SwiftUI

struct PersonalInfoScreen: View{
    @EnvironmentObject var profile: UserProfile
    @EnvironmentObject var onboardingVM: OnboardingViewModel
    @State private var showDatePicker = false
    
    var body: some View {
        VStack(spacing: 30) {
            ProgressBar(currentStep: 1, totalSteps: 4)
            
            VStack(alignment: .leading, spacing: 20) {
                Text("Let's get to know you")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("We'll use this information to personalize your nutrition plan")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 20) {
                CustomTextField(title: "Full Name", text: $profile.name, icon: "person.fill")
                
                CustomTextField(title: "Email", text: $profile.email, icon: "envelope.fill")
                
                Button(action: {
                    showDatePicker.toggle()
                }) {
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.green)
                        Text("Date of Birth")
                        Spacer()
                        Text(profile.dob)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .sheet(isPresented: $showDatePicker) {
                    SetBirthdayView(initialDate: profile.dob) { newDate in
                        profile.dob = newDate
                    }
                }
            }
            
            Spacer()
            
            HStack {
                Button("Back") {
                    onboardingVM.previousStep()
                }
                .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Continue") {
                    onboardingVM.nextStep()
                }
                .buttonStyle(.borderedProminent)
                .disabled(profile.name.isEmpty || profile.email.isEmpty)
            }
        }
        .padding()
    }
}
