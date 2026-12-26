import SwiftUI

extension View {
    func bloomCanvasBackground(accentPhase: CyclePhase? = nil) -> some View {
        background(OrganicAmbientBackground(accentPhase: accentPhase))
    }
}
