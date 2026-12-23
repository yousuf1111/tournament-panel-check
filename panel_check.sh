#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#  PANEL CHECK - HARD VERSION (single phone, Termux)
#  Naam badalne se nahi bachega: ye script naam nahi,
#  behaviour check karti hai -
#   * Play Store ke bahar se install hue apps (sideloaded)
#   * Haal me install/update hue apps
#   * Overlay + Accessibility + dangerous permission combo
#   * Abhi chal rahe overlay window, service, process, port
#   * Game APK ka hash + game files kab modify hui
#   * Root / bootloader unlock / dusra user profile
#   * Pehle wali report se snapshot diff (beech me kya badla)
#  Read-only hai: kuch delete/change nahi karti.
#
#  Chalana:
#    bash panel_check_hard.sh <organizer-ka-random-code>
#  Deep check ke liye Shizuku (rish) setup rakho, warna
#  basic check hoga aur report me mode=local likha aayega.
# ============================================================

CODE="${1:-NO-CODE}"
STAMP="$(date '+%Y-%m-%d_%H-%M-%S' 2>/dev/null)"
REPORT="panel_hard_report_${STAMP}.txt"
TMPD="$(mktemp -d 2>/dev/null || echo /tmp/panelhard$$)"
mkdir -p "$TMPD"
SCORE=0
FLAGS=""

say() { echo "$*" | tee -a "$REPORT"; }
flag() {
  SCORE=$((SCORE + $1))
  FLAGS="${FLAGS}
  [+$1] $2"
  say "  !! FLAG (+$1): $2"
}
section() { say ""; say "--- $1 ---"; }

# ---------- mode: rish (Shizuku) > adb > local ----------
MODE="local"
if command -v rish >/dev/null 2>&1 && rish -c 'id' 2>/dev/null | grep -q 'uid='; then
  MODE="rish"
elif command -v adb >/dev/null 2>&1 && adb devices 2>/dev/null | grep -qw 'device'; then
  MODE="adb"
fi
run_sh() {
  case "$MODE" in
    rish) rish -c "$1" 2>/dev/null ;;
    adb)  adb shell "$1" 2>/dev/null | tr -d '\r' ;;
    *)    bash -c "$1" 2>/dev/null ;;
  esac
}
prop() { run_sh "getprop $1"; }
setting() { run_sh "settings get $1 $2"; }


# ---------- Baseline mode: saaf phone par game files ki list banao ----------
# Chalana: bash panel_check.sh baseline
# Phir har check me current files is list se milayi jayengi.
# File badli, nayi file aayi, ya file gayab hui - sab dikhega.
GAMES_LIST="FreeFire:com.dts.freefireth FreeFireMAX:com.dts.freefiremax BGMI:com.pubg.imobile PUBG:com.tencent.ig CODM:com.activision.callofduty.shooter"
make_manifest() { # $1 = package, $2 = output file
  : > "$2"
  for base in "/sdcard/Android/data/$1" "/sdcard/Android/obb/$1"; do
    [ -d "$base" ] || continue
    find "$base" -type f \( -iname '*.pak' -o -iname '*.ini' -o -iname '*.sav' -o -iname '*.cfg' -o -iname '*.json' -o -iname '*.dat' -o -iname '*.so' -o -iname '*.obb' -o -iname '*.map' -o -iname '*.unity3d' \) \
      ! -path '*/puffer*' ! -path '*/Cache/*' ! -path '*/cache/*' ! -path '*/Logs/*' ! -path '*/temp/*' ! -path '*/Temp/*' ! -path '*/contentcache/*' ! -path '*/UnityShaderCache/*' 2>/dev/null | while read -r f; do
      SZ="$(stat -c %s "$f" 2>/dev/null || echo 0)"
      if [ "$SZ" -lt 20971520 ] 2>/dev/null && command -v sha256sum >/dev/null 2>&1; then
        H="$(sha256sum "$f" 2>/dev/null | cut -d' ' -f1)"
      else
        H="big:$(stat -c %Y "$f" 2>/dev/null)"
      fi
      echo "$f|$SZ|$H" >> "$2"
    done
  done
  sort -o "$2" "$2"
}
if [ "$CODE" = "baseline" ]; then
  for g in $GAMES_LIST; do
    PKG="${g##*:}"
    run_sh "pm path $PKG" | grep -q 'package:' || continue
    OUT="/sdcard/Download/panel_baseline_${PKG}.txt"
    echo "Baseline ban raha hai: $PKG"
    make_manifest "$PKG" "$OUT"
    echo "Save ho gaya: $OUT ($(wc -l < "$OUT") files)"
  done
  echo "Baseline taiyaar hai. Ab har check me file badlaav isse pakda jayega."
  exit 0
fi

: > "$REPORT"
say "=================================================="
say " PANEL CHECK - HARD VERSION"
say "=================================================="
say "Organizer code : $CODE"
say "Date/time      : $(date '+%Y-%m-%d %H:%M:%S %Z' 2>/dev/null)"
say "Check mode     : $MODE"
say "Device         : $(prop ro.product.manufacturer) $(prop ro.product.model)"
say "Android        : $(prop ro.build.version.release) (SDK $(prop ro.build.version.sdk))"
say "Android ID     : $(setting secure android_id)"
# Script khud modify ki gayi ho to ye hash organizer wali copy se match nahi karega
if command -v sha256sum >/dev/null 2>&1 && [ -f "$0" ]; then
  say "Script SHA256  : $(sha256sum "$0" | cut -d' ' -f1)"
fi
[ "$MODE" = "local" ] && say "NOTE: mode=local matlab BASIC check. Deep check ke liye Shizuku/rish setup karo."

# ---------- 1. Root / bootloader / SELinux ----------
section "1. Root / bootloader / SELinux"
VB="$(prop ro.boot.verifiedbootstate)"
say "  Verified boot : ${VB:-pata nahi}"
[ -n "$VB" ] && [ "$VB" != "green" ] && flag 30 "Verified boot green nahi hai ($VB) - bootloader unlock/root ho sakta hai"
[ "$(prop ro.boot.flash.locked)" = "0" ] && flag 30 "Bootloader unlocked hai"
[ "$(prop ro.debuggable)" = "1" ] && flag 20 "ro.debuggable=1"
case "$(prop ro.build.tags)" in *test-keys*) flag 20 "Build tags me test-keys";; esac
SE="$(run_sh 'getenforce')"
say "  SELinux       : ${SE:-pata nahi}"
[ "$SE" = "Permissive" ] && flag 30 "SELinux Permissive hai (root ke baad aksar hota hai)"
for p in /system/bin/su /system/xbin/su /sbin/su /data/adb/magisk /data/adb/ksu /data/adb/lspd /data/adb/modules; do
  run_sh "ls -d $p" | grep -q "$p" && flag 30 "Root file mili: $p"
