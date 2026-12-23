# Panel deeply kaise kaam karta hai, aur protection

## Panel ke 5 hisse

1. **Key login**: Panel app pehle apne server se key
   check karta hai. Isliye panel chalte waqt phone se
   bahar connection banta hai.
2. **Floating menu**: "Display over other apps" overlay
   permission se game ke upar chhota button/menu banta
   hai. Yahi hotkey hai.
3. **Game ke andar ghusna**: Android me ek app dusre ki
   memory nahi padh sakta. Isliye panel ko koi rasta
   chahiye: root, Shizuku permission, virtual space,
   ya modded game APK jisme panel pehle se ghusa ho.
4. **Data padhna aur aim badalna**: Ghusne ke baad panel
   dushman ki position padhta hai (ESP/wallhack ke liye
   screen par box banata hai) aur fire/hotkey par aim
   ko sir ki taraf ghuma deta hai (aimbot/headshot).
   Kuch panel sirf touch/macro se drag karwate hain,
   uske liye accessibility service chahiye.
5. **Chhupna**: Overlay ko screen recording se chhupaya
   jata hai, isliye recording saaf dikhti hai lekin
   player ko menu dikhta hai. Naam badalna, cache saaf
   karna, device ID badalna bhi chhupne ke tareeke hain.

## Protection: har hisse ka tod script me

| Panel ka hissa | Pakad |
|---|---|
| Key login connection | Chal rahe network connection ki list |
| Floating menu | Overlay permission + active overlay window |
| Root se ghusna | Root/bootloader/verified boot check |
| Shizuku se ghusna | Shizuku permission audit + shell process |
| Virtual space | Clone container + dusra profile check |
| Modded APK | Installer source + certificate + APK hash |
| Macro/touch | Accessibility service list |
| Overlay+accessibility dono ek app me | Combo flag, sabse bada shak |
| Recording se chhupna | Recording par bharosa nahi, live check + report |
| Naam badalna | Behaviour check, naam par bharosa nahi |
| Delete karke chhupna | Forensic nishaan, trash, uninstall record |
| Phone badalna | Android ID + model snapshot diff |

## Organizer ke niyam (protection ka dusra hissa)
- Rooted phone tournament me band.
- Report par 5 minute me live check, prize roko.
- Match se pehle aur baad snapshot, farak dekho.
- Game UID aur Termux ek hi live screen-share me.
- Ek flag par ban nahi, live follow-up pehle.

## Deep analysis: mechanism, nishaan, script pakad, gap
## Deep analysis: mechanism, traces, script coverage, gaps

### 1. Key-login panel (paid panel)
Kaam: panel app khulte hi apne server se key/licence
check karta hai, tab menu khulta hai.
Nishaan: match se pehle unknown app khula hona, bahar
network connection, foreground service, battery usage.
Script: network connection list, process/service list,
sideloaded app usage history (section 15), recent apps.
Gap: connection kis server ko gaya ye bina deep network
capture ke pakka nahi hota. Isliye ye saboot nahi,
sirf shak hai. Live check me app khulwa kar dekho.

### 2. Overlay menu / hotkey
Kaam: "Display over other apps" se game ke upar chhota
button banta hai. Hotkey dabane par aim/headshot wala
kaam trigger hota hai.
Nishaan: overlay permission, abhi active overlay window
(type 2038), foreground service.
Script: section 3 overlay permission + active window,
overlay+accessibility combo flag.
Gap: panel band karke check karwaya to active window
nahi milega, lekin permission aur usage nishaan bachega.
Isliye match ke turant baad, app band karne se pehle check.

### 3. Injection ke 4 raaste
Android me ek app dusre ki memory seedha nahi padh
sakta. Panel ko inme se ek rasta chahiye:
- Root: sabse taqatwar, memory padhna/badlana asaan.
  Nishaan: bootloader unlock, verified boot orange,
  SELinux permissive, root files/mount.
  Script: section 1 + section 15 boot props list.
  Gap: root chhupane wale module props ko saaf dikha
  sakte hain. Isliye rooted phone hi tournament me
  band rakho, aur shak ho to live restart me bootloader
  warning dekho, wo chhupana mushkil hai.
- Shizuku: bina root shell-power. Nishaan: Shizuku
  permission granted wala unknown app, shell process.
  Script: Shizuku audit (sirf granted=true par flag,
  requested-only par nahi), shell process list.
  Gap: Shizuku hamare check ke liye bhi chahiye, isliye
  Shizuku khud shak nahi, galat app ko permission shak hai.
