import SwiftUI

struct VocabHomeView: View {
    @EnvironmentObject private var appVM: AppViewModel

    @State private var searchText: String = ""
    @State private var showAddWordSheet: Bool = false
    @State private var showAIGenerateSheet: Bool = false

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        dailySummaryCard
                        quickCollectionsRow
                        topicsSection
                    } else {
                        searchResultsSection
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Từ vựng cơ bản")
            .searchable(text: $searchText, prompt: "Tìm từ tiếng Anh hoặc nghĩa Việt...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showAddWordSheet = true
                        } label: {
                            Label("Thêm từ thủ công", systemImage: "plus.circle")
                        }
                        Button {
                            showAIGenerateSheet = true
                        } label: {
                            Label("Nhờ Gemini tạo 5 từ mới", systemImage: "sparkles")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showAddWordSheet) {
                AddCustomWordSheet()
            }
            .sheet(isPresented: $showAIGenerateSheet) {
                AIGenerateVocabSheet()
            }
        }
    }

    private var dailySummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mục tiêu hôm nay")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white.opacity(0.85))
                    Text("\(appVM.stats.todayReviewedCount) / \(appVM.settings.dailyGoalWords) từ đã ôn")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Label("\(appVM.stats.streakDays) ngày", systemImage: "flame.fill")
                        .font(.subheadline.bold())
                        .foregroundColor(.yellow)
                    Text("Đã thuộc \(appVM.masteredCount)/\(appVM.allWords.count)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
            }

            ProgressView(value: min(1.0, Double(appVM.stats.todayReviewedCount) / Double(max(1, appVM.settings.dailyGoalWords))))
                .tint(.yellow)
                .scaleEffect(x: 1, y: 1.4, anchor: .center)

            NavigationLink {
                FlashcardStudyView(
                    title: "Ôn tập cần học",
                    words: appVM.dueWords,
                    shuffleOnStart: true,
                    maxCount: 15
                )
            } label: {
                HStack {
                    Image(systemName: "rectangle.stack.fill")
                    Text("Học nhanh \(min(15, appVM.dueWords.count)) thẻ Flashcard")
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .foregroundColor(.indigo)
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(Color.white)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(
            LinearGradient(colors: [Color.indigo, Color.blue], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(18)
    }

    private var quickCollectionsRow: some View {
        HStack(spacing: 12) {
            NavigationLink {
                TopicWordListView(title: "Từ yêu thích", topicId: "favorites")
            } label: {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Yêu thích")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.primary)
                        Text("\(appVM.favoriteWords.count) từ")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)
            }

            NavigationLink {
                TopicWordListView(title: "Từ của tôi", topicId: "custom")
            } label: {
                HStack {
                    Image(systemName: "folder.badge.plus")
                        .foregroundColor(.purple)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Từ của tôi")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.primary)
                        Text("\(appVM.customWords.count) từ")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(12)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)
            }
        }
    }

    private var topicsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Chủ đề giao tiếp hằng ngày")
                .font(.headline)

            LazyVGrid(columns: gridColumns, spacing: 12) {
                ForEach(BuiltInData.topics) { topic in
                    NavigationLink {
                        TopicWordListView(title: topic.title, topicId: topic.id)
                    } label: {
                        TopicCard(
                            topic: topic,
                            totalCount: appVM.words(for: topic.id).count,
                            masteredCount: appVM.masteredCount(for: topic.id)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var searchResultsSection: some View {
        let query = searchText.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = appVM.allWords.filter {
            $0.english.lowercased().contains(query) || $0.vietnamese.lowercased().contains(query)
        }

        return VStack(alignment: .leading, spacing: 10) {
            Text("Kết quả (\(matches.count))")
                .font(.headline)
            if matches.isEmpty {
                Text("Không tìm thấy từ nào phù hợp.")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 20)
            } else {
                ForEach(matches) { word in
                    WordRowCard(word: word)
                }
            }
        }
    }
}

struct TopicCard: View {
    let topic: VocabTopic
    let totalCount: Int
    let masteredCount: Int

    var accentColor: Color {
        switch topic.colorName {
        case "blue": return .blue
        case "orange": return .orange
        case "pink": return .pink
        case "teal": return .teal
        case "green": return .green
        case "indigo": return .indigo
        case "yellow": return .orange
        case "red": return .red
        default: return .indigo
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: topic.icon)
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(accentColor)
                    .cornerRadius(10)
                Spacer()
                Text("\(masteredCount)/\(totalCount)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
            }

            Text(topic.title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Text(topic.subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }
}

struct WordRowCard: View {
    let word: VocabWord
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(word.english)
                        .font(.headline)
                    Text(word.partOfSpeech)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Text(word.ipa)
                    .font(.caption)
                    .foregroundColor(.indigo)
                Text(word.vietnamese)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            Spacer()
            Button {
                appVM.toggleFavorite(word.id)
            } label: {
                Image(systemName: appVM.favoriteWordIds.contains(word.id) ? "star.fill" : "star")
                    .foregroundColor(.orange)
            }
            .buttonStyle(.plain)

            Button {
                speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
            } label: {
                Image(systemName: "speaker.wave.2.circle.fill")
                    .font(.title2)
                    .foregroundColor(.indigo)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }
}

struct TopicWordListView: View {
    let title: String
    let topicId: String

    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    var words: [VocabWord] {
        appVM.words(for: topicId)
    }

    var body: some View {
        List {
            if !words.isEmpty {
                Section {
                    NavigationLink {
                        FlashcardStudyView(title: title, words: words)
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.stack.fill")
                                .foregroundColor(.indigo)
                            Text("Học Flashcard chủ đề này (\(words.count) từ)")
                                .fontWeight(.semibold)
                        }
                    }
                }
            }

            Section("Danh sách từ (\(words.count))") {
                if words.isEmpty {
                    Text("Chưa có từ nào trong mục này.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(words) { word in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(word.english)  \(word.ipa)")
                                        .font(.headline)
                                    Text(word.vietnamese)
                                        .font(.subheadline)
                                        .foregroundColor(.indigo)
                                }
                                Spacer()
                                Button {
                                    appVM.toggleFavorite(word.id)
                                } label: {
                                    Image(systemName: appVM.favoriteWordIds.contains(word.id) ? "star.fill" : "star")
                                        .foregroundColor(.orange)
                                }
                                .buttonStyle(.plain)

                                Button {
                                    speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                                } label: {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .foregroundColor(.indigo)
                                }
                                .buttonStyle(.plain)
                                .padding(.leading, 8)
                            }
                            Text("VD: \(word.exampleEn)")
                                .font(.caption)
                                .foregroundColor(.primary)
                            Text(word.exampleVi)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        if topicId == "custom" {
                            for idx in indexSet {
                                appVM.deleteCustomWord(words[idx].id)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(title)
    }
}

struct FlashcardStudyView: View {
    let title: String
    let words: [VocabWord]
    var shuffleOnStart: Bool = false
    var maxCount: Int? = nil

    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @Environment(\.dismiss) private var dismiss

    @State private var studyDeck: [VocabWord] = []
    @State private var hasLoadedDeck: Bool = false
    @State private var currentIndex: Int = 0
    @State private var isFlipped: Bool = false
    @State private var dragOffset: CGFloat = 0
    @State private var swipeNotice: String? = nil
    @State private var requeuedWordIds: Set<String> = []
    @State private var aiExplanation: String? = nil
    @State private var isLoadingAI: Bool = false
    @State private var aiError: String? = nil

    var currentWord: VocabWord? {
        guard currentIndex < studyDeck.count else { return nil }
        return studyDeck[currentIndex]
    }

    var body: some View {
        Group {
            if let word = currentWord {
                studyContent(for: word)
            } else if hasLoadedDeck {
                completedView
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: initializeDeckIfNeeded)
    }

    private func initializeDeckIfNeeded() {
        guard !hasLoadedDeck else { return }
        hasLoadedDeck = true
        let base = shuffleOnStart ? words.shuffled() : words
        if let limit = maxCount {
            studyDeck = Array(base.prefix(limit))
        } else {
            studyDeck = base
        }
        if let word = studyDeck.first {
            speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
        }
    }

    private func studyContent(for word: VocabWord) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text("Thẻ \(currentIndex + 1) / \(studyDeck.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    appVM.toggleFavorite(word.id)
                } label: {
                    Image(systemName: appVM.favoriteWordIds.contains(word.id) ? "star.fill" : "star")
                        .foregroundColor(.orange)
                        .font(.title3)
                }
            }
            .padding(.horizontal)

            ProgressView(value: Double(currentIndex + 1), total: Double(max(1, studyDeck.count)))
                .tint(.indigo)
                .padding(.horizontal)

            ScrollView {
                VStack(spacing: 14) {
                    if let notice = swipeNotice {
                        Label(notice, systemImage: "arrow.triangle.2.circlepath")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.orange)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.orange.opacity(0.14))
                            .clipShape(Capsule())
                    }

                    ZStack(alignment: .top) {
                        flashcardCard(for: word)
                            .offset(x: dragOffset)
                            .rotationEffect(.degrees(Double(dragOffset) / 24.0))
                            .gesture(
                                DragGesture(minimumDistance: 20)
                                    .onChanged { value in
                                        if abs(value.translation.width) > abs(value.translation.height) {
                                            dragOffset = value.translation.width
                                        }
                                    }
                                    .onEnded { value in
                                        if abs(value.translation.width) > 85 && abs(value.translation.width) > abs(value.translation.height) {
                                            let direction: CGFloat = value.translation.width < 0 ? -420 : 420
                                            withAnimation(.easeOut(duration: 0.18)) {
                                                dragOffset = direction
                                            }
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                                                swipeToNextAsNeedReview(word: word)
                                            }
                                        } else {
                                            withAnimation(.spring()) {
                                                dragOffset = 0
                                            }
                                        }
                                    }
                            )

                        if abs(dragOffset) > 30 {
                            Label("Vuốt qua → Cần học lại", systemImage: "arrow.uturn.left.circle.fill")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(Color.orange)
                                .clipShape(Capsule())
                                .padding(.top, 10)
                        }
                    }

                    Text("Chạm thẻ để lật • Vuốt ngang để qua từ mới (tự đánh dấu cần học lại)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    if let aiExplanation = aiExplanation {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Giải thích từ Gemini AI", systemImage: "sparkles")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.purple)
                            Text(aiExplanation)
                                .font(.subheadline)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.purple.opacity(0.08))
                        .cornerRadius(14)
                    }

                    if let aiError = aiError {
                        Text(aiError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal)
            }

            bottomControls(for: word)
        }
    }

    @ViewBuilder
    private func bottomControls(for word: VocabWord) -> some View {
        if isFlipped {
            VStack(spacing: 8) {
                Text("Bạn nhớ từ này mức nào?")
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack(spacing: 8) {
                    ForEach(SRSGrade.allCases, id: \.rawValue) { grade in
                        Button {
                            gradeAndNext(word: word, grade: grade)
                        } label: {
                            VStack(spacing: 2) {
                                Text(grade.title)
                                    .font(.subheadline.weight(.bold))
                                Text(grade.hint)
                                    .font(.caption2)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(gradeColor(grade).opacity(0.15))
                            .foregroundColor(gradeColor(grade))
                            .cornerRadius(12)
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        } else {
            Button {
                withAnimation(.spring()) {
                    isFlipped = true
                }
            } label: {
                Text("Lật xem nghĩa & ví dụ")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }

    private func flashcardCard(for word: VocabWord) -> some View {
        VStack(spacing: 16) {
            Text(word.english)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)

            Text("\(word.partOfSpeech)  \(word.ipa)")
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack(spacing: 12) {
                Button {
                    speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                } label: {
                    Label("Nghe chuẩn", systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Button {
                    speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true)
                } label: {
                    Label("Đọc chậm", systemImage: "tortoise.fill")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            if isFlipped {
                Divider()

                Text(word.vietnamese)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.indigo)
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Ví dụ:")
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
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemBackground))
                .cornerRadius(12)

                Button {
                    askGeminiExplain(word)
                } label: {
                    if isLoadingAI {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Label("Hỏi Gemini mẹo nhớ & ví dụ thêm", systemImage: "sparkles")
                            .font(.subheadline.weight(.medium))
                    }
                }
                .buttonStyle(.bordered)
                .tint(.purple)
                .disabled(isLoadingAI)
            } else {
                Text("Chạm thẻ để lật xem nghĩa tiếng Việt")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 16)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: 280)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
        .onTapGesture {
            withAnimation(.spring()) {
                isFlipped.toggle()
            }
        }
    }

    private var completedView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundColor(.green)
            Text("Hoàn thành phiên học!")
                .font(.title2.bold())
            Text("Bạn đã ôn xong \(studyDeck.count) từ vựng. Hãy duy trì thói quen mỗi ngày nhé!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button("Quay lại") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            Spacer()
        }
    }

    private func gradeColor(_ grade: SRSGrade) -> Color {
        switch grade {
        case .again: return .red
        case .hard: return .orange
        case .good: return .blue
        case .easy: return .green
        }
    }

    private func gradeAndNext(word: VocabWord, grade: SRSGrade) {
        appVM.recordReview(wordId: word.id, grade: grade)
        aiExplanation = nil
        aiError = nil
        swipeNotice = nil
        dragOffset = 0
        isFlipped = false
        currentIndex += 1
        if let next = currentWord {
            speechService.speak(next.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
        }
    }

    private func swipeToNextAsNeedReview(word: VocabWord) {
        appVM.recordReview(wordId: word.id, grade: .again)
        if !requeuedWordIds.contains(word.id) {
            requeuedWordIds.insert(word.id)
            studyDeck.append(word)
        }
        swipeNotice = "Đã đánh dấu \"\(word.english)\" cần học lại"
        aiExplanation = nil
        aiError = nil
        dragOffset = 0
        isFlipped = false
        currentIndex += 1
        if let next = currentWord {
            speechService.speak(next.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
        }
    }

    private func askGeminiExplain(_ word: VocabWord) {
        let key = appVM.currentGeminiKey()
        guard !key.isEmpty else {
            aiError = "Vui lòng nhập Gemini API Key ở tab Cá nhân để dùng tính năng này."
            return
        }
        isLoadingAI = true
        aiError = nil
        Task {
            do {
                let text = try await appVM.geminiService.explainWord(
                    word,
                    apiKey: key,
                    model: appVM.settings.geminiModel
                )
                aiExplanation = text
            } catch {
                aiError = error.localizedDescription
            }
            isLoadingAI = false
        }
    }
}

struct AddCustomWordSheet: View {
    @EnvironmentObject private var appVM: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var english = ""
    @State private var partOfSpeech = "n."
    @State private var ipa = ""
    @State private var vietnamese = ""
    @State private var exampleEn = ""
    @State private var exampleVi = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin từ mới") {
                    TextField("Từ tiếng Anh (VD: Umbrella)", text: $english)
                    TextField("Loại từ (n., v., adj., phrase)", text: $partOfSpeech)
                    TextField("Phiên âm IPA (tùy chọn)", text: $ipa)
                    TextField("Nghĩa tiếng Việt", text: $vietnamese)
                }
                Section("Câu ví dụ (tùy chọn)") {
                    TextField("Ví dụ tiếng Anh", text: $exampleEn)
                    TextField("Dịch tiếng Việt", text: $exampleVi)
                }
            }
            .navigationTitle("Thêm từ của tôi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Lưu") {
                        let newWord = VocabWord(
                            id: "custom_\(UUID().uuidString.prefix(8))",
                            english: english.trimmingCharacters(in: .whitespacesAndNewlines),
                            partOfSpeech: partOfSpeech.isEmpty ? "n." : partOfSpeech,
                            ipa: ipa,
                            vietnamese: vietnamese.trimmingCharacters(in: .whitespacesAndNewlines),
                            exampleEn: exampleEn.isEmpty ? "I use \"\(english)\" every day." : exampleEn,
                            exampleVi: exampleVi.isEmpty ? "Tôi dùng từ này mỗi ngày." : exampleVi,
                            topicId: "custom",
                            isCustom: true
                        )
                        appVM.addCustomWord(newWord)
                        dismiss()
                    }
                    .disabled(english.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || vietnamese.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct AIGenerateVocabSheet: View {
    @EnvironmentObject private var appVM: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var topicInput = ""
    @State private var isLoading = false
    @State private var errorMsg: String? = nil
    @State private var generatedWords: [VocabWord] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("Nhập chủ đề bạn muốn học") {
                    TextField("VD: Đi khám bệnh, Đặt phòng, Phỏng vấn...", text: $topicInput)
                    Button {
                        generate()
                    } label: {
                        HStack {
                            Spacer()
                            if isLoading {
                                ProgressView()
                            } else {
                                Label("Tạo 5 từ vựng bằng Gemini", systemImage: "sparkles")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(isLoading || topicInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                if let errorMsg = errorMsg {
                    Section {
                        Text(errorMsg)
                            .foregroundColor(.red)
                            .font(.subheadline)
                    }
                }

                if !generatedWords.isEmpty {
                    Section("Đã tạo \(generatedWords.count) từ mới") {
                        ForEach(generatedWords) { word in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(word.english) \(word.ipa)")
                                    .font(.headline)
                                Text(word.vietnamese)
                                    .font(.subheadline)
                                    .foregroundColor(.indigo)
                                Text(word.exampleEn)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        Button {
                            appVM.addCustomWords(generatedWords)
                            dismiss()
                        } label: {
                            Text("Lưu tất cả vào 'Từ của tôi'")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .navigationTitle("Gemini tạo từ vựng")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
    }

    private func generate() {
        let key = appVM.currentGeminiKey()
        guard !key.isEmpty else {
            errorMsg = "Chưa có Gemini API Key. Vào tab Cá nhân để nhập khóa API trước nhé."
            return
        }
        isLoading = true
        errorMsg = nil
        Task {
            do {
                generatedWords = try await appVM.geminiService.generateTopicVocab(
                    topicPrompt: topicInput,
                    apiKey: key,
                    model: appVM.settings.geminiModel
                )
            } catch {
                errorMsg = error.localizedDescription
            }
            isLoading = false
        }
    }
}
