import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            VocabHomeView()
                .tag(0)
                .tabItem {
                    Label("Từ vựng", systemImage: "book.closed.fill")
                }

            PracticeView()
                .tag(1)
                .tabItem {
                    Label("Luyện nói", systemImage: "mic.fill")
                }

            ConversationView()
                .tag(2)
                .tabItem {
                    Label("Giao tiếp", systemImage: "bubble.left.and.text.bubble.right.fill")
                }

            AITutorView(onBackToHome: { selectedTab = 0 })
                .tag(3)
                .tabItem {
                    Label("Gia sư AI", systemImage: "sparkles")
                }

            SettingsProgressView()
                .tag(4)
                .tabItem {
                    Label("Cá nhân", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(.indigo)
        .sheet(item: $appVM.highlightedNotificationWord) { word in
            NotificationWordSheet(word: word)
                .environmentObject(appVM)
                .environmentObject(speechService)
        }
    }
}

struct NotificationWordSheet: View {
    let word: VocabWord
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer().frame(height: 8)

                Text("Từ vựng từ thông báo")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.indigo)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.indigo.opacity(0.12))
                    .clipShape(Capsule())

                VStack(spacing: 10) {
                    Text(word.english)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)

                    Text("\(word.partOfSpeech)  \(word.ipa)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text(word.vietnamese)
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.indigo)
                        .padding(.top, 4)
                }

                HStack(spacing: 14) {
                    Button {
                        speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                    } label: {
                        Label("Nghe chuẩn", systemImage: "speaker.wave.2.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true)
                    } label: {
                        Label("Nghe chậm", systemImage: "tortoise.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Ví dụ giao tiếp")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Button {
                            speechService.speak(word.exampleEn, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                        } label: {
                            Image(systemName: "speaker.wave.2.circle.fill")
                                .font(.title3)
                        }
                    }
                    Text(word.exampleEn)
                        .font(.body.weight(.medium))
                    Text(word.exampleVi)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(14)

                Spacer()

                HStack(spacing: 12) {
                    Button {
                        appVM.recordReview(wordId: word.id, grade: .hard)
                        dismiss()
                    } label: {
                        Text("Chưa nhớ lắm")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)

                    Button {
                        appVM.recordReview(wordId: word.id, grade: .good)
                        dismiss()
                    } label: {
                        Text("Đã nhớ từ này")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
            }
            .padding()
            .navigationTitle("Ôn nhanh")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
        .onAppear {
            speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
        }
    }
}
