# Guida gaming: TV Android + console (PS5, Xbox Series, Switch)

Obiettivo: **input lag minimo**, immagine corretta e TV che si comporta bene con la console.
Queste impostazioni stanno nel menu immagine/ingressi della TV, quindi vanno fatte a mano
(il nome esatto cambia per marca: vedi tabella sotto).

## 1. Cavo e porta HDMI (la cosa più importante)
- Usa la porta HDMI marcata **4K 120Hz / HDMI 2.1 / eARC** (di solito la 3 o la 4).
  Se la TV ha una sola porta 2.1 ed è anche eARC (soundbar), la console ha la precedenza se ti serve 120Hz.
- Usa il **cavo in dotazione** con la console (Ultra High Speed). Cavi vecchi = schermo nero o 60Hz.

## 2. Formato segnale HDMI avanzato
Senza questo la porta lavora "in risparmio" e niente 4K HDR/120Hz:

| Marca | Dove |
|-------|------|
| Sony | Impostazioni > Canali e ingressi > Ingressi esterni > **Formato segnale HDMI** → *Formato avanzato (VRR)* |
| Philips | Impostazioni > Impostazioni generali > Sorgenti di ingresso > **HDMI Ultra HD** → *Ottimale (gioco automatico)* |
| TCL | Impostazioni > Canali e ingressi > Ingressi > **Formato HDMI EDID** → *2.1 / Auto* |
| Hisense | Impostazioni > Sistema > Impostazioni segnale > **Formato HDMI 2.1 / Avanzato** |
| Xiaomi | Impostazioni > Ingressi > **Versione HDMI** → *2.1* |

## 3. Modalità Gioco e ALLM
- **ALLM / Modalità gioco automatica**: ON → la TV passa da sola in Modalità Gioco quando accendi la console.
- In gioco, nel menu Immagine:
  - Modalità immagine: **Gioco**
  - **Movimento fluido / MEMC / Motionflow / Natural Motion / Clear Motion: OFF**
  - **Riduzione rumore / MPEG noise: OFF**
  - Nitidezza: 0 o bassa
  - Contrasto dinamico / ottimizzazione automatica luminosità: OFF (o basso)
- **VRR** (se presente): ON — la PS5 e la Xbox lo usano per eliminare scatti e tearing.
- **Risparmio energetico / sensore luce ambiente**: OFF mentre giochi.

## 4. HDR
- Sulla TV: se c'è **HGIG**, attivalo (in Mappatura toni / HDR Gaming). Altrimenti lascia la mappatura dinamica.
- Poi calibra dalla console: **PS5** Impostazioni > Schermo e video > *Regola HDR*;
  **Xbox** Impostazioni > Generali > TV e opzioni di visualizzazione > *Calibra HDR per i giochi*.

## 5. Impostazioni console
**PS5** – Schermo e video: Uscita video *4K*, *120Hz: automatico*, *VRR: automatico*,
*ALLM: attivo*, *HDR: attivo quando supportato*, *Gamma RGB: automatico*.
Sistema > HDMI: *Abilita collegamento HDMI* ON (accensione TV insieme alla console).

**Xbox Series** – TV e opzioni di visualizzazione: *4K UHD 120Hz*, Modalità video:
*Consenti modalità a latenza ridotta automatica*, *Consenti frequenza aggiornamento variabile*,
*Consenti 4K* e *HDR10*. Dispositivi e collegamenti > *HDMI-CEC* ON.

**Switch** – Impostazioni > TV: *Risoluzione automatica*, *Intervallo RGB: automatico*,
*Sincronizza accensione TV* ON.

## 6. Accesso rapido
- Con la voce **5** dello script l'HDMI-CEC è attivo: accendi la console e la TV va da sola sull'ingresso giusto.
- In Projectivy aggiungi l'**ingresso HDMI della console** nella prima riga: un clic dalla home.
- Rinomina l'ingresso (es. "PS5") da *Ingressi* nella TV.

## Problemi comuni
| Sintomo | Soluzione |
|---------|-----------|
| Schermo nero / lampeggia a 120Hz | Cavo originale, porta HDMI 2.1, formato avanzato ON |
| Input lag alto | Modalità Gioco attiva? Movimento fluido OFF? |
| Colori slavati | Gamma RGB console e TV entrambi su *Automatico* |
| La TV non si accende con la console | HDMI-CEC ON sia sulla TV (script voce 5) sia sulla console |
