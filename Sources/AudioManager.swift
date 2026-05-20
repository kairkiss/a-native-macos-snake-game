import Cocoa

class AudioManager {
    static let shared = AudioManager()
    
    var volume: Double = 0.5
    var isMuted: Bool = false
    
    private init() {}
    
    private func playSound(_ name: String) {
        guard !isMuted else { return }
        if let sound = NSSound(named: name) {
            sound.volume = Float(volume)
            sound.play()
        }
    }
    
    func playEatSound() {
        playSound("Pop")
    }
    
    func playGameOverSound() {
        playSound("Basso")
    }
    
    func playTurnSound() {
        // Tink is nice for turning
        playSound("Tink")
    }
}
