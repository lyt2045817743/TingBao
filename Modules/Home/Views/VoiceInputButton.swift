import SwiftUI

struct VoiceInputButton: View {
    @Bindable var coordinator: VoiceInputCoordinator
    let onResult: (VoiceInputResult) -> Void
    
    var body: some View {
        Button {
            toggleRecording()
        } label: {
            ZStack {
                Circle()
                    .fill(coordinator.isRecording ? Color.tbError : Color.tbPrimary)
                    .frame(width: 64, height: 64)
                    .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                
                if coordinator.isRecording {
                    Image(systemName: "stop.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: "mic.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                
                if coordinator.isRecording {
                    Circle()
                        .stroke(Color.tbError.opacity(0.5), lineWidth: 2)
                        .frame(width: 80, height: 80)
                        .scaleEffect(coordinator.audioLevel > 0 ? 1.0 + CGFloat(coordinator.audioLevel) * 0.5 : 1.0)
                        .opacity(coordinator.audioLevel > 0 ? Double(1 - coordinator.audioLevel) : 0)
                        .animation(.easeOut(duration: 0.1), value: coordinator.audioLevel)
                }
            }
        }
        .buttonStyle(.plain)
        .onChange(of: coordinator.lastResult) { _, newValue in
            if let result = newValue {
                onResult(result)
                coordinator.clearResult()
            }
        }
    }
    
    private func toggleRecording() {
        Task {
            if coordinator.isRecording {
                coordinator.stopRecording()
            } else {
                do {
                    try await coordinator.startRecording()
                } catch {
                    ToastManager.shared.show(
                        error.localizedDescription,
                        variant: .error
                    )
                }
            }
        }
    }
}

struct VoiceInputResult: Equatable {
    let rawTranscript: String
    let processedTranscript: String
    let type: VoiceInputType
}

enum VoiceInputType {
    case itemLocation
    case shoppingItem
    case unknown
}

#Preview {
    @Previewable @State var coordinator = VoiceInputCoordinator()
    VoiceInputButton(coordinator: coordinator) { result in
        print("Result: \(result.processedTranscript)")
    }
}
