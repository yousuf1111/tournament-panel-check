PANEL CHECK SCRIPT - SINGLE PHONE KE LIYE
=========================================

Ye script player ke apne phone par Termux me chalti hai.
Dusra phone / handcam nahi chahiye.
Script sirf report banati hai, kuch delete ya change nahi karti.

ORGANIZER (aap) KE LIYE
-----------------------
1. Player ko panel_check.sh file bhejo.
2. Har check par ek naya random code do, jaise 483920.
   Code report me print hota hai, isliye purani report nahi chalegi.
3. Script match se pehle ya match ke turant baad live screen-share
   par chalwao. Player khud chala kar bheje to report fake ho sakti hai.
4. Report me "Risk score" aur "Flags" dekho.
   50+ = HIGH RISK, 20-49 = shak, 0-19 = is check me kuch nahi mila.

PLAYER KE PHONE PAR SETUP (ek baar)
----------------------------------
1. Termux install karo (F-Droid wala version best hai).
2. Termux khol kar chalao:
      termux-setup-storage
   (storage permission Allow karo)
3. panel_check.sh ko Download folder me rakho.

HAR CHECK PAR CHALANA
---------------------
Termux me ye command chalao (code organizer dega):

    cd ~/storage/downloads
    bash panel_check.sh 483920

Game ka package naam pata ho to wo bhi de sakte ho, game
Play Store se install hai ya modded APK hai ye bhi check hoga:

    bash panel_check.sh 483920 com.dts.freefireth

Report Download folder me panel_report_...txt naam se banegi.
Wahi file organizer ko bhejni hai.

DEEP CHECK (zyada strong)
-------------------------
Bina kuch extra kiye basic check hota hai: root signs,
accessibility, installed apps, VPN, Downloads ki APK files.

Deep check ke liye phone par Shizuku app chala kar uska
"rish" setup Termux me karna hota hai. Tab script khud
overlay permission wale apps aur abhi chal rahe overlay
windows bhi check kar legi. Report me "Check mode: rish"
likha aayega. "local" likha hai matlab basic check hua hai.

SACH BAAAT (limit)
------------------
- Clean report ka matlab 100% guarantee nahi hai. Kuch panel
  naam badal lete hain, kuch root ke andar chhupte hain.
- Isliye script ke saath ye rule bhi rakho: main ID only,
  minimum level, aur prize kuch der hold karke do.
- Flag aane par seedha ban mat karo, pehle live check me
  player se wo app/service dikhwao. Kuch flags normal bhi
  ho sakte hain (jaise TalkBack, Discord overlay).
