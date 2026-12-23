import Foundation
import Speech
import AVFoundation

final class SpeechRecognitionService: ObservableObject {
    @Published var isRecording: Bool = false
    @Published var recognizedText: String = ""
    @Published var errorMessage: String? = nil
    @Published var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = SFSpeechRecognizer.authorizationStatus()

    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                self?.authorizationStatus = authStatus
                guard authStatus == .authorized else {
                    self?.errorMessage = "Vui lòng cấp quyền Nhận diện giọng nói trong Cài đặt iPhone."
                    completion(false)
                    return
                }

                AVAudioSession.sharedInstance().requestRecordPermission { micGranted in
                    DispatchQueue.main.async {
                        if !micGranted {
                            self?.errorMessage = "Vui lòng cấp quyền Micro trong Cài đặt iPhone."
                        }
                        completion(micGranted)
                    }
                }
            }
        }
    }

    func startRecording(accent: VoiceAccent = .us) {
        stopRecording()
        errorMessage = nil
        recognizedText = ""

        requestPermissions { [weak self] granted in
            guard let self = self, granted else { return }
            self.beginAudioSessionAndRecognize(accent: accent)
        }
    }

    private func beginAudioSessionAndRecognize(accent: VoiceAccent) {
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: accent.rawValue))
        guard let recognizer = recognizer, recognizer.isAvailable else {
            DispatchQueue.main.async {
                self.errorMessage = "Bộ nhận diện giọng nói tiếng Anh hiện chưa sẵn sàng trên máy."
            }
            return
        }
        self.speechRecognizer = recognizer

        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Không thể khởi động phiên ghi âm: \(error.localizedDescription)"
            }
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        self.recognitionRequest = request

        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Không thể bật Micro: \(error.localizedDescription)"
            }
            return
        }

        DispatchQueue.main.async {
            self.isRecording = true
        }

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                DispatchQueue.main.async {
                    self.recognizedText = result.bestTranscription.formattedString
                }
                if result.isFinal {
                    self.stopRecording()
                }
            }
            if let error = error {
                let nsError = error as NSError
                // Ignore benign cancellation errors when user taps Stop
                if nsError.code != 216 && nsError.code != 1110 {
                    DispatchQueue.main.async {
                        self.errorMessage = error.localizedDescription
                    }
                }
                self.stopRecording()
            }
        }
    }

    func stopRecording() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil

        DispatchQueue.main.async {
            self.isRecording = false
        }
    }

    static func evaluate(target: String, spoken: String) -> SpeakingEvaluation {
        let targetRawWords = target.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        let spokenNormalized = normalizeWords(spoken)
        var remainingSpoken = spokenNormalized

        var tokens: [WordMatchToken] = []
        var matchedCount = 0

        for raw in targetRawWords {
            let clean = normalizeToken(raw)
            guard !clean.isEmpty else {
                tokens.append(WordMatchToken(word: raw, isMatched: true))
                continue
            }
            if let idx = remainingSpoken.firstIndex(of: clean) {
                remainingSpoken.remove(at: idx)
                tokens.append(WordMatchToken(word: raw, isMatched: true))
                matchedCount += 1
            } else {
                tokens.append(WordMatchToken(word: raw, isMatched: false))
            }
        }

        let countable = max(1, targetRawWords.filter { !normalizeToken($0).isEmpty }.count)
        let percent = Int((Double(matchedCount) / Double(countable) * 100.0).rounded())

        return SpeakingEvaluation(
            targetText: target,
            spokenText: spoken,
            tokens: tokens,
            accuracyPercent: min(100, max(0, percent))
        )
    }

    private static func normalizeWords(_ text: String) -> [String] {
        text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    private static func normalizeToken(_ token: String) -> String {
        token.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()
    }
}
