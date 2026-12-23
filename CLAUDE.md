# Pravidla pro práci na Želvím sudoku (repozitář je VEŘEJNÝ)

Odpovídej česky. Uživatel není programátor: kroky na GitHubu mu dávej po jednom a čekej na „hotovo“.

- **Žádné osobní údaje** v repozitáři (je veřejný): žádná skutečná jména uživatelů, věk, rodinné vztahy. V ukázkách a testech
  používej obecná jména (Jana, Rozárka). Podpisový klíč, heslo, tokeny ani párovací kód sem nikdy nepatří.
- Zdroj je `zelvi-sudoku.html`. **Po každé změně spusť `python3 scripts/build_web.py`** (index.html a sw.js pro web);
  workflow jinak skončí chybou „Neaktuální“. Spouští ho sám hook `.claude/hooks/build.sh` po každé odpovědi.
- Nový český text v aplikaci = nový pár v tabulce `ZS_EN` (anglická verze vzniká nahrazením přesných úseků). Texty
  synchronizace jsou ve slovníku `SYT` (obě jazykové verze přímo v kódu).
- Nová verze APK: zvyš `android/verze.txt` („versionCode versionName“, versionCode vždy o 1 výš). Push do `main` → Actions
  postaví a vydá `v<verze>`. Klíč je v Secrets `ZELVI_KEYSTORE` (base64 .jks, alias `zelvi`) a `ZELVI_KEYSTORE_PASSWORD`.
  Jiný klíč = aktualizace nejde nainstalovat a postup v telefonu by se ztratil.
  Stavba ověřuje certifikát (SHA-256 `886f9648…657ccd`) a otisky nástrojů z npm (`android/pripravit_nastroje.sh`, `android/build.sh`);
  otisky měnit jen po kontrole nové verze nástroje.
- Záloha Androidu na Google je vypnutá (`allowBackup="false"`, uživatel, 22. 12. 2026): přenášela token a na novém telefonu vznikla druhá kopie téhož zařízení. Nezapínat.
- Při změně struktury stavu `S` zvyš `v` a přidej migraci; `migrate1` a `tidy` nemazat (chrání stará data a zálohy).
  Uložený stav i záloha procházejí při načtení kontrolou `cleanRaw`: nové pole s volným textem (jméno apod.) doplň tam jako `own`
  a při zobrazení escapuj, číselné pole jako `num`; jiný text se znaky `<>"` a zpětným apostrofem se zahodí.
- Synchronizace (blok „synchronizace“ v `zelvi-sudoku.html`): počítadla se sčítají přes vlastní příspěvek zařízení
  (`own = stav − součet ostatních`, `SY.dev`), proto se stav `S` a `localStorage['zelvi-sync']` vždy ukládají spolu.
  Nové počítadlo ve statistikách = doplnit `SY_CNT` (a regulární výraz `SY_RE_CNT`), nová množina = `sySets`/`syUnion`,
  nová hodnota „naposledy změněné vyhrává“ = `SY_LW` (nastavení přes `SY_SET`, velikost písma `fs` záměrně ne; výchozí
  hodnota má váhu 0, takže nikdy nepřepíše vyplněnou – `syDef`; u jmen `SY_KEEP` vyplněné vždy přednost před prázdným, i novějším). Formát ve schránce má `v:1`; při nekompatibilní změně ho zvyš.
  Smazat vše a obnova ze zálohy se zapnutou synchronizací ji v tomto zařízení vypnou (dohodnuto 10. 12. 2026, jako Gamgol a
  Moonlight Mart): stará záloha ani smazání nikdy nepřepíše ostatní zařízení.
  Odchod z aplikace = rychlé nahrání (`syLeave` → `syNow(false,true)`: nic nestahuje; když synchronizace zrovna běží, `syAgain`).
- QR párování: knihovna `window.ZSQR` (samostatný `<script>` před překlady, převzatá z MemoChatu), QR = `ZELVI:` + 8 slov velkými
  písmeny, bez tokenu. Kamera v APK přes `WebChromeClient.onPermissionRequest` + oprávnění CAMERA (ptá se až při skenování).
- Nabídka nové verze (jen APK): jednou za 20 h `GET /repos/tvspk/zelvi-sudoku/releases/latest` (bez tokenu), porovná s
  `ZSAndroid.version()`, pruh na domovské obrazovce; `ZSAndroid.open` otevře jen adresy vydání tohoto repozitáře. Tag vydání = `v<versionName>`.
- Testy: `sh testy/spust_testy.sh`; synchronizace `python3 testy/test_synchronizace.py` (napodobený GitHub, ~4 min; spolehlivěji přes http:
  `python3 -m http.server 8799 &` v `testy/` a `ZS_URL=http://127.0.0.1:8799/p.html`, tak běží i na GitHubu), QR `testy/test_qr.py`,
  APK `android/scripts/test_apk.py`. Skutečné API GitHubu z prostředí netestuj.
