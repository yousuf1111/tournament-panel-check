# Tournament Panel Check

## One-command install

In Termux, paste this one line:

```bash
curl -fsSL https://raw.githubusercontent.com/yousuf1111/tournament-panel-check/main/install.sh | bash
```

Then run a check with one command: `panelcheck <organizer-code>`
Read the latest report: `panelcheck report`
See where files are: `panelcheck where`

New to Termux? Full beginner guide: [docs/BEGINNER-GUIDE.md](docs/BEGINNER-GUIDE.md)

**English** | [Hinglish](README.hi.md)

A read-only Termux script that helps Free Fire / BGMI tournament
organizers detect panel hacks on a player's phone. It runs on a
single phone, needs no second device or handcam, and only produces
a report. It deletes and changes nothing.

It checks behaviour and forensic traces, not app names, so renaming
a cheat does not hide it.

## What it detects

| Cheat type | How the script catches it |
|---|---|
| Modded game APK | Game not installed from Play Store, different signing certificate, different APK hash |
| External panel / injector | Sideloaded app + overlay + accessibility + dangerous-permission combo, active overlay window |
| Config / regedit file pack | Game-folder config/pak/obb files listed with date and size, zip packs in Downloads |
| Virtual space / clone | Clone apps, extra user profiles |
| Root module (Magisk/KernelSU) | Bootloader unlock, verified boot state, SELinux permissive, mount traces |
| Macro / auto-tapper | Accessibility service enabled |
| Memory editor | Known-tool list, root/clone checks |
| Anti-ban / device-ID changer | VPN/proxy/private-DNS checks, Android ID change in snapshot diff |
| Hardware cheat | Mouse/keyboard/controller, USB state, screen cast |
| Memory injection | Deleted library mappings and loaded `.so` list in the game process |
| Deleted-file traces | Uninstalled-app records, leftover data folders, trash files, recent apps, system log |
| Renamed/hidden files | File-header scan: real type detected even if the extension was changed |

Also: recently installed apps, recently changed files on flash
storage, RAM/process report, screen-density override (iPad view),
fake GPS, phone restart time, and a before/after snapshot diff.

## How to run

One-time setup on the player's phone:

1. Install Termux (the F-Droid build is best).
2. In Termux run `termux-setup-storage` and allow permission.
3. For the deep check, run the Shizuku app and set up its `rish`
   in Termux. The report should say `Check mode: rish`;
   `local` means only the basic check ran.

For every check, the organizer gives a random code:

```bash
bash panel_check.sh 483920
```

The report is saved as `panel_hard_report_...txt` and copied to the
Download folder. Risk score: 50+ = HIGH RISK, 20-49 = suspicious,
0-19 = nothing found in this check.

## Organizer workflow

Checking all 48 players is impossible, and unnecessary:

1. Announce the rule first: a reported player's phone check is
   compulsory; refusing or delaying means disqualification.
2. On a report, hold the prize and run the script on live
   screen-share within 5 minutes.
3. Check only the suspect plus the top 3 winners, and 2-3 random
   players now and then.
4. Device binding: note game UID + phone model + Android ID at
   registration. If the Android ID changes between the before/after
   reports, the phone was swapped.
5. Keep the live share uncut: game UID first, then Termux script
   in the same session. One session proves one phone.
6. Ban rooted phones from the tournament. A root flag is itself
   proof of breaking the rule, panel found or not.

Guides: [Organizer guide](docs/ORGANIZER-GUIDE.md) ·
[Hack types research](docs/HACK-TYPES.md) ·
[Hinglish setup](docs/SETUP-HINGLISH.md)

## Honest limits

- A clean report is not a 100% guarantee. A root-hidden panel can
  sometimes pass, but the bootloader/root flags will still show.
- Do not ban on a flag alone. Make the player show that app or
  service in a live check first; some flags are normal
  (TalkBack, Discord overlay).
- The script's own SHA256 is printed in the report. If a player
  edits the script to fake a clean report, the hash will not match.

## License

MIT. Free for every tournament organizer.
