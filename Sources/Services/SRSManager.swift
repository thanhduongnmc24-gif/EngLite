import Foundation

enum SRSManager {
    static func update(record: SRSRecord?, wordId: String, grade: SRSGrade, now: Date = Date()) -> SRSRecord {
        var current = record ?? SRSRecord(wordId: wordId)
        current.lastReviewedDate = now

        switch grade {
        case .again:
            current.repetitions = 0
            current.intervalDays = 0
            current.wrongCount += 1
            current.easeFactor = max(1.3, current.easeFactor - 0.2)
            current.nextReviewDate = Calendar.current.date(byAdding: .minute, value: 10, to: now) ?? now

        case .hard:
            current.repetitions = max(1, current.repetitions)
            current.intervalDays = max(1, Int(Double(max(1, current.intervalDays)) * 1.2))
            current.easeFactor = max(1.3, current.easeFactor - 0.15)
            current.nextReviewDate = Calendar.current.date(byAdding: .day, value: current.intervalDays, to: now) ?? now

        case .good:
            current.repetitions += 1
            if current.repetitions == 1 {
                current.intervalDays = 1
            } else if current.repetitions == 2 {
                current.intervalDays = 6
            } else {
                current.intervalDays = max(1, Int((Double(current.intervalDays) * current.easeFactor).rounded()))
            }
            current.nextReviewDate = Calendar.current.date(byAdding: .day, value: current.intervalDays, to: now) ?? now

        case .easy:
            current.repetitions += 1
            if current.repetitions == 1 {
                current.intervalDays = 4
            } else {
                current.intervalDays = max(4, Int((Double(max(2, current.intervalDays)) * current.easeFactor * 1.3).rounded()))
            }
            current.easeFactor = min(3.0, current.easeFactor + 0.15)
            current.nextReviewDate = Calendar.current.date(byAdding: .day, value: current.intervalDays, to: now) ?? now
        }

        return current
    }
}
