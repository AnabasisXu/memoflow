#!/usr/bin/env bash
# MemoFlow layered verification suite.
#   analyze -> flutter test -> optional APK artifact check
# Usage: tool/test_all.sh [--targeted] [--skip-analyze] [--skip-tests] [--apk <path>]
# Exit code is 0 only when every enabled layer passes.
set -uo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
cd "$REPO" || exit 1

run_analyze=1
run_tests=1
targeted=0
apk=""
while [ $# -gt 0 ]; do
  case "$1" in
    --skip-analyze) run_analyze=0 ;;
    --skip-tests) run_tests=0 ;;
    --targeted) targeted=1 ;;
    --apk)
      shift
      apk=${1:-}
      [ -n "$apk" ] || { echo "--apk needs a path" >&2; exit 2; }
      ;;
    -h|--help)
      sed -n '2,6p' "$0"
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      exit 2
      ;;
  esac
  shift
done

HEAD=$(git rev-parse --short=7 HEAD 2>/dev/null || echo unknown)
echo "== memoflow test-all HEAD=$HEAD =="

declare -a NAMES RESULTS DETAILS
FAIL=0
record() {
  NAMES+=("$1")
  if [ "$2" -eq 0 ]; then RESULTS+=("PASS"); else RESULTS+=("FAIL"); FAIL=1; fi
  DETAILS+=("$3")
  printf '%s  %-10s %s\n' "${RESULTS[-1]}" "$1" "$3"
}

if [ "$run_analyze" -eq 1 ]; then
  echo "-- [analyze] flutter analyze"
  if t0=$(date +%s); then
    if out=$(flutter analyze --no-pub 2>&1); then
      record analyze 0 "no issues ($(( $(date +%s) - t0 ))s)"
    else
      printf '%s\n' "$out" | tail -40 >&2
      record analyze 1 "analyzer failed ($(( $(date +%s) - t0 ))s)"
    fi
  fi
fi

if [ "$run_tests" -eq 1 ]; then
  if [ "$targeted" -eq 1 ]; then
    echo "-- [test] targeted widget/unit tests"
    targets=(
      test/core/desktop/shortcuts_test.dart
      test/core/desktop/back_shortcut_listener_test.dart
      test/features/settings/desktop_shortcuts_overview_screen_test.dart
      test/features/settings/desktop_shortcuts_settings_screen_test.dart
      test/features/settings/settings_screen_test.dart
      test/features/memos/widgets/memo_card_action_keyboard_nav_test.dart
      test/features/memos/memos_list_screen_test.dart
      test/features/memos/memos_list_desktop_shortcut_delegate_test.dart
      test/features/home/home_quick_action_navigation_test.dart
      test/data/api/versioned_api_routes_integration_test.dart
      test/data/api/create_memo_route_compatibility_test.dart
      test/data/api/update_memo_route_compatibility_test.dart
      test/data/api/attachment_upload_size_limit_test.dart
    )
  else
    echo "-- [test] flutter test --no-pub"
    targets=(test)
  fi
  if t0=$(date +%s); then
    if out=$(flutter test --no-pub "${targets[@]}" 2>&1); then
      summary=$(printf '%s\n' "$out" | grep -E 'All tests passed|^[0-9]+ tests passed' | tail -1)
      record test 0 "${summary:-passed} ($(( $(date +%s) - t0 ))s)"
    else
      printf '%s\n' "$out" | awk '/❌/{show=1} show{print} /Test failed\./{show=0}' | tail -1200 >&2
      printf '%s\n' "$out" | tail -10 >&2
      record test 1 "tests failed ($(( $(date +%s) - t0 ))s)"
    fi
  fi
fi

if [ -n "$apk" ]; then
  echo "-- [apk] verify artifact $apk"
  apk_ok=1
  detail=""
  if [ ! -f "$apk" ]; then
    apk_ok=0
    detail="missing file"
  else
    if unzip -l "$apk" | grep -qE 'lib/(armeabi-v7a|x86|x86_64)/'; then
      apk_ok=0
      detail="non-arm64 native libs present"
    fi
    if ! unzip -l "$apk" | grep -q 'lib/arm64-v8a/libflutter.so'; then
      apk_ok=0
      detail="missing arm64 libflutter.so"
    fi
    if [ "$apk_ok" -eq 1 ]; then
      sha=$(sha256sum "$apk" | awk '{print $1}')
      detail="sha256=$sha size=$(wc -c < "$apk") mtime=$(date -r "$apk" '+%Y-%m-%d %H:%M:%S')"
    fi
  fi
  record apk "$apk_ok" "$detail"
fi

echo
echo "===== SUMMARY HEAD=$HEAD ====="
for i in "${!NAMES[@]}"; do
  printf '%-4s %-10s %s\n' "${RESULTS[i]}" "${NAMES[i]}" "${DETAILS[i]}"
done
if [ "$FAIL" -eq 0 ]; then
  echo "TEST_ALL_OK"
  exit 0
fi
echo "TEST_ALL_FAILED"
exit 1