- Virtual space/clone: game dusre app ke andar chalta
  hai, host app game ki memory/files dekh sakta hai.
  Nishaan: clone container app, dusra user profile,
  stub process (:p0 type naam), device admin.
  Script: section 2 profile, known clone tools,
  section 15 stub process.
  Gap: naya clone app naam se nahi pakda jayega,
  behaviour (stub process, profile) se pakda jayega.
- Modded APK: panel game ke andar pehle se ghusa hai.
  Nishaan: Play Store ke bahar installer, alag signing
  certificate, APK hash alag, debuggable flag.
  Script: section 8 installer/certificate/hash,
  section 15 debuggable apps.
  Gap: hash milane ke liye same version ke asli game
  ka hash organizer ke paas hona chahiye.

### 4. ESP / wallhack aur aimbot/headshot
Kaam: dushman ki position padh kar screen par box/line
(ESP), aur aim ko sir ki taraf ghumana (aimbot).
Nishaan: game process ki memory me ghusi library,
deleted/rwx/memfd mapping, overlay window.
Script: section 11 memory map check (deleted, rwx,
memfd, bahari .so).
Gap: game band ho to memory map nahi milega. Match ke
turant baad game khula rakh kar check karwana sabse
mazboot hai. Ye organizer protocol me likha hai.

### 5. Macro / accessibility drag
Kaam: accessibility service touch ka kaam khud karta
hai, fire ke saath drag headshot jaisa asar.
Nishaan: TalkBack ke alawa accessibility ON, installed
accessibility services, overlay ke saath combo.
Script: section 3 + section 15 installed services.
Gap: kuch asal apps (password manager, automation)
bhi accessibility use karte hain. Ek flag par ban nahi,
app khulwa kar dekho wo karta kya hai.

### 6. Streamproof / recording se chhupna
Kaam: overlay window ko secure mark karke recording/
screenshot se bahar rakha jata hai. Player ko dikhta
hai, recording me nahi.
Nishaan: recording saaf hona koi saboot nahi hai.
Script: recording par bharosa hi nahi karti, phone ke
andar ke nishaan dekhti hai.
Gap: sirf recording dekh kar panel hai ya nahi, ye
kabhi pakka nahi hoga. Live phone check hi ilaaj hai.

### 7. Config / regedit file pack
Kaam: zip se game folder ki files overwrite hoti hain.
Nishaan: game folder ki upar wali config/map files ki
nayi date, .so library, baseline hash farak, script
type files (.lua/.xml/.cfg), zip pack Downloads me.
Script: section 7 storage, section 8 Free Fire check,
baseline compare (badli + nayi + gayab files),
section 15 script-type files aur obb list.
Gap: baseline na ho to sirf date/size ka shak bachta
hai. Saaf phone par baseline banana zaroori hai.
Map/skin download normal hai, isliye contentcache
baseline se bahar rakha hai.

### 8. Skin tool / glitch file
Kaam: contentcache ke asset badal kar bundle sirf apne
phone par dikhta hai, server par nahi milta.
Nishaan: contentcache/Compulsory me haal me badli
files, skin tool app sideloaded.
Script: section 8 Compulsory recent files.
Gap: skin download bhi contentcache badalta hai,
isliye ye akela saboot nahi, saath ke flag dekho.

### 9. Emulator / PC panel
Kaam: game PC emulator par, panel bahar se aim/ESP.
Nishaan: qemu props, ranchu/goldfish hardware, x86
abilist, emulator model naam, qemu device files.
Script: section 15 emulator check, bada flag.
Gap: achhi tarah chhupaya emulator props badal sakta
hai. Device binding (model + Android ID registration
par) iska dusra tod hai.

### 10. Remote control / dusra banda khelna
Kaam: dusra banda dusre device se phone chala kar
khelta hai, ya mouse/keyboard/controller judta hai.
Nishaan: remote-control app, ADB TCP port, port 5555,
Bluetooth mouse/keyboard, external display/cast.
Script: section 11 input/USB/cast, section 15 remote.
Gap: remote app hona hi gunaah nahi. Match ke time
active tha ya nahi, usage history aur live check se dekho.

