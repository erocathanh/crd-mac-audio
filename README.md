# Nghe âm thanh máy Mac qua Chrome Remote Desktop 🎧

> Tài liệu thực hành của khoá **AI CONTENT OS** — Eroca Thanh.

Bạn điều khiển máy Mac từ xa bằng Chrome Remote Desktop nhưng **không nghe được âm thanh**? Đây là hạn chế của bản Mac (máy Windows thì có sẵn âm thanh). Trang này giúp bạn bật được.

**Bạn sẽ làm: chạy 1 lệnh + 2 thao tác tay. Tổng khoảng 5–10 phút.**

Nói thật trước để bạn khỏi hụt hẫng: không có cách nào "một nút là xong" — macOS bắt buộc chính bạn gõ mật khẩu máy và bấm nút Cho phép (đó là lớp bảo vệ của Apple, ai cũng phải qua, kể cả ây ai). Phần còn lại script lo hết — script (đoạn lệnh tự động, chính là file bạn sắp tải về) do Thanh cùng đội ây ai viết, mở ra đọc được từng dòng.

---

## Máy nào cần làm?

- **Máy được điều khiển là Mac** → cần làm theo trang này.
- **Máy được điều khiển là Windows** → không cần làm gì, âm thanh có sẵn.
- Máy bạn cầm đi điều khiển (điện thoại, máy khác) → không cần cài gì.

## Cần chuẩn bị

