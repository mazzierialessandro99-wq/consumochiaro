# TV Pulizia: Android TV / Google TV più leggera e pronta per la console

Kit da usare dal PC: si collega alla TV via Wi-Fi (ADB) e:

- **toglie le app inutili e le pubblicità** nella home (in modo reversibile)
- **rende l'interfaccia più veloce** (animazioni dimezzate o spente)
- **sostituisce la home di Google** con una home pulita e senza pubblicità (Projectivy Launcher)
- **prepara la TV per la console** (HDMI-CEC) + guida per Modalità Gioco, ALLM, VRR e HDR

Cosa **resta**: Play Store, Assistente vocale, Chromecast integrato, telecomando dal telefono,
ingressi HDMI, Netflix/YouTube/Prime ecc. (le app di streaming le togli solo se lo scegli tu).

> Il sistema operativo della TV non viene sostituito: sulle TV Android non si può fare in modo sicuro
> senza rischiare di bloccarla. Si ottiene lo stesso risultato pratico (sistema snello + home pulita)
> senza perdere la garanzia. **Tutto si annulla** dal menu "Ripristina tutto" o con un ripristino di fabbrica.

---

## 1. Prepara la TV (una volta sola)

1. **Impostazioni > Sistema > Info** → premi **7 volte** su *Build sistema operativo Android TV*
   finché compare "Ora sei uno sviluppatore".
2. **Impostazioni > Sistema > Opzioni sviluppatore** → attiva **Debug USB** (e *Debug ADB in rete* se c'è).
3. Annota l'**indirizzo IP**: *Impostazioni > Rete e Internet > (la tua rete)* oppure *Info > Stato*
   (quello del tipo `192.168.x.x`).

## 2. Avvia lo script dal PC (stessa rete Wi-Fi della TV)

**Windows**
1. Scarica *SDK Platform-Tools for Windows* da
   <https://developer.android.com/tools/releases/platform-tools> ed estrai la cartella
   `platform-tools` **dentro questa cartella** (`tv-pulizia/platform-tools/`).
2. Doppio clic su **`avvia-windows.bat`**.

**macOS / Linux**
```bash
brew install android-platform-tools     # macOS  (Linux: sudo apt install adb)
./tv-pulizia.sh
```

## 3. Ordine consigliato nel menu

| # | Voce | Cosa fa |
|---|------|---------|
| 1 | Collega la TV | Inserisci l'IP; sulla TV scegli **"Consenti sempre"** |
| 2 | Pulizia consigliata | Toglie le app in `app-sicure.txt` (pubblicità, salvaschermi, tutorial…) |
| 3 | App opzionali | Chiede una per una (Prime, Disney+, Google TV app…) |
| 4 | Interfaccia più veloce | Animazioni 0.5x: la TV sembra subito più reattiva |
| 5 | Ottimizza per console | HDMI-CEC: accendi la console → la TV si accende sull'ingresso giusto |
| 7 | Home pulita | Vedi sotto |
| 9 | Ripristina tutto | Rimette ogni app tolta e le animazioni normali |

Ogni pulizia salva prima un `backup-app-….txt` con l'elenco completo delle app.

### Home pulita (consigliata)
1. Sulla TV installa **Projectivy Launcher** dal Play Store (gratuito, senza pubblicità).
2. Aprilo → *Impostazioni > Generali* → attiva **"Sostituisci launcher corrente"**
   (Override current launcher) e dai il permesso richiesto.
3. Mettici solo le app che usi + una riga con gli **ingressi HDMI** (la console a un clic).
4. Solo se la home di Google ricompare ancora: voce **7** del menu per disattivarla.

### App del produttore
Le app del produttore (TCL, Hisense, Xiaomi, Philips, Sony…) cambiano da modello a modello.
Usa la voce **6** per vederle, poi copia in `app-extra.txt` quelle che non vuoi:
verranno tolte insieme alla pulizia consigliata. Nel dubbio non toccare app con
`tv`, `input`, `hdmi`, `settings`, `remote`, `bluetooth`, `update` nel nome.

### Altre impostazioni senza script
- *Impostazioni > Account e accesso > (account) >* **Modalità solo app** (Google TV): niente consigli e pubblicità.
- *Impostazioni > App > Accesso speciale > ...*: disattiva l'avvio automatico delle app che non usi.
- Riavvia la TV dopo la pulizia.
- A fine lavoro puoi **disattivare Debug USB** dalle Opzioni sviluppatore.

Per la console: **[GUIDA-GAMING.md](GUIDA-GAMING.md)**.
