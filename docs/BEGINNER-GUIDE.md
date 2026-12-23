# Beginner Guide / Shuruaat se Guide

Termux kabhi use nahi kiya? Koi baat nahi. Ye guide bilkul
shuruaat se hai. / Never used Termux? No problem, start here.

## Step 1: Termux install karo / Install Termux

1. Phone me F-Droid app se **Termux** install karo.
   (Play Store wala Termux purana hai, F-Droid wala sahi hai.)
2. Termux kholo. Kaali screen aayegi, wahi sahi hai.
   Waha type karke command chalate hain.

## Step 2: Ek command se install / One-command install

Termux me ye ek line copy-paste karke Enter dabao:

```bash
curl -fsSL https://raw.githubusercontent.com/yousuf1111/tournament-panel-check/main/install.sh | bash
```

- Storage permission mange to **Allow** karo.
- Install khud ho jayega. Script `~/panel-check/` folder me
  save hogi, aur `panelcheck` command ban jayega.

## Step 3: Check chalao / Run the check

Organizer ek random code dega, jaise 483920. Bas ye chalao:

```bash
panelcheck 483920
```

1-2 minute lagega. Screen par sab check hota dikhega.
Aakhir me **Risk score** aur **Verdict** aayega:

- **50 se upar** = HIGH RISK, prize roko, live check karo
- **20-49** = shak hai, organizer manually dekhe
- **0-19** = is check me kuch nahi mila

## Step 4: Report padho / Read the report

Ek command se sabse nayi report khul jayegi:

```bash
panelcheck report
```

Report file Download folder me bhi save hoti hai,
naam `panel_hard_report_...txt` hota hai. Wahi file
organizer ko bhej do.

## File kaha hai? / Where are the files?

```bash
panelcheck where
```

Ye bata dega script kaha hai, report kaha hai,
sabse nayi report kaunsi hai.

## Deep check (optional, zyada tagda)

Bina kuch extra kiye basic check hota hai. Deep check ke liye:

1. **Shizuku** app install karke chalao (uske andar
   "Start via Wireless debugging" wala tareeka hai).
2. Shizuku me "Use Shizuku in terminal apps" se `rish`
   file export karke Termux me rakho.
3. Report me `Check mode: rish` aaya matlab deep check hua.
   `local` aaya matlab basic check hua.

## Aam galtiyaan / Common problems

| Problem | Ilaaj / Fix |
|---|---|
| `panelcheck: command not found` | Termux band karke phir kholo, ya install command phir chalao |
| Permission denied | `termux-setup-storage` chalao aur Allow karo |
| Report nahi mili | Pehle `panelcheck <code>` chalao, phir `panelcheck report` |
| Download folder khali dikha | `panelcheck where` se sahi jagah dekho |
| Code bhool gaye | Organizer se naya code lo, bina code report purani lag sakti hai |

## Organizer ke liye yaad rakho

- Suspect player ko live screen-share par check karwao,
  5 minute ke andar, prize hold karke.
- Report me code aur time hota hai, purani report nahi chalegi.
- Flag aaye to seedha ban mat karo, pehle live check me
  wo app dikhwao.
- Poori guide: [ORGANIZER-GUIDE.md](ORGANIZER-GUIDE.md)
