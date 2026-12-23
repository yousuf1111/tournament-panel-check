PANEL CHECK - HARD VERSION GUIDE
================================

File: panel_check_hard.sh
Script SHA256 (asli copy ki pehchan):
217d666a6043f9dc9d91929909a3f2b01822fce4f1b20fae1cf951bbc2f983f5

Report me "Script SHA256" line aati hai. Agar player wali
report ka hash upar wale se match nahi karta, matlab player
ne script modify ki hai - report reject karo.

YE VERSION NAAM NAHI, BEHAVIOUR PAKADTA HAI
-------------------------------------------
Player app ka naam badal le, file rename kar le, tab bhi:
1. Play Store ke bahar se install hue saare apps ki list
   (panel aksar Telegram se APK install hota hai)
2. Sabse haal me install/update hue 15 apps, time ke saath
3. Sideloaded app ke paas overlay + dangerous permission
   combo hai to seedha bada flag
4. Accessibility service ON hai to naam ke saath list
5. Abhi chal raha overlay window, app process, service,
   khule port (Frida injection port bhi)
6. Game auto-detect (Free Fire, Free Fire MAX, BGMI,
   PUBG, CODM): Play Store se install hai ya modded,
   game APK ka SHA256 hash, game folder me 7 din ke andar
   modify hui files aur .so library files
7. Root, bootloader unlock, SELinux permissive, dusra
   user profile/clone space, device admin app
8. VPN, private DNS, proxy, hidden folder, Downloads ki
   APK aur .so files
9. Snapshot diff: match se pehle chalao, match ke turant
   baad phir chalao. Beech me jo app/service/overlay
   badla, wo diff me dikhega.

CHALANA
-------
Match se pehle (organizer random code dega):
    bash panel_check_hard.sh 483920

Match khatam hote hi, bina time diye, naye code ke saath:
    bash panel_check_hard.sh 771204

Dono baar live screen-share par chalwao.

DEEP CHECK KE LIYE SHIZUKU
--------------------------
Report me "Check mode: rish" aana chahiye, tabhi overlay
window, process, service aur permission wala deep check
hota hai. "local" aaya matlab basic check hua hai.
Player ke phone par Shizuku app chala kar uska rish setup
Termux me ek baar karna hota hai.

LIMIT (sach baat)
-----------------
- Root ke andar chhupa panel (Magisk module type) kabhi
  kabhi isse bhi bach sakta hai, lekin bootloader unlock /
  verified boot flag se shak pakka ho jayega.
- Clean report = guarantee nahi. Main ID, minimum level
  aur prize hold wala rule saath rakho.
- Flag aaye to seedha ban mat karo, pehle live check me
  player se wo app dikhwao.

SIRF SUSPECT PLAYER CHECK KARNA HO TO (48 sabko nahi)
-----------------------------------------------------
1. Tournament rule pehle se announce karo: jis player par
   report aayegi, uska phone check compulsory hai. Mana
   kiya ya der ki to disqualify, prize nahi milega.
2. Report aate hi player ko lobby me roko, prize hold karo.
   5 minute ke andar live screen-share par script chalwao.
   Jitni der doge, utna delete karne ka time milega.
3. Player panel delete kar bhi de to forensic section
   (section 9) ye nishaan dhoondhega:
   - Uninstall hue app ka bacha hua record
   - Android/data me bache hue folder (haal me modify hue)
   - Trash me gayi delete ki gayi files
   - Recent apps screen aur system log me khule apps
   - Battery stats me app usage ke nishaan
4. Sirf suspect + top 3 winner check karo. Beech beech me
   2-3 random player bhi check kar lo, darr bana rahega.

PHONE BADALNE WALI CHAAL (join saaf phone se, match rooted se)
--------------------------------------------------------------
Player registration/joining bina root wale phone se karke
match rooted phone se khel sakta hai. Iska ilaaj device
binding hai:
1. Registration par game UID + phone model + Android ID
   note karo (script report me teeno aate hain).
2. Match se pehle random code do, player usi phone se
   script chalaye. Report ki Android ID registration wali
   se match honi chahiye.
3. Match ke turant baad naye code se phir report lo.
   Android ID ya model badla = phone badla = disqualify.
4. Suspect check me live screen-share bina kaate chalao:
   pehle game khol kar UID dikhaye, phir usi share me
   Termux khol kar script chalaye. Ek hi session me dono
   dikha matlab check usi phone ka hai jis par game hai.
