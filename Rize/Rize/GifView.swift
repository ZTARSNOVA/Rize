//
//  GifView.swift
//  Rize
//
//  Created by Camila Zuniga on 16/08/26.
//

import SwiftUI
import UIKit
import ImageIO

struct GifView: UIViewRepresentable {
    let name: String
    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        guard let path = Bundle.main.path(forResource: name, ofType: "gif"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            print("The GIF could not be loaded: \(name)")
            return imageView
        }
        var images = [UIImage]()
        let frameCount = CGImageSourceGetCount(source)
        var duration: Double = 0
        
        for i in 0..<frameCount {
            if let image = CGImageSourceCreateImageAtIndex(source, i, nil) {
                images.append(UIImage(cgImage: image))
            }
            if let properties = CGImageSourceCopyPropertiesAtIndex(source, i, nil) as? [String: Any],
               let frameDuration = properties[kCGImagePropertyGIFDelayTime as String] as? Double {
                duration += frameDuration
            }
        }
        if duration == 0 {
            duration = Double(frameCount) * 0.1
        }
        imageView.animationImages = images
        imageView.animationDuration = duration
        imageView.animationRepeatCount = 0
        imageView.startAnimating()
        
        return imageView
    }
    func updateUIView(_ uiView: UIImageView, context: Context) {
    }
}
