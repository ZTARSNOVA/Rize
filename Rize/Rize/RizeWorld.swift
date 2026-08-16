//
//  RizeWorld.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import SwiftUI

struct RizeWorld: View {

    @State private var scale = 5.0
    @State private var showHomepage = false
    @State private var playGif = false
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ZStack {
                //Background
                if playGif {
                    GifView(name: "Background").ignoresSafeArea()
                } else {
                    Image("Frame1")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .ignoresSafeArea()
                }
                //Logo RizeWorld
                Image("Logo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 400, height: 400)
                    .shadow(color: .black.opacity(0.3), radius: 5)
                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: scale)
                    .padding(.top, -300)
                    .offset(x: 20, y: -50)
                //Button START
                Spacer()
                
                Button(action: {
                    playGif = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        showHomepage = true
                    }
                }) {
                    Text("START")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(Color(hex: "#EAFE07"))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.3), radius: 6, y: 2)
                }
                .offset(y: 350)
            }
            .navigationDestination(isPresented: $showHomepage) {
                ContentView()
            }
        }
    }
}

#Preview {
    RizeWorld()
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
