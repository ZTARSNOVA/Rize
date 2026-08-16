//
//  CameraManager.swift
//  Rize
//
//  Created by Camila Zuniga on 14/08/26.
//
import AVFoundation
import Vision
import Combine
import CoreGraphics
import CoreImage
import UIKit

struct LiveComment: Identifiable, Equatable {
    let id = UUID()
    let text: String
}

final class CameraManager: NSObject, ObservableObject {

   
    @Published var detections: [String] = []        // segundo plano
    @Published var liveComments: [LiveComment] = []
    @Published var detectedSport: String = ""
    @Published var isWellnessActive = false
    @Published var isDetecting = true
    @Published var statusMessage: String?
    @Published var frontCameraActive = false
    @Published var isSwapped = false

  
    let rearDisplayLayer = AVSampleBufferDisplayLayer()
    let frontDisplayLayer = AVSampleBufferDisplayLayer()

    // MARK: - Sesión MultiCam
    private let session = AVCaptureMultiCamSession()
    private let rearOutput = AVCaptureVideoDataOutput()
    private let frontOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "rizeworld.session")
    private let rearQueue = DispatchQueue(label: "rizeworld.rear")
    private let frontQueue = DispatchQueue(label: "rizeworld.front")
    private var lastAnalysisTime = Date.distantPast
    private var latestMainBuffer: CMSampleBuffer?

    func start() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            guard granted else {
                DispatchQueue.main.async {
                    self.statusMessage = "Enable camera access in Settings"
                }
                return
            }
            self.sessionQueue.async { self.configure() }
        }
    }

    func toggleSwap() { isSwapped.toggle() }

   
    func toggleWellness() {
        isWellnessActive.toggle()
        liveComments = []
        detectedSport = ""
        guard isWellnessActive else { return }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            guard let self, self.isWellnessActive else { return }
            self.pushComment("💪 Motivation is doing what makes you feel good!")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            guard let self, self.isWellnessActive else { return }
            self.pushComment("What are you practicing today…?")
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) { [weak self] in
            guard let self, self.isWellnessActive else { return }
            self.pushComment("🤍 Looking for wellness.")
        }
    }

    func pushComment(_ text: String) {
        liveComments.append(LiveComment(text: text))
        if liveComments.count > 3 { liveComments.removeFirst() }
    }


    func captureMoment() {
        guard let buffer = latestMainBuffer,
              let pixelBuffer = CMSampleBufferGetImageBuffer(buffer) else { return }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }
        let image = UIImage(cgImage: cgImage)

        CaptureStore.save(image, date: Date(), sport: detectedSport)
        pushComment("📸 Saved to RizeHub!")
    }

   
    private func configure() {
        session.beginConfiguration()

        guard let rearDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let rearInput = try? AVCaptureDeviceInput(device: rearDevice),
              session.canAddInput(rearInput) else {
            session.commitConfiguration()
            DispatchQueue.main.async { self.statusMessage = "Rear camera unavailable" }
            return
        }
        session.addInputWithNoConnections(rearInput)

        rearOutput.alwaysDiscardsLateVideoFrames = true
        rearOutput.setSampleBufferDelegate(self, queue: rearQueue)
        session.addOutputWithNoConnections(rearOutput)
        let rearConnection = AVCaptureConnection(inputPorts: rearInput.ports, output: rearOutput)
        if rearConnection.isVideoOrientationSupported { rearConnection.videoOrientation = .portrait }
        session.addConnection(rearConnection)

        var frontOK = false
        if let frontDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
           let frontInput = try? AVCaptureDeviceInput(device: frontDevice),
           session.canAddInput(frontInput) {
            session.addInputWithNoConnections(frontInput)

            frontOutput.alwaysDiscardsLateVideoFrames = true
            frontOutput.setSampleBufferDelegate(self, queue: frontQueue)
            session.addOutputWithNoConnections(frontOutput)
            let frontConnection = AVCaptureConnection(inputPorts: frontInput.ports, output: frontOutput)
            if frontConnection.isVideoOrientationSupported { frontConnection.videoOrientation = .portrait }
            if frontConnection.isVideoMirroringSupported { frontConnection.isVideoMirrored = true }
            session.addConnection(frontConnection)
            frontOK = true
        }

        session.commitConfiguration()
        session.startRunning()
        DispatchQueue.main.async { self.frontCameraActive = frontOK }
    }
}


extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {

        if output === rearOutput {
            rearDisplayLayer.enqueue(sampleBuffer)
            guard !isSwapped else { return }
            latestMainBuffer = sampleBuffer
            analyze(sampleBuffer)

        } else if output === frontOutput {
            frontDisplayLayer.enqueue(sampleBuffer)
            guard isSwapped else { return }
            latestMainBuffer = sampleBuffer
            analyze(sampleBuffer)
        }
    }

    private func analyze(_ sampleBuffer: CMSampleBuffer) {
        guard isDetecting || isWellnessActive else { return }
        let now = Date()
        guard now.timeIntervalSince(lastAnalysisTime) > 0.5 else { return }
        lastAnalysisTime = now
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        if isDetecting { detectObjects(in: pixelBuffer) }
        if isWellnessActive { analyzeWellness(in: pixelBuffer) }
    }

 
    private func detectObjects(in pixelBuffer: CVPixelBuffer) {
        let request = VNClassifyImageRequest { [weak self] request, _ in
            guard let self,
                  let results = request.results as? [VNClassificationObservation] else { return }
            let labels = results
                .filter { $0.confidence > 0.25 }
                .prefix(3)
                .map { "\(Self.cleanLabel($0.identifier)) \(Int($0.confidence * 100))%" }
            DispatchQueue.main.async { self.detections = Array(labels) }
        }
        try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up).perform([request])
    }

   
    private func analyzeWellness(in pixelBuffer: CVPixelBuffer) {
        let request = VNClassifyImageRequest()
        try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up).perform([request])
        guard let results = request.results as? [VNClassificationObservation] else { return }

        var found: String?
        for r in results where r.confidence > 0.2 {
            if let s = Self.sportLabel(for: r.identifier) { found = s; break }
        }

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if let found {
                if self.detectedSport != found {
                    self.detectedSport = found
                    self.pushComment(found)
                }
            } else {
                self.detectedSport = ""
            }
        }
    }

    private static func sportLabel(for identifier: String) -> String? {
        let id = identifier.lowercased()
        if id.contains("swim") { return "🏊 Swimming" }
        if id.contains("cycl") || id.contains("bike") { return "🚴 Cycling" }
        if id.contains("run") { return "🏃 Running" }
        if id.contains("lift") || id.contains("weight") { return "🏋️ Weightlifting" }
        if id.contains("soccer") || id.contains("football") { return "⚽ Soccer" }
        if id.contains("basket") { return "🏀 Basketball" }
        if id.contains("chess") { return "♟️ Chess" }
        if id.contains("tennis") { return "🥎 Tennis" }
        return nil
    }

    private static func cleanLabel(_ identifier: String) -> String {
        let last = identifier.split(separator: "_").last.map(String.init) ?? identifier
        return last.capitalized
    }
}