done
run_sh 'mount' | grep -iE 'magisk|kernelsu' | head -3 | while read -r l; do say "  Mount: $l"; done
run_sh 'mount' | grep -qiE 'magisk|kernelsu' && flag 30 "Mount me Magisk/KernelSU dikha"

# ---------- 2. Dusra profile / device admin / keyboard / dev options ----------
section "2. Profile, device admin, keyboard, developer options"
USERS="$(run_sh 'pm list users')"
echo "$USERS" | while read -r l; do [ -n "$l" ] && say "  $l"; done
UC="$(echo "$USERS" | grep -c 'UserInfo')"
[ "$UC" -gt 1 ] && flag 20 "Phone me $UC user profile hain (clone/second-space ho sakta hai)"
ADM="$(run_sh 'dumpsys device_policy' | grep -iE 'admin=|DeviceAdmin' | head -5)"
[ -n "$ADM" ] && { echo "$ADM" | while read -r l; do say "  DeviceAdmin: $l"; done; flag 15 "Device admin app active hai (panel anti-uninstall ke liye use karta hai)"; }
say "  Keyboard      : $(setting secure default_input_method)"
NL="$(setting secure enabled_notification_listeners)"
[ -n "$NL" ] && [ "$NL" != "null" ] && say "  Notification listener: $NL"
[ "$(setting global development_settings_enabled)" = "1" ] && say "  Developer options ON hain"
[ "$(setting global adb_enabled)" = "1" ] && say "  USB debugging ON hai"
[ "$(setting global adb_wifi_enabled)" = "1" ] && flag 10 "Wireless debugging ON hai"

# ---------- 3. Accessibility + overlay ----------
section "3. Accessibility and overlay (biggest panel sign) / Accessibility aur overlay"
ACC="$(setting secure enabled_accessibility_services)"
if [ -n "$ACC" ] && [ "$ACC" != "null" ]; then
  echo "$ACC" | tr ':' '\n' > "$TMPD/acc.txt"
  while read -r s; do [ -n "$s" ] && say "  Accessibility ON: $s"; done < "$TMPD/acc.txt"
  grep -qiv 'talkback' "$TMPD/acc.txt" && flag 25 "TalkBack ke alawa accessibility service ON hai"
else
  say "  Koi accessibility service ON nahi / padh nahi paya"
fi
OVL="$(run_sh 'cmd appops query-op --user 0 SYSTEM_ALERT_WINDOW allow')"
if [ -n "$OVL" ]; then
  say "  Overlay permission wale apps:"
  echo "$OVL" | head -40 | while read -r l; do say "    $l"; done
else
  say "  Overlay list nahi mili (deep mode chahiye)"
fi
if [ "$MODE" != "local" ]; then
  WIN="$(run_sh 'dumpsys window windows' | grep -B3 -A1 'type=2038' | head -60)"
  if [ -n "$WIN" ]; then
    echo "$WIN" | while read -r l; do say "  $l"; done
    flag 20 "Abhi overlay window active hai (upar package naam dekho, wahi floating panel ho sakta hai)"
  else
    say "  Abhi koi overlay window active nahi"
  fi
fi


# Combo: ek hi app ke paas overlay + accessibility dono = panel jaisa
if [ -f "$TMPD/acc.txt" ] && [ -n "$OVL" ]; then
  cut -d/ -f1 "$TMPD/acc.txt" | sort -u | while read -r p; do
    [ -z "$p" ] && continue
    case "$p" in *talkback*|com.google.android.marvin.talkback) continue;; esac
    if echo "$OVL" | grep -q "$p"; then
      say "  COMBO SHAK: $p ke paas overlay + accessibility dono hain"
    fi
  done
  COMBO="$(cut -d/ -f1 "$TMPD/acc.txt" | grep -vi talkback | while read -r p; do echo "$OVL" | grep -q "$p" && echo "$p"; done | head -1)"
  [ -n "$COMBO" ] && flag 35 "Ek hi app $COMBO ke paas overlay + accessibility dono hain (panel ka sabse bada nishaan)"
fi

# ---------- 4. Chal rahe process / service / port ----------
section "4. Running processes, services, open ports / Chal rahe process, service, port"
if [ "$MODE" != "local" ]; then
  run_sh 'ps -A -o USER,PID,NAME' | grep -E '^u[0-9]+_a' | head -40 > "$TMPD/proc.txt"
  say "  Chal rahe user-app process:"
  while read -r l; do say "    $l"; done < "$TMPD/proc.txt"
  run_sh 'dumpsys activity services' | grep -E 'ServiceRecord' | head -30 | while read -r l; do say "  Service: $l"; done
else
  say "  Basic mode me process/service list nahi milti (Shizuku/ADB chahiye)"
fi
PORTS="$(run_sh 'ss -tlnp'; run_sh 'netstat -tlnp')"
if [ -n "$PORTS" ]; then
  echo "$PORTS" | grep -E 'LISTEN' | head -20 | while read -r l; do say "  Port: $l"; done
  echo "$PORTS" | grep -qE ':27042|:27043' && flag 40 "Frida wala port (27042) khula hai - injection tool chal raha hai"
fi


  say "  Bahar ke network connection (panel key-login yaha dikh sakta hai):"
  run_sh 'ss -tnp' 2>/dev/null | head -25 | while read -r l; do say "    $l"; done

# ---------- 5. App inventory: sideloaded + haal ke install ----------
section "5. App audit (source and time, not name) / Apps ki jaanch"
run_sh 'pm list packages -3 -i' | sed 's/^package://' > "$TMPD/pkgs.txt"
TOTAL="$(wc -l < "$TMPD/pkgs.txt" | tr -d ' ')"
say "  Total third-party apps: $TOTAL"
# Sideloaded = installer Play Store nahi hai. Panel aksar Telegram/APK se aata hai.
grep -v 'installer=com.android.vending' "$TMPD/pkgs.txt" | grep -vE '^(com.termux|moe.shizuku.privileged.api) ' > "$TMPD/sideloaded.txt" || true
grep -E '^(com.termux|moe.shizuku.privileged.api) ' "$TMPD/pkgs.txt" | while read -r l; do say "    Check tool (shak nahi): $l"; done
SIDE_N="$(grep -c . "$TMPD/sideloaded.txt" 2>/dev/null)"
say "  Play Store ke bahar se install apps: $SIDE_N"
while read -r l; do [ -n "$l" ] && say "    SIDELOADED: $l"; done < "$TMPD/sideloaded.txt"
[ "$SIDE_N" -gt 0 ] && flag 15 "$SIDE_N app Play Store ke bahar se install hain (upar list dekho, unknown app = shak)"

