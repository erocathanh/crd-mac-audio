#!/bin/bash
# ============================================================
# setup.sh — Bật âm thanh máy Mac cho Chrome Remote Desktop
# Một phần của khoá AI CONTENT OS — Eroca Thanh
#
# Script (đoạn lệnh tự động) này làm gì — bạn đọc được từng bước:
#   1. Kiểm tra Chrome Remote Desktop đã cài trên máy chưa
#   2. Cài BlackHole 2ch — thiết bị âm thanh ảo, mã nguồn mở (GPL-3)
#   3. Ghi file cấu hình để Chrome Remote Desktop thu âm từ BlackHole
#      (file cũ nếu có sẽ được sao lưu, gỡ cài đặt sẽ tự trả lại)
#   4. Nạp thiết bị mới + khởi động lại Chrome Remote Desktop
#
# Sau script còn 2 thao tác tay — xem mục "2 thao tác tay" trong
# trang hướng dẫn (README).
#
# ⚠️ Nếu bạn đang điều khiển máy này TỪ XA: bước cuối làm đứt kết nối
#    vài giây — kết nối lại là được, không hỏng gì.
# ============================================================

set -u

buoc() { printf "\n\033[1;34m▶ %s\033[0m\n" "$1"; }
loi()  { printf "\n\033[1;31m✗ %s\033[0m\n" "$1"; }
ok()   { printf "\033[1;32m✓ %s\033[0m\n" "$1"; }

DA_DOI=0   # đánh dấu phiên này có thay đổi gì thật không

# --- 0a. Chỉ chạy trên máy Mac
if [ "$(uname)" != "Darwin" ]; then
  loi "Script này chỉ dành cho máy Mac."
  echo "Máy Windows: Chrome Remote Desktop có sẵn âm thanh, không cần cài gì."
  exit 1
fi

# --- 0b. Không chạy bằng sudo (script tự xin mật khẩu đúng chỗ)
if [ "$(id -u)" -eq 0 ]; then
  loi "Đừng thêm sudo phía trước. Bạn chạy lại đúng dòng này:"
  echo "    bash ~/Downloads/setup-crd-audio.sh"
  echo "(script tự hỏi mật khẩu ở đúng bước cần — thêm sudo vào cả câu lệnh sẽ gây lỗi ngầm)."
  exit 1
fi

# --- 0c. Tài khoản phải có quyền quản trị (admin)
if ! groups 2>/dev/null | grep -qw admin; then
  loi "Tài khoản đang đăng nhập không có quyền quản trị (admin) nên không cài được."
  echo "Bạn đăng nhập vào tài khoản admin của máy (thường là tài khoản tạo đầu tiên) rồi chạy lại."
  exit 1
fi

# --- 1. Chrome Remote Desktop đã cài chưa?
buoc "Bước 1/4 — Kiểm tra Chrome Remote Desktop"
if [ ! -f /Library/LaunchAgents/org.chromium.chromoting.plist ]; then
  loi "Máy chưa thiết lập Chrome Remote Desktop (bản truy cập từ xa)."
  echo "Bạn vào https://remotedesktop.google.com/access → mục 'Thiết lập quyền truy cập từ xa',"
  echo "cài xong chạy lại script này."
  exit 1
fi
ok "Chrome Remote Desktop đã cài."

# --- 2. Cài BlackHole 2ch (thiết bị âm thanh ảo)
buoc "Bước 2/4 — Cài BlackHole 2ch"
if [ -d "/Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver" ]; then
  ok "BlackHole 2ch đã có sẵn — bỏ qua."
else
  # Homebrew có thể đã cài nhưng chưa vào PATH (hay gặp trên máy Apple Silicon
  # khi bỏ qua 2 dòng "Next steps" lúc cài) — dò thẳng file trước khi kết luận thiếu.
  if ! command -v brew >/dev/null 2>&1; then
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      if [ -x "$b" ]; then eval "$("$b" shellenv)"; break; fi
    done
  fi
  if ! command -v brew >/dev/null 2>&1; then
    loi "Máy chưa có Homebrew (công cụ cài phần mềm cho Mac)."
    echo "Chọn 1 trong 2 cách rồi chạy lại script này:"
    echo "  Cách 1 (khuyên dùng): cài Homebrew theo hướng dẫn tại https://brew.sh"
    echo "  Cách 2: tải BlackHole bản 2ch tại https://existential.audio/blackhole/ và cài."
    exit 1
  fi
  echo "(macOS sẽ hỏi mật khẩu máy của bạn — mật khẩu KHÔNG hiện ra khi gõ, cứ gõ rồi Enter.)"
  brew install --cask blackhole-2ch || { loi "Cài BlackHole không thành công. Chụp màn hình lỗi gửi vào lớp nhé."; exit 1; }
  ok "Đã cài BlackHole 2ch."
  DA_DOI=1
fi

