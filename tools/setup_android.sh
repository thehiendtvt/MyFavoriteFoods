#!/usr/bin/env bash
# Tạo thư mục android/ (nếu chưa có) mà không ghi đè code của bạn, rồi vá cấu hình.
set -e
if [ ! -d android ]; then
  tmp=$(mktemp -d)
  cp -r lib "$tmp/lib"; cp pubspec.yaml "$tmp/pubspec.yaml"
  flutter create --platforms=android --org com.monngon --project-name mon_ngon_cua_toi .
  rm -rf lib && cp -r "$tmp/lib" lib && cp "$tmp/pubspec.yaml" pubspec.yaml
else
  echo "Đã có thư mục android/, bỏ qua bước flutter create"
fi
python3 tools/patch_android.py
