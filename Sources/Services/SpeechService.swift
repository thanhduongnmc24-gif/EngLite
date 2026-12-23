import Foundation
import AVFoundation

final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isSpeaking: Bool = false
    @Published var activeLineId: String? = nil

    private let synthesizer = AVSpeechSynthesizer()
    private var queue: [(id: String?, text: String, rate: Float, accent: VoiceAccent)] = []
    private var isPlayingQueue: Bool = false

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, accent: VoiceAccent = .us, rate: Float = 0.48, slow: Bool = false, lineId: String? = nil) {
        stop()
        configurePlaybackSession()

        let effectiveRate = slow ? max(0.28, rate * 0.72) : rate
        let utterance = makeUtterance(text: text, accent: accent, rate: effectiveRate)
        DispatchQueue.main.async {
            self.isSpeaking = true
            self.activeLineId = lineId
        }
        synthesizer.speak(utterance)
    }

    func speakDialogue(lines: [DialogueLine], accent: VoiceAccent, rate: Float) {
        stop()
        configurePlaybackSession()
        queue = lines.map { (id: $0.id, text: $0.english, rate: rate, accent: accent) }
        isPlayingQueue = true
        playNextInQueue()
    }

    func stop() {
        queue.removeAll()
        isPlayingQueue = false
        if synthesizer.isSpeaking || synthesizer.isPaused {
            synthesizer.stopSpeaking(at: .immediate)
        }
        DispatchQueue.main.async {
            self.isSpeaking = false
            self.activeLineId = nil
        }
    }

    private func playNextInQueue() {
        guard !queue.isEmpty else {
            isPlayingQueue = false
            DispatchQueue.main.async {
                self.isSpeaking = false
                self.activeLineId = nil
            }
            return
        }
        let next = queue.removeFirst()
        let utterance = makeUtterance(text: next.text, accent: next.accent, rate: next.rate)
        utterance.postUtteranceDelay = 0.45
        DispatchQueue.main.async {
            self.isSpeaking = true
            self.activeLineId = next.id
        }
        synthesizer.speak(utterance)
    }

    private func makeUtterance(text: String, accent: VoiceAccent, rate: Float) -> AVSpeechUtterance {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: accent.rawValue)
        utterance.rate = min(max(rate, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
        utterance.pitchMultiplier = 1.0
        return utterance
    }

    private func configurePlaybackSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            // Keep graceful fallback if session cannot switch
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if isPlayingQueue {
            playNextInQueue()
        } else {
            DispatchQueue.main.async {
                self.isSpeaking = false
                self.activeLineId = nil
            }
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        if !isPlayingQueue {
            DispatchQueue.main.async {
                self.isSpeaking = false
                self.activeLineId = nil
            }
        }
    }
}
