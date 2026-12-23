import SwiftUI

struct ConversationView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    @State private var selectedSection: Int = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Mục giao tiếp", selection: $selectedSection) {
                    Text("Hội thoại mẫu").tag(0)
                    Text("Mẫu câu nhanh").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if selectedSection == 0 {
                    List(BuiltInData.dialogues) { lesson in
                        NavigationLink {
                            DialogueDetailView(lesson: lesson)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: lesson.icon)
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.indigo)
                                    .cornerRadius(12)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lesson.title)
                                        .font(.headline)
                                    Text(lesson.subtitle)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text("\(lesson.level) • \(lesson.lines.count) câu")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundColor(.indigo)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.insetGrouped)
                } else {
                    List(BuiltInData.survivalPhrases) { phrase in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(phrase.category)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(.indigo)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.indigo.opacity(0.12))
                                    .clipShape(Capsule())
                                Spacer()
                                Button {
                                    speechService.speak(phrase.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true)
                                } label: {
                                    Image(systemName: "tortoise.fill")
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)

                                Button {
                                    speechService.speak(phrase.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                                } label: {
                                    Image(systemName: "speaker.wave.2.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.indigo)
                                }
                                .buttonStyle(.plain)
                                .padding(.leading, 8)
                            }
                            Text(phrase.english)
                                .font(.headline)
                            Text(phrase.ipa)
                                .font(.caption)
                                .foregroundColor(.indigo)
                            Text(phrase.vietnamese)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Giao tiếp cơ bản")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DialogueDetailView: View {
    let lesson: DialogueLesson

    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @EnvironmentObject private var recognizer: SpeechRecognitionService

    @State private var showVietnamese: Bool = true
    @State private var shadowLine: DialogueLine? = nil
    @State private var shadowResult: SpeakingEvaluation? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button {
                    if speechService.isSpeaking {
                        speechService.stop()
                    } else {
                        recognizer.stopRecording()
                        speechService.speakDialogue(
                            lines: lesson.lines,
                            accent: appVM.settings.voiceAccent,
                            rate: appVM.settings.speechRate
                        )
                    }
                } label: {
                    Label(
                        speechService.isSpeaking ? "Dừng phát" : "Nghe cả bài",
                        systemImage: speechService.isSpeaking ? "stop.circle.fill" : "play.circle.fill"
                    )
                    .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)

                Spacer()

                Toggle("Hiện dịch", isOn: $showVietnamese)
                    .labelsHidden()
                Text("Dịch Việt")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(lesson.lines) { line in
                        let isActive = speechService.activeLineId == line.id
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(line.speaker)
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.indigo)
                                Spacer()
                                Button {
                                    recognizer.stopRecording()
                                    speechService.speak(line.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true, lineId: line.id)
                                } label: {
                                    Image(systemName: "tortoise.fill")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(.trailing, 8)

                                Button {
                                    recognizer.stopRecording()
                                    speechService.speak(line.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, lineId: line.id)
                                } label: {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .foregroundColor(.indigo)
                                }
                                .padding(.trailing, 8)

                                Button {
                                    shadowLine = line
                                    shadowResult = nil
                                    recognizer.recognizedText = ""
                                } label: {
                                    Image(systemName: "mic.circle.fill")
                                        .font(.title3)
                                        .foregroundColor(.orange)
                                }
                            }

                            Text(line.english)
                                .font(.body.weight(.semibold))

                            if showVietnamese {
                                Text(line.vietnamese)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            if !line.pronunciationTip.isEmpty {
                                Text("Mẹo nói: \(line.pronunciationTip)")
                                    .font(.caption)
                                    .foregroundColor(.teal)
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(isActive ? Color.indigo.opacity(0.12) : Color(.secondarySystemGroupedBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(isActive ? Color.indigo : Color.clear, lineWidth: 1.5)
                        )
                        .cornerRadius(14)
                    }
                }
                .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            speechService.stop()
            recognizer.stopRecording()
        }
        .sheet(item: $shadowLine) { line in
            ShadowLineSheet(line: line)
                .environmentObject(appVM)
                .environmentObject(speechService)
                .environmentObject(recognizer)
        }
    }
}

struct ShadowLineSheet: View {
    let line: DialogueLine
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @EnvironmentObject private var recognizer: SpeechRecognitionService
    @Environment(\.dismiss) private var dismiss

    @State private var evaluation: SpeakingEvaluation? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text("Tập nói theo câu (Shadowing)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.orange)

                Text(line.english)
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Text(line.vietnamese)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Button {
                    recognizer.stopRecording()
                    speechService.speak(line.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true)
                } label: {
                    Label("Nghe mẫu chậm", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(.bordered)

                Button {
                    if recognizer.isRecording {
                        recognizer.stopRecording()
                        if !recognizer.recognizedText.isEmpty {
                            evaluation = SpeechRecognitionService.evaluate(target: line.english, spoken: recognizer.recognizedText)
                            appVM.recordSpeakingPractice()
                        }
                    } else {
                        speechService.stop()
                        evaluation = nil
                        recognizer.startRecording(accent: appVM.settings.voiceAccent)
                    }
                } label: {
                    Image(systemName: recognizer.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                        .font(.system(size: 68))
                        .foregroundColor(recognizer.isRecording ? .red : .indigo)
                }

                Text(recognizer.isRecording ? "Đang thu âm... Chạm để dừng" : "Chạm Micro để nói theo")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                if !recognizer.recognizedText.isEmpty {
                    Text("Bạn nói: \"\(recognizer.recognizedText)\"")
                        .font(.subheadline)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)
                }

                if let eval = evaluation {
                    Text("Độ khớp: \(eval.accuracyPercent)%")
                        .font(.title2.bold())
                        .foregroundColor(eval.accuracyPercent >= 75 ? .green : .orange)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Luyện nói câu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") {
                        recognizer.stopRecording()
                        dismiss()
                    }
                }
            }
        }
        .onDisappear {
            recognizer.stopRecording()
        }
    }
}
