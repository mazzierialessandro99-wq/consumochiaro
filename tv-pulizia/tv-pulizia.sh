#!/usr/bin/env bash
# TV Pulizia - alleggerisce Android TV / Google TV via ADB (Linux / macOS).
# Tutto è reversibile: le app vengono tolte solo per l'utente (pm uninstall --user 0)
# e si ripristinano dal menu, oppure con un ripristino di fabbrica.

set -u
cd "$(dirname "$0")"

LOG_RIMOSSE="rimosse.txt"
LOG_DISATTIVATE="launcher-disattivati.txt"
PROJECTIVY="com.spocky.projengmenu"
LAUNCHER_GOOGLE=(com.google.android.apps.tv.launcherx com.google.android.tungsten.setupwraith
                 com.google.android.tvlauncher com.google.android.leanbacklauncher)

# ---------- utilità ----------
c_ok()  { printf '\033[32m%s\033[0m\n' "$*"; }
c_err() { printf '\033[31m%s\033[0m\n' "$*"; }
c_inf() { printf '\033[36m%s\033[0m\n' "$*"; }
sh_tv() { adb shell "$@" 2>&1 | tr -d '\r'; }
conferma() { read -r -p "$1 [s/N] " r; [[ "$r" =~ ^[sSyY]$ ]]; }

installata() { adb shell pm list packages "$1" 2>/dev/null | tr -d '\r' | grep -qx "package:$1"; }

leggi_lista() { # stampa i nomi pacchetto di un file lista, ignorando commenti
    [ -f "$1" ] || return 0
    sed -e 's/#.*//' -e 's/[[:space:]]//g' "$1" | grep -v '^$'
}
descrizione() { grep -E "^$2[[:space:]]" "$1" | sed -n 's/.*#[[:space:]]*//p'; }

richiedi_adb() {
    command -v adb >/dev/null && return
    c_err "ADB non trovato."
    echo "  macOS:  brew install android-platform-tools"
    echo "  Linux:  sudo apt install adb   (o il gestore pacchetti della tua distro)"
    exit 1
}

collegato() { adb get-state 2>/dev/null | grep -q device; }

collega() {
    if collegato; then c_ok "TV già collegata."; return; fi
    echo "Sulla TV: Impostazioni > Sistema > Info > premi 7 volte 'Build Android TV OS'"
    echo "poi Impostazioni > Sistema > Opzioni sviluppatore > attiva 'Debug USB' / 'Debug ADB'."
    echo "L'indirizzo IP è in Impostazioni > Rete e Internet > (la tua rete)."
    read -r -p "IP della TV (es. 192.168.1.50): " ip
    [ -z "$ip" ] && return
    adb connect "$ip:5555"
    echo "Se sulla TV compare 'Consentire debug USB?', scegli 'Consenti sempre'."
    for _ in $(seq 1 15); do collegato && break; sleep 2; done
    if collegato; then c_ok "Collegata."; info_tv; else c_err "Collegamento non riuscito: controlla IP e conferma sulla TV."; fi
}

info_tv() {
    c_inf "Modello: $(sh_tv getprop ro.product.manufacturer) $(sh_tv getprop ro.product.model)"
    c_inf "Android: $(sh_tv getprop ro.build.version.release)"
}

backup() {
    local f="backup-app-$(date +%Y%m%d-%H%M%S).txt"
    sh_tv pm list packages | sed 's/^package://' | sort > "$f"
    c_ok "Elenco app salvato in $f"
}

togli() { # $1 pacchetto, $2 descrizione
    if ! installata "$1"; then echo "  - $1 non presente, salto"; return; fi
    local out; out=$(sh_tv pm uninstall -k --user 0 "$1")
    if echo "$out" | grep -q Success; then
        c_ok "  ✓ tolta: ${2:-$1}"
        grep -qx "$1" "$LOG_RIMOSSE" 2>/dev/null || echo "$1" >> "$LOG_RIMOSSE"
    else
        c_err "  ✗ $1: $out"
    fi
}

pulizia_lista() { # $1 file, $2 chiedi singolarmente (1/0)
    local pkg desc
    for pkg in $(leggi_lista "$1"); do
        desc=$(descrizione "$1" "$pkg")
        installata "$pkg" || continue
        if [ "$2" = 1 ]; then conferma "Togliere $desc ($pkg)?" || continue; fi
        togli "$pkg" "$desc"
    done
}

pulizia_sicura() {
    echo "Verranno tolte queste app (se presenti):"
    for p in $(leggi_lista app-sicure.txt); do echo "  • $(descrizione app-sicure.txt "$p")"; done
    conferma "Procedo?" || return
    backup
    pulizia_lista app-sicure.txt 0
    pulizia_lista app-extra.txt 0
}

