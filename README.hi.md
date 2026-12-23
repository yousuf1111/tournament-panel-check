# Tournament Panel Check

## Ek command se install

Termux me ye ek line paste karo:

```bash
curl -fsSL https://raw.githubusercontent.com/yousuf1111/tournament-panel-check/main/install.sh | bash
```

Phir ek command se check: `panelcheck <organizer-ka-code>`
Report padhne ke liye: `panelcheck report`
File kaha hai dekhne ke liye: `panelcheck where`

Termux naya hai to poori guide: [docs/BEGINNER-GUIDE.md](docs/BEGINNER-GUIDE.md)

**Free Fire / BGMI tournament me panel-hack pakadne ki Termux script.**
Single phone par chalti hai, dusra phone ya handcam nahi chahiye.
Read-only hai: kuch delete ya change nahi karti, sirf report banati hai.

> A read-only Termux script that helps tournament organizers detect
> panel hacks, config-file packs, modded game APKs and rooted-device
> cheats on a player's phone. It checks behaviour and forensic traces,
> not app names, so renaming a cheat does not hide it.

## Ye kya-kya pakadti hai

Panel sirf app nahi hota. Script har type ke nishaan check karti hai:

| Cheat type | Script kaise pakadti hai |
|---|---|
| Modded game APK | Game Play Store se install nahi, signing certificate alag, APK hash alag |
| External panel / injector | Sideloaded app + overlay + accessibility + dangerous permission combo, chal raha overlay window |
| Config / regedit file pack | Game folder ki config/pak/obb files date-size ke saath, Downloads ke zip pack |
| Virtual space / clone | Clone app, dusra user profile |
| Root module (Magisk/KernelSU) | Bootloader unlock, verified boot, SELinux permissive, mount ke nishaan |
| Macro / auto-tapper | Accessibility service ON |
| Memory editor | Known tool list, root/clone check |
| Anti-ban / device ID changer | VPN/proxy/DNS check, snapshot diff me Android ID badlaav |
| Hardware cheat | Mouse/keyboard/controller, USB, screen cast |
| Injection (memory) | Game process ki memory me deleted library mapping, loaded `.so` list |
| Delete karke chhupana | Uninstall hue app ka record, bache hue data folder, trash files, recent apps, system log |

Saath me: haal me install hue apps, flash storage par haal me badli
files, RAM/process report, screen density override (iPad view),
fake GPS, phone restart ka time, aur match se pehle/baad ka
snapshot diff.

## Chalana kaise hai

Player ke phone par ek baar setup:

1. Termux install karo (F-Droid wala version best hai)
2. Termux me chalao: `termux-setup-storage` (permission Allow karo)
3. Deep check ke liye Shizuku app chala kar uska `rish` setup
   Termux me karo. Report me `Check mode: rish` aana chahiye.
   `local` aaya matlab basic check hua hai.

Har check par organizer ek random code dega:

```bash
bash panel_check.sh 483920
```

Report `panel_hard_report_...txt` naam se banti hai aur Download
folder me copy ho jaati hai. Report me risk score aur flags milte hain:
50+ = HIGH RISK, 20-49 = shak, 0-19 = is check me kuch nahi mila.

## Organizer ke liye sahi tareeka

48 players ko check karana namumkin hai, zaroorat bhi nahi:

1. Rule pehle announce karo: jis par report aayegi uska phone check
   compulsory hai, mana kiya ya der ki to disqualify.
2. Report aate hi player ko roko, prize hold karo, 5 minute ke andar
   live screen-share par script chalwao.
3. Sirf suspect + top 3 winner check karo, beech me 2-3 random bhi.
4. Device binding: registration par game UID + phone model +
   Android ID note karo. Match se pehle aur baad ki report me
   Android ID badla matlab phone badla (join saaf phone se,
   match rooted phone se wali chaal yahi pakdi jaati hai).
5. Live share bina kaate: pehle game khol kar UID, phir usi share
   me Termux se script. Ek session = ek hi phone ka proof.
6. Rooted phone par khelna mana rakho. Root flag aana hi rule
   todne ka proof hai, panel mile ya na mile.

Poori guide: [docs/ORGANIZER-GUIDE.md](docs/ORGANIZER-GUIDE.md)
Hack types ki research: [docs/HACK-TYPES.md](docs/HACK-TYPES.md)
Setup Hinglish me: [docs/SETUP-HINGLISH.md](docs/SETUP-HINGLISH.md)

## Sach baat (limit)

- Clean report = 100% guarantee nahi. Root ke andar chhupa panel
  kabhi bach sakta hai, lekin bootloader/root flag shak pakka
  kar dega.
- Flag aaye to seedha ban mat karo, pehle live check me player
  se wo app/service dikhwao. Kuch flags normal bhi hote hain
  (TalkBack, Discord overlay).
- Script ka SHA256 report me aata hai. Player script modify karke
  clean report banaye to hash match nahi karega.

## License

MIT. Free hai, tournament organizers ke kaam aaye isiliye public hai.
