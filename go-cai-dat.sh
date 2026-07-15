#!/bin/bash
# ============================================================
# go-cai-dat.sh — Hoàn tác thiết lập âm thanh Chrome Remote
#                 Desktop (trả máy về như trước khi cài)
# Một phần của khoá AI CONTENT OS — Eroca Thanh
#
# ⚠️ Nếu bạn đang điều khiển máy này TỪ XA: bước cuối làm đứt
#    kết nối vài giây — kết nối lại là được.
# ============================================================

set -u

if [ "$(uname)" != "Darwin" ]; then
  echo "Script này chỉ dành cho máy Mac."
  exit 1
fi
if [ "$(id -u)" -eq 0 ]; then
  echo "✗ Đừng thêm sudo phía trước — chạy: bash ~/Downloads/go-crd-audio.sh"
  exit 1
fi

F="/Library/PrivilegedHelperTools/org.chromium.chromoting.settings.json"

if [ -f "${F}.bak" ]; then
  echo "▶ Trả lại file cấu hình gốc của máy (bản đã sao lưu lúc cài — cần mật khẩu máy)..."
  sudo mv "${F}.bak" "$F" || { echo "✗ Không khôi phục được (sai mật khẩu?). Chạy lại script."; exit 1; }
  echo "✓ Đã khôi phục cấu hình cũ."
elif [ -f "$F" ]; then
  echo "▶ Xoá file cấu hình thu âm (cần mật khẩu máy)..."
  sudo rm -f "$F" || { echo "✗ Không xoá được (sai mật khẩu?). Chạy lại script."; exit 1; }
  [ -f "$F" ] && { echo "✗ File cấu hình vẫn còn — chạy lại script."; exit 1; }
  echo "✓ Đã xoá."
else
  echo "✓ Máy không có file cấu hình thu âm — bỏ qua."
fi

echo "▶ Khởi động lại Chrome Remote Desktop (đang điều khiển từ xa sẽ đứt vài giây)..."
if launchctl kickstart -k "gui/$(id -u)/org.chromium.chromoting" 2>/dev/null; then
  echo "✓ Đã khởi động lại."
else
  echo "⚠️ Không tự khởi động lại được — bạn khởi động lại máy (Restart) là xong."
fi

echo ""
echo "✓ Xong phần tự động. Còn 2 việc tay (làm hay không tuỳ bạn):"
echo ""
echo "  ① Mở app 'Audio MIDI Setup' → chọn 'Multi-Output Device / Thiết bị Nhiều Đầu ra'"
echo "     → bấm nút '−' để xoá, rồi vào System Settings (Cài đặt Hệ thống) → Sound (Âm thanh)"
echo "     → Output (Đầu ra) → chọn lại loa thường."
echo ""
echo "  ② Gỡ hẳn BlackHole (nếu trước đó cài bằng Homebrew):"
echo "       brew uninstall --cask blackhole-2ch"
echo ""
echo "Máy trở về như trước khi thiết lập."
