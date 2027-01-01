# Chooses the Clang that Blood builds with on a Mac: . tools/clang.sh. Apple's own if it is new enough, which takes macOS 15, and else
# that of Homebrew.
if [ -z "${BLOOD_CC:-}" ] && [ "$(clang --version | sed -nE 's/^Apple clang version ([0-9]+).*/\1/p')" -lt 17 ] 2>/dev/null; then
    export BLOOD_CC=/opt/homebrew/opt/llvm/bin/clang
    [ -x "$BLOOD_CC" ] || { echo "Apple's command line tools are too old. Update them in System Settings, General, Software Update, or: brew install llvm" >&2; exit 1; }
fi