- Máy Mac đã thiết lập Chrome Remote Desktop bản truy cập từ xa (nếu chưa: vào [remotedesktop.google.com/access](https://remotedesktop.google.com/access) làm mục "Thiết lập quyền truy cập từ xa").
- Mật khẩu của máy Mac, và tài khoản bạn đăng nhập phải là tài khoản quản trị (admin — thường là tài khoản tạo đầu tiên của máy).
- Nên làm **lúc bạn đang ngồi cạnh máy Mac** — bước cấp quyền cuối phải bấm tại máy.

---

## Phần 1 — Chạy 1 lệnh

Mở app **Terminal** trên máy Mac (bấm Cmd + phím Space, gõ: terminal, Enter), dán dòng này rồi Enter:

```bash
curl -fsSL https://raw.githubusercontent.com/erocathanh/crd-mac-audio/main/setup.sh -o ~/Downloads/setup-crd-audio.sh && less ~/Downloads/setup-crd-audio.sh
```

Dòng trên **tải script về thư mục Downloads và mở cho bạn đọc trước** — bạn xem nó làm gì (từng bước có ghi chú tiếng Việt), bấm phím `q` để đóng. Yên tâm rồi thì chạy:

```bash
bash ~/Downloads/setup-crd-audio.sh
```

Script có thể hỏi mật khẩu máy của bạn 1–2 lần — lần nào cũng là mật khẩu đăng nhập máy Mac, mật khẩu không hiện ra khi gõ, cứ gõ rồi Enter. Lưu ý: chạy đúng dòng trên, **đừng tự thêm chữ sudo phía trước** (script tự xin quyền ở đúng bước cần).

Script làm gì:

- Kiểm tra Chrome Remote Desktop đã cài chưa.
- Cài **BlackHole 2ch** — thiết bị âm thanh ảo mã nguồn mở, đóng vai "chiếc micrô nghe lại chính loa máy bạn".
- Ghi 1 file cấu hình để Chrome Remote Desktop thu âm từ BlackHole (tính năng có sẵn nhưng ẩn của Google — không có nút bật trong phần cài đặt). File cấu hình cũ nếu có sẽ được sao lưu, khi gỡ cài đặt sẽ tự trả lại.
- Nạp thiết bị mới + khởi động lại Chrome Remote Desktop.

Chạy lại script bao nhiêu lần cũng an toàn — 4 bước tự động này bước nào xong rồi nó tự bỏ qua. Nếu script bảo bạn khởi động lại máy: sau khi máy lên lại, chạy lại lệnh `bash ~/Downloads/setup-crd-audio.sh` (file vẫn còn trong Downloads).

## Phần 2 — Thao tác tay ① : Gộp loa (để bạn vẫn nghe, máy vẫn truyền âm đi)

🎬 **Video hướng dẫn 90 giây: sẽ bổ sung tại đây — làm theo 4 bước dưới là đủ.**

1. Mở app **Audio MIDI Setup** (Cmd + Space, gõ: audio midi, Enter).
2. Bấm nút **+** ở góc dưới bên trái → chọn dòng **Create Multi-Output Device** (máy để tiếng Việt hiện là **"Thiết bị Nhiều Đầu ra"**).
3. Ở danh sách bên phải, **đánh dấu chọn (tick) 2 ô**: loa bạn đang nghe (ví dụ "MacBook Pro Speakers / Loa MacBook Pro") và **BlackHole 2ch**.
4. Vào **System Settings (Cài đặt Hệ thống) → Sound (Âm thanh) → Output (Đầu ra)** → chọn **Multi-Output Device / Thiết bị Nhiều Đầu ra**. (Máy macOS đời cũ: **System Preferences / Tùy chọn Hệ thống → Sound → thẻ Output**.)

Từ giờ âm thanh vừa phát ra loa cho bạn nghe, vừa "chảy" vào BlackHole để truyền đi xa. (Cách gộp loa này theo đúng hướng dẫn chính chủ của BlackHole: [Multi-Output Device](https://github.com/ExistentialAudio/BlackHole/wiki/Multi-Output-Device).)

Hai lưu ý nhỏ:

- Khi đang chọn Multi-Output Device, **phím tăng giảm âm lượng trên bàn phím không tác dụng** — bạn chỉnh âm lượng trên loa/màn hình, hoặc lúc nào không cần nghe từ xa thì đổi Output về loa thường là phím hoạt động lại.
- **Cắm tai nghe hay AirPods là macOS tự nhảy sang loa đó** → từ xa sẽ mất tiếng. Chọn lại Output = Multi-Output Device là có lại ngay.

## Phần 3 — Thao tác tay ② : Cấp quyền micrô (làm 1 lần duy nhất)

1. Vẫn ngồi cạnh máy Mac, lấy điện thoại (hoặc máy khác) mở Chrome Remote Desktop **kết nối thử vào máy Mac này**.
2. Trên màn hình máy Mac sẽ hiện hộp thoại xin quyền micrô cho **"ChromeRemoteDesktopHost"** → bấm **Allow (Cho phép)**.
3. Xong! Ngắt kết nối thử. Từ nay các phiên điều khiển từ xa đều nghe được âm thanh — miễn là Output vẫn đang chọn Multi-Output Device (xem lưu ý về tai nghe ở trên).

Vì sao xin quyền micrô? Vì Chrome Remote Desktop "nghe" BlackHole như nghe một chiếc micrô — nó không thu tiếng phòng của bạn, chỉ thu âm thanh máy phát ra.

---

## Khi gặp trục trặc

- **Kết nối rồi mà không có tiếng** → kiểm tra 3 chỗ: (1) System Settings (Cài đặt Hệ thống) → Sound (Âm thanh) → Output (Đầu ra) đang chọn **Multi-Output Device / Thiết bị Nhiều Đầu ra** chưa — nhất là sau khi cắm/tháo tai nghe; (2) System Settings → Privacy & Security (Quyền riêng tư & Bảo mật) → **Microphone (Micrô)** → công tắc **ChromeRemoteDesktopHost** đã bật chưa; (3) chạy lại `bash ~/Downloads/setup-crd-audio.sh` — script tự kiểm 4 bước tự động và báo chỗ thiếu.
- **Script báo "BlackHole chưa hiện ra"** → khởi động lại máy (Restart), rồi chạy lại `bash ~/Downloads/setup-crd-audio.sh`.
- **Không thấy hộp thoại xin quyền micrô khi kết nối thử** → mở System Settings → Privacy & Security → Microphone xem có dòng ChromeRemoteDesktopHost không; có thì bật lên, không có thì khởi động lại máy rồi kết nối thử lại.
- **Tiếng bị vọng/đúp khi ngồi tại máy** → bạn đang mở cả loa máy lẫn loa nơi điều khiển — tắt một bên.
- Vẫn kẹt → chụp màn hình lỗi, đăng vào lớp AI CONTENT OS, Thanh và đội ây ai sẽ gỡ cho bạn.

## Muốn trả máy về như cũ?

```bash
curl -fsSL https://raw.githubusercontent.com/erocathanh/crd-mac-audio/main/go-cai-dat.sh -o ~/Downloads/go-crd-audio.sh && bash ~/Downloads/go-crd-audio.sh
```

Lệnh gỡ sẽ tự trả lại file cấu hình gốc (nếu lúc cài có sao lưu), và hướng dẫn bạn xoá thiết bị gộp loa + gỡ BlackHole nếu muốn sạch hẳn.

## Ghi công & cách nó hoạt động

- [BlackHole](https://existential.audio/blackhole/) — thiết bị âm thanh ảo mã nguồn mở (GPL-3) của Existential Audio.
- Cơ chế thu âm là tính năng ẩn của chính Chrome Remote Desktop, đọc ra từ [mã nguồn mở Chromium](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/remoting/host/audio_capturer_mac.cc): bản Mac chỉ thu âm khi file cấu hình `org.chromium.chromoting.settings.json` chỉ định thiết bị thu — script ở đây làm đúng việc đó, không can thiệp gì khác vào máy bạn.
- Toàn bộ quy trình được Thanh cùng đội ây ai giải mã và chạy thật ngày 15/07/2026, đóng gói lại cho học viên AI CONTENT OS.

— Eroca Thanh
