//
//  ContentView.swift
//  Rize
//
//  Created by Camila Zuniga on 14/08/26.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    @StateObject private var camera = CameraManager()
    @State private var showHub = false
    @State private var showChat = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black

                slot(layer: camera.rearDisplayLayer,
                     isMain: !camera.isSwapped,
                     size: geo.size)
                    .zIndex(camera.isSwapped ? 2 : 0)

                if camera.frontCameraActive {
                    slot(layer: camera.frontDisplayLayer,
                         isMain: camera.isSwapped,
                         size: geo.size)
                        .zIndex(camera.isSwapped ? 0 : 2)
                }


              
                VStack(spacing: 14) {
                    Spacer()

                    if camera.isWellnessActive && !camera.detectedSport.isEmpty {
                        Text(camera.detectedSport)
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(.green.opacity(0.85), in: Capsule())
                    }

                 
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(camera.liveComments) { comment in
                            Text(comment.text)
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(.black.opacity(0.55), in: Capsule())
                                .transition(.move(edge: .leading).combined(with: .opacity))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 16)
                    .animation(.spring(), value: camera.liveComments)

                    if let status = camera.statusMessage {
                        Text(status)
                            .font(.footnote)
                            .foregroundStyle(.white)
                            .padding(8)
                            .background(.black.opacity(0.6), in: Capsule())
                    }

                    HStack(spacing: 28) {
                        
                        if camera.isWellnessActive && !camera.detectedSport.isEmpty {
                            Button { camera.captureMoment() } label: {
                                Image(systemName: "camera.circle.fill")
                                    .font(.system(size: 58))
                                    .foregroundStyle(.white)
                                    .shadow(radius: 6)
                            }
                            .transition(.scale.combined(with: .opacity))
                        }
                        
                       
                        Button { showChat = true } label: {
                            Image(systemName: "text.bubble.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 58, height: 58)
                                .background(Color(red: 0.45, green: 0.78, blue: 0.95), in: Circle())
                                .shadow(color: .blue.opacity(0.4), radius: 5)
                        }

                        
                        Button { withAnimation { camera.toggleWellness() } } label: {
                            Image("CeeceDetect")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 84, height: 84)
                                .clipShape(Circle())
                                .overlay(
                                    Circle().stroke(camera.isWellnessActive ? Color.green : .white.opacity(0.9),
                                                    lineWidth: 3)
                                )
                                .shadow(radius: 8)
                        }

                        
                        Button { showHub = true } label: {
                            Image(systemName: "house.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 58, height: 58)
                                .background(Color(red: 0.45, green: 0.78, blue: 0.95), in: Circle())
                                .shadow(color: .blue.opacity(0.4), radius: 5)
                        }
                    }
                    .padding(.bottom, 24)
                    .animation(.spring(), value: camera.detectedSport)
                }
                .zIndex(10)
            }
        }
        .ignoresSafeArea()
        .statusBarHidden()
        .onAppear { camera.start() }
        .sheet(isPresented: $showHub) { RizeHubView() }
        .sheet(isPresented: $showChat) { CeeceView() }
    }

    private func slot(layer: AVSampleBufferDisplayLayer,
                      isMain: Bool,
                      size: CGSize) -> some View {
        CameraPreview(layer: layer)
            .frame(width: isMain ? size.width : 110,
                   height: isMain ? size.height : 160)
            .clipShape(RoundedRectangle(cornerRadius: isMain ? 0 : 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(isMain ? 0 : 0.8), lineWidth: 2)
            )
            .overlay(alignment: .bottomTrailing) {
                if !isMain {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(.black.opacity(0.6), in: Circle())
                        .padding(6)
                        .contentShape(Circle())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.35)) { camera.toggleSwap() }
                        }
                }
            }
            .shadow(radius: isMain ? 0 : 6)
            .frame(maxWidth: .infinity, maxHeight: .infinity,
                   alignment: isMain ? .center : .topTrailing)
            .padding(isMain ? 0 : 10)
    }
}
