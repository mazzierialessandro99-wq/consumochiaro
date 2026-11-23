# TV Pulizia - alleggerisce Android TV / Google TV via ADB (Windows).
# Avvio: tasto destro su "avvia-windows.bat" > Apri, oppure:
#   powershell -ExecutionPolicy Bypass -File tv-pulizia.ps1
# Tutto è reversibile (pm uninstall --user 0) dal menu "Ripristina tutto".

Set-Location $PSScriptRoot
$LogRimosse = "rimosse.txt"
$LogDisattivate = "launcher-disattivati.txt"
$Projectivy = "com.spocky.projengmenu"
$LauncherGoogle = @("com.google.android.apps.tv.launcherx", "com.google.android.tungsten.setupwraith",
                    "com.google.android.tvlauncher", "com.google.android.leanbacklauncher")
$Anim = @("window_animation_scale", "transition_animation_scale", "animator_duration_scale")

# Usa adb.exe accanto allo script se presente (cartella platform-tools estratta qui)
$Adb = "adb"
if (Test-Path "$PSScriptRoot\platform-tools\adb.exe") { $Adb = "$PSScriptRoot\platform-tools\adb.exe" }
elseif (Test-Path "$PSScriptRoot\adb.exe") { $Adb = "$PSScriptRoot\adb.exe" }

function Ok($t)  { Write-Host $t -ForegroundColor Green }
function Err($t) { Write-Host $t -ForegroundColor Red }
function Inf($t) { Write-Host $t -ForegroundColor Cyan }
function Tv { (& $Adb shell @args 2>&1 | Out-String).Trim() }
function Conferma($t) { (Read-Host "$t [s/N]") -match '^[sSyY]$' }
function Collegato { ((& $Adb get-state 2>$null) -join '') -match 'device' }
function Installata($p) { (Tv pm list packages $p) -split "`r?`n" | Where-Object { $_.Trim() -eq "package:$p" } }

function Leggi-Lista($f) {
    if (-not (Test-Path $f)) { return @() }
    Get-Content $f | ForEach-Object {
        $n = ($_ -replace '#.*', '').Trim()
        if ($n) { [pscustomobject]@{ Pkg = $n; Desc = (($_ -split '#', 2)[1] + '').Trim() } }
    }
}

function Info-Tv {
    Inf ("Modello: " + (Tv getprop ro.product.manufacturer) + " " + (Tv getprop ro.product.model))
    Inf ("Android: " + (Tv getprop ro.build.version.release))
}

function Collega {
    if (Collegato) { Ok "TV già collegata."; return }
    Write-Host "Sulla TV: Impostazioni > Sistema > Info > premi 7 volte 'Build Android TV OS'"
    Write-Host "poi Impostazioni > Sistema > Opzioni sviluppatore > attiva 'Debug USB' / 'Debug ADB'."
    Write-Host "L'indirizzo IP è in Impostazioni > Rete e Internet > (la tua rete)."
    $ip = Read-Host "IP della TV (es. 192.168.1.50)"
    if (-not $ip) { return }
    & $Adb connect "${ip}:5555"
    Write-Host "Se sulla TV compare 'Consentire debug USB?', scegli 'Consenti sempre'."
    for ($i = 0; $i -lt 15 -and -not (Collegato); $i++) { Start-Sleep 2 }
    if (Collegato) { Ok "Collegata."; Info-Tv } else { Err "Collegamento non riuscito: controlla IP e conferma sulla TV." }
}

function Backup {
    $f = "backup-app-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".txt"
    (Tv pm list packages) -split "`r?`n" | ForEach-Object { $_ -replace '^package:', '' } | Sort-Object | Set-Content $f
    Ok "Elenco app salvato in $f"
}

function Togli($p, $d) {
    if (-not (Installata $p)) { Write-Host "  - $p non presente, salto"; return }
    $out = Tv pm uninstall -k --user 0 $p
    if ($out -match 'Success') {
        Ok "  ✓ tolta: $(if ($d) { $d } else { $p })"
        if (-not ((Test-Path $LogRimosse) -and (Select-String -Path $LogRimosse -SimpleMatch -Pattern $p -Quiet))) {
            Add-Content $LogRimosse $p
        }
    } else { Err "  ✗ ${p}: $out" }
}

function Pulizia-Lista($f, [bool]$chiedi) {
    foreach ($e in Leggi-Lista $f) {
        if (-not (Installata $e.Pkg)) { continue }
        if ($chiedi -and -not (Conferma "Togliere $($e.Desc) ($($e.Pkg))?")) { continue }
        Togli $e.Pkg $e.Desc
    }
}

