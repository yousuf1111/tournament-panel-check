# Free Fire hack types aur detection / How Free Fire is hacked

Detection ke liye research note. Har type ke saath script
use kaise pakadti hai.

## 1. Panel / injector app
Alag app, floating button/menu, hotkey se headshot, ESP,
aim lock. Overlay + accessibility permission chahiye.
Detection: overlay permission wale sideloaded apps,
accessibility service, active overlay window, Shizuku
permission audit, shell process list.

## 2. Modded Free Fire APK
Asli game ki jagah badla hua game, libil2cpp.so patch,
dobara sign kiya hua certificate.
Detection: installer source Play Store nahi, signing
certificate, APK hash, version/install time.

## 3. Config / regedit file pack
Zip me com.dts.freefireth ya com.dts.freefiremax folder,
Android/data me overwrite. Mach.config, machine.config,
settings.map, stabilizer .so jaisi files.
Detection: game folder ki upar wali files date ke saath,
.so file par bada flag, baseline hash compare.

## 4. Skin tool / glitch file
contentcache ke andar asset bundle badal kar bundle/skin
sirf apne phone par dikhta hai, server par nahi.
Detection: contentcache/Compulsory config me haal me
badli files, contentcache recent-modified list.

## 5. Virtual space / clone
Game dusre app ke andar chalaya jata hai taaki panel
chhupe. Detection: clone container apps, dusra user
profile, device admin, process tree ke nishaan.

## 6. Root module
Magisk/KernelSU/APatch se memory me ghusna, root chhupana.
Detection: root/bootloader/verified boot/SELinux signs.
Root phone tournament me ban rakho.

## 7. Macro / auto tapper
Accessibility se fire button auto tap, drag headshot.
Detection: accessibility service list, sideloaded
accessibility apps.

## 8. Memory editor / Shizuku injector
Bina root Shizuku permission se dusre app ki memory
badalna. Detection: Shizuku permission kin apps ko hai,
shell power process, game memory maps me ghusi library.

## 9. Anti-ban / device ID changer, VPN/DNS
Ban se bachne ke liye pehchan badalna.
Detection: Android ID snapshot diff, VPN/private DNS/proxy.

## Normal cheezein jo hack nahi hain
Map, skin, bundle download contentcache/Optional me
aata hai, ye normal hai. Isliye baseline me contentcache
chhoda gaya hai aur sirf core files milayi jati hain.

## 10. Emulator / PC panel
Game PC emulator par, panel bahar se. Nishaan: qemu
props, ranchu/goldfish hardware, x86 abilist.
Detection: section 15 emulator check (bada flag),
registration par device binding.

## 11. Remote control / dusra banda
Remote app, ADB TCP, Bluetooth mouse/keyboard, cast.
Detection: section 11 input/cast, section 15 remote
app + port 5555 + Bluetooth list.

## 12. Key-login paid panel
Server se key check, phir menu. Nishaan: unknown app
ka usage history, bahar connection, foreground service.
Detection: section 4 connection/process, section 15
sideloaded app usage history.

## Deep note
Har mechanism ke nishaan, script pakad, gap aur
organizer protocol ke liye PANEL-DEEP.md padho.
Garena ke hisaab se unauthorized third-party program,
modified client aur skin MOD sab cheating hai:
https://support-freefireind.garena.com/ind/articles/ind_anti-hack_faq