### 11. Anti-ban / device ID / phone badalna
Kaam: pehchan badal kar ban se bachna, ya saaf phone
se register karke dusre phone se khelna.
Nishaan: Android ID/model/fingerprint snapshot diff,
VPN/private DNS/proxy, automatic time OFF.
Script: section 6, section 10 snapshot (ab device
model aur fingerprint bhi), section 11 time/mock GPS.
Gap: pehla check hi dusre phone par ho to diff nahi
milega. Registration par UID + model + Android ID
likhna zaroori hai.

### 12. Delete karke saboot mitana
Nishaan: uninstall record, bache hue data folder,
trash files, recent apps, usage history, battery
stats, log, thumbnail, rename ki gayi file ka asal type.
Script: section 9 forensic, 12-14 recovery scan,
section 15 usage history.
Gap: permanent delete ki gayi file asal me recover
nahi hoti. Turant check hi sabse bada ilaaj hai.

## Organizer protection protocol (final)

### Match se pehle (rules announce karo)
1. Rooted/unlocked-bootloader phone band hai.
2. Emulator/PC se khelna band hai, sirf asal phone.
3. Report hue player ka phone check compulsory hai.
   Mana karna ya der karna = disqualify, prize nahi.
4. Registration par game UID, phone model, Android ID
   likho (device binding).
5. Winner aur reported player ka check hoga, ye pehle
   se sabko batao.

### Report aane par (live check)
1. Prize roko, player ko roko. 5 minute ke andar check.
2. Ek hi uncut live screen-share: pehle game UID
   dikhao, phir usi session me Termux khol kar script
   chalao. Beech me cut nahi.
3. Game band mat karwao pehle, khula game memory check
   ke liye mazboot hai. Script ke baad band kar sakte ho.
4. Organizer har baar naya random code do. Purani
   report dobara nahi chalegi.
5. Report ka score, flags, mode (rish = deep,
   local = basic) aur script SHA256 milao.
6. Shak bacha to gallery Trash, Shizuku authorized
   apps list, aur accessibility settings live khulwao.

### Score samajhna / Score meaning
- 50+: HIGH RISK. Prize roko, live follow-up check.
  Pakke nishaan (root, emulator, injection mapping,
  modded game) hon to disqualify.
- 20-49: SHAK. Ek-ek flag khulwa kar dekho. Normal
  wajah nikle (TalkBack, Discord overlay, map download)
  to chhod do.
- 0-19: Is check me kuch nahi mila. Ye guarantee
  nahi hai, khaas kar root-chhupaya panel.
- Mode local ho to report kamzor hai, deep check
  (Shizuku) dobara karwao.

### False positive se bachav
- Ek flag par kabhi ban nahi. Flag ka matlab hai
  "khulwa kar dekho", seedha gunaah nahi.
- Termux/Shizuku hamare check ke tool hain, shak nahi.
- Map/skin/bundle download normal hai.
- TalkBack, password manager, Discord overlay,
  game booster ke overlay normal ho sakte hain.
- Game update ke baad baseline purani padti hai,
  nayi baseline banao warna galat farak dikhega.
- Sideloaded app ka matlab sirf Play Store ke bahar
  se aaya hai. App khulwa kar dekho wo hai kya.

## Sources / Srot
- Garena Free Fire Anti-Hack FAQ:
  https://support-freefireind.garena.com/ind/articles/ind_anti-hack_faq
- Garena Abuse Policy (skin MOD bhi cheating):
  http://ffsupport.garena.com/hc/en-us/articles/4412928339866-Abuse-Policy
- Emulator pehchan (props/kernel nishaan):
  https://dev.to/engnzdl/how-apps-spot-an-android-emulator-part-1-build-props-and-kernel-tells-ng1
- Root chhupana aur uske nishaan:
  https://deepwiki.com/rushizgithub/shamiko/7.2-detection-vectors-and-countermeasures
- Shizuku permission model:
  https://github.com/RedSigilDelta/termux-forge/blob/HEAD/05-shizuku/04-permissions.md
- App virtualization/clone container:
  https://gulertech.co.uk/mobile/maswe-0052-app-virtualization-detection-not-implemented/
- Usage history forensic (usagestats):
  https://www.androidforensics.org/en/blog/android-app-usage-pattern-of-life
- FLAG_SECURE recording se chhupna:
  https://blog.ostorlab.co/understanding-android-flag-secure-screen-security.html
