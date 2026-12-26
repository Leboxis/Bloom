import SwiftUI

extension View {
    func bloomCanvasBackground() -> some View {
        background(BloomColors.canvasGradient.ignoresSafeArea())
    }
}
