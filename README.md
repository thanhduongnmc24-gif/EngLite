# EngLite — Ứng dụng Học Tiếng Anh Giao Tiếp Cơ Bản (iOS)

Ứng dụng học tiếng Anh giao tiếp & từ vựng cơ bản (A1–A2) viết bằng SwiftUI, build tự động file `.ipa` unsigned qua GitHub Actions + XcodeGen.

## Tính năng chính
- **Từ vựng cơ bản & Flashcard SRS**: 8 chủ đề đời sống hằng ngày, phiên âm IPA, ví dụ song ngữ, phát âm giọng Mỹ/Anh offline (có chế độ đọc chậm) và thuật toán lặp lại ngắt quãng SM-2.
- **Luyện tập & Luyện nói qua Micro**: Trắc nghiệm nghĩa, Nghe & điền từ, và Luyện phát âm bằng `SFSpeechRecognizer` chấm khớp từng từ theo thời gian thực.
- **Giao tiếp cơ bản**: Hội thoại thực tế theo tình huống, phát toàn đoạn (hỗ trợ phát nền), chế độ Shadowing tập nói từng câu và mẫu câu giao tiếp nhanh.
- **Gia sư AI (Gemini API Key)**: Nhập API Key Gemini cá nhân (lưu an toàn trong iOS Keychain) để luyện chat/nói chuyện đóng vai theo tình huống, sửa lỗi ngữ pháp và tạo thêm từ vựng theo chủ đề.
- **Thông báo nhắc từ vựng hằng ngày**: Dùng Local Notification offline (không cần server/APNs), tùy chỉnh số lần/ngày và khung giờ, chạm vào thông báo mở thẳng thẻ từ để học và nghe phát âm.

## Cách build file IPA
1. Đẩy toàn bộ mã nguồn lên kho GitHub (nhánh `main` hoặc `master`).
2. Vào tab **Actions** trên GitHub để xem workflow `Build EngLite IPA` tự động chạy.
3. Tải file `EngLite.ipa` tại mục **Releases** hoặc **Artifacts** và cài bằng ESign / TrollStore / SideStore.
