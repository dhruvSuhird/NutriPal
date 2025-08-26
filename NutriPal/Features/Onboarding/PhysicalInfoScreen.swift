import SwiftUI

struct PhysicalInfoScreen: View {
    @EnvironmentObject var profile: UserProfile
    @EnvironmentObject var onboardingVM: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 30) {
            ProgressBar(currentStep: 2, totalSteps: 4)
            
            VStack(alignment: .leading, spacing: 20) {
                Text("Physical Information")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Help us calculate your daily nutritional needs")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(alignment: .center, spacing: 32) {
                ConfigurableWheelPicker(
                    title: "Height",
                    values: Array(100...230),
                    unit: "cm",
                    selectedValue: $profile.height
                )
                
                ConfigurableWheelPicker(
                    title: "Weight",
                    values: Array(30...200),
                    unit: "kg",
                    selectedValue: $profile.currentWeight
                )
            }
            .frame(maxHeight: 180)
            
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
                .disabled(profile.height == 0 || profile.currentWeight == 0)
            }
        }
        .padding()
    }
}
