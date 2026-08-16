//
//  CameraPreview.swift
//  Rize
//
//  Created by Camila Zuniga on 14/08/26.
//
import SwiftUI
import AVFoundation

struct CameraPreview: UIViewRepresentable {
    let layer: AVSampleBufferDisplayLayer

    func makeUIView(context: Context) -> PreviewView {
        PreviewView(displayLayer: layer)
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.setLayer(layer)
    }
}

final class PreviewView: UIView {
    private var displayLayer: AVSampleBufferDisplayLayer?

    init(displayLayer: AVSampleBufferDisplayLayer) {
        super.init(frame: .zero)
        backgroundColor = .black
        setLayer(displayLayer)
    }

    required init?(coder: NSCoder) { fatalError() }

    func setLayer(_ newLayer: AVSampleBufferDisplayLayer) {
        guard newLayer !== displayLayer else { return }
        displayLayer?.removeFromSuperlayer()
        displayLayer = newLayer
        newLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(newLayer)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        displayLayer?.frame = bounds
    }
}
