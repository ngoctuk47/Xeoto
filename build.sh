#!/bin/bash
# Chạy trên macOS có Xcode. Tạo XeOTo.ipa (chưa ký).
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build XeOTo.ipa
mkdir -p build/Payload/XeOTo.app
xcrun swiftc Model.swift tests/main.swift -o build/test && build/test
xcrun -sdk iphoneos swiftc -O -parse-as-library -target arm64-apple-ios16.0 \
  Model.swift App.swift -o build/Payload/XeOTo.app/XeOTo
cp Info.plist build/Payload/XeOTo.app/
(cd build && zip -qry ../XeOTo.ipa Payload)
echo "Xong: XeOTo.ipa"