# Saare apps ka install/update time ek hi dumpsys se
run_sh 'dumpsys package packages' > "$TMPD/dump.txt"
if [ -s "$TMPD/dump.txt" ]; then
  awk '
    /Package \[/ { pkg=$2; gsub(/[\[\]]/,"",pkg) }
    /firstInstallTime=/ { sub(/.*firstInstallTime=/,""); fi=$0 }
    /lastUpdateTime=/ { sub(/.*lastUpdateTime=/,""); print $0 " | install:" fi " | " pkg }
  ' "$TMPD/dump.txt" | sort -r > "$TMPD/times.txt"
  say "  Sabse haal me install/update hue 15 apps:"
  head -15 "$TMPD/times.txt" | while read -r l; do say "    $l"; done
  # Sideloaded apps ke dangerous permission combo
  say "  Sideloaded apps ke khatarnak permission:"
  while read -r line; do
    p="$(echo "$line" | cut -d' ' -f1)"
    [ -z "$p" ] && continue
    PERMS="$(awk -v p="Package [$p]" '$0 ~ p {f=1} f && /Package \[/ && $0 !~ p {exit} f' "$TMPD/dump.txt" \
      | grep -oE 'android.permission.(SYSTEM_ALERT_WINDOW|BIND_ACCESSIBILITY_SERVICE|FOREGROUND_SERVICE|QUERY_ALL_PACKAGES|REQUEST_INSTALL_PACKAGES|MANAGE_EXTERNAL_STORAGE|WRITE_SETTINGS|GET_USAGE_STATS|KILL_BACKGROUND_PROCESSES)' \
      | sort -u)"
    CNT="$(echo "$PERMS" | grep -c . 2>/dev/null)"
    if [ "$CNT" -ge 2 ]; then
      say "    $p -> $(echo "$PERMS" | tr '\n' ' ')"
    fi
    if echo "$PERMS" | grep -q 'SYSTEM_ALERT_WINDOW' && [ "$CNT" -ge 3 ]; then
      flag 30 "Sideloaded app $p ke paas overlay + $CNT dangerous permission hain (panel jaisa behaviour)"
    fi
  done < "$TMPD/sideloaded.txt"
else
  say "  App time/permission data nahi mila (deep mode chahiye)"
fi

# Naam wale known tools (bonus check)
KNOWN='topjohnwu.magisk|kernelsu|lsposed|xposed|frida|gameguardian|catch_.me_.if_.you_.can_|luckypatcher|parallel.space|lbe.parallel|excelliance|dualspace|virtualxposed'
HIT="$(cut -d' ' -f1 "$TMPD/pkgs.txt" | grep -iE "$KNOWN")"
if [ -n "$HIT" ]; then
  echo "$HIT" | while read -r p; do say "  MILA: $p"; done
  flag 40 "Known cheat/clone/root tool installed hai"
fi


# Shizuku audit: Shizuku khud hamare check ke liye hai, lekin panel
# wale bhi Shizuku se bina root injection karte hain. Isliye ye dekho
# ki Shizuku ki permission kin apps ko mili hai.
say "  Shizuku permission wale apps (panel bhi Shizuku use karta hai):"
if [ -s "$TMPD/dump.txt" ]; then
  awk '
    /Package \[/ { pkg=$2; gsub(/[\[\]]/,"",pkg) }
    /moe.shizuku.manager.permission.API_V23: granted=true/ { print pkg }
  ' "$TMPD/dump.txt" | sort -u > "$TMPD/shizuku_apps.txt"
  awk '
    /Package \[/ { pkg=$2; gsub(/[\[\]]/,"",pkg) }
    /moe.shizuku.manager.permission.API_V23/ { print pkg }
  ' "$TMPD/dump.txt" | sort -u > "$TMPD/shizuku_requested.txt"
  comm -23 "$TMPD/shizuku_requested.txt" "$TMPD/shizuku_apps.txt" | while read -r p; do
    [ -n "$p" ] && say "    Shizuku permission maangi hai, mili nahi (shak nahi): $p"
  done
  while read -r p; do
    [ -z "$p" ] && continue
    case "$p" in
      moe.shizuku.privileged.api|com.termux) say "    Theek hai (check ke liye): $p" ;;
      *) say "    SHAK: $p ko Shizuku permission hai"
         flag 25 "Unknown app $p ko Shizuku permission mili hai (bina root panel chal sakta hai)" ;;
    esac
  done < "$TMPD/shizuku_apps.txt"
  [ -s "$TMPD/shizuku_apps.txt" ] || say "    Kisi app ko Shizuku permission nahi mili / data nahi mila"
else
  say "    Shizuku audit ke liye deep mode chahiye"
fi
if [ "$MODE" != "local" ]; then
  say "  Shell power se chal rahe process (Shizuku se chale hue):"
  run_sh 'ps -A -o USER,PID,NAME' | grep -E '^shell' | head -20 | while read -r l; do say "    $l"; done
fi

# ---------- 6. VPN / Private DNS / proxy ----------
section "6. VPN, Private DNS, proxy"
run_sh 'ip addr' | grep -qE 'tun[0-9]|ppp[0-9]' && flag 15 "VPN tunnel active hai"
PDNS="$(setting global private_dns_specifier)"
[ -n "$PDNS" ] && [ "$PDNS" != "null" ] && say "  Private DNS: $PDNS"
PROXY="$(setting global http_proxy)"
[ -n "$PROXY" ] && [ "$PROXY" != "null" ] && flag 10 "HTTP proxy set hai: $PROXY"

# ---------- 7. Storage deep scan ----------
section "7. Storage scan (APK, .so, hidden folders, recent files) / Storage scan"
for d in /sdcard/Download /sdcard/Downloads /sdcard/Telegram /sdcard/Android/media; do
  [ -d "$d" ] || continue
  find "$d" -maxdepth 3 -iname '*.apk' -mtime -60 2>/dev/null | head -20 | while read -r f; do say "  APK: $f"; done
  find "$d" -maxdepth 3 \( -iname '*.so' -o -iname '*.dex' \) 2>/dev/null | head -20 | while read -r f; do say "  LIB FILE: $f"; done
  find "$d" -maxdepth 3 \( -iname '*.zip' -o -iname '*.rar' -o -iname '*.7z' \) -mtime -60 2>/dev/null | head -20 | while read -r f; do say "  ZIP PACK: $f"; done
done
ls -a /sdcard 2>/dev/null | grep '^\.' | grep -v '^\.$' | grep -v '^\.\.$' | head -20 | while read -r f; do say "  Hidden folder/file: /sdcard/$f"; done
say "  Pichhle 24 ghante me Download me badli files:"
find /sdcard/Download -maxdepth 2 -type f -mtime -1 2>/dev/null | head -20 | while read -r f; do say "    $f"; done

# ---------- 8. Game auto-detect + integrity ----------
section "8. Game check (auto-detect) / Game ki jaanch"
GAMES="FreeFire:com.dts.freefireth FreeFireMAX:com.dts.freefiremax BGMI:com.pubg.imobile PUBG:com.tencent.ig CODM:com.activision.callofduty.shooter"
FOUND_GAME=0
for g in $GAMES; do
  NAME="${g%%:*}"; PKG="${g##*:}"
  run_sh "pm path $PKG" | grep -q 'package:' || continue
  FOUND_GAME=1
  say "  Game mila: $NAME ($PKG)"
  INFO="$(run_sh "dumpsys package $PKG")"
  echo "$INFO" | grep -E 'versionName=|installerPackageName=|firstInstallTime=|lastUpdateTime=' | head -4 | while read -r l; do say "    $l"; done
  INST="$(echo "$INFO" | grep -m1 'installerPackageName=' | cut -d= -f2)"
  [ -n "$INST" ] && [ "$INST" != "com.android.vending" ] && flag 30 "$NAME Play Store se install nahi hai (installer: $INST) - modded game ho sakta hai"
  say "    Game ke saare APK hisse (split APK):"
  run_sh "pm path $PKG" | while read -r l; do say "      $l"; done
  say "    Signing certificate (modded game me ye asli se alag hota hai):"
  echo "$INFO" | grep -iE 'signing|certificate|sha-?256' | head -5 | while read -r l; do say "      $l"; done
  if [ "$MODE" != "local" ]; then
    say "    Game process:"
    run_sh 'ps -A -o USER,PID,PPID,NAME' | grep "$PKG" | head -5 | while read -r l; do say "      $l"; done
  fi
  APK="$(run_sh "pm path $PKG" | head -1 | sed 's/^package://')"
  if [ -n "$APK" ] && command -v sha256sum >/dev/null 2>&1; then
    H="$(sha256sum "$APK" 2>/dev/null | cut -d' ' -f1)"
    [ -z "$H" ] && H="$(run_sh "sha256sum $APK" | cut -d' ' -f1)"
    say "    Game APK SHA256: ${H:-padh nahi paya}"
    say "    (Organizer: same version ke asli game ke hash se milao, alag = file modify hui hai)"
  fi
  say "    Game folder me pichhle 7 din me modify hui files:"
  find "/sdcard/Android/data/$PKG" "/sdcard/Android/obb/$PKG" -type f -mtime -7 2>/dev/null | head -30 | while read -r f; do say "      $f"; done
  say "    Game folder ki config/pak/obb type files (30 din ke andar modify):"
  find "/sdcard/Android/data/$PKG" "/sdcard/Android/obb/$PKG" -type f \( -iname '*.pak' -o -iname '*.obb' -o -iname '*.json' -o -iname '*.ini' -o -iname '*.cfg' -o -iname '*.dat' -o -iname '*.config' \) -mtime -30 2>/dev/null | head -30 | while read -r f; do ls -l "$f" 2>/dev/null | while read -r l; do say "      $l"; done; done
  SO="$(find "/sdcard/Android/data/$PKG" -iname '*.so' 2>/dev/null | head -10)"
  if [ -n "$SO" ]; then
    echo "$SO" | while read -r f; do say "      .so FILE: $f"; done
    flag 25 "$NAME ke data folder me .so library file hai (injection ho sakta hai)"
  fi



  if [ "$PKG" = "com.dts.freefireth" ] || [ "$PKG" = "com.dts.freefiremax" ]; then
    FFDIR="/sdcard/Android/data/$PKG"
    say "    Free Fire data folder ki upar wali files (config hack yahi aata hai):"
    ls -lt "$FFDIR" 2>/dev/null | head -20 | while read -r l; do say "      $l"; done
    for f in "$FFDIR"/*.so "$FFDIR"/*.config "$FFDIR"/*.map; do
      [ -f "$f" ] || continue
      case "$f" in
        *.so) say "    SHAK: game folder me library file: $f"; flag 30 "Free Fire folder me .so library file hai: $f" ;;
        *) say "    Config/map file: $f ($(stat -c %y "$f" 2>/dev/null | cut -d. -f1))" ;;
      esac
    done
    say "    contentcache me haal me badli files (skin/asset badlaav):"
    find "$FFDIR/files/contentcache" -type f -mtime -3 2>/dev/null | head -15 | while read -r f; do say "      $f"; done

    say "    Skin tool wali jagah (contentcache Compulsory config) haal me badli files:"
    find "$FFDIR/files/contentcache/Compulsory" -type f -mtime -7 2>/dev/null | head -15 | while read -r f; do say "      $f"; done
    say "    il2cpp folder:"
    ls -lt "$FFDIR/files/il2cpp" 2>/dev/null | head -8 | while read -r l; do say "      $l"; done
  fi
  if [ "$PKG" = "com.pubg.imobile" ]; then
    PAKDIR="/sdcard/Android/data/$PKG/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Paks"
    say "    BGMI Paks folder ki .pak files (config hack yahi aata hai):"
    ls -lt "$PAKDIR"/*.pak 2>/dev/null | head -20 | while read -r l; do say "      $l"; done
    PATCHN="$(ls "$PAKDIR"/game_patch_*.pak "$PAKDIR"/core_patch_*.pak 2>/dev/null | wc -l)"
    say "    Patch pak files ki ginti: $PATCHN (zyada/duplicate patch = shak)"
    CFGDIR="/sdcard/Android/data/$PKG/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/Config/Android"
    say "    BGMI config files:"
    ls -lt "$CFGDIR" 2>/dev/null | head -10 | while read -r l; do say "      $l"; done
    for ini in "$CFGDIR"/*.ini; do
      [ -f "$ini" ] || continue
      grep -inE 'grass|recoil|ipad|120fps|90fps|unlock' "$ini" 2>/dev/null | head -5 | while read -r l; do say "      INI SHAK ($ini): $l"; done
    done
    say "    SaveGames (.sav) files:"
    ls -lt "/sdcard/Android/data/$PKG/files/UE4Game/ShadowTrackerExtra/ShadowTrackerExtra/Saved/SaveGames" 2>/dev/null | head -10 | while read -r l; do say "      $l"; done
  fi
  BASE="/sdcard/Download/panel_baseline_${PKG}.txt"
  if [ -f "$BASE" ]; then
    make_manifest "$PKG" "$TMPD/manifest_now.txt"
    NEWCHANGED="$(comm -13 "$BASE" "$TMPD/manifest_now.txt" | head -30)"
    if [ -n "$NEWCHANGED" ]; then
      say "    Baseline se badli/nayi game files:"
      echo "$NEWCHANGED" | while read -r l; do say "      BADLI: $l"; done
      flag 30 "$NAME ki game files baseline se badli hui hain (config/file hack ho sakta hai)"
    else
      say "    Baseline se koi nayi/badli file nahi"
    fi
    GONE="$(comm -23 "$BASE" "$TMPD/manifest_now.txt" | head -15)"
    [ -n "$GONE" ] && { say "    Baseline se gayab files (delete/update ho sakta hai):"; echo "$GONE" | while read -r l; do say "      GAYAB: $l"; done; }
  else
    say "    Baseline nahi hai. Saaf phone par ek baar chalao: panelcheck baseline"
  fi
done
[ "$FOUND_GAME" = "0" ] && say "  Known game list me se koi game nahi mila (dusri game ho to organizer ko batao)"

# ---------- 9. Forensic: delete karne ke baad bache nishaan ----------
# Report ke baad check hota hai, player panel delete kar sakta hai.
# Ye section delete ke baad bache traces dhoondhta hai.
section "9. Forensic check (traces after deletion) / Delete ke baad ke nishaan"
run_sh 'pm list packages' | sed 's/^package://' | sort > "$TMPD/allpkgs.txt"
run_sh 'pm list packages -u -3' | sed 's/^package://' | sort > "$TMPD/allu.txt"
cut -d' ' -f1 "$TMPD/pkgs.txt" | sort > "$TMPD/installed3.txt"
comm -23 "$TMPD/allu.txt" "$TMPD/installed3.txt" > "$TMPD/uninstalled.txt"
if [ -s "$TMPD/uninstalled.txt" ]; then
  say "  Uninstall hue apps jinka record abhi bhi phone me hai:"
  while read -r p; do [ -n "$p" ] && say "    DELETED APP: $p"; done < "$TMPD/uninstalled.txt"
  flag 15 "Haal me app uninstall hue hain (upar list - match ke baad delete kiya ho sakta hai)"
else
  say "  Uninstall hue app ka record nahi mila"
fi
# Android/data me bache folder jinka app ab installed nahi hai
for base in /sdcard/Android/data /sdcard/Android/obb; do
  [ -d "$base" ] || continue
  ls "$base" 2>/dev/null | sort > "$TMPD/folders.txt"
  comm -23 "$TMPD/folders.txt" "$TMPD/allpkgs.txt" > "$TMPD/orphan.txt"
  while read -r f; do
    [ -z "$f" ] && continue
    if find "$base/$f" -maxdepth 0 -mtime -3 2>/dev/null | grep -q .; then
      say "    Bacha hua folder (3 din ke andar modify): $base/$f"
    fi
  done < "$TMPD/orphan.txt"
done
# Trash me gayi files (delete karne par 30 din tak .trashed naam se rehti hain)
TRASH="$(find /sdcard/Download /sdcard/DCIM -maxdepth 2 -iname '.trashed*' 2>/dev/null | head -20)"
if [ -n "$TRASH" ]; then
  say "  Trash me mili delete ki gayi files:"
  echo "$TRASH" | while read -r f; do say "    $f"; done
fi
if [ "$MODE" != "local" ]; then
  say "  Recent apps screen me dikhe apps (band karne ke baad bhi rehte hain):"
  run_sh 'dumpsys activity recents' | grep -oE 'cmp=[^ }]+' | sort -u | head -40 | while read -r l; do say "    $l"; done
  say "  Battery stats me app usage ke nishaan:"
  run_sh 'dumpsys batterystats' | grep -iE 'Package [a-z][a-z0-9_.]+' | head -20 | while read -r l; do say "    $l"; done
  run_sh 'logcat -d -t 3000' > "$TMPD/log.txt"
  LOGHIT="$(grep -iE 'aimbot|wallhack|inject|modmenu' "$TMPD/log.txt" | head -10)"
  if [ -n "$LOGHIT" ]; then
    echo "$LOGHIT" | while read -r l; do say "  LOG: $l"; done
    flag 30 "System log me hack/inject type shabd mile"
  fi
  say "  Log me haal me khule apps (ActivityManager):"
  grep -E 'START.*cmp=' "$TMPD/log.txt" | tail -15 | while read -r l; do say "    $l"; done
else
  say "  Deep forensic (recents/log/battery) ke liye Shizuku/ADB chahiye"
fi

# ---------- 10. Snapshot diff (match se pehle vs baad) ----------
section "10. Snapshot diff (what changed since last check) / Pichhli baar se badlaav"
SNAP="/sdcard/Download/panel_snapshot.txt"
{
  echo "PKGS:"; cut -d' ' -f1 "$TMPD/pkgs.txt" | sort
  echo "ACC:"; echo "$ACC"
  echo "OVERLAY:"; echo "$OVL" | sort
  echo "ANDROID_ID:"; setting secure android_id
  echo "DEVICE:"; prop ro.product.manufacturer; prop ro.product.model
  echo "FINGERPRINT:"; prop ro.build.fingerprint
} > "$TMPD/state.txt"
if [ -f "$SNAP" ]; then
  DIFF="$(diff "$SNAP" "$TMPD/state.txt" | grep -E '^[<>]' | head -40)"
  if [ -n "$DIFF" ]; then
    echo "$DIFF" | while read -r l; do say "  $l"; done
    flag 20 "Pichhle check ke baad phone me badlaav hua hai (upar diff dekho)"
  else
    say "  Pichhle check se koi badlaav nahi"
  fi
else
  say "  Pehla check hai, snapshot ban gaya. Match ke baad phir chalao, diff yahi dikhega."
fi
cp "$TMPD/state.txt" "$SNAP" 2>/dev/null


# ---------- 11. Hardware / flash storage / memory ----------
section "11. Hardware, flash storage and memory / Hardware, flash, memory"
say "  Build fingerprint : $(prop ro.build.fingerprint)"
say "  Hardware          : $(prop ro.hardware) / $(prop ro.board.platform)"
say "  Kernel            : $(run_sh 'uname -r')"
say "  Uptime            : $(run_sh 'uptime')"
UP="$(run_sh 'cat /proc/uptime' | cut -d. -f1)"
if [ -n "$UP" ] && [ "$UP" -lt 900 ] 2>/dev/null; then
  flag 10 "Phone 15 minute se kam pehle restart hua hai (check se pehle safai ho sakti hai)"
fi
say "  RAM / swap:"
run_sh 'cat /proc/meminfo' | grep -E 'MemTotal|MemAvailable|SwapTotal|SwapFree' | while read -r l; do say "    $l"; done
say "  Storage (flash):"
run_sh 'df -h /data /sdcard' | while read -r l; do say "    $l"; done
say "  Screen size/density (iPad-view type badlaav pakadne ke liye):"
(run_sh 'wm size'; run_sh 'wm density') | while read -r l; do say "    $l"; done
WMS="$(run_sh 'wm size'; run_sh 'wm density')"
echo "$WMS" | grep -qi 'override' && flag 15 "Screen size/density override set hai (iPad view ho sakta hai)"
[ "$(setting global auto_time)" = "0" ] && flag 10 "Automatic time OFF hai (time badal kar event cheat ho sakta hai)"
MOCK="$(run_sh 'cmd appops query-op --user 0 MOCK_LOCATION allow')"
[ -n "$MOCK" ] && { say "  Mock location permission: $MOCK"; flag 15 "Fake GPS / mock location app ko permission mili hai"; }
if [ "$MODE" != "local" ]; then
  say "  Bahari input device (mouse/keyboard/controller):"
  run_sh 'dumpsys input' | grep -iE 'Device [0-9]+:|Classes:' | head -20 | while read -r l; do say "    $l"; done
  run_sh 'dumpsys input' | grep -qiE 'mouse|keyboard' && flag 15 "Mouse/keyboard jaisa bahari device juda hai (hardware cheat ho sakta hai)"
  say "  USB haalat:"
  run_sh 'dumpsys usb' | grep -iE 'connected|host_connected|configured' | head -5 | while read -r l; do say "    $l"; done
  say "  Screen cast / recording:"
  run_sh 'dumpsys media_projection' | head -10 | while read -r l; do say "    $l"; done
  run_sh 'dumpsys display' | grep -iE 'cast|wifi display|mirroring' | head -5 | while read -r l; do say "    $l"; done
  say "  Sabse zyada RAM khane wale process:"
  run_sh 'dumpsys meminfo' | grep -A12 'Total PSS by process' | head -14 | while read -r l; do say "    $l"; done
  # Game process ki memory me ghusi hui library (deleted mapping = injection ka saboot)
  for g in $GAMES; do
    PKG="${g##*:}"
    PID="$(run_sh "pidof $PKG" | cut -d' ' -f1)"
    [ -z "$PID" ] && continue
    say "  Game process memory map check: $PKG (PID $PID)"
    MAPS="$(run_sh "cat /proc/$PID/maps")"
    if [ -z "$MAPS" ]; then
      say "    Memory map padh nahi paya (permission limit)"
    else
      echo "$MAPS" | grep -iE '\(deleted\)' | head -10 | while read -r l; do say "    DELETED MAPPING: $l"; done
      echo "$MAPS" | grep -qiE '\(deleted\)' && flag 40 "Game ki memory me deleted library mapping mili (injection ka mazboot saboot)"
      echo "$MAPS" | grep -E 'rwxp|memfd' | head -10 | while read -r l; do say "    RWX/MEMFD MAPPING: $l"; done
      echo "$MAPS" | grep -qE 'rwxp' && flag 25 "Game ki memory me rwx (likhne+chalane wali) mapping mili (injection ho sakta hai)"
      echo "$MAPS" | grep -oE '/[^ ]+\.so' | sort -u | grep -vE '^/(system|apex|vendor|product)/' | head -20 | while read -r l; do say "    Game me loaded .so: $l"; done
    fi
  done
else
  say "  Hardware/memory deep check ke liye Shizuku/ADB chahiye"
fi
# Flash storage par haal me badli files (poora sdcard, upar ke level)
say "  Storage me pichhle 24 ghante me badli badi files:"
find /sdcard -maxdepth 2 -type f -mtime -1 -size +1M 2>/dev/null | head -20 | while read -r f; do ls -l "$f" 2>/dev/null | while read -r l; do say "    $l"; done; done


# ---------- 12. Recovery / trash (delete ki gayi files, photo) ----------
section "12. Recovery and trash check (deleted files) / Delete ki gayi files"
say "  Trash/recycle me mili files (delete ke baad 30 din tak rehti hain):"
find /sdcard -maxdepth 3 \( -iname '.trashed*' -o -iname '.trash*' -o -iname '*recycle*' \) 2>/dev/null | head -40 | while read -r f; do ls -ld "$f" 2>/dev/null | while read -r l; do say "    $l"; done; done
if [ "$MODE" != "local" ]; then
  say "  MediaStore me trashed items ka record:"
  run_sh 'cmd content query --uri content://media/external/file --projection _display_name:relative_path:is_trashed:date_expires --where "is_trashed=1"' | head -30 | while read -r l; do say "    $l"; done
fi
say "  Thumbnail cache (delete ki gayi photo ke chhote nishaan):"
ls -lt /sdcard/DCIM/.thumbnails 2>/dev/null | head -10 | while read -r l; do say "    $l"; done
say "  Pichhle 2 din ki photo/screenshot files (sirf naam aur date):"
find /sdcard/DCIM /sdcard/Pictures -maxdepth 3 -type f -mtime -2 2>/dev/null | head -30 | while read -r f; do ls -l "$f" 2>/dev/null | while read -r l; do say "    $l"; done; done
say "  NOTE: Google Photos / gallery app ke andar wala trash app ke private"
say "  data me hota hai, script use nahi padh sakti. Live check me player"
say "  se gallery ka Trash/Recycle Bin khulwa kar dikhwana padega."
say "  Flash memory se hamesha ke liye delete hui file bina root ke"
say "  recover nahi hoti (encryption + TRIM), isliye turant check zaroori hai."


# ---------- 13. Permanent delete ke baad recovery ki asal haalat ----------
section "13. Permanent-delete recovery reality / Permanent delete recovery"
say "  Bahari SD card / dusri storage:"
ls /storage 2>/dev/null | while read -r l; do say "    /storage/$l"; done
for v in /storage/*; do
  [ -d "$v/DCIM" ] || continue
  case "$v" in *emulated*) continue;; esac
  say "  SD card mila: $v (SD card se delete file recover hone ka chance hota hai)"
  find "$v" -maxdepth 3 \( -iname '.trashed*' -o -iname '*.apk' \) 2>/dev/null | head -20 | while read -r f; do say "    $f"; done
done
say "  Cache aur dusri jagah bachi copies (WhatsApp/Telegram/media):"
for d in /sdcard/Android/media /sdcard/WhatsApp/Media /sdcard/Telegram /sdcard/Pictures/.thumbnails /sdcard/DCIM/.thumbnails; do
  [ -d "$d" ] || continue
  find "$d" -maxdepth 3 -type f -mtime -7 2>/dev/null | head -15 | while read -r f; do ls -l "$f" 2>/dev/null | while read -r l; do say "    $l"; done; done
done
say "  Recovery/undelete type apps installed hain kya:"
cut -d' ' -f1 "$TMPD/pkgs.txt" | grep -iE 'recover|undelete|restore.*photo|photo.*restore' | while read -r p; do say "    $p"; done
if run_sh 'ls /dev/block/by-name' | grep -q .; then
  say "  Raw partition list padh sakte hain (root/deep access hai)"
else
  say "  Raw flash partition nahi padh sakte (bina root ke band hai)"
fi
say "  SACH: Modern Android me permanent delete ki gayi file encryption"
say "  key mitne aur TRIM ki wajah se asli me recover nahi hoti."
say "  Recovery apps zyada tar trash, thumbnail aur cache hi dikhate hain."
say "  SD card par chance hai, phone ki andar wali memory par nahi."
say "  Isliye panel ke saboot ke liye delete se pehle turant check hi ilaaj hai."


say "  Chhupe hue media folder (.nomedia wale, recovery apps yahi scan karte hain):"
find /sdcard -maxdepth 3 -name '.nomedia' 2>/dev/null | head -20 | while read -r f; do say "    $(dirname "$f")"; done
ls -lt /sdcard/LOST.DIR 2>/dev/null | head -10 | while read -r l; do say "  LOST.DIR: $l"; done


# ---------- 14. Recovery-app style deep scan ----------
# Recovery app jin jagahon ko scan karte hain, wahi scan yaha hai,
# taaki alag recovery app lagane ki zaroorat na pade.
section "14. Recovery-style deep scan (renamed files too) / Rename ki gayi file bhi"
say "  File ke andar ka asal type check ho raha hai (extension badla ho tab bhi):"
COUNT=0
find /sdcard/Download /sdcard/DCIM /sdcard/Pictures /sdcard/Android/media -maxdepth 4 -type f -mtime -30 -size +10k 2>/dev/null | head -500 > "$TMPD/scanfiles.txt"
while read -r f; do
  [ -f "$f" ] || continue
  MAGIC="$(od -An -tx1 -N4 "$f" 2>/dev/null | tr -d ' \n')"
  TYPE=""
  case "$MAGIC" in
    504b0304) TYPE="ZIP/APK" ;;
    7f454c46) TYPE="ELF/.so library" ;;
    52617221) TYPE="RAR" ;;
    377abcaf) TYPE="7Z" ;;
  esac
  [ -z "$TYPE" ] && continue
  case "$f" in
    *.zip|*.apk|*.rar|*.7z|*.so|*.xapk|*.apks) continue ;;
  esac
  COUNT=$((COUNT + 1))
  say "    CHHUPAYI FILE: $f asal me $TYPE hai"
done < "$TMPD/scanfiles.txt"
[ "$COUNT" -gt 0 ] && flag 25 "$COUNT file extension badal kar chhupayi gayi mili (upar list dekho)"
[ "$COUNT" = "0" ] && say "  Extension badal kar chhupayi gayi koi file nahi mili"
if [ "$MODE" != "local" ]; then
  say "  MediaStore ki haal ki files ka record:"
  run_sh 'cmd content query --uri content://media/external/file --projection _display_name:relative_path:date_modified --sort "date_modified DESC"' | head -25 | while read -r l; do say "    $l"; done
fi


# ---------- 15. Deep gap checks (emulator, remote, usage, clone) ----------
section "15. Deep checks: emulator, remote control, usage history, clone / Gehri jaanch"
# Emulator / PC panel: player phone bole lekin game emulator par ho
EMU=""
[ "$(prop ro.kernel.qemu)" = "1" ] && EMU="$EMU ro.kernel.qemu=1"
[ "$(prop ro.boot.qemu)" = "1" ] && EMU="$EMU ro.boot.qemu=1"
case "$(prop ro.hardware)" in ranchu|goldfish|vbox86|nox|ttVM_x86) EMU="$EMU hardware=$(prop ro.hardware)";; esac
case "$(prop ro.build.characteristics)" in *emulator*) EMU="$EMU characteristics=emulator";; esac
case "$(prop ro.product.model)" in *sdk_gphone*|*Emulator*|*"Android SDK"*) EMU="$EMU model=$(prop ro.product.model)";; esac
case "$(prop ro.product.cpu.abilist)" in *x86*) EMU="$EMU abilist=$(prop ro.product.cpu.abilist)";; esac
for p in /dev/qemu_pipe /dev/goldfish_pipe /dev/socket/qemud /dev/socket/genyd; do
  run_sh "ls $p" | grep -q "$p" && EMU="$EMU $p"
done
run_sh 'cat /proc/cpuinfo' | grep -qi 'goldfish' && EMU="$EMU cpuinfo-goldfish"
if [ -n "$EMU" ]; then
  say "  Emulator ke nishaan:$EMU"
  flag 40 "Ye asal phone nahi lagta, emulator/PC environment ke nishaan hain:$EMU"
else
  say "  Emulator ke nishaan nahi mile"
fi
# Root chhupane wali props ki poori list (organizer aankh se milaye)
say "  Boot/root props (sab saaf hone chahiye):"
for k in ro.boot.verifiedbootstate ro.boot.vbmeta.device_state ro.boot.veritymode ro.boot.flash.locked ro.boot.warranty_bit ro.build.type ro.build.tags ro.secure ro.debuggable ro.bootmode; do
  say "    $k = $(prop $k)"
done
[ "$(prop ro.boot.vbmeta.device_state)" = "unlocked" ] && flag 30 "vbmeta device_state unlocked hai"
[ "$(prop ro.build.type)" = "userdebug" ] && flag 15 "Build type userdebug hai (normal phone me user hota hai)"
# Remote control / dusra device se khelna
ADBT="$(prop service.adb.tcp.port)"
[ -n "$ADBT" ] && [ "$ADBT" != "-1" ] && flag 20 "ADB TCP port set hai ($ADBT) - dusre device se control ho sakta hai"
echo "$PORTS" | grep -qE ':5555' && flag 20 "Port 5555 khula hai (ADB/remote control ho sakta hai)"
REMOTE="$(cut -d' ' -f1 "$TMPD/pkgs.txt" | grep -iE 'anydesk|teamviewer|airdroid|scrcpy|rustdesk')"
[ -n "$REMOTE" ] && { echo "$REMOTE" | while read -r p; do say "  Remote-control app: $p"; done; flag 15 "Remote-control app installed hai (dusra banda khel sakta hai, live check me dekho)"; }
AOVPN="$(setting secure always_on_vpn_app)"
[ -n "$AOVPN" ] && [ "$AOVPN" != "null" ] && say "  Always-on VPN app: $AOVPN"
if [ "$MODE" != "local" ]; then
  say "  Bluetooth se jude device (mouse/keyboard/controller):"
  run_sh 'dumpsys bluetooth_manager' | grep -iE 'name:|address:' | head -12 | while read -r l; do say "    $l"; done
  say "  External display / cast:"
  run_sh 'dumpsys display' | grep -iE 'DisplayDeviceInfo|type=' | head -12 | while read -r l; do say "    $l"; done
  # Clone container ke stub process (:p0, :p1 type naam)
  STUB="$(run_sh 'ps -A -o NAME' | grep -E ':[a-z][0-9]+$' | sort -u | head -15)"
  if [ -n "$STUB" ]; then
    echo "$STUB" | while read -r l; do say "  Clone-jaisa stub process: $l"; done
    flag 15 "Clone/virtual-space jaisi stub process chal rahi hai (upar list dekho)"
  fi
  # Usage history: sideloaded app kab khula tha
  run_sh 'dumpsys usagestats' > "$TMPD/usage.txt"
  if [ -s "$TMPD/usage.txt" ]; then
    say "  Sideloaded apps ke usage nishaan (kab khule the):"
    while read -r line; do
      p="$(echo "$line" | cut -d' ' -f1)"
      [ -z "$p" ] && continue
      grep -m2 -F "$p" "$TMPD/usage.txt" | while read -r l; do say "    $l"; done
    done < "$TMPD/sideloaded.txt"
  fi
  say "  Installed accessibility services (band wali bhi):"
  run_sh 'dumpsys accessibility' | grep -iE 'service|package' | head -20 | while read -r l; do say "    $l"; done
fi
# Debuggable / test-only third-party apps (panel aksar aise banta hai)
if [ -s "$TMPD/dump.txt" ]; then
  DBG="$(awk '
    /Package \[/ { pkg=$2; gsub(/[\[\]]/,"",pkg) }
    /flags=\[/ && /DEBUGGABLE/ { print pkg }
  ' "$TMPD/dump.txt" | sort -u)"
  # Sirf third-party wale rakho
  DBG3="$(echo "$DBG" | grep -Fxf <(cut -d' ' -f1 "$TMPD/pkgs.txt") 2>/dev/null)"
  if [ -n "$DBG3" ]; then
    echo "$DBG3" | while read -r p; do say "  Debuggable app: $p"; done
    flag 15 "Debuggable third-party app installed hai (panel/mod tool ho sakta hai)"
  fi
fi
# Free Fire ke aas-paas ki extra cheezein
for PKG in com.dts.freefireth com.dts.freefiremax; do
  [ -d "/sdcard/Android/data/$PKG" ] || continue
  say "  $PKG me script-type files (.lua/.xml/.cfg, 30 din):"
  find "/sdcard/Android/data/$PKG" -type f \( -iname '*.lua' -o -iname '*.xml' -o -iname '*.cfg' \) -mtime -30 2>/dev/null | head -15 | while read -r f; do say "    $f"; done
  say "  $PKG obb folder:"
  ls -lt "/sdcard/Android/obb/$PKG" 2>/dev/null | head -8 | while read -r l; do say "    $l"; done
done
say "  Android/data me game ke alawa haal me bane ajeeb folder:"
find /sdcard/Android/data -maxdepth 1 -type d -mtime -7 2>/dev/null | grep -viE 'freefire|com.google|com.android|com.termux|shizuku' | head -15 | while read -r f; do say "    $f"; done

# ---------- Result ----------
say ""
say "=================================================="
say " RESULT"
say "=================================================="
if [ -n "$FLAGS" ]; then say "Flags:$FLAGS"; else say "Flags: koi nahi"; fi
say "Risk score / Risk score: $SCORE"
if   [ "$SCORE" -ge 50 ]; then say "Verdict: HIGH RISK - hold the prize, do a live check / prize roko, live check karo"
elif [ "$SCORE" -ge 20 ]; then say "Verdict: SUSPICIOUS - organizer should check manually / SHAK HAI - organizer manually check kare"
else say "Verdict: Nothing found in this check (not a guarantee) / Is check me kuch nahi mila (guarantee nahi hai)"; fi
say "Report file: $REPORT"
command -v sha256sum >/dev/null 2>&1 && say "Report SHA256: $(sha256sum "$REPORT" | cut -d' ' -f1)"
cp "$REPORT" /sdcard/Download/ 2>/dev/null && say "Copy saved: /sdcard/Download/$REPORT"
rm -rf "$TMPD"