# --- 3. Ghi file cấu hình cho Chrome Remote Desktop
buoc "Bước 3/4 — Ghi cấu hình thu âm"
CAU_HINH="/Library/PrivilegedHelperTools/org.chromium.chromoting.settings.json"
if [ -f "$CAU_HINH" ] && grep -q '"audio_capture_device_uid"[[:space:]]*:[[:space:]]*"BlackHole2ch_UID"' "$CAU_HINH" 2>/dev/null; then
  ok "File cấu hình đã đúng — bỏ qua."
else
  if [ -f "$CAU_HINH" ]; then
    echo "⚠️ Máy đang có file cấu hình khác — sao lưu thành ${CAU_HINH}.bak"
    echo "   (khi bạn gỡ cài đặt, bản gốc này sẽ tự được trả lại)."
    sudo cp "$CAU_HINH" "${CAU_HINH}.bak" || { loi "Không sao lưu được file cũ."; exit 1; }
  fi
  echo "(cần mật khẩu máy để ghi file hệ thống — có thể là lần hỏi mật khẩu thứ 2, bình thường nhé)"
  printf '{"audio_capture_device_uid": "BlackHole2ch_UID"}\n' | sudo tee "$CAU_HINH" >/dev/null \
    || { loi "Không ghi được file cấu hình."; exit 1; }
  ok "Đã ghi cấu hình."
  DA_DOI=1
fi

# --- 4. Nạp thiết bị mới + khởi động lại Chrome Remote Desktop
buoc "Bước 4/4 — Nạp thiết bị + khởi động lại dịch vụ"
if ! system_profiler SPAudioDataType 2>/dev/null | grep -q "BlackHole 2ch"; then
  echo "Nạp lại dịch vụ âm thanh (máy mất tiếng 1–2 giây, app đang phát nhạc có thể phải chọn lại loa)..."
  sudo killall coreaudiod 2>/dev/null || true
  i=0
  until system_profiler SPAudioDataType 2>/dev/null | grep -q "BlackHole 2ch"; do
    i=$((i+1))
    if [ "$i" -ge 10 ]; then
      loi "BlackHole chưa hiện ra sau khi nạp lại."
      echo "Bạn KHỞI ĐỘNG LẠI MÁY: bấm logo Apple  góc trên trái → Restart (Khởi động lại)."
      echo "Máy lên lại, mở Terminal chạy đúng dòng này (file vẫn còn trong Downloads):"
      echo "    bash ~/Downloads/setup-crd-audio.sh"
      echo "— script tự bỏ qua các bước đã xong, chạy tiếp đúng chỗ đang dở."
      exit 1
    fi
    sleep 2
  done
  DA_DOI=1
fi
ok "BlackHole 2ch đang hoạt động."

if [ "$DA_DOI" -eq 1 ]; then
  if launchctl kickstart -k "gui/$(id -u)/org.chromium.chromoting" 2>/dev/null; then
    ok "Đã khởi động lại Chrome Remote Desktop."
  else
    loi "Không tự khởi động lại được Chrome Remote Desktop."
    echo "Không sao — bạn KHỞI ĐỘNG LẠI MÁY (Apple  → Restart) là mọi thứ tự hoàn tất,"
    echo "rồi làm tiếp 2 thao tác tay bên dưới."
  fi
else
  ok "Không có gì thay đổi trong lần chạy này — bỏ qua khởi động lại (không làm đứt kết nối)."
fi

printf "\n\033[1;32m═══ XONG PHẦN TỰ ĐỘNG ═══\033[0m\n"
echo ""
echo "Còn 2 thao tác tay (ảnh + video trong trang hướng dẫn):"
echo ""
echo "  ① GỘP LOA: mở app 'Audio MIDI Setup' (bấm Cmd+Space, gõ: audio midi, Enter)"
echo "     → bấm nút '+' góc dưới trái → chọn dòng 'Create Multi-Output Device'"
echo "       (máy tiếng Việt: 'Thiết bị Nhiều Đầu ra')"
echo "     → đánh dấu chọn (tick) loa bạn đang nghe + 'BlackHole 2ch'"
echo "     → vào System Settings (Cài đặt Hệ thống) → Sound (Âm thanh) → Output (Đầu ra)"
echo "       → chọn 'Multi-Output Device / Thiết bị Nhiều Đầu ra'."
echo "       (Máy macOS cũ: System Preferences / Tùy chọn Hệ thống → Sound → thẻ Output.)"
echo ""
echo "  ② CẤP QUYỀN: lần đầu kết nối từ xa vào máy này, macOS hiện hộp thoại"
echo "     xin quyền micrô cho 'ChromeRemoteDesktopHost' → bấm Allow (Cho phép)."
echo "     Hộp thoại này phải bấm TẠI máy — nên làm lúc bạn còn ngồi cạnh máy:"
echo "     lấy điện thoại kết nối thử vào, rồi bấm Cho phép trên máy Mac."
echo ""
echo "Xong ② là các phiên điều khiển từ xa nghe được âm thanh máy này 🎧"
echo "— miễn là Output (Đầu ra) vẫn đang chọn Multi-Output Device."
echo "(Cắm tai nghe/AirPods là macOS tự nhảy loa — mất tiếng từ xa thì chọn lại là xong.)"
