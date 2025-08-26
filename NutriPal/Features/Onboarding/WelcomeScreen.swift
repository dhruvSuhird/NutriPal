//
//  WelcomeScreen.swift
//  NutriPal
//
//  Created by Dhruv Suhird on 7/23/25.
//


import SwiftUI

struct WelcomeScreen: View {
    @EnvironmentObject var onboardingVM: OnboardingViewModel
    @State private var logoScale: CGFloat = 0.5
    @State private var titleOpacity: Double = 0
    @State private var buttonOffset: CGFloat = 100
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            VStack(spacing: 20) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
                    .scaleEffect(logoScale)
                    .animation(.spring(response: 1.0, dampingFraction: 0.6), value: logoScale)
                
                Text("NutriPal")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .opacity(titleOpacity)
                    .animation(.easeIn(duration: 1.0).delay(0.5), value: titleOpacity)
                
                Text("Your personal nutrition companion")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .opacity(titleOpacity)
                    .animation(.easeIn(duration: 1.0).delay(0.7), value: titleOpacity)
            }
            
            Spacer()
            
            Button(action: {
                onboardingVM.nextStep()
            }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.green)
                    .cornerRadius(12)
            }
            .offset(y: buttonOffset)
            .animation(.spring(response: 0.8, dampingFraction: 0.7).delay(1.0), value: buttonOffset)
            .padding(.bottom, 50)
        }
        .padding()
        .onAppear {
            logoScale = 1.0
            titleOpacity = 1.0
            buttonOffset = 0
        }
    }
}