velocita() {
    echo "Animazioni: 1) veloci (0.5x, consigliato)  2) spente  3) normali"
    read -r -p "Scelta: " s
    local v=0.5; case "$s" in 2) v=0;; 3) v=1;; esac
    for k in window_animation_scale transition_animation_scale animator_duration_scale; do
        sh_tv settings put global "$k" "$v" >/dev/null
    done
    c_ok "Animazioni impostate a ${v}x."
}

gaming() {
    sh_tv settings put global hdmi_control_enabled 1 >/dev/null        # HDMI-CEC: console accende la TV
    sh_tv settings put global hdmi_control_auto_wakeup_enabled 1 >/dev/null
    sh_tv settings put global hdmi_control_auto_device_off_enabled 1 >/dev/null
    c_ok "HDMI-CEC attivo: accendendo la console la TV si accende e passa all'ingresso giusto."
    echo "Ora segui GUIDA-GAMING.md per Modalità Gioco, ALLM, VRR e HDR:"
    echo "quelle impostazioni stanno nel menu immagine della TV e non si toccano via ADB."
}

elenca() {
    echo "1) Solo app installate da te/produttore   2) Tutte (anche di sistema)"
    read -r -p "Scelta: " s
    if [ "$s" = 2 ]; then sh_tv pm list packages | sed 's/^package://' | sort
    else sh_tv pm list packages -3 | sed 's/^package://' | sort; fi | ${PAGER:-less}
}

cambia_launcher() {
    if ! installata "$PROJECTIVY"; then
        c_err "Installa prima 'Projectivy Launcher' dal Play Store della TV, aprilo una volta"
        echo "e attiva 'Sostituisci launcher corrente' nelle sue impostazioni (Generali)."
        echo "Spesso basta già questo e non serve disattivare la home di Google."
        return
    fi
    c_inf "Projectivy è installato."
    echo "Opzione avanzata: disattivare la home di Google (via le pubblicità alla radice)."
    echo "Se qualcosa non va: torna in questo menu e scegli 'Ripristina tutto'."
    conferma "Disattivare la home di Google?" || return
    for p in "${LAUNCHER_GOOGLE[@]}"; do
        installata "$p" || continue
        if sh_tv pm disable-user --user 0 "$p" | grep -q disabled; then
            c_ok "  ✓ disattivato $p"; echo "$p" >> "$LOG_DISATTIVATE"
        fi
    done
    sh_tv am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null
    c_ok "Fatto. Premi HOME sul telecomando: se chiede, scegli Projectivy -> 'Sempre'."
}

ripristina() {
    conferma "Ripristinare tutte le app tolte e le animazioni normali?" || return
    if [ -f "$LOG_DISATTIVATE" ]; then
        while read -r p; do [ -n "$p" ] && sh_tv pm enable "$p" >/dev/null && c_ok "  ✓ riattivato $p"; done < "$LOG_DISATTIVATE"
        rm -f "$LOG_DISATTIVATE"
    fi
    if [ -f "$LOG_RIMOSSE" ]; then
        while read -r p; do [ -n "$p" ] && sh_tv cmd package install-existing "$p" >/dev/null && c_ok "  ✓ ripristinata $p"; done < "$LOG_RIMOSSE"
        rm -f "$LOG_RIMOSSE"
    fi
    for k in window_animation_scale transition_animation_scale animator_duration_scale; do
        sh_tv settings put global "$k" 1 >/dev/null
    done
    c_ok "Ripristino completato."
}

# ---------- menu ----------
richiedi_adb
while true; do
    echo
    c_inf "===== TV Pulizia ====="
    collegato && info_tv || c_err "TV non collegata"
    cat <<'MENU'
 1) Collega la TV
 2) Pulizia consigliata (sicura)
 3) Pulizia app opzionali (chiede una per una)
 4) Interfaccia più veloce (animazioni)
 5) Ottimizza per console (HDMI-CEC)
 6) Elenca app installate
 7) Home pulita: passa a Projectivy Launcher
 8) Salva elenco app (backup)
 9) Ripristina tutto
 0) Esci
MENU
    read -r -p "Scelta: " sc
    if [[ "$sc" =~ ^[2-9]$ ]] && ! collegato; then c_err "Prima collega la TV (1)."; continue; fi
    case "$sc" in
        1) collega;; 2) pulizia_sicura;; 3) backup; pulizia_lista app-opzionali.txt 1;;
        4) velocita;; 5) gaming;; 6) elenca;; 7) cambia_launcher;; 8) backup;;
        9) ripristina;; 0) exit 0;; *) echo "Scelta non valida";;
    esac
done
