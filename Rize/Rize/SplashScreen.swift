//
//  SplashScreen.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import SwiftUI

struct SplashScreen: View {
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0.5
    @State private var isActive = false
    var body: some View {
        if isActive {
            RizeWorld()
        } else{
            ZStack {
                Color(red: 0/255, green: 153/255, blue: 204/255)
                    .edgesIgnoringSafeArea(.all)
                Image("LaunchScreenImage")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                    .scaleEffect(scale)
                    .opacity(opacity)
                    .onAppear {
                        withAnimation(.easeIn(duration: 1.5)) {
                            scale = 1.2
                            opacity = 1.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            isActive = true
                        }
                    }
            }
        }
    }
}