function Pulizia-Sicura {
    Write-Host "Verranno tolte queste app (se presenti):"
    Leggi-Lista "app-sicure.txt" | ForEach-Object { Write-Host "  • $($_.Desc)" }
    if (-not (Conferma "Procedo?")) { return }
    Backup
    Pulizia-Lista "app-sicure.txt" $false
    Pulizia-Lista "app-extra.txt" $false
}

function Velocita {
    $s = Read-Host "Animazioni: 1) veloci (0.5x, consigliato)  2) spente  3) normali"
    $v = switch ($s) { "2" { "0" } "3" { "1" } default { "0.5" } }
    foreach ($k in $Anim) { Tv settings put global $k $v | Out-Null }
    Ok "Animazioni impostate a ${v}x."
}

function Gaming {
    Tv settings put global hdmi_control_enabled 1 | Out-Null
    Tv settings put global hdmi_control_auto_wakeup_enabled 1 | Out-Null
    Tv settings put global hdmi_control_auto_device_off_enabled 1 | Out-Null
    Ok "HDMI-CEC attivo: accendendo la console la TV si accende e passa all'ingresso giusto."
    Write-Host "Ora segui GUIDA-GAMING.md per Modalità Gioco, ALLM, VRR e HDR:"
    Write-Host "quelle impostazioni stanno nel menu immagine della TV e non si toccano via ADB."
}

function Elenca {
    $s = Read-Host "1) Solo app installate da te/produttore   2) Tutte (anche di sistema)"
    $arg = if ($s -eq "2") { @() } else { @("-3") }
    (Tv pm list packages @arg) -split "`r?`n" | ForEach-Object { $_ -replace '^package:', '' } | Sort-Object | Out-Host -Paging
}

function Cambia-Launcher {
    if (-not (Installata $Projectivy)) {
        Err "Installa prima 'Projectivy Launcher' dal Play Store della TV, aprilo una volta"
        Write-Host "e attiva 'Sostituisci launcher corrente' nelle sue impostazioni (Generali)."
        Write-Host "Spesso basta già questo e non serve disattivare la home di Google."
        return
    }
    Inf "Projectivy è installato."
    Write-Host "Opzione avanzata: disattivare la home di Google (via le pubblicità alla radice)."
    Write-Host "Se qualcosa non va: torna in questo menu e scegli 'Ripristina tutto'."
    if (-not (Conferma "Disattivare la home di Google?")) { return }
    foreach ($p in $LauncherGoogle) {
        if (-not (Installata $p)) { continue }
        if ((Tv pm disable-user --user 0 $p) -match 'disabled') { Ok "  ✓ disattivato $p"; Add-Content $LogDisattivate $p }
    }
    Tv am start -a android.intent.action.MAIN -c android.intent.category.HOME | Out-Null
    Ok "Fatto. Premi HOME sul telecomando: se chiede, scegli Projectivy -> 'Sempre'."
}

function Ripristina {
    if (-not (Conferma "Ripristinare tutte le app tolte e le animazioni normali?")) { return }
    if (Test-Path $LogDisattivate) {
        Get-Content $LogDisattivate | Where-Object { $_ } | ForEach-Object { Tv pm enable $_ | Out-Null; Ok "  ✓ riattivato $_" }
        Remove-Item $LogDisattivate
    }
    if (Test-Path $LogRimosse) {
        Get-Content $LogRimosse | Where-Object { $_ } | ForEach-Object { Tv cmd package install-existing $_ | Out-Null; Ok "  ✓ ripristinata $_" }
        Remove-Item $LogRimosse
    }
    foreach ($k in $Anim) { Tv settings put global $k 1 | Out-Null }
    Ok "Ripristino completato."
}

# ---------- menu ----------
if (-not (Get-Command $Adb -ErrorAction SilentlyContinue)) {
    Err "ADB non trovato."
    Write-Host "Scarica 'SDK Platform-Tools for Windows' da developer.android.com/tools/releases/platform-tools"
    Write-Host "ed estrai la cartella 'platform-tools' qui, accanto a questo script."
    Read-Host "Premi Invio per uscire"; exit 1
}

while ($true) {
    Write-Host ""
    Inf "===== TV Pulizia ====="
    if (Collegato) { Info-Tv } else { Err "TV non collegata" }
    Write-Host @"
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
"@
    $sc = Read-Host "Scelta"
    if ($sc -match '^[2-9]$' -and -not (Collegato)) { Err "Prima collega la TV (1)."; continue }
    switch ($sc) {
        "1" { Collega } "2" { Pulizia-Sicura } "3" { Backup; Pulizia-Lista "app-opzionali.txt" $true }
        "4" { Velocita } "5" { Gaming } "6" { Elenca } "7" { Cambia-Launcher } "8" { Backup }
        "9" { Ripristina } "0" { exit 0 } default { Write-Host "Scelta non valida" }
    }
}
