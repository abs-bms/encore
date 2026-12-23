# Source this (bash) before building for Android: `source android/env.sh`.
# Windows (Git Bash) and Linux (CI) both work; ANDROID_HOME, ANDROID_NDK_HOME and
# JAVA_HOME from the environment win when set.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) HOST=windows-x86_64; EXE=.exe; CMD=.cmd; BAT=.bat ;;
  *) HOST=linux-x86_64; EXE=; CMD=; BAT= ;;
esac
export HOST EXE CMD BAT
if [[ -z "${ANDROID_HOME:-}" ]]; then
  if [[ "$HOST" == windows-x86_64 ]]; then
    ANDROID_HOME="C:/Users/$USERNAME/AppData/Local/Android/Sdk"
  elif [[ -d /usr/local/lib/android/sdk ]]; then
    ANDROID_HOME=/usr/local/lib/android/sdk
  else
    ANDROID_HOME="$HOME/Android/Sdk"
  fi
fi
export ANDROID_HOME
export ANDROID_NDK_HOME="${ANDROID_NDK_HOME:-$(ls -d "$ANDROID_HOME"/ndk/* 2>/dev/null | sort -V | tail -1)}"
if [[ -z "${JAVA_HOME:-}" ]]; then
  if [[ "$HOST" == windows-x86_64 ]]; then
    JAVA_HOME="${JAVA_HOME_17:-$(ls -d "/c/Program Files/Microsoft/jdk-17"* 2>/dev/null | tail -1)}"
  elif command -v java >/dev/null; then
    JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"
  fi
fi
export JAVA_HOME
export PATH="$HOME/.cargo/bin:$JAVA_HOME/bin:$PATH"
API=26
TC="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/$HOST"
for t in aarch64-linux-android x86_64-linux-android; do
  u=$(echo "$t" | tr 'a-z-' 'A-Z_'); l=$(echo "$t" | tr '-' '_')
  export CC_$l="$TC/bin/$t$API-clang$CMD"
  export CXX_$l="$TC/bin/$t$API-clang++$CMD"
  export AR_$l="$TC/bin/llvm-ar$EXE"
  export RANLIB_$l="$TC/bin/llvm-ranlib$EXE"
  export CARGO_TARGET_${u}_LINKER="$TC/bin/$t$API-clang$CMD"
done
export ANDROID_API=$API
