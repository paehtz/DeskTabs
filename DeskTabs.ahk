#Requires AutoHotkey v2.0
#SingleInstance Off      ; selbst geregelt: /cmd reicht Befehle weiter, sonst ersetzt ein Start die laufende Leiste
;@Ahk2Exe-SetMainIcon DeskTabs.ico
;@Ahk2Exe-SetName DeskTabs
;@Ahk2Exe-SetDescription DeskTabs - clickable taskbar buttons for Windows 11 virtual desktops
;@Ahk2Exe-SetCopyright Henning Pähtz (GPL-3.0-or-later)
;@Ahk2Exe-SetVersion 1.1.27.0
; ============================================================================
;  DeskTabs  —  klickbare Buttons fuer virtuelle Desktops (Win 11)
;  Von Henning Pähtz (paehtz.de), baut auf Ciantic/VirtualDesktopAccessor.dll
;  Lizenz: GNU GPL v3 oder spaeter, mit Zusatzbedingungen nach Abschnitt 7
;  (Namensnennung, siehe NOTICE). Bis Version 1.1.8 MIT.
;  Stand: 2026-06-04
; ----------------------------------------------------------------------------
;  - Liest Desktop-Namen LIVE aus Windows (in Windows benannt, nichts doppelt)
;  - Aktiver Desktop wird hervorgehoben
;  - Linksklick auf einen Button  -> dorthin wechseln
;  - Mausrad ueber der Leiste     -> vor/zurueck blaettern
;  - Ziehen am Griff (links)      -> Leiste verschieben (Position wird gemerkt)
;  - Liegt auf allen Desktops (an alle angepinnt), immer sichtbar
; ============================================================================

; ------------------------------ Programm ------------------------------------
; Versionsnummer: bei jedem Release zusammen mit ;@Ahk2Exe-SetVersion oben anheben.
global APP_VERSION := "1.1.27"
global APP_URL      := "https://github.com/paehtz/DeskTabs"
global APP_DOCS_URL := Map("en", APP_URL "#readme", "de", APP_URL "/blob/main/README.de.md")  ; spaeter: paehtz.de/desktabs
global APP_CHANGELOG_URL := APP_URL "/releases"
global APP_AUTHOR   := "Henning Pähtz"
global APP_AUTHOR_URL := "https://www.paehtz.de"
global APP_MAIL     := "henning@paehtz.de"
global APP_API_LATEST := "https://api.github.com/repos/paehtz/DeskTabs/releases/latest"
global gUpdateTag := ""      ; neuere Version laut GitHub ("v1.2.0"), leer = keine bekannt
global gAbout := ""          ; offenes "Ueber"-Fenster (Gui) oder ""

; ---------------------------- Konfiguration ---------------------------------
global CONF := Map(
    "DllPath",        A_ScriptDir "\VirtualDesktopAccessor.dll",
    "IniPath",        A_ScriptDir "\settings.ini",
    "FontName",       "Segoe UI",
    "FontSizePt",     10,
    "PadX",           18,      ; Innenabstand links/rechts im Tab (px @100%), Minimum bei wenig Platz
    "PadXMax",        24,      ; ... und so viel, solange die Leiste ins Platzbudget passt (MaxBarWidthPct)
    "Gap",            4,       ; Abstand zwischen den Tabs (px @100%), wie zwischen Taskleisten-Buttons
    "GripW",          16,      ; Breite des Ziehgriffs (px @100%)
    "SwitchMethod",   "dll",   ; "dll"    = Direktsprung per GoToDesktopNumber (Standard, ohne Zwischen-Desktops)
                               ; "native" = Strg+Win+Pfeil nachbilden, Desktop fuer Desktop (Fallback; Menue "Direkt springen")
    "ColDivider",     0xCFCFCF, ; Trennstrich-Farbe (sanft, Material)
    "DividerInsetY",  9,       ; vertikaler Abstand des Trennstrichs oben/unten (px @100%)
    "OffsetX",        10,      ; Abstand vom linken Bildschirmrand (px @100%)
    "SnapToTaskbar",  1,       ; 1 = beim Ziehen vertikal auf die Taskleiste einrasten (X bleibt frei)
    "SnapDistance",   40,      ; zusaetzl. Fang-Abstand (px @100%) ueber der Taskleiste; auf der Taskleiste haelt es ohnehin (Ueberlappung)
    "ThemeMode",      "auto",  ; "auto" = Windows-Theme folgen (Taskleisten-Helligkeit), "light", "dark"
    ; Farben (werden beim Start je nach Theme aus THEME_LIGHT/THEME_DARK ueberschrieben).
    ; Die Werte hier sind der HELLE Standard und dienen als Fallback.
    "ColBarBg",       0xE9E9E9, ; Leisten-Hintergrund (passt an helle Taskleiste)
    "ColInactiveBg",  0xE9E9E9, ; inaktive Buttons: blenden mit der Leiste
    "ColInactiveTx",  0x1F1F1F, ; dunkler Text
    "ColActiveBg",    0x0078D4, ; aktiver Button: Windows-Akzentfarbe
    "ColActiveTx",    0xFFFFFF, ; weisser Text auf Akzent
    "ColGripBg",      0xE9E9E9,
    "ColGripTx",      0x909090,
    "WheelSwitch",    1,       ; 1 = Mausrad blaettert Desktops, 0 = aus
    "ShowIndex",      0,       ; 1 = Nummer vor dem Namen ("3 · Acme Bakery")
    "ColorCoding",    1,       ; 1 = farbiger Akzentbalken pro Desktop unten am Button
    "AccentBarH",     3,       ; Hoehe des Farbbalkens (px @100%)
    "TabShape",       "tabs",  ; Form: "tabs" = freistehende Tabs | "register" = aktiver Tab haengt an einer farbigen Kante ueber die ganze Taskleiste
    "ActiveStyle",    "desktop", ; aktiver Tab: "desktop" = eigene Desktop-Farbe, getoent | "accent" = Windows-Akzentfarbe, getoent | "solid" = kraeftig gefuellt
    "TintL",          86,      ; Helligkeit (%) des getoenten aktiven Tabs - Farbton bleibt, nur heller (je Theme ueberschrieben)
    "TintS",          100,     ; Anteil (%) der Original-Saettigung im getoenten Tab
    "CornerRadius",   4,       ; Eckenradius der Tabs (px @100%), wie Windows-11-Taskleisten-Buttons
    "TabMargin",      4,       ; Abstand der Tabs zum oberen/unteren Rand der Leiste (px @100%)
    "ShowDividers",   0,       ; 1 = duenne Trennstriche zwischen den Tabs
    "ShowIcons",      1,       ; 1 = Symbole aus settings.ini [Icons] im Tab zeigen
    "DefaultIcons",   1,       ; Desktops ohne eigenes Symbol: 1 = eines aus einem Vorschlagssatz, 2 = ihre Nummer, 0 = keins
                               ;     (nur Anzeige, nichts wird in die Datei geschrieben; "Symbol entfernen" hebt es auf)
    "NumberBadge",    "auto",  ; kleine Nummer oben links am Symbol: "auto" = wenn die Tastenkuerzel an sind | "on" | "off"
    "IconSize",       18,      ; Kantenlaenge des Symbols neben dem Text (px @100%)
    "IconOnlySize",   24,      ; Kantenlaenge in der Stufe "nur Symbol" (px @100%), wie die Taskleisten-Symbole
    "IconGap",        7,       ; Abstand zwischen Symbol und Text (px @100%)
    "IconFont",       "Segoe Fluent Icons",  ; Symbolschrift von Windows 11 (Fallback: Segoe MDL2 Assets)
    "ColHoverBg",     0xFFFFFF, ; Hover-Farbe: wird mit HoverPct ueber den Leistengrund gelegt (Windows hellt auf)
    "ColHoverTx",     0x1F1F1F,
    "HoverPct",      58,      ; Deckkraft (%) der Hover-Aufhellung; je Theme ueberschrieben
    "GradientPct",   14,      ; Staerke des senkrechten Verlaufs in gefuellten Tabs (0 = flach), wie bei Fluent-Buttons
    "ActiveShadow",  1,       ; 1 = harter Schatten unter dem aktiven Tab: er wirkt leicht abgehoben (Menue: Aktiver Desktop)
    "ActiveBold",    0,       ; 1 = Beschriftung des aktiven Desktops fett (im Ansicht-Menue schaltbar)
    "ActiveBarBoost", 2,      ; um so viele px waechst der Farbbalken des aktiven Desktops (px @100%)
    "AutoHideFullscreen", 1,   ; 1 = Leiste ausblenden, wenn Vollbild-App im Vordergrund
    "ClickActiveTaskView", 0,  ; 1 = Klick auf aktiven Desktop oeffnet Task-Ansicht (Win+Tab); aus: versehentliche Klicks nervten
    "Palette",        [0xE5471D, 0x2E7D32, 0x1565C0, 0x6A1B9A, 0xEF6C00, 0x00838F, 0xC2185B, 0x558B2F],
    "MaxNameLen",     22,      ; Stufe "full": Namen laenger als das werden gekuerzt
    "CompactMode",    "auto",  ; "auto" = Stufe nach Platz waehlen | "full" | "short" | "icon" (fest)
    "MaxBarWidthPct", 40,      ; auto: max. Anteil der Taskleistenbreite, bevor eine Stufe runtergeschaltet wird
    "ShortNameLen",   8,       ; Stufe "short": Namen laenger als das werden gekuerzt
    "TimeLog",        1,       ; 1 = Aufenthaltszeit pro Desktop als CSV protokollieren (timelog\desktop-log_YYYY-MM.csv)
    "TimeLogMinSec",  5,       ; kuerzere Aufenthalte (Durchfahrten) nicht eintragen, Zeit zaehlt zum Ziel-Desktop
    "TimeLogIdleMin", 5,       ; nach so vielen Minuten ohne Eingabe gilt "Pause": Segment wird geschlossen
    "CallHotkey",     "^#t",   ; Gespraech auf dem aktuellen Desktop starten/beenden ("" = kein Kuerzel)
    "Language",       "auto",  ; "auto" = Windows-Anzeigesprache | "de" | "en" | Code einer lang\xx.ini
    "UpdateCheck",    1,       ; 1 = einmal taeglich bei GitHub nach einer neueren Version fragen (nur Versionsnummer, keine Daten)
    "Hotkeys",        0,       ; 1 = Tastenkuerzel fuer den Direktsprung (Ziffernreihe UND Ziffernblock)
    "DragToTab",      1,       ; 1 = Fenster an der Titelleiste auf einen Tab ziehen schickt es auf diesen Desktop
    "RestoreZOrder",  1,       ; 1 = je Desktop merken, welche Fenster vorne lagen, und das beim Zurueckkommen wiederherstellen
    "AttentionDot",   1,       ; 1 = Punkt am Tab, wenn ein Programm auf einem anderen Desktop blinkt
    "QuietFlash",     1,       ; 1 = dessen Blinken beenden, damit es nicht in der Taskleiste dieses Desktops auftaucht
    "SwitchAlert",    1,       ; 1 = Desktop-Wechsel durch andere Programme melden (Tab blinkt, Rahmen bleibt)
    "ClaudeCode",     0,       ; 1 = Claude-Code-Funktionen (Chat-Fenster am Projektkuerzel, gleich breit verteilen, /cmd)
    "DockStart",      1,       ; 1 = Leiste dockt links vom Start-Knopf an (zentrierte Taskleiste), mit Trennstrich
    "ShowFix",        1,       ; 1 = neue Fenster, die Windows nicht ausblendet, einmal hierher und zurueck schieben
    "WinFinder",      1,       ; 1 = Strg+Alt+Ziffernblock-Plus oeffnet die Fenstersuche
    "ClaudeF5Ask",    1,       ; 1 = F5 in einem Claude-Fenster erst nach Rueckfrage (laedt sonst die ganze App neu)
    "ClaudePaneIcons", 1,      ; 1 = Artefakt-, Browser- und Dokumentfenster der Claude-App mit eigenem Taskleisten-Symbol
    "ChatStarter",    1,       ; 1 = Strg+Alt+Ziffernblock 0 oeffnet die Chat-Suche (nur mit Claude-App-Funktionen)
    "SnapKeys",       1,       ; 1 = Strg+Alt+Ziffernblock legt das aktive Fenster in einen Bereich (Stufen: [Snap] in settings.ini)
    "SnapDrag",       1,       ; 1 = Fenster mit Strg+Alt ziehen zeigt den Zielbereich und legt es dort ab (Drag'n'Go)
    "CalmSwitch",     0,       ; 1 = Strg+Win+Pfeil wechselt ueber DeskTabs, ohne die Schiebe-Animation von Windows
    "Snow",           1,       ; Schnee beim Klick auf einen Tab: 1 = automatisch (1. Advent bis 26.12.), 2 = immer, 0 = nie
    "HotkeyMod",      "^#"     ; Modifikator: "^#" Strg+Win | "^!" Strg+Alt | "#!" Win+Alt | "^+" Strg+Umschalt
)

; ---- Theme-Farbsaetze (werden je nach Windows-Theme in CONF uebernommen) ----
; Die Palette (Farbbalken pro Desktop) bleibt fuer beide Themes gleich.
global THEME_LIGHT := Map(
    "ColBarBg",      0xE9E9E9,
    "ColInactiveBg", 0xE9E9E9,
    "ColInactiveTx", 0x1F1F1F,
    "ColActiveBg",   0x0078D4,
    "ColActiveTx",   0xFFFFFF,
    "ColGripBg",     0xE9E9E9,
    "ColGripTx",     0x909090,
    "TintL",         86,        ; hell: heller Ton in der Desktop-Farbe - der fette Text und der dicke Balken tragen das Erkennen, die Flaeche muss nur stuetzen
    "TintS",         100,
    "ColHoverBg",    0xFFFFFF,   ; hell: Weiss ueber den Grund -> Tab wird heller
    "HoverPct",      58,
    "ColHoverTx",    0x1F1F1F,
    "ColDivider",    0xCFCFCF
)
global THEME_DARK := Map(
    "ColBarBg",      0x202020,   ; dunkle Win-11-Taskleiste
    "ColInactiveBg", 0x202020,
    "ColInactiveTx", 0xE6E6E6,   ; heller Text
    "ColActiveBg",   0x0078D4,   ; Akzentfarbe (liest sich auf dunkel gut)
    "ColActiveTx",   0xFFFFFF,
    "ColGripBg",     0x202020,
    "ColGripTx",     0x808080,
    "TintL",         32,        ; dunkel: derselbe Ton, etwas heller als die Leiste
    "TintS",         78,
    "ColHoverBg",    0xFFFFFF,   ; dunkel: wenig Weiss -> Tab wird leicht heller
    "HoverPct",      12,
    "ColHoverTx",    0xFFFFFF,
    "ColDivider",    0x3F3F3F
)
global gTheme := ""             ; aktuell angewandtes Theme ("light"/"dark")
global gIniStamp := ""          ; letzte bekannte Aenderungszeit der settings.ini (Live-Reload)
global gSegStart := ""          ; Zeit-Log: Beginn des laufenden Aufenthalts (YYYYMMDDHHMMSS), "" = keins offen
global gSegDesk := -1           ; Zeit-Log: Desktop-Index des laufenden Aufenthalts
global gSegName := ""           ; Zeit-Log: Desktop-Name beim Segmentstart
global gLogPaused := false      ; Zeit-Log: Pause (Bildschirm gesperrt oder laenger inaktiv)
global gSegSrc := "", gSegId := "", gSegAct := ""   ; Zeit-Log: Herkunft, Desktop-GUID, laufender Vorgang (Gespraech)
global gSwitchSrc := ""          ; Herkunft des naechsten eigenen Wechsels (click|key|wheel), fuer das Zeit-Log
global gGap := 0                 ; Zeit-Log: laufende Luecke Map(state, start, info) - idle|locked|suspended|paused
global gWasLocked := false       ; vor dem Ruhezustand gesperrt? (dann nach dem Aufwachen weiter "locked")
global gCall := 0                ; laufendes Gespraech Map(id, name, sub, start, tick), siehe StartCall
global gCallGui := 0, gCallDC := 0, gCallHbm := 0, gCallObm := 0, gCallConfirm := 0, gNoteGui := 0, gNoteHover := 0
global gNoteCtrls := Map()          ; Hwnd -> [Steuerelement, Grundfarbe, Hover-Farbe] der Bubbles
global gToast := 0, gToastDC := 0, gToastHbm := 0, gToastObm := 0, gToastXY := [0, 0, 0, 0]
global gSegSub := ""          ; Zeit-Log: Unterprojekt des laufenden Aufenthalts
global gLogCarry := "", gLogPend := 0   ; Zeit-Log-Filter: mitgenommene Uebergangszeit, wartender Eintrag

; ----------- Fenster verschieben, Aufmerksamkeit, zurueck zum letzten Desktop ----------

; Das Fenster, an dem der Nutzer gerade arbeitet (nicht die Leiste, nicht Taskleiste/Desktop)
WorkWindow() {
    global MyGui
    hwnd := DllCall("GetForegroundWindow", "Ptr")
    if (!hwnd || (MyGui && hwnd = MyGui.Hwnd))
        return 0
    cls := ""
    try cls := WinGetClass("ahk_id " hwnd)
    if (cls = "" || InStr(",Shell_TrayWnd,Shell_SecondaryTrayWnd,Progman,WorkerW,#32768,", "," cls ","))
        return 0
    return hwnd
}

; Aktives Fenster (Tastenkuerzel) bzw. ein bestimmtes Fenster (Tab-Menue) auf Desktop idx schicken.
; Man bleibt, wo man ist - das Fenster geht, nicht der Nutzer.
MoveActiveTo(idx, *) => MoveWindowTo(idx, WorkWindow())
; Fenster mitnehmen: erst verschieben (mit Bestaetigungsblinken), dann selbst dorthin
; wechseln und das Fenster wieder nach vorne holen
TakeActiveTo(idx, *) {
    hwnd := WorkWindow()
    if (hwnd)
        MoveWindowTo(idx, hwnd)
    SwitchToDesktop(idx)
    if (hwnd)
        try WinActivate("ahk_id " hwnd)
}
; Windows-Einstellung "auf allen Desktops anzeigen" wird respektiert:
;   nur dieses Fenster auf allen Desktops -> wer es gezielt verschiebt, will es dort haben:
;                                             Einstellung aufheben, verschieben, offen sagen
;   die ganze App auf allen Desktops       -> nichts anfassen (betraefe alle ihre Fenster), nur Hinweis
MoveWindowTo(idx, hwnd, *) {
    if (!hwnd || idx < 0 || idx >= GetDesktopCount() || !WinExist("ahk_id " hwnd))
        return
    pin := PinState(hwnd)
    if (pin = 2) {
        ShowBarTip(idx, T("tip.apppinned", TruncName(ProgName(hwnd), 30)), 5000)
        return
    }
    title := ""
    try title := WinGetTitle("ahk_id " hwnd)
    if (pin = 1)
        VD("UnPinWindow", "Ptr", hwnd)
    VD("MoveWindowToDesktopNumber", "Ptr", hwnd, "Int", idx)
    if (VD("GetWindowDesktopNumber", "Ptr", hwnd, "Int") = idx)
        StartConfirmBlink(idx)                 ; angekommen: Ziel-Tab blinkt zur Bestaetigung
    if (pin = 1 && idx = GetCurrentDesktop())           ; nicht verschoben, nur nicht mehr ueberall
        ShowBarTip(idx, T("tip.unpinned", TruncName(ProgName(hwnd), 30), GetDesktopNameRaw(idx)), 3500)
    else
        ShowBarTip(idx, T(pin = 1 ? "tip.movedunpinned" : "tip.moved", TruncName(title != "" ? title : "?", 40), GetDesktopNameRaw(idx)), 3500)
}

; 2 = die ganze App wird auf allen Desktops angezeigt, 1 = nur dieses Fenster, 0 = normal (ein Desktop)
PinState(hwnd) {
    if (!hwnd)
        return 0
    try if (VD("IsPinnedApp", "Ptr", hwnd, "Int") = 1)
        return 2
    try if (VD("IsPinnedWindow", "Ptr", hwnd, "Int") = 1)
        return 1
    return 0
}
; Fenster auf allen Desktops anzeigen bzw. wieder nur auf dem aktuellen (Griff-Menue, Ziehen auf den Griff)
TogglePinWindow(hwnd, *) {
    if (!hwnd || !WinExist("ahk_id " hwnd) || PinState(hwnd) = 2)
        return
    name := TruncName(ProgName(hwnd), 30)
    if (PinState(hwnd) = 1) {
        VD("UnPinWindow", "Ptr", hwnd)
        ShowBarTip(-2, T("tip.unpinned", name, GetDesktopNameRaw(GetCurrentDesktop())), 3500)
    } else {
        VD("PinWindow", "Ptr", hwnd)
        StartConfirmBlink(-2)                  ; -2 = der Griff
        ShowBarTip(-2, T("tip.pinned", name), 3500)
    }
}
; Tab-Menue: App nicht mehr auf allen Desktops, dieses Fenster landet auf Desktop idx
UnpinAppTo(idx, hwnd, *) {
    if (!hwnd || !WinExist("ahk_id " hwnd))
        return
    VD("UnPinApp", "Ptr", hwnd)
    if (idx != GetCurrentDesktop())
        VD("MoveWindowToDesktopNumber", "Ptr", hwnd, "Int", idx)
    StartConfirmBlink(idx)
    ShowBarTip(idx, T("tip.appunpinnedto", TruncName(ProgName(hwnd), 30), GetDesktopNameRaw(idx)), 3500)
}
; Alle Fenster der App auf allen Desktops (wie "Fenster dieser App auf allen Desktops anzeigen" in Windows)
TogglePinApp(hwnd, *) {
    if (!hwnd || !WinExist("ahk_id " hwnd))
        return
    name := TruncName(ProgName(hwnd), 30)
    if (PinState(hwnd) = 2) {
        VD("UnPinApp", "Ptr", hwnd)
        ShowBarTip(-2, T("tip.appunpinned", name), 3500)
    } else {
        VD("PinApp", "Ptr", hwnd)
        StartConfirmBlink(-2)
        ShowBarTip(-2, T("tip.apppinnednow", name), 3500)
    }
}

; Kurzinfo ueber einem Tab (Slot 3, verschwindet nach ms)
ShowBarTip(num, txt, ms) {
    global MyGui, BTNS, gHidden
    if (!MyGui || gHidden)
        return
    bx := 0, by := 0
    MyGui.GetPos(&bx, &by)
    ix := bx
    for item in BTNS
        if (item["num"] = num)
            ix := bx + item["x"]
    CoordMode("ToolTip", "Screen")
    static hide := () => ToolTip(, , , 3)     ; feste Referenz: neuer Aufruf verlaengert statt alter Timer kappt
    ToolTip(txt, ix, by - px(34), 3)
    SetTimer(hide, -ms)
}

; Blinkt ein Programm auf einem anderen Desktop (so ruft Windows sonst nur in der
; Taskleiste dieses Desktops um Aufmerksamkeit), bekommt dessen Tab einen Punkt.
InitAttentionWatch() {
    global gShellMsg
    gShellMsg := DllCall("RegisterWindowMessage", "Str", "SHELLHOOK", "UInt")
    DllCall("RegisterShellHookWindow", "Ptr", A_ScriptHwnd)
    OnMessage(gShellMsg, OnShellHook)
}
OnShellHook(wParam, lParam, msg, hwnd) {
    global gAttention, gCurrent
    if (!CONF["AttentionDot"] || wParam != 0x8006)      ; HSHELL_FLASH
        return
    global gSelfTick
    if (A_TickCount - gSelfTick < 2000) { ; Blinken direkt nach einem eigenen Wechsel ist Windows'
        return                            ; Fokus-Gerangel (siehe FocusTopWindow), kein echter Ruf
    }
    desk := -1
    try desk := VD("GetWindowDesktopNumber", "Ptr", lParam, "Int")
    if (desk >= 0 && desk != gCurrent) {
        if (!gAttention.Has(desk)) {
            gAttention[desk] := true
            RenderBar()
        }
        ; Ein blinkendes Fenster eines anderen Desktops zeigt Windows auf JEDER Taskleiste;
        ; ein Klick darauf wechselt dorthin. Blinken beenden: Der Ruf bleibt als Punkt am Tab,
        ; die Taskleiste bleibt bei den Fenstern dieses Desktops.
        if (CONF["QuietFlash"]) {
            StopFlash(lParam)
            SetTimer(StopFlash.Bind(lParam), -400)     ; manche Programme setzen kurz danach nach
        }
    }
}
StopFlash(h) {
    fi := Buffer(A_PtrSize = 8 ? 32 : 20, 0)          ; FLASHWINFO
    NumPut("UInt", fi.Size, fi, 0)
    NumPut("Ptr", h, fi, A_PtrSize)
    NumPut("UInt", 0, fi, A_PtrSize * 2)                ; FLASHW_STOP
    try DllCall("FlashWindowEx", "Ptr", fi)
}

; Zurueck zum zuletzt genutzten Desktop (Tastenkuerzel oder Mittelklick auf die Leiste).
; "Genutzt" heisst: laenger als die Durchfahrt-Grenze des Zeit-Logs dort gewesen.
GoBack(*) {
    global gLastDesk
    if (gLastDesk >= 0 && gLastDesk < GetDesktopCount() && gLastDesk != GetCurrentDesktop())
        SwitchToDesktop(gLastDesk)
}
OnMButtonUp(wParam, lParam, msg, hwnd) {
    global MyGui
    if (!MyGui || (hwnd != MyGui.Hwnd && DllCall("GetParent", "Ptr", hwnd, "Ptr") != MyGui.Hwnd))
        return
    GoBack()
    return 0
}

AttentionSig() {
    global gAttention
    s := ""
    for k in gAttention
        s .= k ","
    return s
}

; ------------- Explorer-Neustart ----------------------------------------------
; Startet der Explorer neu (Absturz, Task-Manager), entsteht die Taskleiste neu. Waehrenddessen
; koennen Abfragen an sie (UI Automation beim Andocken) lange blockieren; am 27.11. reagierte
; die Leiste danach nicht mehr. Deshalb: bei "TaskbarCreated" ein paar Sekunden keine Abfragen
; an die Taskleiste, dann Shell-Hook neu anmelden und die Leiste neu aufbauen.
InitExplorerWatch() {
    msg := DllCall("RegisterWindowMessage", "Str", "TaskbarCreated", "UInt")
    OnMessage(msg, OnTaskbarCreated)
}
OnTaskbarCreated(*) {
    global gExplorerTick := A_TickCount
    SetTimer(ExplorerBack, -5000)
    return 0
}
ExplorerQuiet() {
    global gExplorerTick
    return IsSet(gExplorerTick) && A_TickCount - gExplorerTick < 9000
}
ExplorerBack() {
    try DllCall("RegisterShellHookWindow", "Ptr", A_ScriptHwnd)              ; geht beim Neustart verloren
    RebuildAll()
    UpdateStripe()
}
; Hook-Prozesse ("/hook"), deren Claude-Sitzung verschwunden ist, bleiben manchmal eingefroren
; zurueck (Thread "Suspended", kein Code von DeskTabs laeuft). Aelter als 2 Minuten = beenden.
CleanStaleHooks() {
    try {
        for pr in ComObjGet("winmgmts:").ExecQuery("SELECT ProcessId, CommandLine, CreationDate FROM Win32_Process WHERE Name='AutoHotkey64.exe' OR Name='DeskTabs.exe'") {
            cl := ""
            try cl := String(pr.CommandLine)
            if (!InStr(cl, " /hook") || pr.ProcessId = DllCall("GetCurrentProcessId", "UInt"))
                continue
            born := SubStr(pr.CreationDate, 1, 14)                              ; Ortszeit
            if (DateDiff(A_Now, born, "Minutes") >= 2)
                ProcessClose(pr.ProcessId)
        }
    }
}
; ------------- Neue Fenster auf dem richtigen Desktop -------------------------
; Programme, die ihre Fenster selbst auf Desktops verteilen (Chrome beim Wiederherstellen, die
; Claude-App), schieben ein Fenster gleich nach dem Oeffnen auf seinen Desktop. Windows fuehrt es
; dann dort, blendet es aber auf dem aktuellen oft nicht aus: Alle Fenster stehen auf einem Desktop,
; ein Klick auf das Taskleisten-Symbol springt erst hin (Henning 26.11., Chrome). Deshalb wird jedes
; neu erscheinende Hauptfenster kurz danach geprueft und notfalls einmal hierher und zurueck
; geschoben; dann blendet Windows es aus. Nur Ereignisse, kein Dauerabfragen.
InitShowWatch() {
    global gShowCb, gShowHook
    gShowCb := CallbackCreate(ShowEventProc)
    gShowHook := DllCall("SetWinEventHook", "UInt", 0x8002, "UInt", 0x8002     ; EVENT_OBJECT_SHOW
        , "Ptr", 0, "Ptr", gShowCb, "UInt", 0, "UInt", 0, "UInt", 0x0002, "Ptr")   ; ohne eigene Fenster
}
ShowEventProc(hHook, event, hwnd, idObject, idChild, thread, time) {
    global gShowQueue
    if (idObject != 0 || idChild != 0 || !hwnd || !IsSet(CONF))              ; beim Beenden schon frei
        return
    if (!CONF["ShowFix"])                                   ; abschaltbar ([View] ShowFix=0), Gegentest 27.11.
        return
    if (DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr") != hwnd)              ; nur Hauptfenster
        return
    if (ExplorerQuiet())                                    ; Explorer faehrt hoch: nichts anfassen (27.11.)
        return
    if (!IsSet(gShowQueue) || !IsObject(gShowQueue))
        gShowQueue := Map()
    gShowQueue[hwnd] := A_TickCount
    SetTimer(ShowWatchCheck, -600)
}
ShowWatchCheck() {
    global gShowQueue
    if (!IsSet(gShowQueue) || !IsObject(gShowQueue) || !gShowQueue.Count)
        return
    if (ExplorerQuiet())
        return (gShowQueue := Map())
    cur := GetCurrentDesktop(), again := false
    if (cur < 0)
        return
    for h, t in gShowQueue.Clone() {
        if (A_TickCount - t > 4000 || !DllCall("IsWindow", "Ptr", h)) {         ; nach 4 s nicht mehr verfolgen
            gShowQueue.Delete(h)
            continue
        }
        again := true
        if (!DllCall("IsWindowVisible", "Ptr", h) || (WinGetExStyleSafe(h) & 0x80) || DllCall("IsHungAppWindow", "Ptr", h))
            continue
        exe := ""
        try exe := WinGetProcessName("ahk_id " h)
        if (exe = "" || exe = "explorer.exe") {                ; Fenster der Shell nie verschieben: der Aufruf
            gShowQueue.Delete(h)                                ; wartet auf den Explorer, beim Neustart haengt
            continue                                            ; DeskTabs sonst fest (27.11.)
        }
        cl := 0
        DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 14, "UInt*", &cl, "UInt", 4)
        if (cl)
            continue                                                            ; ordentlich ausgeblendet
        d := -1
        try d := VD("GetWindowDesktopNumber", "Ptr", h, "Int")
        if (d < 0 || d = cur || PinState(h))
            continue
        VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", cur)                   ; einmal hierher und zurueck
        VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", d)
        gShowQueue.Delete(h)
    }
    if (again && gShowQueue.Count)
        SetTimer(ShowWatchCheck, -700)                                          ; Programme verschieben oft erst spaeter
}
WinGetExStyleSafe(h) {
    try return WinGetExStyle("ahk_id " h)
    return 0
}
; ------------- Fenster per Titelleiste auf einen Tab ziehen -------------------
; Windows meldet Beginn und Ende jedes Fenster-Ziehens (EVENT_SYSTEM_MOVESIZESTART/END).
; Laesst man das Fenster ueber einem Tab los, wandert es auf diesen Desktop - an seine
; alte Stelle und in seinen alten Zustand (maximiert bleibt maximiert). Man selbst
; bleibt auf dem aktuellen Desktop.
InitDragWatch() {
    global gDragCb, gDragHook
    gDragCb := CallbackCreate(DragEventProc)
    gDragHook := DllCall("SetWinEventHook", "UInt", 0x000A, "UInt", 0x000B     ; MOVESIZESTART .. MOVESIZEEND
        , "Ptr", 0, "Ptr", gDragCb, "UInt", 0, "UInt", 0, "UInt", 0, "Ptr")
}
DragEventProc(hHook, event, hwnd, idObject, idChild, thread, time) {
    global gDragHwnd, gDragPlace, gDragPin, MyGui
    if (!IsSet(CONF) || !IsSet(gOd))                            ; beim Beenden sind die globalen Variablen schon frei
        return
    if (idObject = 0 && CONF["SnapKeys"] && CONF["SnapDrag"])
        SnapDragEvent(event, hwnd)                              ; Drag'n'Go: mit Strg+Alt ziehen
    if (idObject != 0 || !CONF["DragToTab"])
        return
    if (event = 0x000A) {
        if (MyGui && hwnd = MyGui.Hwnd)
            return
        wp := Buffer(44, 0)
        NumPut("UInt", 44, wp)
        DllCall("GetWindowPlacement", "Ptr", hwnd, "Ptr", wp)
        gDragHwnd := hwnd, gDragPlace := wp
        gDragPin := PinState(hwnd)                ; einmal zu Beginn: auf allen Desktops?
        ToolTip(, , , 4)                          ; Namens-Kurzinfo weg, beim Ziehen spricht DragTipTick
        global gHoverTipNum := -1
        SetTimer(DragTipTick, 40)
        return
    }
    ; Ende des Ziehens
    SetTimer(DragTipTick, 0)
    ToolTip(, , , 3)
    global gDragTipNum := -1
    if (hwnd != gDragHwnd || !gDragHwnd)
        return
    gDragHwnd := 0
    for it in BTNS                            ; Hover waehrend des Ziehens war geometrisch gesetzt
        it["hover"] := false
    RenderBar()
    num := DropTarget(DragBarX(), gDragPin)
    if (num = -1)
        return
    DllCall("SetWindowPlacement", "Ptr", hwnd, "Ptr", gDragPlace)   ; zurueck an den alten Platz
    if (num = -2)
        TogglePinWindow(hwnd)                 ; auf den Griff gezogen: auf allen Desktops (bzw. wieder nur hier)
    else
        MoveWindowTo(num, hwnd)
}
; X-Position des Mauszeigers in der Leiste (geometrisch, auch wenn gerade ein Fenster
; daruebergezogen wird), -1 = nicht ueber der Leiste
DragBarX() {
    global MyGui, gHidden
    if (!MyGui || gHidden)
        return -1
    CoordMode("Mouse", "Screen")
    MouseGetPos(&mx, &my)
    wx := 0, wy := 0, ww := 0, wh := 0
    MyGui.GetPos(&wx, &wy, &ww, &wh)
    slack := px(6)                            ; die Leiste ist flach: etwas Spielraum ober- und unterhalb
    if (mx < wx || mx >= wx + ww || my < wy - slack || my >= wy + wh + slack)
        return -1
    return mx - wx
}
; Was passiert beim Loslassen an Position lx? Desktop-Index, -2 = Griff (auf allen Desktops
; anzeigen bzw. wieder nur hier), -1 = nichts. pin = PinState des gezogenen Fensters.
DropTarget(lx, pin) {
    global gLayout
    if (lx < 0 || pin = 2)                    ; ganze App auf allen Desktops: nichts anfassen
        return -1
    if (lx < gLayout["gripW"])
        return -2
    item := ItemAtX(lx)
    if (!item)
        return -1
    ; der eigene Desktop nur, wenn das Fenster auf allen liegt: dann heisst es "nur noch hier"
    return (item["num"] != GetCurrentDesktop() || pin = 1) ? item["num"] : -1
}
; Waehrend des Ziehens: Ziel deutlich markieren und per Kurzinfo sagen, was beim Loslassen passiert.
; Der normale Hover (HoverTick) pausiert dann: er haengt am Fenster unter dem Mauszeiger
; und bliebe beim Ziehen auf dem zuletzt beruehrten Tab stehen. Hier gilt nur die Geometrie.
DragTipTick() {
    global gDragHwnd, gDragTipNum, gDragPin, BTNS
    lx := gDragHwnd ? DragBarX() : -1
    item := (lx >= 0) ? ItemAtX(lx) : 0
    changed := false
    for it in BTNS {
        h := (item && it["num"] = item["num"])
        if (h != it["hover"])
            it["hover"] := h, changed := true
    }
    num := DropTarget(lx, gDragPin)
    ; ganze App auf allen Desktops: nichts markieren, aber sagen, warum
    appTip := (gDragPin = 2 && lx >= 0) ? (item ? item["num"] : -2) : -99
    key := (appTip != -99) ? "a" appTip : num
    if (key = gDragTipNum) {
        if (changed)
            RenderBar()
        return
    }
    gDragTipNum := key
    RenderBar()                               ; Ziel deutlich markieren (siehe RenderBar)
    if (appTip != -99)
        ShowBarTip(appTip, T("tip.apppinned", TruncName(ProgName(gDragHwnd), 30)), 5000)
    else if (num = -1)
        ToolTip(, , , 3)
    else if (num = -2)
        ShowBarTip(-2, gDragPin = 1 ? T("tip.dropunpin", GetDesktopNameRaw(GetCurrentDesktop())) : T("tip.droppin"), 5000)
    else
        ShowBarTip(num, T(gDragPin = 1 ? "tip.dropmoveunpin" : "tip.dropmove", GetDesktopNameRaw(num)), 5000)
}

; Anzeigename eines Programms (Dateibeschreibung der exe, z.B. "Microsoft Word"),
; sonst der Prozessname ohne .exe
ProgName(hwnd) {
    path := "", name := ""
    try path := WinGetProcessPath("ahk_id " hwnd)
    try name := RegExReplace(WinGetProcessName("ahk_id " hwnd), "i)\.exe$")
    if (path != "") {
        size := DllCall("version\GetFileVersionInfoSizeW", "Str", path, "Ptr", 0, "UInt")
        if (size) {
            vi := Buffer(size, 0)
            if DllCall("version\GetFileVersionInfoW", "Str", path, "UInt", 0, "UInt", size, "Ptr", vi) {
                pt := 0, ln := 0
                if DllCall("version\VerQueryValueW", "Ptr", vi, "Str", "\VarFileInfo\Translation", "Ptr*", &pt, "UInt*", &ln) && ln >= 4 {
                    lang := Format("{:04X}{:04X}", NumGet(pt, 0, "UShort"), NumGet(pt, 2, "UShort"))
                    if DllCall("version\VerQueryValueW", "Ptr", vi, "Str", "\StringFileInfo\" lang "\FileDescription", "Ptr*", &pt, "UInt*", &ln) && ln > 1 {
                        d := Trim(StrGet(pt, ln, "UTF-16"))
                        if (d != "")
                            return d
                    }
                }
            }
        }
    }
    return (name != "") ? name : "?"
}

; ---------------- Fensterliste im Tab-Menue ("Fenster hierher holen") --------
; Alle normalen Fenster des aktuellen Desktops, wie sie auch Alt+Tab zeigt.
WindowsOnDesktop(desk) {
    global MyGui
    out := []
    for hwnd in WinGetList() {
        if (MyGui && hwnd = MyGui.Hwnd)
            continue
        try {
            if !(WinGetStyle("ahk_id " hwnd) & 0x10000000)                   ; WS_VISIBLE
                continue
            ex := WinGetExStyle("ahk_id " hwnd)
            if ((ex & 0x80) && !(ex & 0x40000))                                ; Werkzeugfenster ohne APPWINDOW
                continue
            if (DllCall("GetWindow", "Ptr", hwnd, "UInt", 4, "Ptr"))           ; hat Besitzer (Dialog o. ae.)
                continue
            title := WinGetTitle("ahk_id " hwnd)
            if (title = "" || InStr(",Shell_TrayWnd,Shell_SecondaryTrayWnd,Progman,WorkerW,", "," WinGetClass("ahk_id " hwnd) ","))
                continue
            if (VD("GetWindowDesktopNumber", "Ptr", hwnd, "Int") != desk)
                continue
            if (PinState(hwnd))                                                ; ohnehin auf allen Desktops
                continue
            out.Push(Map("hwnd", hwnd, "title", title, "proc", RegExReplace(WinGetProcessName("ahk_id " hwnd), "i)\.exe$")))
        }
        if (out.Length >= 25)
            break
    }
    return out
}

; ------------------------ Fremde Desktop-Wechsel ----------------------------
; Oeffnet man z.B. eine PDF und laeuft der Reader auf einem anderen Desktop, springt
; Windows still dorthin - und die Zeit landet unbemerkt beim falschen Projekt. Wechsel,
; die weder von DeskTabs noch von den Windows-Tastenkuerzeln oder der Task-Ansicht
; kommen, meldet die Leiste: der neue Tab blinkt, danach bleibt ein Rahmen, bis die
; Maus ueber ihn faehrt. Dazu eine kurze Kurzinfo, welches Programm es war.

; Windows-eigene Wechsel per Tastatur mitbekommen (~ = Taste geht normal durch)
InitSwitchWatch() {
    for , key in ["~^#Left", "~^#Right", "~^#d", "~^#F4"]
        try Hotkey(key, MarkKeySwitch)
    try Hotkey("~#Tab", MarkTaskView)
}
MarkKeySwitch(*) {
    global gKeyTick := A_TickCount
}
; Ruhiger Wechsel: Strg+Win+Pfeil links/rechts faengt DeskTabs ab und springt selbst (wie ein
; Klick auf einen Tab), dann schiebt Windows die Bildschirme nicht animiert zur Seite. Sonst
; gehen die Tasten wie gewohnt an Windows durch.
ApplyCalmSwitch() {
    for dir, key in Map(-1, "^#Left", 1, "^#Right") {
        if (CONF["CalmSwitch"]) {
            try Hotkey(key, CalmStep.Bind(dir), "On")
        } else {
            try Hotkey("~" key, MarkKeySwitch, "On")
        }
    }
}
CalmStep(dir, *) {
    t := GetCurrentDesktop() + dir
    if (t >= 0 && t < GetDesktopCount())
        SwitchToDesktop(t, true)
}
MarkTaskView(*) {
    global gTaskViewTick := A_TickCount
}

; Aus UpdateHighlight: war der Wechsel von from nach to "fremd"?
CheckForeignSwitch(from, to) {
    global gSelfTick, gKeyTick, gTaskViewTick, gPrevCount
    cnt := GetDesktopCount()
    countChanged := (gPrevCount && cnt != gPrevCount)   ; Desktop angelegt/entfernt: Windows wechselt selbst
    now := A_TickCount
    if (!CONF["SwitchAlert"] || countChanged
        || now - gSelfTick < 2000 || now - gKeyTick < 2000 || now - gTaskViewTick < 60000) {
        ClearSwitchAlert()                    ; gewollter Wechsel: alter Hinweis erledigt
        return
    }
    StartSwitchAlert(to)
}

StartConfirmBlink(num) {
    global gConfirmNum, gConfirmPhase
    gConfirmNum := num, gConfirmPhase := 4    ; 4 Phasen x 160 ms = zweimal aufblinken
    SetTimer(ConfirmTick, 160)
    RenderBar()
}
ConfirmTick() {
    global gConfirmNum, gConfirmPhase
    gConfirmPhase -= 1
    if (gConfirmPhase <= 0) {
        gConfirmPhase := 0, gConfirmNum := -1
        SetTimer(ConfirmTick, 0)
    }
    RenderBar()
}

StartSwitchAlert(num) {
    global gAlertNum, gAlertPhase
    gAlertNum := num, gAlertPhase := 8        ; 8 Phasen x 250 ms = viermal blinken
    SetTimer(SwitchAlertTick, 250)
    ShowSwitchTip(num)
    RenderBar()
}
SwitchAlertTick() {
    global gAlertPhase
    gAlertPhase -= 1
    if (gAlertPhase <= 0) {
        gAlertPhase := 0
        SetTimer(SwitchAlertTick, 0)
    }
    RenderBar()
}
ClearSwitchAlert() {
    global gAlertNum, gAlertPhase
    if (gAlertNum < 0)
        return
    gAlertNum := -1, gAlertPhase := 0
    SetTimer(SwitchAlertTick, 0)
    ToolTip(, , , 3)
    RenderBar()
}

; Kurzinfo ueber dem Tab: wohin gewechselt wurde und welches Programm vorne ist
ShowSwitchTip(num) {
    global MyGui, BTNS, gHidden
    if (!MyGui || gHidden)
        return
    proc := ""
    try proc := WinGetProcessName("A")
    name := GetDesktopNameRaw(num)
    txt := (proc != "" && proc != "explorer.exe") ? T("alert.switched", name, RegExReplace(proc, "i)\.exe$")) : T("alert.switched.noproc", name)
    bx := 0, by := 0
    MyGui.GetPos(&bx, &by)
    ix := bx
    for item in BTNS
        if (item["num"] = num)
            ix := bx + item["x"]
    CoordMode("ToolTip", "Screen")
    ToolTip(txt, ix, by - px(34), 3)
    SetTimer(() => ToolTip(, , , 3), -8000)
}

; Rahmen um einen Tab (fuer den Hinweis nach dem Blinken)
StrokeRoundRect(g, x, y, w, h, r, argb, lw) {
    pen := 0
    DllCall("gdiplus\GdipCreatePen1", "UInt", argb, "Float", lw, "Int", 2, "Ptr*", &pen)
    path := RoundRectPath(x + lw / 2, y + lw / 2, w - lw, h - lw, r)
    DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", pen, "Ptr", path)
    DllCall("gdiplus\GdipDeletePath", "Ptr", path)
    DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
}

; ------------------------------ Zeit-Log ------------------------------------
; Schreibt pro Aufenthalt auf einem Desktop eine CSV-Zeile (Monatsdatei im
; Unterordner timelog\): start,end,seconds,desktop_index,desktop_name. Gedacht fuer
; Nutzer ohne Time-Tracker und fuer Coding-Agenten, die daraus abrechnen.
LogDir() => A_ScriptDir "\timelog"
LogFile(ts) => LogDir() "\desktop-log_" SubStr(ts, 1, 4) "-" SubStr(ts, 5, 2) ".csv"

; Bis 1.1.4 lagen die Monatsdateien direkt neben dem Skript: einmalig in den
; Unterordner umziehen. Eine gleichnamige Datei dort wird nie ueberschrieben.
MigrateLogs() {
    Loop Files, A_ScriptDir "\desktop-log_*.csv" {
        try {
            DirCreate(LogDir())
            if !FileExist(LogDir() "\" A_LoopFileName)
                FileMove(A_LoopFileFullPath, LogDir() "\" A_LoopFileName)
        }
    }
}
IsoTime(ts) => FormatTime(ts, "yyyy-MM-dd'T'HH:mm:ss")
CsvQuote(s) => '"' StrReplace(s, '"', '""') '"'

LogOpen(num, src := "") {
    global gSegStart, gSegDesk, gSegName, gSegSub, gSegSrc, gSegId, gSegAct
    if (!CONF["TimeLog"])
        return
    gSegStart := A_Now, gSegDesk := num, gSegName := GetDesktopNameRaw(num), gSegSub := SubActive(num)
    gSegSrc := src, gSegId := DesktopGuid(num), gSegAct := CallLabel()
}

; Laufendes Segment abschliessen. endTime optional (z.B. Beginn einer Pause).
; hard = true (Pause, Sperre, Beenden, Log aus): alles sofort schreiben.
; hard = false (normaler Desktop-Wechsel): Durchfahrten und kurze Abstecher filtern.
;
; Filter (TimeLogMinSec): Ein Aufenthalt unter der Mindestzeit ist nur ein Uebergang.
; Er wird nicht geschrieben, seine Sekunden zaehlen zum naechsten echten Aufenthalt
; (Durchfahrt 1 -> 2 -> 3 -> 4: die Fahrzeit gehoert zu Desktop 4). Damit ein kurzer
; Abstecher A -> B -> A keinen zweiten A-Eintrag erzeugt, wartet jeder echte Eintrag
; in gLogPend, bis der naechste feststeht; setzt dieser denselben Desktop nahtlos
; fort, wird der wartende Eintrag einfach verlaengert.
LogClose(endTime := "", hard := true) {
    global gSegStart, gSegDesk, gSegName, gSegSub, gLogCarry, gLogPend, gSegSrc, gSegId, gSegAct
    if (!CONF["TimeLog"] || gSegStart = "") {
        if (hard)
            LogFlush()
        return
    }
    end := (endTime = "") ? A_Now : endTime
    start := (gLogCarry != "") ? gLogCarry : gSegStart   ; mitgenommene Uebergangszeit
    secs := DateDiff(end, gSegStart, "Seconds")
    gSegStart := ""
    if (!hard && secs < CONF["TimeLogMinSec"]) {
        if (gLogCarry = "")
            gLogCarry := start                           ; frueheste Startzeit der Durchfahrt merken
        return
    }
    gLogCarry := ""
    if (DateDiff(end, start, "Seconds") < 1) {
        if (hard)
            LogFlush()
        return
    }
    if (IsObject(gLogPend) && gLogPend["desk"] = gSegDesk && gLogPend["sub"] == gSegSub
        && gLogPend["act"] == gSegAct && gLogPend["end"] = start)
        gLogPend["end"] := end                           ; nahtlose Fortsetzung desselben Desktops (Unterprojekt, Gespraech)
    else {
        LogFlush()
        gLogPend := Map("start", start, "end", end, "desk", gSegDesk, "name", gSegName, "sub", gSegSub
            , "src", gSegSrc, "id", gSegId, "act", gSegAct)
    }
    if (hard)
        LogFlush()
}

; Wartenden Eintrag in die Monatsdatei schreiben
LogFlush() {
    global gLogPend, gLogCarry
    gLogCarry := ""
    if (!IsObject(gLogPend))
        return
    p := gLogPend, gLogPend := 0
    LogWriteRow(p["start"], p["end"], p["desk"] + 1, p["name"], p["sub"], "active", p["id"], p["src"], p["act"])
}

; Eine Zeile schreiben. Ueber Mitternacht wird geteilt: jeder Tag (und jede Monatsdatei)
; bekommt seinen eigenen Teil, der Folgeteil traegt als Herkunft "midnight".
LogWriteRow(start, end, idx, name, sub, state, id, src, act) {
    while (DateDiff(end, start, "Seconds") > 0) {
        midnight := DateAdd(SubStr(start, 1, 8), 1, "Days")
        cut := (DateDiff(end, midnight, "Seconds") > 0) ? midnight : end
        file := LogFile(start)
        try {
            DirCreate(LogDir())
            LogHeader(file)
            FileAppend(Format("{1},{2},{3},{4},{5},{6},{7},{8},{9},{10}`n", IsoTime(start), IsoTime(cut)
                , DateDiff(cut, start, "Seconds"), idx, CsvQuote(name), CsvQuote(sub), state, id, src, CsvQuote(act)), file, "UTF-8")
        }
        start := cut, src := "midnight"
    }
}

; Kopfzeile sicherstellen. Das Format waechst nur nach rechts: 1.1.12 kam "subproject" dazu,
; 1.1.16 "state", "desktop_id", "source" und "activity". Eine Monatsdatei mit aelterer
; Kopfzeile bekommt die neue (alte Zeilen bleiben, ihnen fehlen nur die neuen Spalten).
LogHeader(file) {
    static done := Map()
    if (done.Has(file))
        return
    head := "start,end,seconds,desktop_index,desktop_name,subproject,state,desktop_id,source,activity"
    if !FileExist(file)
        FileAppend(head "`n", file, "UTF-8")
    else {
        txt := FileRead(file, "UTF-8")
        p := InStr(txt, "`n")
        first := RTrim(SubStr(txt, 1, p - 1), "`r")
        if (p && first != head && SubStr(first, 1, 17) = "start,end,seconds") {
            f := FileOpen(file, "w", "UTF-8")       ; mit BOM, wie FileAppend sie anlegt
            f.Write(head "`n" SubStr(txt, p + 1)), f.Close()
        }
    }
    done[file] := true
}

; Desktop-Wechsel ins Log uebernehmen (aus UpdateHighlight)
LogDesktop(num) {
    global gSegDesk, gLogPaused
    static first := true
    if (!CONF["TimeLog"] || gLogPaused || num = gSegDesk)
        return
    LogClose("", false)
    LogOpen(num, first ? "start" : SwitchSource())
    first := false
}
; Woher kam der Wechsel? click|wheel|key (DeskTabs-Tasten oder Strg+Win+Pfeil)|taskview|other
SwitchSource() {
    global gSelfTick, gKeyTick, gTaskViewTick, gSwitchSrc
    now := A_TickCount
    if (now - gSelfTick < 2000) {
        s := (gSwitchSrc != "") ? gSwitchSrc : "click"
        gSwitchSrc := ""
        return s
    }
    if (now - gKeyTick < 2000)
        return "key"
    if (now - gTaskViewTick < 60000)
        return "taskview"
    return "other"
}

; ---- Luecken im Zeit-Log: statt still zu fehlen, steht jede Pause als eigene Zeile da ----
; state: idle (keine Eingabe), locked (Sperre), suspended (Ruhezustand), paused (vom Nutzer
; angehalten), off (DeskTabs lief nicht; beim Start nachgetragen). Desktop-Spalten leer.
GapBegin(state, ts := "", info := "") {
    global gGap, gLogPaused
    if (!CONF["TimeLog"])
        return
    ts := (ts = "") ? A_Now : ts
    if (IsObject(gGap))
        GapEnd(ts, false)
    else
        LogClose(ts)
    gGap := Map("state", state, "start", ts, "info", info)
    gLogPaused := true
}
GapEnd(ts := "", reopen := true, src := "resume") {
    global gGap, gLogPaused
    ts := (ts = "") ? A_Now : ts
    if (IsObject(gGap)) {
        g := gGap, gGap := 0
        LogFlush()
        if (DateDiff(ts, g["start"], "Seconds") >= 1)
            LogWriteRow(g["start"], ts, "", "", "", g["state"], "", g["info"], "")
    }
    gLogPaused := false
    if (reopen && CONF["TimeLog"])
        LogOpen(GetCurrentDesktop(), src)
}
GapIs(state) {
    global gGap
    return IsObject(gGap) && gGap["state"] = state
}

; Inaktivitaet: laeuft im Refresh-Takt. Nach TimeLogIdleMin Minuten ohne Eingabe beginnt
; rueckwirkend eine Luecke "idle"; mit der naechsten Eingabe endet sie. Waehrend eines
; Gespraechs zaehlt Stille am Rechner nicht als Pause.
LogIdleTick() {
    global gLogPaused, gCall
    if (!CONF["TimeLog"])
        return
    idleMs := A_TimeIdle
    thr := CONF["TimeLogIdleMin"] * 60000
    if (!gLogPaused && idleMs >= thr && !IsObject(gCall))
        GapBegin("idle", DateAdd(A_Now, -Round(idleMs / 1000), "Seconds"), "idle>" CONF["TimeLogIdleMin"] "min")
    else if (GapIs("idle") && idleMs < thr)
        GapEnd(DateAdd(A_Now, -Round(idleMs / 1000), "Seconds"))
}

; Bildschirm gesperrt/entsperrt (WM_WTSSESSION_CHANGE)
OnSessionChange(wParam, lParam, msg, hwnd) {
    if (GapIs("paused"))
        return
    if (wParam = 7)                   ; WTS_SESSION_LOCK
        GapBegin("locked")
    else if (wParam = 8 && GapIs("locked"))   ; WTS_SESSION_UNLOCK
        GapEnd()
}
; Ruhezustand (WM_POWERBROADCAST)
OnPowerBroadcast(wParam, lParam, msg, hwnd) {
    global gWasLocked
    if (!CONF["TimeLog"] || GapIs("paused"))
        return
    if (wParam = 4) {                 ; PBT_APMSUSPEND
        gWasLocked := GapIs("locked")
        GapBegin("suspended")
    } else if ((wParam = 7 || wParam = 0x12) && GapIs("suspended")) {   ; aufgewacht
        if (gWasLocked)
            GapBegin("locked")        ; weiter gesperrt bis zum Entsperren
        else
            GapEnd()
    }
}
; Beim Start: Zeit zwischen dem letzten Eintrag und jetzt als "off" nachtragen
LogOffGap() {
    if (!CONF["TimeLog"])
        return
    last := ""
    for , m in [A_Now, DateAdd(SubStr(A_Now, 1, 6) "01", -1, "Days")] {
        f := LogFile(m)
        if !FileExist(f)
            continue
        txt := ""
        try txt := FileRead(f, "UTF-8")
        lines := StrSplit(RTrim(txt, "`r`n"), "`n", "`r")
        if (lines.Length < 2)
            continue
        flds := StrSplit(lines[lines.Length], ",")
        if (flds.Length >= 2 && RegExMatch(flds[2], "^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d$"))
            last := RegExReplace(flds[2], "[-T:]")
        break
    }
    if (last != "" && DateDiff(A_Now, last, "Seconds") >= 60)
        LogWriteRow(last, A_Now, "", "", "", "off", "", "", "")
}
; Vom Nutzer angehalten (Menue Zeit-Log), z. B. beim Testen
ToggleLogPause(*) {
    if (GapIs("paused"))
        GapEnd(, true, "resume")
    else
        GapBegin("paused")
    BuildTray()
}

; ---- Timer: Pille ueber dem Tab, eigene Spalte "activity" im Zeit-Log ----
; Ein Timer fuer Desktop X (Telefonat, Arbeit ueber mehrere Desktops fuer einen Kunden)
; laeuft weiter, auch wenn man zwischendurch auf andere Desktops wechselt: jede Zeile traegt
; bis zum Beenden "timer:<Desktop>[ / <Unterprojekt>]", und Stille am Rechner gilt in der
; Zeit nicht als Pause. Beim Beenden fragt DeskTabs nach einer freiwilligen Notiz und traegt
; sie in alle Zeilen des Timers nach (" | <Notiz>"). Bis 1.1.17 hiess das "Gespraech" und
; die Zeilen "call:..." (alte Zeilen bleiben so). Start/Ende per Tab-Menue oder Tastenkuerzel
; (CallHotkey, Standard Strg+Win+T, gilt fuer den aktuellen Desktop).
CallLabel() {
    global gCall
    return IsObject(gCall) ? "timer:" gCall["name"] (gCall["sub"] != "" ? " / " gCall["sub"] : "") : ""
}
CallActiveOn(num) {
    global gCall
    return IsObject(gCall) && gCall["id"] = DesktopGuid(num)
}
CallDuration() {
    global gCall
    s := IsObject(gCall) ? DateDiff(A_Now, gCall["start"], "Seconds") : 0
    return (s >= 3600) ? Format("{}:{:02}:{:02}", s // 3600, Mod(s // 60, 60), Mod(s, 60)) : Format("{}:{:02}", s // 60, Mod(s, 60))
}
StartCall(num, *) {
    global gCall, gSegStart, gLogPaused
    if (IsObject(gCall))
        StopCall()
    if (GapIs("idle"))
        GapEnd()
    gCall := Map("id", DesktopGuid(num), "name", GetDesktopNameRaw(num), "sub", SubActive(num), "start", A_Now)
    IniSet("State", "Call", gCall["start"] "|" gCall["id"] "|" gCall["name"] "|" gCall["sub"])
    if (CONF["TimeLog"] && !gLogPaused && gSegStart != "") {   ; ab jetzt mit Gespraech
        LogClose(A_Now, true)
        LogOpen(GetCurrentDesktop(), "timer-start")
    }
    CallPillPaint()
    SetTimer(CallTick, 1000)
}
StopCall(*) {
    global gCall, gSegStart, gLogPaused
    if (!IsObject(gCall))
        return
    dur := CallDuration(), label := CallLabel(), since := gCall["start"], nm := gCall["name"]
    if (CONF["TimeLog"] && !gLogPaused && gSegStart != "")
        LogClose(A_Now, true)
    gCall := 0
    if (CONF["TimeLog"] && !gLogPaused && gSegStart = "")
        LogOpen(GetCurrentDesktop(), "timer-end")
    IniDel("State", "Call")
    SetTimer(CallTick, 0)
    CallPillHide()
    if (CONF["TimeLog"])                      ; freiwillige Notiz, leer oder Esc = keine; danach die Bestaetigungskarte
        return TimerNoteAsk(label, since, nm, dur)
    ToolTip(T("call.ended", dur), , , 3)
    SetTimer(() => ToolTip(, , , 3), -2500)
}

; ---- Notiz zum Timer: kleines Fenster mit den letzten Notizen dieses Desktops als Bubbles ----
; [TimerNotes] <Desktop>=*Angeheftet|Neueste|...  ("*" = angeheftet: bleibt vorn, faellt nie heraus;
; von den uebrigen bleiben die 6 zuletzt benutzten). Klick auf eine Bubble uebernimmt sie,
; x entfernt sie, Rechtsklick: anheften/loesen, bearbeiten, entfernen.
TimerNotes(desk) {
    out := []
    for , s in StrSplit(IniLookup("TimerNotes", desk), "|")
        if (Trim(s, " *") != "")
            out.Push(Map("text", Trim(LTrim(s, "*")), "pin", SubStr(s, 1, 1) = "*"))
    return out
}
TimerNotesSave(desk, list) {
    s := ""
    for it in list
        s .= (s = "" ? "" : "|") (it["pin"] ? "*" : "") it["text"]
    if (s = "")
        IniDelLoose("TimerNotes", desk)
    else
        IniSet("TimerNotes", desk, s)
}
; Benutzte Notiz nach vorn (angeheftete ganz vorn, sonst hinter die angehefteten)
TimerNoteUse(desk, note) {
    list := TimerNotes(desk), pin := false
    for i, it in list
        if (it["text"] = note) {
            pin := it["pin"], list.RemoveAt(i)
            break
        }
    pos := 1
    if (!pin)
        for it in list
            if (it["pin"])
                pos++
    list.InsertAt(pos, Map("text", note, "pin", pin))
    keep := [], n := 0
    for it in list
        if (it["pin"] || ++n <= 6)
            keep.Push(it)
    TimerNotesSave(desk, keep)
}
; "|" trennt die gespeicherten Notizen, Zeilenumbrueche haben im Log nichts zu suchen
CleanNote(s) => SubStr(Trim(RegExReplace(StrReplace(s, "|", "/"), "\s+", " ")), 1, 120)

TimerNoteAsk(label, since, desk, dur, text := "") {
    global gNoteGui, gNoteCtrls, gNoteHover
    static hooked := false
    try gNoteGui.Destroy()
    g := Gui("+AlwaysOnTop -MinimizeBox -MaximizeBox", T("timer.note.title"))
    gNoteGui := g, gNoteCtrls := Map(), gNoteHover := 0
    if (!hooked)
        OnMessage(0x20, NoteSetCursor), hooked := true          ; WM_SETCURSOR: Hand ueber den Bubbles
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 20, g.MarginY := 16
    state := Map("done", false), names := Map()
    g.Add("Text", "xm w460", T("timer.note.text", desk, dur))
    ed := g.Add("Edit", "xm y+8 w460 r1", text)
    list := TimerNotes(desk)
    if (list.Length) {
        lb := g.Add("Text", "xm y+14 w460 cGray", T("timer.note.recent"))
        lb.GetPos(, &ly, , &lh)
        cx := 20, cy := ly + lh + 6, lim := 480, bottom := cy
        ; Eine Bubble = drei aneinanderliegende Felder mit gemeinsamem Rahmen: Notiz | ✎ | ×
        st := "h28 Border 0x200 Center BackgroundF3F3F3"
        for it in list {
            b := g.Add("Text", Format("x{} y{} {}", cx, cy, st), "   " (it["pin"] ? "📌 " : "") it["text"] "   ")
            b.GetPos(, , &bw)
            if (cx > 20 && cx + bw + 54 > lim) {             ; passt nicht mehr in die Zeile
                cx := 20, cy += 36
                b.Move(cx, cy)
            }
            e := g.Add("Text", Format("x{} y{} w28 {}", cx + bw - 1, cy, st), "✎")
            x := g.Add("Text", Format("x{} y{} w28 {}", cx + bw + 26, cy, st), "×")
            names[b.Hwnd] := it["text"]
            gNoteCtrls[b.Hwnd] := [b, "F3F3F3", "D3E3FD"], gNoteCtrls[e.Hwnd] := [e, "F3F3F3", "D3E3FD"]
            gNoteCtrls[x.Hwnd] := [x, "F3F3F3", "F9D6D5"]
            b.OnEvent("Click", Finish.Bind(it["text"]))
            e.OnEvent("Click", Rename.Bind(it["text"]))
            x.OnEvent("Click", Remove.Bind(it["text"]))
            cx += bw + 54 + 10, bottom := cy + 28
        }
        by := bottom + 18
    } else {
        hint := g.Add("Text", "xm y+10 w460 cGray", T("timer.note.hint"))
        hint.GetPos(, &hy, , &hh)
        by := hy + hh + 14
    }
    ok := g.Add("Button", Format("x20 y{} w130 Default", by), T("timer.note.save"))
    no := g.Add("Button", "x+10 yp w140", T("timer.note.skip"))
    ok.OnEvent("Click", (*) => Finish(ed.Value))
    no.OnEvent("Click", (*) => Finish(""))
    g.OnEvent("Escape", (*) => Finish(""))
    g.OnEvent("Close", (*) => Finish(""))
    g.OnEvent("ContextMenu", NoteMenu)
    SetGuiIcon(g)
    g.Show("AutoSize Center")
    ed.Focus()
    SetTimer(NoteHoverTick, 40)

    Finish(note, *) {
        if (state["done"])
            return
        state["done"] := true
        note := CleanNote(note)
        try g.Destroy()
        if (note != "") {
            LogSetNote(label, since, note)
            TimerNoteUse(desk, note)
        }
        ; sichtbare Bestaetigung am Tab des Desktops (sonst am Griff)
        num := -2
        Loop GetDesktopCount()
            if (GetDesktopNameRaw(A_Index - 1) = desk) {
                num := A_Index - 1
                break
            }
        if (note != "")
            ToastShow(num, T("timer.toast.saved", note, dur))
        else
            ToastShow(num, T("timer.toast.nonote", dur), 0xE916)
        if (note != "")
            StartConfirmBlink(num)
    }
    Reopen(newText) {
        state["done"] := true
        try g.Destroy()
        TimerNoteAsk(label, since, desk, dur, newText)
    }
    Remove(txt, *) {
        l := TimerNotes(desk)
        for i, it in l
            if (it["text"] = txt) {
                l.RemoveAt(i)
                break
            }
        TimerNotesSave(desk, l)
        Reopen(ed.Value)
    }
    Rename(txt, *) {                               ; neuer Text an derselben Stelle, angeheftet bleibt angeheftet
        g.Opt("+OwnDialogs")
        ib := InputBox(T("timer.note.renameq", txt), T("timer.note.title"), "w420 h130", txt)
        nt := CleanNote(ib.Value)
        if (ib.Result != "OK" || nt = "" || nt == txt)
            return
        l := TimerNotes(desk), out := []
        for it in l
            if (it["text"] = txt)
                it["text"] := nt, out.Push(it)
            else if (it["text"] != nt)
                out.Push(it)
        TimerNotesSave(desk, out)
        ; auch frueher eingetragene Notizen? Standard: nein (Enter aendert nichts rueckwirkend)
        n := LogRenameNote(desk, txt, nt, true)
        if (n && MsgBox(T("timer.note.retro", txt, n, desk, nt), T("timer.note.title"), "YesNo Icon? Default2") = "Yes")
            LogRenameNote(desk, txt, nt)
        Reopen(ed.Value)
    }
    TogglePin(txt, *) {
        l := TimerNotes(desk)
        for i, it in l
            if (it["text"] = txt) {
                it["pin"] := !it["pin"], l.RemoveAt(i), l.InsertAt(1, it)
                break
            }
        TimerNotesSave(desk, l)
        Reopen(ed.Value)
    }
    NoteMenu(gui, ctrl, *) {
        if (!ctrl || !names.Has(ctrl.Hwnd))
            return
        txt := names[ctrl.Hwnd], pinned := false
        for it in TimerNotes(desk)
            if (it["text"] = txt)
                pinned := it["pin"]
        m := Menu()
        m.Add(T(pinned ? "timer.note.unpin" : "timer.note.pin"), TogglePin.Bind(txt))
        m.Add(T("timer.note.edit"), Rename.Bind(txt))
        m.Add(T("timer.note.remove"), Remove.Bind(txt))
        m.Show()
    }
}
; Notiz in frueheren Timer-Zeilen eines Desktops umbenennen (alle Monatsdateien). Betroffen ist
; nur das letzte Feld, wenn es "timer:<Desktop>[ / <Unterprojekt>] | <alt>" lautet. dry = nur zaehlen.
LogRenameNote(desk, old, new, dry := false) {
    head := ',"timer:' StrReplace(desk, '"', '""'), tail := " | " StrReplace(old, '"', '""') '"'
    newTail := " | " StrReplace(new, '"', '""') '"', total := 0
    Loop Files, LogDir() "\desktop-log_*.csv" {
        file := A_LoopFileFullPath
        try {
            out := "", n := 0
            Loop Parse, FileRead(file, "UTF-8"), "`n", "`r" {
                line := A_LoopField
                p := InStr(line, ',"timer:', , -1)
                if (p && SubStr(line, -StrLen(tail)) == tail && SubStr(line, p, StrLen(head)) == head) {
                    rest := SubStr(line, p + StrLen(head), 3)
                    if (rest = " / " || rest = " | ")
                        line := SubStr(line, 1, StrLen(line) - StrLen(tail)) newTail, n++
                }
                out .= line "`n"
            }
            total += n
            if (dry || !n)
                continue
            f := FileOpen(file ".tmp", "w", "UTF-8")
            f.Write(RTrim(out, "`n") "`n"), f.Close()
            FileMove(file ".tmp", file, 1)
        }
    }
    return total
}
; Hover der Bubbles: die Bubble unter der Maus hellt sich auf (x rot), sonst Grundfarbe
NoteHoverTick() {
    global gNoteGui, gNoteCtrls, gNoteHover
    alive := false
    try alive := WinExist("ahk_id " gNoteGui.Hwnd)
    if (!alive) {
        SetTimer(NoteHoverTick, 0)
        gNoteHover := 0
        return
    }
    h := 0
    try MouseGetPos(, , , &h, 2)
    if (h = gNoteHover)
        return
    if (gNoteHover && gNoteCtrls.Has(gNoteHover))
        try NoteTint(gNoteCtrls[gNoteHover], 2)
    gNoteHover := gNoteCtrls.Has(h) ? h : 0
    if (gNoteHover)
        try NoteTint(gNoteCtrls[gNoteHover], 3)
}
NoteTint(c, which) {
    c[1].Opt("+Background" c[which])
    c[1].Redraw()
}
; ---- Bestaetigung als schmale Lasche: gleitet wie die Unterprojekt-Auswahl aus dem Tab nach
; oben, steht gut drei Sekunden und gleitet zurueck. Grau wie die Leiste, Symbol in der Desktop-Farbe.
ToastShow(num, text, glyph := 0xE73E) {
    global gToast, gToastDC, gToastHbm, gToastObm, gToastXY, MyGui, BTNS, gLayout
    if (!MyGui || !gLayout)
        return
    ToastHide()
    item := 0
    for it in BTNS
        if (it["num"] = num) {
            item := it
            break
        }
    col := (num >= 0) ? DesktopColor(num) : CONF["ColActiveBg"]
    fill := CONF["ColBarBg"], tx := CONF["ColInactiveTx"]
    GdipStart()
    font := MakeFont(), sf := MakeFormat()
    DllCall("gdiplus\GdipSetStringFormatAlign", "Ptr", sf, "Int", 0)
    mB := 0, mG := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", 1, "Int", 1, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &mB)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mB, "Ptr*", &mG)
    tw := Min(MeasureText(mG, font, sf, text) + px(2), px(420))
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", mG), DllCall("gdiplus\GdipDisposeImage", "Ptr", mB)
    padX := px(14), isz := px(16), gap := px(8), h := px(34)
    w := padX + isz + gap + tw + padX
    if (item)
        w := Max(w, item["w"])
    bx := 0, by := 0
    try WinGetPos(&bx, &by, , , MyGui.Hwnd)
    left := item ? bx + item["x"] : bx
    if (left + w > A_ScreenWidth)
        left := Max(0, A_ScreenWidth - w)
    bi := Buffer(40, 0)
    NumPut("UInt", 40, bi, 0), NumPut("Int", w, bi, 4), NumPut("Int", -h, bi, 8), NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
    gToastDC := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    bits := 0
    gToastHbm := DllCall("CreateDIBSection", "Ptr", gToastDC, "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
    gToastObm := DllCall("SelectObject", "Ptr", gToastDC, "Ptr", gToastHbm, "Ptr")
    g := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", gToastDC, "Ptr*", &g)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", 0)
    r := px(CONF["CornerRadius"]), d := r * 2                ; oben rund, unten eckig (sitzt auf der Leiste)
    path := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", 0, "Float", 0, "Float", d, "Float", d, "Float", 180, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", w - d, "Float", 0, "Float", d, "Float", d, "Float", 270, "Float", 90)
    DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", w, "Float", r, "Float", w, "Float", h)
    DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", w, "Float", h, "Float", 0, "Float", h)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", path)
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(fill), "Ptr*", &brush)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush), DllCall("gdiplus\GdipDeletePath", "Ptr", path)
    fam := 0, fI := 0
    DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", CONF["IconFont"], "Ptr", 0, "Ptr*", &fam)
    if (fam)
        DllCall("gdiplus\GdipCreateFont", "Ptr", fam, "Float", isz, "Int", 0, "Int", 2, "Ptr*", &fI)
    sfC := MakeFormat()
    if (fI)
        DrawText(g, fI, sfC, Chr(glyph), padX, 0, isz, h, ARGB(col))
    DrawText(g, font, sf, text, padX + isz + gap, 0, tw, h, ARGB(tx))
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    DllCall("gdiplus\GdipDeleteFont", "Ptr", font), DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf), DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sfC)
    if (fI)
        DllCall("gdiplus\GdipDeleteFont", "Ptr", fI)
    if (fam)
        DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
    gToast := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08080000 -DPIScale")   ; NOACTIVATE | LAYERED
    gToast.Show(Format("NA x{1} y{2} w1 h1", left, by - 1))
    try DllCall("VirtualDesktopAccessor\PinWindow", "Ptr", gToast.Hwnd)
    gToastXY := [left, by, w, h]
    ToastSlide(true)
    SetTimer(ToastOut, -3200)
}
; Lasche um hh Pixel aus der Leiste geschoben zeigen (oberer Teil des Bildes zuerst)
ToastAt(hh) {
    global gToast, gToastDC, gToastXY
    if (!gToast || !gToastDC)
        return
    pt := Buffer(8, 0), sz := Buffer(8, 0), src := Buffer(8, 0)
    NumPut("Int", gToastXY[1], "Int", gToastXY[2] - hh, pt), NumPut("Int", gToastXY[3], "Int", hh, sz)
    try DllCall("UpdateLayeredWindow", "Ptr", gToast.Hwnd, "Ptr", 0, "Ptr", pt, "Ptr", sz, "Ptr", gToastDC
        , "Ptr", src, "UInt", 0, "UInt*", 0x01FF0000, "UInt", 2)
}
ToastSlide(out) {
    global gToast, gToastXY
    h := gToastXY[4]
    Loop 8 {
        if (!gToast)
            return
        f8 := A_Index / 8                            ; (nicht "t": T() ist die Uebersetzung)
        k := out ? 1 - (1 - f8) ** 3 : (1 - f8) ** 3
        ToastAt(Max(1, Round(h * k)))
        Sleep(12)
    }
}
ToastOut() {
    ToastSlide(false)
    ToastHide()
}
ToastHide(*) {
    global gToast, gToastDC, gToastHbm, gToastObm
    SetTimer(ToastOut, 0)
    old := gToast, gToast := 0
    try old.Destroy()
    if (gToastDC) {
        DllCall("SelectObject", "Ptr", gToastDC, "Ptr", gToastObm), DllCall("DeleteObject", "Ptr", gToastHbm), DllCall("DeleteDC", "Ptr", gToastDC)
        gToastDC := 0
    }
}
NoteSetCursor(wParam, lParam, msg, hwnd) {
    global gNoteCtrls
    if (!gNoteCtrls.Has(wParam))
        return
    DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32649, "Ptr"))   ; IDC_HAND
    return 1
}
; Notiz eines beendeten Timers nachtragen: jede Zeile ab seinem Start, deren activity noch
; genau "timer:<...>" ist, bekommt " | <Notiz>". Die Monatsdatei wird atomar ersetzt.
LogSetNote(label, since, note) {
    old := "," CsvQuote(label), new := "," CsvQuote(label " | " note), from := IsoTime(since)
    files := [LogFile(since)]
    if (LogFile(A_Now) != files[1])
        files.Push(LogFile(A_Now))
    for file in files {
        if !FileExist(file)
            continue
        try {
            out := "", n := 0
            Loop Parse, FileRead(file, "UTF-8"), "`n", "`r" {
                line := A_LoopField
                if (line != "" && StrCompare(SubStr(line, 1, 19), from) >= 0 && SubStr(line, -StrLen(old)) == old)
                    line := SubStr(line, 1, StrLen(line) - StrLen(old)) new, n++
                out .= line "`n"
            }
            if (!n)
                continue
            f := FileOpen(file ".tmp", "w", "UTF-8")
            f.Write(RTrim(out, "`n") "`n"), f.Close()
            FileMove(file ".tmp", file, 1)
        }
    }
}
ToggleCallHere(*) {
    global gCall
    if (IsObject(gCall))
        StopCall()
    else
        StartCall(GetCurrentDesktop())
}
; Nach einem Neustart von DeskTabs ein laufendes Gespraech fortsetzen (hoechstens 12 h alt)
RestoreCall() {
    global gCall
    v := IniRead(CONF["IniPath"], "State", "Call", "")
    p := StrSplit(v, "|")
    if (p.Length < 3 || !RegExMatch(p[1], "^\d{14}$") || DateDiff(A_Now, p[1], "Hours") >= 12) {
        if (v != "")
            IniDel("State", "Call")
        return
    }
    gCall := Map("start", p[1], "id", p[2], "name", p[3], "sub", (p.Length >= 4) ? p[4] : "")
    SetTimer(CallTick, 1000)
    SetTimer(CallPillPaint, -1500)            ; wenn die Leiste steht
}
CallTick() {
    global gCall, gCallConfirm
    if (!IsObject(gCall))
        return SetTimer(CallTick, 0)
    if (gCallConfirm && A_TickCount - gCallConfirm > 3000)
        gCallConfirm := 0
    CallPillPaint()
}
; Kleine Pille mit Hoerer und Laufzeit, mittig ueber dem Tab des Gespraechs. Klick: "Beenden?",
; zweiter Klick binnen 3 s beendet.
CallPillPaint() {
    global gCall, gCallGui, gCallDC, gCallHbm, gCallObm, gCallConfirm, MyGui, BTNS, gHidden, gLayout
    if (!IsObject(gCall) || !MyGui || !gLayout)
        return
    num := -1, item := 0
    for it in BTNS
        if (DesktopGuid(it["num"]) = gCall["id"]) {
            num := it["num"], item := it
            break
        }
    col := (num >= 0) ? DesktopColor(num) : CONF["ColActiveBg"]
    txt := gCallConfirm ? T("call.stopq") : CallDuration()
    GdipStart()
    mBmp := 0, mG := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", 1, "Int", 1, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &mBmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mBmp, "Ptr*", &mG)
    fB := MakeFont(true, CONF["FontSizePt"] - 1), sf := MakeFormat()
    fam := 0, fI := 0
    DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", CONF["IconFont"], "Ptr", 0, "Ptr*", &fam)
    if (fam)
        DllCall("gdiplus\GdipCreateFont", "Ptr", fam, "Float", px(12), "Int", 0, "Int", 2, "Ptr*", &fI)
    tw := MeasureText(mG, fB, sf, txt)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", mG), DllCall("gdiplus\GdipDisposeImage", "Ptr", mBmp)
    w := px(10) + px(14) + px(5) + tw + px(10), h := px(22)
    bx := 0, by := 0
    try MyGui.GetPos(&bx, &by)
    cx := item ? bx + item["x"] + item["w"] // 2 : bx + gLayout["gripW"] // 2 + w // 2
    x := cx - w // 2, y := by - h + px(6)
    if (!gCallGui) {
        gCallGui := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08080000 -DPIScale")   ; NOACTIVATE | LAYERED
        gCallGui.Show(Format("NA x{1} y{2} w1 h1", x, y))
        try DllCall("VirtualDesktopAccessor\PinWindow", "Ptr", gCallGui.Hwnd)
    }
    if (gCallDC) {
        DllCall("SelectObject", "Ptr", gCallDC, "Ptr", gCallObm), DllCall("DeleteObject", "Ptr", gCallHbm), DllCall("DeleteDC", "Ptr", gCallDC)
    }
    bi := Buffer(40, 0)
    NumPut("UInt", 40, bi, 0), NumPut("Int", w, bi, 4), NumPut("Int", -h, bi, 8), NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
    gCallDC := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    bits := 0
    gCallHbm := DllCall("CreateDIBSection", "Ptr", gCallDC, "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
    gCallObm := DllCall("SelectObject", "Ptr", gCallDC, "Ptr", gCallHbm, "Ptr")
    g := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", gCallDC, "Ptr*", &g)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", 0)
    fill := gCallConfirm ? Mix(0x000000, col, 25) : col
    fg := ReadableOn(fill)
    FillRoundRect(g, 0, 0, w, h, h / 2, ARGB(fill))
    if (fI)
        DrawText(g, fI, sf, Chr(0xE916), px(10), 0, px(14), h, ARGB(fg))      ; Stoppuhr
    DrawText(g, fB, sf, txt, px(10) + px(14) + px(5), 0, tw, h, ARGB(fg))
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    DllCall("gdiplus\GdipDeleteFont", "Ptr", fB), DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    if (fI)
        DllCall("gdiplus\GdipDeleteFont", "Ptr", fI)
    if (fam)
        DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
    pt := Buffer(8, 0), sz := Buffer(8, 0), src := Buffer(8, 0)
    NumPut("Int", x, "Int", y, pt), NumPut("Int", w, "Int", h, sz)
    DllCall("UpdateLayeredWindow", "Ptr", gCallGui.Hwnd, "Ptr", 0, "Ptr", pt, "Ptr", sz, "Ptr", gCallDC
        , "Ptr", src, "UInt", 0, "UInt*", gHidden ? 0x01000000 : 0x01FF0000, "UInt", 2)   ; im Vollbild unsichtbar
}
CallPillHide() {
    global gCallGui, gCallDC, gCallHbm, gCallObm, gCallConfirm
    gCallConfirm := 0
    g := gCallGui, gCallGui := 0            ; erst loesen: waehrend Destroy kommen noch Nachrichten (WM_SETCURSOR)
    try g.Destroy()
    if (gCallDC) {
        DllCall("SelectObject", "Ptr", gCallDC, "Ptr", gCallObm), DllCall("DeleteObject", "Ptr", gCallHbm), DllCall("DeleteDC", "Ptr", gCallDC)
        gCallDC := 0
    }
}
CallPillUp(wParam, lParam, msg, hwnd) {
    global gCallGui, gCallConfirm
    if (!gCallGui || hwnd != CallPillHwnd())
        return
    if (gCallConfirm)
        StopCall()
    else {
        gCallConfirm := A_TickCount
        CallPillPaint()
    }
    return 0
}
; Fenster-Handle der Pille, 0 wenn sie gerade verschwindet
CallPillHwnd() {
    global gCallGui
    try return gCallGui.Hwnd
    return 0
}
CallPillCursor(wParam, lParam, msg, hwnd) {
    global gCallGui
    if (!gCallGui || hwnd != CallPillHwnd())
        return
    DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32649, "Ptr"))   ; IDC_HAND
    return 1
}

; Hat sich settings.ini seit dem letzten Blick geaendert? Erster Aufruf merkt
; sich nur den Stand. Eigene Schreibzugriffe (IniSet) aktualisieren den Stempel
; sofort, damit sie keinen Neuaufbau ausloesen.
SettingsChanged() {
    global gIniStamp
    stamp := ""
    try stamp := FileGetTime(CONF["IniPath"], "M")
    if (gIniStamp = "") {
        gIniStamp := stamp
        return false
    }
    if (stamp = gIniStamp)
        return false
    gIniStamp := stamp
    return true
}

global SCALE := A_ScreenDPI / 96
global VDA := 0
global BTNS := []            ; Array von Maps {ctrl, num}
global gBarDC := 0           ; Speicher-DC mit dem fertig gezeichneten Leistenbild (fuer WM_PAINT)
global gBarBmp := 0          ; zugehoeriges HBITMAP
global gRenderSig := ""      ; Zustand des letzten Renderns (nur bei Aenderung neu zeichnen)
global gGripHover := false   ; Maus ueber dem Ziehgriff?
global gSetPick := 0, gSetHover := 0, gSetCount := Map(), gSetNames := Map()   ; Kacheln Fensteranordnungen: Platz unter der Maus, Zahl und Namen je Desktop
global gHotkeys := []        ; aktuell registrierte Tastenkuerzel
global gIconCache := Map()   ; Pfad -> geladenes GDI+-Bitmap (einmal laden, oft zeichnen)
global gIconFetch := Map()   ; URLs, die in dieser Sitzung schon geholt wurden
global gLayout := 0          ; Geometrie der aktuellen Leiste (Map)
global gGdipToken := 0
global GUIW := 0, GUIH := 0
global MyGui := 0
global MSG_VD_CHANGED := 0x1400
global gCurrent := -1        ; aktuell aktiver Desktop (fuer Hervorhebung/Hover)
global gHidden := false      ; true, wenn wegen Vollbild ausgeblendet
global gWinEventHook := 0    ; Hook auf Vordergrund-Wechsel (gegen Flackern)
global gWinEventCb := 0
global gBurst := 0           ; Restzahl schneller Re-Asserts nach Fensterwechsel
global gBuilding := false    ; Re-Entrancy-Schutz: laeuft gerade ein BuildBar?
global gSwitching := false   ; laeuft gerade ein Desktop-Wechsel? (gegen Rebuild-Race)
global gSelfTick := 0, gKeyTick := 0, gTaskViewTick := 0   ; letzte gewollte Wechsel (DeskTabs, Tastatur, Task-Ansicht)
global gAlertNum := -1, gAlertPhase := 0, gPrevCount := 0  ; Hinweis auf fremden Wechsel
global gAttention := Map(), gShellMsg := 0  ; Desktops mit blinkendem Programm (Punkt am Tab)
global gMenuCaption := "", gMenuAction := "", gMenuActionCol := 0
global gConfirmNum := -1, gConfirmPhase := 0   ; Bestaetigungsblinken nach dem Verschieben
global gReorderFrom := -1, gSkipUpUntil := 0   ; Desktops umsortieren; Klicks bis zu diesem Zeitpunkt gehoeren zum Ziehen
global gOd := Map(), gOdNext := 0x10000, gMenuGlyphs := Map(), gMenuSwatches := Map(), gMenuHints := Map()   ; selbst gezeichnete Menues
global gCard := 0, gNoticeDismissed := "", gWasWelcomed := ""   ; Hinweis-Karten (Update, Neu in dieser Version)
global gZBlockUntil := 0         ; bis dahin kein Abbild (Wechsel laeuft, Wiederherstellung steht aus)
global gZSnap := Map()          ; Desktop-GUID -> Fenster in Z-Reihenfolge (oberstes zuerst), siehe ZSnapCurrent
global gSP := 0, gSPClosed := 0   ; Unterprojekt-Auswahl am aktiven Tab (SubPanelOpen)
global gBarReused := false, gBarPos := [0, 0]   ; Neuaufbau im vorhandenen Fenster (kein Aufblitzen)
global gNameCache := 0         ; Desktop-Namen, nur waehrend eines Aufbaus gemerkt
global gIniGen := 0            ; zaehlt eigene Schreibzugriffe auf settings.ini (Zwischenspeicher ungueltig)
global gFsHit := ""            ; Fenster, das zuletzt als Vollbild galt (nur fuer _debug.txt)
global gStripe := 0           ; Register-Form: Kante ueber der Taskleiste (eigenes Fenster)
global gSnow := 0             ; Weihnachtsschnee: laufender Flockenschauer
global gClaudeStat := Map()   ; je Desktop: Claude-Sitzungen, die auf Eingabe warten (w) / laufen (r)
global gClaudeDone := Map()   ; Desktops, auf denen alles fertig ist, seit sie zuletzt besucht wurden
global gClaudePulse := true   ; Pulsieren des Punkts "laeuft"
global gHookSess := Map()     ; Plugin: Stand je Claude-Sitzung {st: r|w|d|x, t: Zeitstempel}
global gHookActive := false   ; Plugin liefert (dann kein Auslesen der Seitenleiste)
global gShortcutsGui := 0     ; Fenster "Tastenkuerzel und Gesten"
global gPadX := 18          ; aktueller Innenabstand der Tabs (BuildBar passt ihn an den Platz an)
global gOrdCache := Map()    ; Desktop-Index -> feste laufende Nummer (DeskOrdinal)
global gHoverTipNum := -1    ; Tab, dessen voller Name gerade als Kurzinfo ansteht/erscheint
global gDragCb := 0, gDragHook := 0, gDragHwnd := 0, gDragPlace := 0, gDragPin := 0, gDragTipNum := -1   ; Fenster auf Tab ziehen
global gLastDesk := -1, gDeskSince := A_TickCount   ; zuletzt genutzter Desktop (fuer "zurueck")
global gCompact := "full"    ; aktuell dargestellte Stufe: "full" | "short" | "icon"
global gDockR := 0           ; Andocken am Start-Knopf: rechte Kante der Leiste (physische px), 0 = aus
global gTaskbarW := 0        ; Breite der Primaer-Taskleiste (fuer das Breiten-Budget im auto-Modus)

; ------------------------------ Sprache -------------------------------------
; Alle sichtbaren Texte laufen durch T("schluessel", args*). Deutsch und Englisch
; sind eingebaut. Eine Datei lang\<code>.ini (UTF-8, Zeilen "schluessel=Text")
; neben dem Skript ergaenzt oder ueberschreibt Texte, ohne den Code anzufassen.
global LANG_DE := Map(
    "menu.sub", "Unterprojekt",
    "menu.call.start", "Timer starten",
    "menu.call.stop", "Timer beenden ({1})",
    "call.stopq", "Beenden?",
    "call.ended", "Timer beendet: {1}",
    "sc.d.call", "Timer für diesen Desktop starten oder beenden (die ganze Zeit zählt hierfür, auch wenn Du wechselst)",
    "timer.note.title", "DeskTabs: Notiz zum Timer",
    "timer.note.text", "Wofür lief der Timer für „{1}“ ({2})? Die Notiz ist freiwillig.",
    "timer.note.recent", "Zuletzt bei diesem Desktop · Klick übernimmt · ✎ umbenennen · × entfernen · Rechtsklick: anheften",
    "timer.note.renameq", "Neuer Text für „{1}“:",
    "timer.note.retro", "„{1}“ steht in {2} früheren Einträgen von „{3}“ im Zeit-Log.`n`nAuch dort in „{4}“ ändern?`n`nJa: überall ändern   ·   Nein: nur den Vorschlag`n`nSchon abgeschlossene Tage in anderen Programmen (etwa ManicTime) ändern sich dadurch nicht.",
    "timer.toast.saved", "Notiz „{1}“ gespeichert · {2}",
    "timer.toast.nonote", "Timer beendet · {1} · ohne Notiz",
    "timer.note.hint", "Zum Beispiel „Telefonat mit Christian“. Deine Notizen erscheinen hier beim nächsten Mal als Vorschläge.",
    "timer.note.save", "Speichern",
    "timer.note.skip", "Ohne Notiz",
    "timer.note.pin", "Anheften (bleibt immer vorn)",
    "timer.note.unpin", "Nicht mehr anheften",
    "timer.note.edit", "Umbenennen…",
    "timer.note.remove", "Entfernen",
    "menu.timelog.pause", "Zeit-Log pausieren",
    "menu.report", "Zeit-Auswertung…",
    "report.missing", "Die Vorlage data\report.html fehlt. Bitte DeskTabs neu installieren oder das Paket vollständig entpacken.",
    "report.failed", "Die Zeit-Auswertung ließ sich nicht öffnen:`n{1}",
    "menu.sub.current", "Unterprojekt: {1}",
    "menu.sub.none", "(keins)",
    "sub.panel.none", "ohne Unterprojekt",
    "menu.sub.add", "Neues Unterprojekt…",
    "menu.sub.remove", "Entfernen",
    "prompt.sub.title", "Unterprojekt für „{1}“",
    "prompt.sub.text", "Name des Unterprojekts (z. B. ein Kunde oder „Wartung“). Es wird gleich aktiv:",
    "sc.k.altclick", "{1} + Klick auf einen Tab",
    "sc.k.ctrlclick", "{1} + Klick auf einen Tab",
    "sc.d.ctrlclick", "Darstellung dieses Tabs umschalten: nur Symbol, Kürzel (falls festgelegt), wieder normal",
    "sc.k.setclick", "Klick auf eine Anordnungs-Kachel",
    "sc.d.setclick", "ihre Fenster nach vorne holen (Rechtsklick: alle Möglichkeiten)",
    "sc.k.setshift", "{1} + Klick auf eine Kachel",
    "sc.d.setshift", "alles, was gerade sichtbar ist, als neuen Stand der Anordnung speichern",
    "sc.k.setctrl", "{1} + Klick auf eine Kachel",
    "sc.d.setctrl", "alle Fenster des Desktops bündig ausrichten (auch auf einem leeren Platz)",
    "set.tidynone", "„{1}“: nichts nachzurichten, alles liegt schon bündig",
    "sc.d.altclick", "Unterprojekte: wählen, anlegen, entfernen (stehen im Tab und im Zeit-Log)",
    "sc.k.clickactivesub", "Klick auf den aktiven Tab",
    "sc.d.clickactivesub", "Unterprojekt schnell wählen (wenn der Desktop welche hat)",
    "menu.help.shortcuts", "Tastenkürzel und Gesten…",
    "sc.title", "DeskTabs: Tastenkürzel und Gesten",
    "sc.hkoff", "Die Tastenkürzel sind gerade aus (grau). Einschalten: Rechtsklick auf die Leiste › Tastenkürzel.",
    "sc.sec.switch", "Desktop wechseln",
    "sc.sec.windows", "Fenster verschieben",
    "sc.sec.desktops", "Desktops verwalten",
    "sc.sec.bar", "Leiste",
    "sc.k.click", "Klick auf einen Tab",
    "sc.d.click", "zu diesem Desktop wechseln",
    "sc.k.clickactive", "Klick auf den aktiven Tab",
    "sc.d.clickactive", "Taskansicht öffnen (Win+Tab): alle Fenster und Desktops",
    "sc.k.wheel", "Mausrad über der Leiste",
    "sc.d.wheel", "durch die Desktops blättern",
    "sc.k.middle", "Mittelklick auf die Leiste",
    "sc.d.back", "zurück zum zuletzt genutzten Desktop",
    "sc.d.jump", "direkt zu Desktop 1 bis 10 (Ziffernreihe oder Ziffernblock)",
    "sc.k.shiftclick", "{1} + Klick auf einen Tab",
    "sc.d.send", "aktives Fenster dorthin schicken, Du bleibst, wo Du bist",
    "sc.k.ctrlshiftclick", "{1} + {2} + Klick auf einen Tab",
    "sc.d.take", "aktives Fenster mitnehmen und dorthin wechseln",
    "sc.k.dragwin", "Fenster an der Titelleiste auf einen Tab ziehen",
    "sc.d.dragwin", "Fenster auf diesen Desktop verschieben",
    "sc.k.dragwingrip", "Fenster an der Titelleiste auf ≡ ziehen",
    "sc.d.dragwingrip", "auf allen Desktops anzeigen (noch einmal: wieder nur hier)",
    "sc.k.shiftgrip", "{1} + Klick auf ≡",
    "sc.d.shiftgrip", "aktives Fenster auf allen Desktops anzeigen; {1} + Klick auf einen Tab: wieder nur dort",
    "sc.k.rtab", "Rechtsklick auf einen Tab",
    "sc.d.rtabwin", "„… hierher verschieben“ und „Fenster hierher holen ›“",
    "sc.k.dragtab", "Tab seitlich ziehen",
    "sc.d.dragtab", "Desktops umsortieren (wie Browser-Tabs)",
    "sc.k.rgrip", "Rechtsklick auf ≡",
    "sc.d.rgrip", "neuer Desktop, Fenster auf allen Desktops, alle Einstellungen",
    "sc.d.rtabdesk", "umbenennen, entfernen, Symbol, Farbe, Kürzel, kompakt",
    "sc.k.draggrip", "≡ ziehen",
    "sc.d.draggrip", "Leiste verschieben (rastet an der Taskleiste ein)",
    "sc.k.ctrlwheel", "{1} + Mausrad über der Leiste",
    "sc.d.ctrlwheel", "Ansichtsstufe wechseln (Name, Kürzel, Symbol)",
    "sc.k.hover", "Maus auf einem Tab ruhen lassen",
    "sc.d.hover", "voller Name, wenn der Tab ihn nicht ganz zeigt",
    "menu.activeshadow", "Schatten unter dem aktiven Tab",
    "menu.shape", "Form:",
    "menu.shape.tabs", "Tabs",
    "menu.shape.register", "Register (Tab hängt an der Taskleiste)",
    "menu.hotkeys.shiftdrag", "Tab seitlich ziehen: Desktops umsortieren (wie Browser-Tabs)",
    "menu.newdesk", "Neuer Desktop…",
    "menu.set.save", "Fensteranordnung speichern…",
    "menu.set.tidy", "Fenster bündig ausrichten",
    "desk.aligned", "{1} Fenster bündig ausgerichtet · {2} Bildschirm(e)",
    "desk.alignnone", "Nichts nachzurichten, alles liegt schon bündig",
    "desk.evened", "{1} Claude-Fenster verteilt · {2} Bildschirm(e)",
    "desk.evennone", "Keine Claude-Chats auf diesem Desktop",
    "sc.k.ctrlgrip", "{1} + Klick auf den Griff ≡",
    "sc.d.ctrlgrip", "alle Fenster des Desktops bündig ausrichten",
    "sc.k.altgrip", "{1} + Klick auf den Griff ≡",
    "sc.d.altgrip", "Claude-Chats auf jedem Bildschirm gleich breit verteilen",
    "menu.claudecode", "Claude-App-Funktionen",
    "menu.dockstart", "Links vom Start-Knopf andocken",
    "menu.chatstarter", "Chat-Suche mit Strg+Alt+Ziffernblock 0",
    "menu.claudef5", "F5 in Claude nur nach Rückfrage",
    "menu.paneicons", "Artefakte, Browser und Dokumente in der Taskleiste kennzeichnen",
    "claude.f5ask", "F5 lädt die ganze Claude-App neu. Alle Fenster springen dabei von ihren Desktops auf den Hauptbildschirm.`n`nClaude-App wirklich neu laden?",
    "cs.title", "Claude-Chat öffnen",
    "cs.hint", "➜ oder Enter: öffnen     Strg+Enter: als eigenes Fenster     #ordner im Suchfeld: nach Ordner filtern     Klick auf Spaltenkopf: sortieren     Esc: schließen",
    "cs.col.title", "Chat",
    "cs.col.time", "Zuletzt",
    "cs.col.open", "Offen",
    "cs.col.folder", "Ordner",
    "cs.folder.all", "Alle Ordner",
    "cs.folder.none", "Ohne Ordner",
    "cs.onlyopen", "nur offene",
    "cs.onlywait", "wartet auf mich",
    "cs.column", "Spalte {1}",
    "cs.todo", "Zu tun: {1}",
    "cs.alldesks", "allen Desktops",
    "cs.min", "vor {1} Min.",
    "cs.hour", "vor {1} Std.",
    "cs.yesterday", "gestern",
    "cs.notinbar", "Nicht in der Seitenleiste gefunden: in der linken Spalte geöffnet.",
    "cs.fail", "Nicht in der Seitenleiste dieser Claude-App gefunden.",
    "claude.tip.w", "● wartet auf Dich: {1}",
    "claude.tip.q", "◐ Frage offen: {1}",
    "claude.tip.r", "◌ läuft: {1}",
    "menu.zones", "Fensterbereiche (Strg+Alt+Ziffernblock) …",
    "menu.winfinder", "Fenster suchen (Strg+Alt+Ziffernblock +) …",
    "wf.title", "Fenster suchen",
    "sw.title", "Suche",
    "sw.tab.win", "Fenster",
    "sw.tab.chat", "Claude-Chats",
    "sw.tab.desk", "Claude auf diesem Desktop",
    "dc.col.screen", "Bildschirm",
    "dc.left", "Links", "dc.main", "Mitte", "dc.right", "Rechts", "dc.up", "Oben", "dc.down", "Unten",
    "dc.min", "minimiert",
    "dc.mainwin", "Claude (Hauptfenster)",
    "dc.hint", "Nummer oder Text tippen, Enter oder Klick: Fenster zeigen     Klick auf Spaltenkopf: sortieren     Esc: schließen",
    "wf.col.title", "Fenster",
    "wf.col.prog", "Programm",
    "wf.col.desk", "Desktop",
    "wf.hint", "➜ oder Enter: hinwechseln     Strg+Enter: auf diesen Desktop holen     Klick auf Spaltenkopf: sortieren     Esc: schließen",
    "snap.title", "Fensterbereiche",
    "snap.intro", "Strg+Alt+Ziffernblock legt das aktive Fenster in einen Bereich seines Bildschirms. Drückst Du dieselbe Taste noch einmal, kommt die nächste Stufe.`nJede Stufe ist eine Breite in Prozent von links nach rechts, etwa „0-25“ für das linke Viertel. Für einen Teil der Höhe „@“ und den Bereich von oben nach unten anfügen: „0-50@0-50“ ist das Viertel oben links. Ohne „@“ volle Höhe.",
    "snap.measure", "Messen: Zieh dieses Fenster an den Kanten auf die gewünschte Größe (auch oben in der Titelleiste), oder ordne andere Fenster an und klick sie nacheinander an:",
    "snap.meas.self", "Dieses Fenster (Strg = ganze %):",
    "snap.meas.other", "Zuletzt aktives Fenster:",
    "snap.copy", "Kopieren",
    "snap.saveclose", "Speichern und schließen",
    "snap.full", "Taste {1} hat schon acht Stufen.",
    "snap.moved", "„{1}“ liegt jetzt bei Taste {2}. Speichern nicht vergessen.",
    "snap.saved", "Gespeichert. Die Tasten arbeiten jetzt mit diesen Stufen.",
    "snap.copied", "{1} in der Zwischenablage",
    "snap.add", "+ neue Stufe",
    "snap.nowin", "Klick ein Fenster an, dann steht hier seine Lage.",
    "snap.hint", "Stufe anklicken = bearbeiten, auf eine andere Taste ziehen = verschieben. Enter übernimmt, leer lassen und Enter löscht sie. In „+ neue Stufe“ eingeben oder einfügen und Enter. Esc bricht das Bearbeiten ab. Gespeichert wird erst mit „Speichern“.",
    "snap.keys", "Tasten Strg+Alt+Ziffernblock benutzen (dazu Strg+Alt+Bild↓ minimieren, Strg+Alt+Bild↑ wiederherstellen)",
    "snap.drag", "Drag'n'Go: Fenster mit gedrückter Strg+Alt ziehen zeigt den Bereich und legt es dort ab",
    "snap.key", "Taste {1}",
    "snap.save", "Speichern",
    "snap.reset", "Vorgaben",
    "snap.cancel", "Schließen",
    "snap.bad", "Taste {1}: „{2}“ ist keine gültige Stufe. Beispiel: 0-25; 0-30; 75-100@0-50",
    "menu.calmswitch", "Strg+Win+Pfeil ohne Animation wechseln",
    "menu.snow", "❄ Schnee",
    "menu.snow.auto", "Automatisch (1. Advent bis 26. Dezember)",
    "menu.snow.on", "An",
    "menu.snow.off", "Aus",
    "menu.set.even", "Gleich breit verteilen",
    "menu.claude.spread", "Auf Bildschirme verteilen",
    "menu.claude.gather", "Chats dieses Projekts hierher holen",
    "menu.claude.close", "Alle Chatfenster schließen …",
    "menu.claude.plugin", "Status-Plugin für Claude Code einrichten …",
    "plugin.intro", "Das Plugin liegt jetzt in:`n{1}`n`nInstalliert wird es mit diesen zwei Befehlen (in jeder Claude-Instanz einmal):",
    "plugin.after", "„Jetzt installieren“ führt sie in einem Konsolenfenster für die Standard-Instanz von Claude aus. Für eine weitere Instanz (eigener CLAUDE_CONFIG_DIR) die Befehle kopieren und dort ausführen. Danach die Claude-App neu starten: Ab dann melden die Sitzungen ihren Stand sofort.",
    "plugin.install", "Jetzt installieren",
    "plugin.copy", "Befehle kopieren",
    "plugin.copied", "Befehle in der Zwischenablage",
    "plugin.close", "Schließen",
    "plugin.restart", "Fertig. Bitte die Claude-App neu starten.",
    "plugin.fail", "Das Plugin konnte nicht angelegt werden:`n{1}",
    "claude.closeask", "{1} ausgedockte Claude-Fenster auf allen Desktops schließen?`n`nNur die Hauptfenster bleiben offen.",
    "claude.closenone", "Keine ausgedockten Claude-Fenster offen",
    "claude.closed", "{1} Claude-Fenster geschlossen",
    "menu.claude.tags", "Projektkürzel dieses Desktops: {1} …",
    "prompt.ctag.title", "Projektkürzel für „{1}“",
    "prompt.ctag.found", "In den Chats auf diesem Desktop gefunden: {1}",
    "prompt.ctag.text", "Kürzel der Claude-Chats, die auf diesen Desktop gehören (wie im Titel in eckigen Klammern). Mehrere durch Komma oder Semikolon trennen, z. B. kapierbar, Privat. Leer lassen: automatisch erkennen.",
    "menu.claude.front", "Claude-Chats nach vorne holen",
    "claude.tile.tip", "Claude-Chats dieses Desktops`nKlick: nach vorne · Alt + Klick: ordnen · Strg + Klick: bündig · Strg + Umschalt + Klick: auf Bildschirme verteilen · Rechtsklick: mehr",
    "set.evened", "„{1}“ gleich breit verteilt · {2} Fenster auf {3} Bildschirm(en)",
    "claude.spread", "{1} Claude-Fenster [{2}] auf {3} Bildschirm(e) verteilt",
    "sc.k.setalt", "{1} + Klick auf eine Kachel",
    "sc.d.setalt", "Claude-Chats auf jedem Bildschirm gleich breit verteilen (auch auf einem leeren Platz)",
    "claude.gathered", "{1} Claude-Fenster [{2}] verteilt · {3} von anderen Desktops geholt",
    "claude.none", "Keine Claude-Fenster mit [{1}] gefunden",
    "claude.sent", "{1} Claude-Fenster [{2}] dorthin geschickt und verteilt",
    "claude.distributed", "{1} Claude-Fenster auf {2} Projekt-Desktop(s) verteilt",
    "claude.distnone", "Hier liegen keine Claude-Chats, die zu einem anderen Desktop gehören",
    "menu.set.overwrite", "Mit aktueller Anordnung überschreiben",
    "menu.set.rename", "Umbenennen",
    "menu.set.delete", "Löschen",
    "set.title", "DeskTabs: Fensteranordnung",
    "set.nameq", "Name für die Anordnung der {1} Fenster auf „{2}“:",
    "set.defname", "Anordnung {1}",
    "set.none", "Auf diesem Desktop ist gerade kein Fenster zu sehen, das sich merken ließe.",
    "set.saved", "Anordnung „{1}“ gespeichert · {2} Fenster",
    "set.partial", "„{1}“ · {2} von {3} Fenstern gefunden",
    "set.nonefound", "„{1}“ · keins der Fenster ist gerade offen",
    "set.renameq", "Neuer Name für „{1}“:",
    "set.deleteq", "Anordnung „{1}“ löschen?",
    "set.tidied", "„{1}“ bündig ausgerichtet · {2} Fenster auf {3} Bildschirm(en)",
    "set.updated", "„{1}“ aktualisiert · {2} Fenster",
    "set.pickname", "Name der Anordnung auf „{1}“:",
    "set.picklist", "Welche Fenster gehören dazu? (oberstes zuerst)",
    "set.col.title", "Fenster",
    "set.col.exe", "Programm",
    "set.cancel", "Abbrechen",
    "menu.set.pick", "Fenster auswählen…",
    "set.tip", "Klick: nach vorne · Umschalt + Klick: aktuellen Stand speichern · Rechtsklick: mehr",
    "menu.set.front", "„{1}“ nach vorne holen",
    "prompt.newdesk.title", "Neuer Desktop",
    "prompt.newdesk.text", "Name des neuen Desktops (leer lassen: Windows vergibt „Desktop N“):",
    "newdesk.create", "Neu anlegen",
    "newdesk.cancel", "Abbrechen",
    "newdesk.reopen", "Oder einen geschlossenen Desktop wieder öffnen (Name, Farbe, Symbol und Platz wie vorher):",
    "newdesk.closedon", "geschlossen am {1}",
    "menu.tab.rename", "Umbenennen…",
    "prompt.rename.title", "„{1}“ umbenennen",
    "prompt.rename.text", "Neuer Name. Farbe, Symbol, Kürzel und Kompakt-Einstellung ziehen mit:",
    "menu.tab.remove", "Desktop entfernen…",
    "menu.tab.home", "Als Standard-Desktop festlegen",
    "home.set", "„{1}“ ist jetzt der Standard-Desktop",
    "ask.remove.windows", "Desktop „{1}“ entfernen?`n`nWindows schließt dabei keine Fenster: Die {2} Fenster darauf wandern nach „{3}“.`n`nFarbe, Symbol und Kürzel bleiben gespeichert und sind wieder da, wenn Du erneut einen Desktop „{1}“ anlegst.",
    "ask.remove.empty", "Desktop „{1}“ entfernen? Es liegen keine Fenster darauf.`n`nFarbe, Symbol und Kürzel bleiben gespeichert und sind wieder da, wenn Du erneut einen Desktop „{1}“ anlegst.",
    "menu.tab.compact", "Kompakt anzeigen (nur Symbol)",
    "menu.tab.look", "Darstellung",
    "menu.tab.look.normal", "Wie alle Tabs (Ansicht)",
    "menu.tab.look.short", "Kürzel „{1}“",
    "menu.tab.look.shortask", "Kürzel…",
    "menu.tab.look.icon", "Nur Symbol",
    "menu.pin.untick", "Haken entfernen: nur noch auf „{1}“ anzeigen",
    "tip.appunpinnedto", "„{1}“ nicht mehr auf allen Desktops, dieses Fenster jetzt auf „{2}“",
    "tip.apppinned", "„{1}“ wird auf allen Desktops angezeigt (Einstellung der ganzen App, ändern per Rechtsklick auf ≡)",
    "tip.movedunpinned", "„{1}“ nach „{2}“ verschoben, jetzt nur noch dort statt auf allen Desktops",
    "tip.unpinned", "„{1}“ nur noch auf „{2}“",
    "tip.pinned", "„{1}“ wird jetzt auf allen Desktops angezeigt",
    "tip.appunpinned", "Fenster von „{1}“ nicht mehr auf allen Desktops",
    "tip.apppinnednow", "Alle Fenster von „{1}“ jetzt auf allen Desktops",
    "tip.droppin", "Loslassen: Fenster auf allen Desktops anzeigen",
    "tip.dropunpin", "Loslassen: Fenster nur noch auf „{1}“ anzeigen",
    "tip.dropmoveunpin", "Loslassen: Fenster nur noch auf „{1}“ statt auf allen Desktops",
    "menu.tab.onlyhere", "„{1}“ nur auf diesem Desktop anzeigen",
    "menu.pin.window", "„{1}“ auf allen Desktops anzeigen",
    "menu.pin.app", "Alle Fenster von „{1}“ auf allen Desktops",
    "menu.hotkeys.ctrlshiftclick", "Strg + Umschalt + Klick auf einen Tab: aktives Fenster mitnehmen und dorthin wechseln",
    "menu.hotkeys.shiftclick", "Umschalt + Klick auf einen Tab: aktives Fenster dorthin schicken",
    "tip.dropmove", "Loslassen: Fenster nach „{1}“ verschieben",
    "menu.dragtotab", "Fenster an der Titelleiste auf einen Tab ziehen = dorthin verschieben",
    "menu.zorder", "Fensterreihenfolge je Desktop wiederherstellen",
    "menu.tab.fetch", "Fenster hierher holen",
    "key.backspace", "Rücktaste",
    "menu.hotkeys.back", "{1}: zurück zum letzten Desktop (auch Mittelklick auf die Leiste)",
    "menu.hotkeys.move", "{1}: aktives Fenster dorthin schicken",
    "menu.attention", "Punkt am Tab, wenn ein Programm auf einem anderen Desktop blinkt",
    "menu.quietflash", "…dabei nicht in der Taskleiste blinken (ein Klick darauf wechselt sonst den Desktop)",
    "tip.moved", "„{1}“ verschoben nach „{2}“",
    "menu.tab.movehere", "„{1}“ hierher verschieben",
    "alert.switched.noproc", "Desktop gewechselt zu „{1}“, nicht von Dir",
    "alert.switched", "Desktop gewechselt zu „{1}“, im Vordergrund: {2}",
    "menu.switchalert", "Desktop-Wechsel durch andere Programme melden",
    "menu.timelog.open", "Ordner öffnen",
    "menu.timelog.on", "Aufzeichnen",
    "menu.more", "Weitere Einstellungen",
    "menu.hotkeys.mods", "Zusatztasten:",
    "menu.numbers", "Nummern",
    "menu.icons.show", "Anzeigen",
    "menu.icons", "Symbole",
    "err.dll_missing", "VirtualDesktopAccessor.dll nicht gefunden:`n{1}",
    "err.dll_load",    "Die DLL konnte nicht geladen werden.",
    "tray.rebuild",    "Leiste neu aufbauen",
    "tray.resetpos",   "Position zurücksetzen",
    "tray.exit",       "Beenden",
    "view.tip",        "Ansicht: {1}",
    "view.auto",       "automatisch ({1})",
    "level.full",      "Symbol und Name",
    "level.short",     "Symbol und Kurzname",
    "level.icon",      "Nur Symbol oder Kürzel",
    "level.big",       "Nur großes Symbol",
    "level.bigtext",   "Großes Symbol und Name",
    "menu.settings",   "Einstellungen…",
    "menu.tab.short",  "Kürzel festlegen…",
    "menu.tab.color",  "Farbe",
    "menu.tab.icon",   "Symbol",
    "menu.icon.library", "Aus der Bibliothek…",
    "iconlib.title",   "Symbol für „{1}“",
    "iconlib.hint",    "Symbol anklicken. Es erscheint in der Farbe des Desktops. Suchen geht deutsch und englisch.",
    "iconlib.search",  "Suchen, z.B. Kalender, Ordner, Zeit…",
    "iconlib.count",   "{1} Symbole",
    "iconlib.t.files", "Dateien",
    "iconlib.t.time",  "Zeit",
    "iconlib.t.people", "Personen",
    "iconlib.t.comm",  "Nachrichten",
    "iconlib.t.media", "Medien",
    "iconlib.t.data",  "Daten",
    "iconlib.t.system", "System",
    "iconlib.t.places", "Orte",
    "iconlib.none",    "Kein Symbol gefunden.",
    "menu.icon.url",   "Von einer Webseite…",
    "menu.icon.file",  "Aus einer Bilddatei…",
    "menu.icon.clear", "Symbol entfernen",
    "prompt.iconurl.title", "Symbol für „{1}“",
    "prompt.iconurl.text", "Adresse der Webseite (leer = Symbol entfernen):",
    "dlg.ok",          "OK",
    "dlg.cancel",      "Abbrechen",
    "prompt.iconfile.title", "Bilddatei für „{1}“ wählen",
    "icon.fetching",   "Symbol wird geholt…",
    "err.icon_fetch",  "Von dieser Adresse konnte kein Symbol geladen werden.",
    "menu.color.custom", "Eigene Farbe…",
    "menu.color.default", "Farbe zurücksetzen",
    "menu.color.fromicon", "Aus dem Symbol übernehmen",
    "err.color_icon",  "Aus diesem Symbol lässt sich keine Farbe ableiten. Das geht nur bei Symbolen von einer Webseite oder aus einer Bilddatei.",
    "color.E5471D",    "Rot",
    "color.2E7D32",    "Grün",
    "color.1565C0",    "Blau",
    "color.6A1B9A",    "Violett",
    "color.EF6C00",    "Orange",
    "color.00838F",    "Petrol",
    "color.C2185B",    "Pink",
    "color.558B2F",    "Olivgrün",
    "menu.showindex",  "Vor dem Namen",
    "menu.colorcoding", "Farbbalken unter den Tabs",
    "menu.active",     "Aktiver Desktop",
    "menu.active.desktop", "Getönt in seiner Farbe",
    "menu.active.accent", "Getönt in der Akzentfarbe",
    "menu.active.solid", "Kräftig gefüllt in der Akzentfarbe",
    "menu.active.soliddesk", "Kräftig gefüllt in seiner Farbe",
    "menu.dividers",   "Trennstriche zwischen den Tabs",
    "menu.activebold", "Fett beschriften",
    "menu.badge",      "Als Badge am Symbol",
    "menu.noicon",     "Für Desktops ohne eigenes Symbol:",
    "menu.noicon.suggest", "Vorschlagssymbol",
    "menu.noicon.number", "Nummer",
    "menu.noicon.none", "Keins",
    "menu.icon.number", "Nummer als Symbol",
    "menu.view",       "Ansicht",
    "menu.view.auto",  "Automatisch (nach Platz)",
    "menu.theme",      "Hell oder dunkel",
    "menu.theme.auto", "Wie Windows",
    "menu.theme.light", "Hell",
    "menu.theme.dark", "Dunkel",
    "menu.hotkeys",    "Tastenkürzel",
    "menu.hotkeys.on", "Einschalten",
    "menu.hotkeys.off", "aus",
    "err.hotkey_mod",  "Mindestens eine Zusatztaste muss gewählt bleiben, sonst würden die blanken Zifferntasten belegt.",
    "key.ctrl",        "Strg",
    "key.win",         "Windows",
    "key.alt",         "Alt",
    "key.shift",       "Umschalt",
    "key.click",       "Klick",
    "err.hotkeys",     "Die Tastenkürzel konnten nicht registriert werden. Vermutlich belegt sie ein anderes Programm. Bitte einen anderen Modifikator wählen.",
    "menu.directjump", "Direkt springen statt durchblättern",
    "menu.snap",       "Beim Verschieben an der Taskleiste einrasten",
    "menu.timelog",    "Zeit-Log",
    "menu.language",   "Sprache",
    "menu.language.auto", "Wie Windows",
    "prompt.short.title", "Kürzel für „{1}“",
    "prompt.short.text", "Kurzname für die Kompakt-Ansicht (leer = keins):",
    "prompt.color.title", "Farbe für „{1}“",
    "prompt.color.text", "Hex-Farbe RRGGBB, z.B. E5471D:",
    "err.color",       "Ungültige Farbe. Bitte sechs Hex-Zeichen, z.B. E5471D.",
    "firstrun.title",  "DeskTabs läuft",
    "firstrun.text",   "Klick auf einen Tab wechselt den Desktop.`nRechtsklick öffnet alle Einstellungen: Symbole, Farben, Ansicht, Sprache.",
    "menu.help",       "Hilfe",
    "menu.help.docs",  "Anleitung und Dokumentation…",
    "menu.help.agents", "Anleitung für KI-Assistenten…",
    "menu.help.changelog", "Was ist neu (Änderungsverlauf)…",
    "menu.feedback.bug", "Fehler melden (GitHub)…",
    "menu.feedback.idea", "Idee einreichen (GitHub)…",
    "menu.feedback.mailbug", "Fehler per E-Mail melden…",
    "menu.feedback.mail", "Idee oder Frage per E-Mail…",
    "menu.update.check", "Nach Updates suchen…",
    "menu.update.auto", "Update-Hinweis anzeigen (täglich prüfen)",
    "menu.help.news", "Neu in dieser Version…",
    "menu.update.available", "Update {1} verfügbar…",
    "menu.about",      "Über DeskTabs…",
    "about.title",     "Über DeskTabs",
    "about.tagline",   "Klickbare Taskleisten-Buttons für virtuelle Desktops",
    "about.version",   "Version {1}",
    "about.author",    "von {1}",
    "about.license",   "Lizenz: GNU GPL v3 mit Namensnennung (siehe NOTICE). Quelltext frei verfügbar, ohne jede Gewährleistung. Weitergaben und Abwandlungen müssen „DeskTabs von Henning Pähtz“ nennen.",
    "about.components", "Enthält VirtualDesktopAccessor (MIT, Jari Pennanen){1}.`nSymbol-Bibliothek: Schrift „Segoe Fluent Icons“ von Windows; Symbolnamen aus der`nMicrosoft-Dokumentation (CC BY 4.0).",
    "about.ahk",       "und AutoHotkey v2 (GPL-2.0 oder später)",
    "about.website",   "Website",
    "about.github",    "Projekt auf GitHub",
    "about.feedback",  "Feedback geben",
    "about.check",     "Nach Updates suchen",
    "about.close",     "Schließen",
    "update.none",     "DeskTabs {1} ist aktuell.",
    "update.error",    "Update-Prüfung nicht möglich (keine Verbindung zu GitHub).",
    "upd.title",       "DeskTabs {1} ist verfügbar",
    "upd.sub",         "Mit einem Klick aktualisieren. Einstellungen und Zeit-Logs bleiben.",
    "upd.sub.page",    "Klick öffnet die Download-Seite.",
    "upd.btn",         "Jetzt aktualisieren",
    "upd.btn.page",    "Zum Download",
    "upd.loading",     "Update wird geladen…",
    "upd.loading.sub", "DeskTabs startet gleich neu.",
    "upd.failed",      "Update nicht möglich",
    "upd.failed.sub",  "Bitte von der Download-Seite installieren.",
    "news.title",      "Neu in DeskTabs {1}",
    "news.all",        "Alle Änderungen auf GitHub",
    "feedback.mail.subject.bug", "DeskTabs {1}: Fehlermeldung",
    "feedback.mail.subject.feedback", "DeskTabs {1}: Idee oder Frage",
    "feedback.mail.body.bug", "Hallo Henning,`n`nin DeskTabs ist mir das hier aufgefallen:`n`nWas passiert ist:`n`nWas ich erwartet hatte:`n`nSo lässt es sich nachstellen:`n1.`n2.`n3.`n`nViele Grüße",
    "feedback.mail.body.feedback", "Hallo Henning,`n`nzu DeskTabs habe ich folgende Idee oder Frage:`n`n`nViele Grüße"
)
global LANG_EN := Map(
    "menu.sub", "Sub-project",
    "menu.call.start", "Start timer",
    "menu.call.stop", "Stop timer ({1})",
    "call.stopq", "Stop?",
    "call.ended", "Timer stopped: {1}",
    "sc.d.call", "start or stop a timer for this desktop (all its time counts here, even when you switch)",
    "timer.note.title", "DeskTabs: timer note",
    "timer.note.text", "What was the timer for “{1}” ({2}) about? The note is optional.",
    "timer.note.recent", "Recent for this desktop · click to use · ✎ rename · × remove · right-click: pin",
    "timer.note.renameq", "New text for “{1}”:",
    "timer.note.retro", "“{1}” appears in {2} earlier entries of “{3}” in the time log.`n`nChange it to “{4}” there as well?`n`nYes: change everywhere   ·   No: only the suggestion`n`nDays already closed in other programs (such as ManicTime) do not change.",
    "timer.toast.saved", "Note “{1}” saved · {2}",
    "timer.toast.nonote", "Timer stopped · {1} · no note",
    "timer.note.hint", "For example “Call with Christian”. Your notes show up here as suggestions next time.",
    "timer.note.save", "Save",
    "timer.note.skip", "No note",
    "timer.note.pin", "Pin (always stays first)",
    "timer.note.unpin", "Unpin",
    "timer.note.edit", "Rename…",
    "timer.note.remove", "Remove",
    "menu.timelog.pause", "Pause the time log",
    "menu.report", "Time report…",
    "report.missing", "The template data\report.html is missing. Please reinstall DeskTabs or unpack the full package.",
    "report.failed", "The time report could not be opened:`n{1}",
    "menu.sub.current", "Sub-project: {1}",
    "menu.sub.none", "(none)",
    "sub.panel.none", "no sub-project",
    "menu.sub.add", "New sub-project…",
    "menu.sub.remove", "Remove",
    "prompt.sub.title", "Sub-project for “{1}”",
    "prompt.sub.text", "Name of the sub-project (a client, or “maintenance”). It becomes active right away:",
    "sc.k.altclick", "{1} + click a tab",
    "sc.k.ctrlclick", "{1} + click a tab",
    "sc.d.ctrlclick", "cycle this tab through: icon only, abbreviation (if set), back to normal",
    "sc.k.setclick", "Click a layout tile",
    "sc.d.setclick", "bring its windows to the front (right-click: all options)",
    "sc.k.setshift", "{1} + click a tile",
    "sc.d.setshift", "save everything visible right now as the layout's new state",
    "sc.k.setctrl", "{1} + click a tile",
    "sc.d.setctrl", "align all windows of the desktop flush (also on an empty slot)",
    "set.tidynone", "“{1}”: nothing to align, everything is flush already",
    "sc.d.altclick", "sub-projects: pick, add, remove (shown in the tab and in the time log)",
    "sc.k.clickactivesub", "Click the active tab",
    "sc.d.clickactivesub", "quick sub-project pick (if the desktop has any)",
    "menu.help.shortcuts", "Keyboard shortcuts and gestures…",
    "sc.title", "DeskTabs: keyboard shortcuts and gestures",
    "sc.hkoff", "The keyboard shortcuts are off right now (grey). Turn them on: right-click the bar › Keyboard shortcuts.",
    "sc.sec.switch", "Switch desktops",
    "sc.sec.windows", "Move windows",
    "sc.sec.desktops", "Manage desktops",
    "sc.sec.bar", "Bar",
    "sc.k.click", "Click a tab",
    "sc.d.click", "switch to that desktop",
    "sc.k.clickactive", "Click the active tab",
    "sc.d.clickactive", "open Task View (Win+Tab): all windows and desktops",
    "sc.k.wheel", "Mouse wheel over the bar",
    "sc.d.wheel", "page through the desktops",
    "sc.k.middle", "Middle-click the bar",
    "sc.d.back", "back to the desktop you last worked on",
    "sc.d.jump", "straight to desktop 1 to 10 (number row or numpad)",
    "sc.k.shiftclick", "{1} + click a tab",
    "sc.d.send", "send the active window there, you stay where you are",
    "sc.k.ctrlshiftclick", "{1} + {2} + click a tab",
    "sc.d.take", "take the active window along and switch there",
    "sc.k.dragwin", "Drag a window by its title bar onto a tab",
    "sc.d.dragwin", "move the window to that desktop",
    "sc.k.dragwingrip", "Drag a window by its title bar onto ≡",
    "sc.d.dragwingrip", "show it on all desktops (again: only here)",
    "sc.k.shiftgrip", "{1} + click ≡",
    "sc.d.shiftgrip", "show the active window on all desktops; {1} + click a tab: only there again",
    "sc.k.rtab", "Right-click a tab",
    "sc.d.rtabwin", "“Move … here” and “Bring a window here ›”",
    "sc.k.dragtab", "Drag a tab sideways",
    "sc.d.dragtab", "reorder desktops (like browser tabs)",
    "sc.k.rgrip", "Right-click ≡",
    "sc.d.rgrip", "new desktop, window on all desktops, all settings",
    "sc.d.rtabdesk", "rename, remove, icon, colour, abbreviation, compact",
    "sc.k.draggrip", "Drag ≡",
    "sc.d.draggrip", "move the bar (snaps to the taskbar)",
    "sc.k.ctrlwheel", "{1} + mouse wheel over the bar",
    "sc.d.ctrlwheel", "change the view level (name, abbreviation, icon)",
    "sc.k.hover", "Rest the mouse on a tab",
    "sc.d.hover", "full name, if the tab does not show all of it",
    "menu.activeshadow", "Shadow under the active tab",
    "menu.shape", "Shape:",
    "menu.shape.tabs", "Tabs",
    "menu.shape.register", "Register (tab hangs from the taskbar)",
    "menu.hotkeys.shiftdrag", "Drag a tab sideways: reorder desktops (like browser tabs)",
    "menu.newdesk", "New desktop…",
    "menu.set.save", "Save window layout…",
    "menu.set.tidy", "Align windows flush",
    "desk.aligned", "{1} windows aligned flush · {2} screen(s)",
    "desk.alignnone", "Nothing to align, everything is flush already",
    "desk.evened", "{1} Claude windows distributed · {2} screen(s)",
    "desk.evennone", "No Claude chats on this desktop",
    "sc.k.ctrlgrip", "{1} + click the grip ≡",
    "sc.d.ctrlgrip", "align all windows of the desktop flush",
    "sc.k.altgrip", "{1} + click the grip ≡",
    "sc.d.altgrip", "distribute the Claude chats evenly on each screen",
    "menu.claudecode", "Claude app features",
    "menu.dockstart", "Dock left of the Start button",
    "menu.chatstarter", "Chat search with Ctrl+Alt+Numpad 0",
    "menu.claudef5", "Ask before F5 in Claude",
    "menu.paneicons", "Mark artifacts, browser and documents in the taskbar",
    "claude.f5ask", "F5 reloads the whole Claude app. All its windows jump from their desktops to the main screen.`n`nReally reload the Claude app?",
    "cs.title", "Open Claude chat",
    "cs.hint", "➜ or Enter: open     Ctrl+Enter: as its own window     #folder in the search box: filter by folder     Click a column header: sort     Esc: close",
    "cs.col.title", "Chat",
    "cs.col.time", "Last active",
    "cs.col.open", "Open",
    "cs.col.folder", "Folder",
    "cs.folder.all", "All folders",
    "cs.folder.none", "No folder",
    "cs.onlyopen", "open only",
    "cs.onlywait", "waiting for me",
    "cs.column", "Column {1}",
    "cs.todo", "To do: {1}",
    "cs.alldesks", "all desktops",
    "cs.min", "{1} min ago",
    "cs.hour", "{1} h ago",
    "cs.yesterday", "yesterday",
    "cs.notinbar", "Not found in the sidebar: opened in the left column.",
    "cs.fail", "Not found in the sidebar of this Claude app.",
    "claude.tip.w", "● waiting for you: {1}",
    "claude.tip.q", "◐ open question: {1}",
    "claude.tip.r", "◌ running: {1}",
    "menu.zones", "Window zones (Ctrl+Alt+Numpad) …",
    "menu.winfinder", "Find window (Ctrl+Alt+Numpad +) …",
    "wf.title", "Find window",
    "sw.title", "Search",
    "sw.tab.win", "Windows",
    "sw.tab.chat", "Claude chats",
    "sw.tab.desk", "Claude on this desktop",
    "dc.col.screen", "Screen",
    "dc.left", "Left", "dc.main", "Centre", "dc.right", "Right", "dc.up", "Above", "dc.down", "Below",
    "dc.min", "minimized",
    "dc.mainwin", "Claude (main window)",
    "dc.hint", "Type a number or text, Enter or click: show the window     Click a column header: sort     Esc: close",
    "wf.col.title", "Window",
    "wf.col.prog", "Program",
    "wf.col.desk", "Desktop",
    "wf.hint", "➜ or Enter: go there     Ctrl+Enter: bring to this desktop     Click a column header: sort     Esc: close",
    "snap.title", "Window zones",
    "snap.intro", "Ctrl+Alt+Numpad puts the active window into a zone of its screen. Press the same key again for the next step.`nEach step is a width in percent from left to right, such as “0-25” for the left quarter. For part of the height add “@” and the range from top to bottom: “0-50@0-50” is the top left quarter. Without “@” full height.",
    "snap.measure", "Measure: drag this window's edges to the size you want (also shown in the title bar), or arrange other windows and click them one after another:",
    "snap.meas.self", "This window (Ctrl = whole %):",
    "snap.meas.other", "Last active window:",
    "snap.copy", "Copy",
    "snap.saveclose", "Save and close",
    "snap.full", "Key {1} already has eight steps.",
    "snap.moved", "“{1}” is now on key {2}. Remember to save.",
    "snap.saved", "Saved. The keys now use these steps.",
    "snap.copied", "{1} copied",
    "snap.add", "+ new step",
    "snap.nowin", "Click a window and its position shows here.",
    "snap.hint", "Click a step to edit it, drag it to another key to move it. Enter applies, leave it empty and press Enter to delete it. Type or paste into “+ new step” and press Enter. Esc cancels editing. Nothing is stored until you press Save.",
    "snap.keys", "Use Ctrl+Alt+Numpad keys (plus Ctrl+Alt+PgDn to minimize, Ctrl+Alt+PgUp to restore)",
    "snap.drag", "Drag'n'Go: dragging a window with Ctrl+Alt held shows the zone and drops it there",
    "snap.key", "Key {1}",
    "snap.save", "Save",
    "snap.reset", "Defaults",
    "snap.cancel", "Close",
    "snap.bad", "Key {1}: “{2}” is not a valid step. Example: 0-25; 0-30; 75-100@0-50",
    "menu.calmswitch", "Ctrl+Win+Arrow switches without animation",
    "menu.snow", "❄ Snow",
    "menu.snow.auto", "Automatic (first Sunday of Advent to 26 December)",
    "menu.snow.on", "On",
    "menu.snow.off", "Off",
    "menu.set.even", "Distribute evenly",
    "menu.claude.spread", "Spread across screens",
    "menu.claude.gather", "Bring this project's chats here",
    "menu.claude.close", "Close all chat windows …",
    "menu.claude.plugin", "Set up the status plugin for Claude Code …",
    "plugin.intro", "The plugin is now in:`n{1}`n`nIt is installed with these two commands (once in every Claude instance):",
    "plugin.after", "“Install now” runs them in a console window for the default Claude instance. For another instance (its own CLAUDE_CONFIG_DIR), copy the commands and run them there. Then restart the Claude app: from then on the sessions report their state immediately.",
    "plugin.install", "Install now",
    "plugin.copy", "Copy commands",
    "plugin.copied", "Commands copied",
    "plugin.close", "Close",
    "plugin.restart", "Done. Please restart the Claude app.",
    "plugin.fail", "The plugin could not be created:`n{1}",
    "claude.closeask", "Close {1} undocked Claude windows on all desktops?`n`nOnly the main windows stay open.",
    "claude.closenone", "No undocked Claude windows open",
    "claude.closed", "{1} Claude windows closed",
    "menu.claude.tags", "Project tags of this desktop: {1} …",
    "prompt.ctag.title", "Project tags for “{1}”",
    "prompt.ctag.found", "Found in the chats on this desktop: {1}",
    "prompt.ctag.text", "Tags of the Claude chats that belong on this desktop (as in the title, in square brackets). Separate several with commas or semicolons, e.g. acme, private. Leave empty: detect automatically.",
    "menu.claude.front", "Bring Claude chats to the front",
    "claude.tile.tip", "Claude chats on this desktop`nClick: to the front · Alt + click: arrange · Ctrl + click: flush · Ctrl + Shift + click: spread across screens · Right-click: more",
    "set.evened", "“{1}” distributed evenly · {2} windows on {3} screen(s)",
    "claude.spread", "{1} Claude windows [{2}] spread over {3} screen(s)",
    "sc.k.setalt", "{1} + click a tile",
    "sc.d.setalt", "distribute the Claude chats evenly on each screen (also on an empty slot)",
    "claude.gathered", "{1} Claude windows [{2}] distributed · {3} brought from other desktops",
    "claude.none", "No Claude windows with [{1}] found",
    "claude.sent", "{1} Claude windows [{2}] sent there and spread",
    "claude.distributed", "{1} Claude windows sent to {2} project desktop(s)",
    "claude.distnone", "No Claude chats here that belong to another desktop",
    "menu.set.overwrite", "Overwrite with current layout",
    "menu.set.rename", "Rename",
    "menu.set.delete", "Delete",
    "set.title", "DeskTabs: window layout",
    "set.nameq", "Name for the layout of the {1} windows on “{2}”:",
    "set.defname", "Layout {1}",
    "set.none", "No window on this desktop could be saved right now.",
    "set.saved", "Layout “{1}” saved · {2} windows",
    "set.partial", "“{1}” · found {2} of {3} windows",
    "set.nonefound", "“{1}” · none of its windows is open",
    "set.renameq", "New name for “{1}”:",
    "set.deleteq", "Delete layout “{1}”?",
    "set.tidied", "“{1}” aligned · {2} windows on {3} screen(s)",
    "set.updated", "“{1}” updated · {2} windows",
    "set.pickname", "Name of the layout on “{1}”:",
    "set.picklist", "Which windows belong to it? (topmost first)",
    "set.col.title", "Window",
    "set.col.exe", "Program",
    "set.cancel", "Cancel",
    "menu.set.pick", "Choose windows…",
    "set.tip", "Click: bring to front · Shift + click: save current state · Right-click: more",
    "menu.set.front", "Bring “{1}” to front",
    "prompt.newdesk.title", "New desktop",
    "prompt.newdesk.text", "Name of the new desktop (leave empty and Windows calls it “Desktop N”):",
    "newdesk.create", "Create",
    "newdesk.cancel", "Cancel",
    "newdesk.reopen", "Or reopen a closed desktop (name, colour, icon and position as before):",
    "newdesk.closedon", "closed on {1}",
    "menu.tab.rename", "Rename…",
    "prompt.rename.title", "Rename “{1}”",
    "prompt.rename.text", "New name. Colour, icon, abbreviation and compact setting move along:",
    "menu.tab.remove", "Remove desktop…",
    "menu.tab.home", "Set as default desktop",
    "home.set", "“{1}” is now the default desktop",
    "ask.remove.windows", "Remove the desktop “{1}”?`n`nWindows closes no windows when doing so: its {2} windows move to “{3}”.`n`nColour, icon and abbreviation stay saved and come back if you create a desktop called “{1}” again.",
    "ask.remove.empty", "Remove the desktop “{1}”? There are no windows on it.`n`nColour, icon and abbreviation stay saved and come back if you create a desktop called “{1}” again.",
    "menu.tab.compact", "Compact (icon only)",
    "menu.tab.look", "Appearance",
    "menu.tab.look.normal", "Like all tabs (View)",
    "menu.tab.look.short", "Abbreviation “{1}”",
    "menu.tab.look.shortask", "Abbreviation…",
    "menu.tab.look.icon", "Icon only",
    "menu.pin.untick", "Untick to show it only on “{1}”",
    "tip.appunpinnedto", "“{1}” no longer on all desktops, this window is now on “{2}”",
    "tip.apppinned", "“{1}” is shown on all desktops (setting of the whole app, change it with a right-click on ≡)",
    "tip.movedunpinned", "Moved “{1}” to “{2}”, now only there instead of on all desktops",
    "tip.unpinned", "“{1}” now only on “{2}”",
    "tip.pinned", "“{1}” is now shown on all desktops",
    "tip.appunpinned", "Windows of “{1}” no longer on all desktops",
    "tip.apppinnednow", "All windows of “{1}” now on all desktops",
    "tip.droppin", "Release to show the window on all desktops",
    "tip.dropunpin", "Release to show the window only on “{1}”",
    "tip.dropmoveunpin", "Release to show the window only on “{1}” instead of all desktops",
    "menu.tab.onlyhere", "Show “{1}” only on this desktop",
    "menu.pin.window", "Show “{1}” on all desktops",
    "menu.pin.app", "All windows of “{1}” on all desktops",
    "menu.hotkeys.ctrlshiftclick", "Ctrl + Shift + click a tab: take the active window along and switch there",
    "menu.hotkeys.shiftclick", "Shift + click a tab: send the active window there",
    "tip.dropmove", "Release to move the window to “{1}”",
    "menu.dragtotab", "Drag a window by its title bar onto a tab to move it there",
    "menu.zorder", "Restore each desktop's window order",
    "menu.tab.fetch", "Bring a window here",
    "key.backspace", "Backspace",
    "menu.hotkeys.back", "{1}: back to the last desktop (or middle-click the bar)",
    "menu.hotkeys.move", "{1}: send the active window there",
    "menu.attention", "Dot on the tab when an app on another desktop wants attention",
    "menu.quietflash", "…and keep it out of the taskbar (clicking it would switch desktops)",
    "tip.moved", "Moved “{1}” to “{2}”",
    "menu.tab.movehere", "Move “{1}” here",
    "alert.switched.noproc", "Switched to “{1}”, not by you",
    "alert.switched", "Switched to “{1}”, now in front: {2}",
    "menu.switchalert", "Flag desktop switches made by other apps",
    "menu.timelog.open", "Open folder",
    "menu.timelog.on", "Record",
    "menu.more", "More settings",
    "menu.hotkeys.mods", "Modifier keys:",
    "menu.numbers", "Numbers",
    "menu.icons.show", "Show",
    "menu.icons", "Icons",
    "err.dll_missing", "VirtualDesktopAccessor.dll not found:`n{1}",
    "err.dll_load",    "The DLL could not be loaded.",
    "tray.rebuild",    "Rebuild bar",
    "tray.resetpos",   "Reset position",
    "tray.exit",       "Exit",
    "view.tip",        "View: {1}",
    "view.auto",       "automatic ({1})",
    "level.full",      "Icon and name",
    "level.short",     "Icon and short name",
    "level.icon",      "Icon or abbreviation only",
    "level.big",       "Large icon only",
    "level.bigtext",   "Large icon and name",
    "menu.settings",   "Settings…",
    "menu.tab.short",  "Set abbreviation…",
    "menu.tab.color",  "Colour",
    "menu.tab.icon",   "Icon",
    "menu.icon.library", "From the library…",
    "iconlib.title",   "Icon for “{1}”",
    "iconlib.hint",    "Click an icon. It is drawn in the desktop's colour. Search works in English and German.",
    "iconlib.search",  "Search, e.g. calendar, folder, time…",
    "iconlib.count",   "{1} icons",
    "iconlib.t.files", "Files",
    "iconlib.t.time",  "Time",
    "iconlib.t.people", "People",
    "iconlib.t.comm",  "Messages",
    "iconlib.t.media", "Media",
    "iconlib.t.data",  "Data",
    "iconlib.t.system", "System",
    "iconlib.t.places", "Places",
    "iconlib.none",    "No icon found.",
    "menu.icon.url",   "From a website…",
    "menu.icon.file",  "From an image file…",
    "menu.icon.clear", "Remove icon",
    "prompt.iconurl.title", "Icon for “{1}”",
    "prompt.iconurl.text", "Website address (empty = removes the icon):",
    "dlg.ok",          "OK",
    "dlg.cancel",      "Cancel",
    "prompt.iconfile.title", "Choose an image file for “{1}”",
    "icon.fetching",   "Fetching icon…",
    "err.icon_fetch",  "No icon could be loaded from that address.",
    "menu.color.custom", "Custom colour…",
    "menu.color.default", "Reset colour",
    "menu.color.fromicon", "Take from the icon",
    "err.color_icon",  "No colour could be derived from this icon. That only works for icons fetched from a website or loaded from an image file.",
    "color.E5471D",    "Red",
    "color.2E7D32",    "Green",
    "color.1565C0",    "Blue",
    "color.6A1B9A",    "Purple",
    "color.EF6C00",    "Orange",
    "color.00838F",    "Teal",
    "color.C2185B",    "Pink",
    "color.558B2F",    "Olive",
    "menu.showindex",  "Before the name",
    "menu.colorcoding", "Colour bar under each tab",
    "menu.active",     "Active desktop",
    "menu.active.desktop", "Tinted in its own colour",
    "menu.active.accent", "Tinted in the accent colour",
    "menu.active.solid", "Solid fill in the accent colour",
    "menu.active.soliddesk", "Solid fill in its own colour",
    "menu.dividers",   "Dividers between tabs",
    "menu.activebold", "Bold label",
    "menu.badge",      "As a badge on the icon",
    "menu.noicon",     "For desktops without their own icon:",
    "menu.noicon.suggest", "Suggested icon",
    "menu.noicon.number", "Number",
    "menu.noicon.none", "None",
    "menu.icon.number", "Number as icon",
    "menu.view",       "View",
    "menu.view.auto",  "Automatic (by available space)",
    "menu.theme",      "Light or dark",
    "menu.theme.auto", "Match Windows",
    "menu.theme.light", "Light",
    "menu.theme.dark", "Dark",
    "menu.hotkeys",    "Keyboard shortcuts",
    "menu.hotkeys.on", "Turn on",
    "menu.hotkeys.off", "off",
    "err.hotkey_mod",  "At least one modifier has to stay selected, otherwise the plain number keys would be taken.",
    "key.ctrl",        "Ctrl",
    "key.win",         "Windows",
    "key.alt",         "Alt",
    "key.shift",       "Shift",
    "key.click",       "click",
    "err.hotkeys",     "The shortcuts could not be registered. Another program probably uses them. Please pick a different modifier.",
    "menu.directjump", "Jump directly instead of stepping through",
    "menu.snap",       "Snap to the taskbar when moving",
    "menu.timelog",    "Time log",
    "menu.language",   "Language",
    "menu.language.auto", "Match Windows",
    "prompt.short.title", "Abbreviation for “{1}”",
    "prompt.short.text", "Short name for the compact levels (empty = none):",
    "prompt.color.title", "Colour for “{1}”",
    "prompt.color.text", "Hex colour RRGGBB, e.g. E5471D:",
    "err.color",       "Invalid colour. Please use six hex digits, e.g. E5471D.",
    "firstrun.title",  "DeskTabs is running",
    "firstrun.text",   "Click a tab to switch desktops.`nRight-click opens every setting: icons, colours, view, language.",
    "menu.help",       "Help",
    "menu.help.docs",  "Guide and documentation…",
    "menu.help.agents", "Guide for AI assistants…",
    "menu.help.changelog", "What's new (changelog)…",
    "menu.feedback.bug", "Report a bug (GitHub)…",
    "menu.feedback.idea", "Suggest an idea (GitHub)…",
    "menu.feedback.mailbug", "Report a bug by e-mail…",
    "menu.feedback.mail", "Send an idea or question by e-mail…",
    "menu.update.check", "Check for updates…",
    "menu.update.auto", "Show update notice (checks daily)",
    "menu.help.news", "New in this version…",
    "menu.update.available", "Update {1} available…",
    "menu.about",      "About DeskTabs…",
    "about.title",     "About DeskTabs",
    "about.tagline",   "Clickable taskbar buttons for virtual desktops",
    "about.version",   "Version {1}",
    "about.author",    "by {1}",
    "about.license",   "License: GNU GPL v3 with attribution (see NOTICE). Source code freely available, without any warranty. Copies and modified versions must credit “DeskTabs by Henning Pähtz”.",
    "about.components", "Includes VirtualDesktopAccessor (MIT, Jari Pennanen){1}.`nIcon library: the Windows font “Segoe Fluent Icons”; icon names from the`nMicrosoft documentation (CC BY 4.0).",
    "about.ahk",       "and AutoHotkey v2 (GPL-2.0 or later)",
    "about.website",   "Website",
    "about.github",    "Project on GitHub",
    "about.feedback",  "Give feedback",
    "about.check",     "Check for updates",
    "about.close",     "Close",
    "update.none",     "DeskTabs {1} is up to date.",
    "update.error",    "Could not check for updates (no connection to GitHub).",
    "upd.title",       "DeskTabs {1} is available",
    "upd.sub",         "Update with one click. Settings and time logs are kept.",
    "upd.sub.page",    "Click to open the download page.",
    "upd.btn",         "Update now",
    "upd.btn.page",    "Download",
    "upd.loading",     "Downloading the update…",
    "upd.loading.sub", "DeskTabs restarts in a moment.",
    "upd.failed",      "Update not possible",
    "upd.failed.sub",  "Please install it from the download page.",
    "news.title",      "New in DeskTabs {1}",
    "news.all",        "All changes on GitHub",
    "feedback.mail.subject.bug", "DeskTabs {1}: bug report",
    "feedback.mail.subject.feedback", "DeskTabs {1}: idea or question",
    "feedback.mail.body.bug", "Hello Henning,`n`nI ran into this in DeskTabs:`n`nWhat happened:`n`nWhat I expected:`n`nHow to reproduce it:`n1.`n2.`n3.`n`nBest regards",
    "feedback.mail.body.feedback", "Hello Henning,`n`nhere is my idea or question about DeskTabs:`n`n`nBest regards"
)
global LANG := LANG_EN          ; aktive Texte (wird in InitLanguage gesetzt)
global gLangCode := "en"

; Sprache bestimmen: CONF/settings.ini "Language", sonst Windows-Anzeigesprache.
; A_Language ist der Hex-Code der Windows-UI-Sprache (0407 = Deutsch, ...).
InitLanguage() {
    global LANG, LANG_DE, LANG_EN, gLangCode
    code := CONF["Language"]
    ov := IniRead(CONF["IniPath"], "View", "Language", "")
    if (ov != "")
        code := ov
    if (code = "auto") {
        deCodes := "0407,0807,0c07,1007,1407"           ; Deutschland, Schweiz, Oesterreich, Luxemburg, Liechtenstein
        code := InStr(deCodes, A_Language) ? "de" : "en"
    }
    gLangCode := code
    ; eingebaute Basis (unbekannte Codes starten auf Englisch), dann lang\<code>.ini drueber
    LANG := (code = "de") ? LANG_DE.Clone() : LANG_EN.Clone()
    file := A_ScriptDir "\lang\" code ".ini"
    if FileExist(file) {
        try {
            Loop Parse, FileRead(file, "UTF-8"), "`n", "`r" {
                line := Trim(A_LoopField)
                if (line = "" || SubStr(line, 1, 1) = ";" || SubStr(line, 1, 1) = "[")
                    continue
                eq := InStr(line, "=")
                if (eq > 1)
                    LANG[Trim(SubStr(line, 1, eq - 1))] := StrReplace(Trim(SubStr(line, eq + 1)), "\n", "`n")
            }
        }
    }
}

; Text holen und Platzhalter {1}, {2} ... fuellen; fehlende Schluessel fallen auf Englisch, dann auf den Schluessel zurueck
T(key, args*) {
    global LANG, LANG_EN
    s := LANG.Has(key) ? LANG[key] : (LANG_EN.Has(key) ? LANG_EN[key] : key)
    return args.Length ? Format(s, args*) : s
}

; ------------------------------- Start --------------------------------------
if (A_Args.Length && A_Args[1] = "/hook")            ; von Claude Code gestartet (Plugin desktabs-status)
    ClaudeHookMain()
if (A_Args.Length && A_Args[1] = "/claudestat")      ; Hilfsprozess (siehe ClaudeStatHelper), nie eine Leiste
    ClaudeStatHelper(A_Args.Length > 1 ? Integer(A_Args[2]) : 0)
if (A_Args.Length && A_Args[1] = "/cmd")
    CmdForward()
Main()

Main() {
    global VDA, MyGui
    OnError(LogErr)
    ReplaceOtherInstance()
    OnMessage(0x4A, OnCopyData)             ; WM_COPYDATA: Befehle von DeskTabs.exe /cmd ...
    NormalizeIniEncoding()
    InitLanguage()
    if !FileExist(CONF["DllPath"]) {
        MsgBox(T("err.dll_missing", CONF["DllPath"]), "DeskTabs", 0x10)
        ExitApp
    }
    VDA := DllCall("LoadLibrary", "Str", CONF["DllPath"], "Ptr")
    if !VDA {
        MsgBox(T("err.dll_load"), "DeskTabs", 0x10)
        ExitApp
    }
    ApplyIniOverrides()                      ; gemerkte Einstellungen aus settings.ini [View]
    MigrateLogs()                            ; alte Zeit-Log-Dateien in den Unterordner
    SyncDesktopIds()                         ; in Windows umbenannt, waehrend DeskTabs aus war?
    ApplyTheme()                             ; Farbsatz passend zum Windows-Theme
    BuildBar()
    ApplyWindowHooks()                       ; Pin auf alle Desktops + Change-Hook
    OnMessage(MSG_VD_CHANGED, OnDesktopChanged)
    if (CONF["WheelSwitch"])
        OnMessage(0x020A, OnWheel)          ; WM_MOUSEWHEEL
    OnMessage(0x0205, OnRButtonUp)          ; WM_RBUTTONUP -> Kontextmenue
    OnMessage(0x0208, OnMButtonUp)          ; WM_MBUTTONUP -> zurueck zum letzten Desktop
    ; Fallback-Timer (falls Hook mal nichts meldet) + Namen + Desktop-Anzahl frisch halten
    SetTimer(Refresh, 1200)
    ; Backstop: im Vordergrund halten (gegen z-Order-Verdraengung)
    SetTimer(AssertTop, 250)
    ; Sofort reagieren, wenn ein Fenster nach vorne kommt -> kein Flackern
    gWinEventCb := CallbackCreate(WinEventProc)
    ; EVENT_SYSTEM_FOREGROUND (0x0003), WINEVENT_OUTOFCONTEXT (0)
    gWinEventHook := DllCall("SetWinEventHook", "UInt", 0x0003, "UInt", 0x0003
        , "Ptr", 0, "Ptr", gWinEventCb, "UInt", 0, "UInt", 0, "UInt", 0, "Ptr")
    ; Hover-Effekt
    SetTimer(HoverTick, 60)
    ; Vollbild-Erkennung (Leiste aus-/einblenden)
    if (CONF["AutoHideFullscreen"])
        SetTimer(FullscreenTick, 500)
    LogOffGap()                              ; Zeit-Log: Zeit seit dem letzten Eintrag als "off" nachtragen
    RestoreCall()                            ; laufendes Gespraech nach einem Neustart fortsetzen
    UpdateHighlight()                        ; oeffnet auch das erste Zeit-Log-Segment
    ; Zeit-Log: Sperren/Entsperren des Bildschirms als Pause erkennen (immer
    ; registrieren, TimeLog kann zur Laufzeit ueber das Menue eingeschaltet werden)
    DllCall("Wtsapi32\WTSRegisterSessionNotification", "Ptr", A_ScriptHwnd, "UInt", 0)
    OnMessage(0x0218, OnPowerBroadcast)      ; WM_POWERBROADCAST: Ruhezustand als Luecke im Zeit-Log
    OnMessage(0x0202, CallPillUp)            ; Klick auf die Gespraechs-Pille
    OnMessage(0x0020, CallPillCursor)
    OnMessage(0x02B1, OnSessionChange)      ; WM_WTSSESSION_CHANGE
    BuildTray()
    OnMessage(0x0202, CardUp)                ; Klicks in die Hinweis-Karten
    OnMessage(0x0020, CardSetCursor)
    OnMessage(0x020A, CardWheel)             ; Mausrad: lange Neuigkeiten scrollen
    global gWasWelcomed := IniRead(CONF["IniPath"], "State", "Welcomed", "")   ; vor FirstRunHint lesen
    SetTimer(NewsAfterUpdate, -4000)         ; erster Start nach einem Update: was ist neu
    SetTimer(AutoUpdateTick, -20000)         ; Update-Pruefung 20 s nach dem Start, hoechstens einmal pro Tag
    SetTimer(FirstRunHint, -1500)            ; beim allerersten Start kurz erklaeren, wo die Einstellungen sind
    ApplyHotkeys()                           ; Direktsprung-Tasten, falls eingeschaltet
    InitSwitchWatch()                        ; Windows-Tastenkuerzel fuer Wechsel mitbekommen
    ApplyCalmSwitch()                        ; ggf. Strg+Win+Pfeil selbst uebernehmen (ohne Animation)
    SetTimer(DockWatch, 2000)                ; Start-Knopf wandert mit der Zahl der Taskleisten-Symbole
    SetTimer(ClaudePaneIconTick, 4000)       ; Artefakt-, Browser- und Dokumentfenster der Claude-App kennzeichnen
    InitShowWatch()                          ; neue Fenster, die Windows nicht richtig ausblendet, einsortieren
    InitExplorerWatch()                      ; Explorer neu gestartet: kurz stillhalten, dann neu anmelden und aufbauen
    SetTimer(CleanStaleHooks, 600000)        ; liegengebliebene Hook-Prozesse wegraeumen
    ApplySnapKeys()                          ; Strg+Alt+Ziffernblock: Fensterbereiche (Ersatz fuer WinSplit)
    ApplyChatStarter()                       ; Strg+Alt+Ziffernblock 0: Claude-Chat suchen und oeffnen
    ApplyClaudeF5()                          ; F5 in Claude-Fenstern nur nach Rueckfrage
    ApplyWinFinder()                         ; Strg+Alt+Ziffernblock-Plus: Fenster suchen
    ClaudeHookLoad()                         ; Stand aus dem Plugin (falls eingerichtet)
    global gHookActive
    if (!gHookActive)
        ClaudeStatStart()                    ; sonst Hilfsprozess: Seitenleiste auslesen
    InitAttentionWatch()                     ; blinkende Programme auf anderen Desktops
    InitDragWatch()                          ; Fenster per Titelleiste auf einen Tab ziehen
}

; Beim allerersten Start (noch keine settings.ini) einmalig erklaeren, wie man
; die Leiste bedient. Danach nie wieder - der Merker steht in der Datei selbst.
FirstRunHint() {
    if (IniRead(CONF["IniPath"], "State", "Welcomed", "") = "1")
        return
    IniSet("State", "Welcomed", 1)
    TrayTip(T("firstrun.text"), T("firstrun.title"), 0x1)
    SetTimer(() => TrayTip(), -12000)
}

; ------------------------ Einstellungen (settings.ini [View]) ---------------
; Alles, was das Kontextmenue umschaltet, landet in settings.ini [View] und
; ueberschreibt beim Start bzw. beim Live-Reload die CONF-Standardwerte.
ApplyIniOverrides() {
    ; Frueher gab es "ueber der Taskleiste" (DockMode=above). Die Leiste lag dann ueber
    ; der Unterkante jedes Fensters - entfernt in 1.1.5. Alte Eintraege zurueck auf die
    ; Taskleiste holen: Schalter und die dazu passende Hoehe vergessen, X bleibt.
    if (IniRead(CONF["IniPath"], "View", "DockMode", "") != "") {
        IniDel("View", "DockMode")
        IniDel("Position", "Y")
    }
    for key, allowed in Map("CompactMode", "auto,full,short,icon,big,bigtext", "ThemeMode", "auto,light,dark"
                          , "Language", "*", "ActiveStyle", "desktop,accent,soliddesk,solid", "TabShape", "tabs,register"
                          , "SwitchMethod", "native,dll", "NumberBadge", "auto,on,off") {
        v := IniRead(CONF["IniPath"], "View", key, "")
        if (v != "" && (allowed = "*" || InStr("," allowed ",", "," v ",")))
            CONF[key] := v
    }
    ; Modifikator frei, aber nur aus den vier Zeichen und nicht leer
    v := IniRead(CONF["IniPath"], "View", "HotkeyMod", "")
    if (v != "" && RegExMatch(v, "^[\^+!#]{1,4}$"))
        CONF["HotkeyMod"] := v
    for key in ["ShowIndex", "ColorCoding", "SnapToTaskbar", "TimeLog", "UpdateCheck", "ShowDividers", "ShowIcons", "Hotkeys", "ActiveBold", "ActiveShadow", "SwitchAlert", "AttentionDot", "DragToTab", "RestoreZOrder", "ClaudeCode", "QuietFlash", "CalmSwitch", "Snow", "DockStart", "SnapKeys", "SnapDrag", "ChatStarter", "ShowFix", "WinFinder", "ClaudeF5Ask", "ClaudePaneIcons"] {
        v := IniRead(CONF["IniPath"], "View", key, "")
        if (v = "0" || v = "1" || (key = "Snow" && v = "2"))
            CONF[key] := Integer(v)
    }
    v := IniRead(CONF["IniPath"], "View", "CallHotkey", "-")
    if (v = "" || RegExMatch(v, "^[\^+!#]{1,4}\w+$"))
        CONF["CallHotkey"] := v
    v := IniRead(CONF["IniPath"], "View", "TimeLogMinSec", "")
    if (RegExMatch(v, "^\d{1,3}$"))
        CONF["TimeLogMinSec"] := Integer(v)
    v := IniRead(CONF["IniPath"], "View", "TimeLogIdleMin", "")
    if (RegExMatch(v, "^\d{1,2}$") && Integer(v) >= 1)
        CONF["TimeLogIdleMin"] := Integer(v)
    v := IniRead(CONF["IniPath"], "View", "DefaultIcons", "")
    if (v = "0" || v = "1" || v = "2")
        CONF["DefaultIcons"] := Integer(v)
}

; Einstellung setzen, merken, anwenden
SetView(key, val) {
    CONF[key] := val
    IniSet("View", key, val)
    if (key = "TimeLog")
        val ? LogOpen(GetCurrentDesktop()) : LogClose()
    if (key = "Hotkeys" || key = "HotkeyMod")
        ApplyHotkeys()
    if (key = "CalmSwitch")
        ApplyCalmSwitch()
    if (key = "SnapKeys")
        ApplySnapKeys()
    if (key = "ChatStarter" || key = "ClaudeCode")
        ApplyChatStarter()
    if (key = "ClaudeF5Ask" || key = "ClaudeCode")
        ApplyClaudeF5()
    if (key = "WinFinder")
        ApplyWinFinder()
    if (key = "ClaudeCode") {
        global gClaudeStat := Map()                 ; aus: Punkte weg, der Hilfsprozess beendet sich selbst
        if (val && !gHookActive)
            ClaudeStatStart()
        else if (val)
            ClaudeHookRecalc()
    }
    if (key = "Language") {
        InitLanguage()
        BuildTray()
    }
    ApplyTheme()
    RebuildAll()
}
ToggleView(key, *) => SetView(key, CONF[key] ? 0 : 1)
SetViewStr(key, val, *) => SetView(key, val)

RebuildAll() {
    BuildBar()
    ApplyWindowHooks()
    UpdateHighlight()
}

; --------------------------- Symbol-Bibliothek ------------------------------
; Windows 11 bringt die Schrift "Segoe Fluent Icons" mit: ueber tausend saubere
; Symbole im System-Stil. Wir nutzen sie als eingebaute Bibliothek - nichts zu
; bundeln, keine Lizenzfrage, und die Symbole lassen sich einfaerben.
GlyphList() {
    static list := ParseGlyphs()
    return list
}

; Die vollstaendige Bibliothek steht in data\glyph-names.txt ("CODE|Name|Suchbegriffe").
; Fehlt die Datei (z.B. weil nur das Skript kopiert wurde), bleibt die eingebaute
; Kurzauswahl uebrig, damit die Bibliothek trotzdem nutzbar ist.
ParseGlyphs() {
    out := []
    file := A_ScriptDir "\data\glyph-names.txt"
    if FileExist(file) {
        try {
            Loop Parse, FileRead(file, "UTF-8"), "`n", "`r" {
                line := Trim(A_LoopField)
                if (line = "" || SubStr(line, 1, 1) = ";")
                    continue
                parts := StrSplit(line, "|")
                if (parts.Length >= 2)
                    out.Push(Map("code", parts[1], "name", parts[2]
                        , "kw", StrLower(parts[1] " " parts[2] " " (parts.Length > 2 ? parts[3] : ""))))
            }
        }
    }
    if (out.Length)
        return out
    for code in StrSplit("E713 E790 E91B E8AC E8EF E8FD E793 E7C4 E8B9 E706 E708 E946"
        . " E897 E72C E80F E71D E74E E8BD E81C E9D9 E734 E8A5 E90F EA80 E8C8 ECAA E71B"
        . " E8F1 E7EE E787 E823 E8EC E81E E9D2 E9F5 E7C1 E7B8 E77B E7EF E774 E896 E71E"
        . " E8FB E715 E8D7 E838 E8B7 E707 E912 E930 E945 E703 E7F4 E71C E8AE E9F9 EB44", " ")
        out.Push(Map("code", code, "name", code, "kw", StrLower(code)))
    return out
}

; Schnellfilter: Beschriftung => Suchbegriffe, durch | getrennt (ODER-Suche).
; Bewusst mehrere Begriffe je Thema, sonst liefert ein Filter nur eine Handvoll
; Treffer - die Namen im Index sind englisch, die deutschen Woerter kommen nur
; bei den gemappten Begriffen dazu.
GlyphTopics() => Map(
      T("iconlib.t.files"),  "folder|file|document|page|ordner|datei|dokument|save|copy|print"
    , T("iconlib.t.time"),   "time|clock|calendar|date|history|timer|hour|zeit|kalender|termin"
    , T("iconlib.t.people"), "people|person|contact|user|account|group|team|profile|kontakt|benutzer"
    , T("iconlib.t.comm"),   "mail|message|chat|comment|send|reply|inbox|phone|call|nachricht|post"
    , T("iconlib.t.media"),  "photo|picture|image|video|camera|music|audio|play|media|bild|foto|musik"
    , T("iconlib.t.data"),   "chart|graph|analytics|data|report|table|calculator|percent|diagramm|daten"
    , T("iconlib.t.system"), "settings|system|device|network|power|security|tool|repair|einstellungen|werkzeug"
    , T("iconlib.t.places"), "map|location|place|home|globe|world|car|train|flight|ort|karte|welt")

IsGlyphSpec(s) => (SubStr(s, 1, 6) = "glyph:")
IsNumberSpec(s) => (s = "number")          ; Nummer des Desktops als Symbol (gefuellter Kreis)
IsDrawnSpec(s) => (IsGlyphSpec(s) || IsNumberSpec(s))   ; gezeichnet statt aus einer Bilddatei
GlyphChar(spec) => Chr(Integer("0x" SubStr(spec, 7)))

; Schriftobjekt der Symbolschrift (mit Fallback auf aeltere Windows-Versionen)
MakeIconFont(sizePx) {
    fam := 0
    DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", CONF["IconFont"], "Ptr", 0, "Ptr*", &fam)
    if (!fam)
        DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", "Segoe MDL2 Assets", "Ptr", 0, "Ptr*", &fam)
    if (!fam)
        return 0
    font := 0
    DllCall("gdiplus\GdipCreateFont", "Ptr", fam, "Float", sizePx, "Int", 0, "Int", 2, "Ptr*", &font)
    DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
    return font
}

; Symbol aus der Bibliothek direkt in eine Zeichenflaeche malen
DrawGlyph(g, spec, x, y, size, rgb) {
    font := MakeIconFont(size * 0.86)
    if (!font)
        return
    sf := MakeFormat()
    DrawText(g, font, sf, GlyphChar(spec), x, y, size, size, ARGB(rgb))
    DllCall("gdiplus\GdipDeleteFont", "Ptr", font)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
}

; Symbol als HBITMAP (fuer Menue-Eintraege und das Auswahlfenster)
GlyphHBitmap(spec, size, rgb, bgRgb) {
    GdipStart()
    bmp := 0, g := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", size, "Int", size, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &bmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", bmp, "Ptr*", &g)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", ARGB(bgRgb))
    DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 5)
    DrawGlyph(g, spec, 0, 0, size, rgb)
    hbm := 0
    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", bmp, "Ptr*", &hbm, "UInt", ARGB(bgRgb))
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp)
    return hbm
}

; Symbol vor einem Menue-Eintrag
MenuGlyph(menu, item, code) {
    global gMenuGlyphs
    gMenuGlyphs[menu.Handle "|" item] := code          ; gezeichnet wird in OdDraw aus der Symbolschrift
}
; Kuerzel-Hinweis rechts im Eintrag, blass (z. B. "Strg + Klick"), damit man die Klicks im Alltag sieht
MenuHint(menu, item, hint) {
    global gMenuHints
    gMenuHints[menu.Handle "|" item] := hint
}
ClickHint(mod := "") => (mod = "" ? "" : mod " + ") T("key.click")

; Auswahlfenster: Suchfeld, Schnellfilter und ein rollbares Raster ueber die
; gesamte Bibliothek. Eine Seite ist EIN gezeichnetes Bild (wie die Leiste), nicht
; hundert Steuerelemente - sonst baut sich das Raster beim Rollen sichtbar auf.
; Fertige Seiten bleiben im Zwischenspeicher, die Nachbarseiten werden vorbereitet.
; Bedienung: Klick markiert, OK (oder Doppelklick, oder Enter) uebernimmt.
ShowIconLibrary(num, *) {
    NCOLS := 12, NROWS := 8, CELLW := 44   ; als lokale Variablen, damit die inneren Funktionen sie mitbekommen
    glyphs := GlyphList()
    raw := GetDesktopNameRaw(num)
    col := DesktopColor(num)
    gridW := NCOLS * CELLW, gridH := NROWS * CELLW
    filtered := [], offset := 0, pages := Map(), sig := "", hoverCell := 0, lastInfo := ""
    selG := 0                                ; markiertes Symbol (Index in glyphs, 0 = keins)

    ; aktuelles Bibliotheks-Symbol des Desktops vormarkieren
    curSpec := IconPathFor(num)
    if (IsGlyphSpec(curSpec)) {
        curCode := SubStr(curSpec, 7)
        for gi, gl in glyphs
            if (gl["code"] = curCode) {
                selG := gi
                break
            }
    }

    g := Gui("+AlwaysOnTop +OwnDialogs -MinimizeBox -MaximizeBox", T("iconlib.title", raw))
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 14, g.MarginY := 12
    g.Add("Text", "xm ym w" (gridW + 21), T("iconlib.hint"))
    search := g.Add("Edit", "xm y+8 w" (gridW - 13) " h26")
    SendMessage(0x1501, 1, StrPtr(T("iconlib.search")), search)   ; EM_SETCUEBANNER
    btnClear := g.Add("Button", "x+4 yp w30 h26", "✕")            ; Suche leeren
    btnClear.OnEvent("Click", (*) => (search.Value := "", ApplyFilter(""), search.Focus()))
    g.SetFont("s9")
    firstBtn := 0
    for label, topic in GlyphTopics() {
        b := g.Add("Button", (firstBtn ? "x+4 yp" : "xm y+8") " h24 w" Max(58, StrLen(label) * 8), label)
        b.OnEvent("Click", ((t, *) => (search.Value := t, ApplyFilter(t))).Bind(topic))
        if (!firstBtn)
            firstBtn := b
    }
    g.SetFont("s10")
    ty := 0, th := 0
    firstBtn.GetPos(, &ty, , &th)
    gridX := 14, gridY := ty + th + 10

    sheet := g.Add("Picture", Format("x{1} y{2} w{3} h{4} +0x100", gridX, gridY, gridW, gridH))
    sb := g.Add("Custom", Format("ClassScrollBar x{1} y{2} w17 h{3} 0x1", gridX + gridW + 4, gridY, gridH))
    info := g.Add("Text", "x" gridX " y" (gridY + gridH + 14) " w" (gridW - 250) " h24 +0x200", "")
    btnOk := g.Add("Button", "x" (gridX + gridW - 211) " y" (gridY + gridH + 12) " w110 h28 Default", T("dlg.ok"))
    btnCancel := g.Add("Button", "x+8 yp w110 h28", T("dlg.cancel"))
    btnOk.OnEvent("Click", (*) => Apply())
    btnCancel.OnEvent("Click", (*) => Close())

    ; Zeichenflaeche in echten Bildpunkten (das Fenster ist bei hoher DPI skaliert)
    rc0 := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", sheet.Hwnd, "Ptr", rc0)
    pw := NumGet(rc0, 8, "Int"), ph := NumGet(rc0, 12, "Int")
    if (pw < NCOLS || ph < NROWS)
        pw := gridW, ph := gridH
    CELLP := pw / NCOLS, CELLH := ph / NROWS
    zoom := pw / gridW

    ; --- eine Seite als Bild zeichnen (und im Zwischenspeicher behalten) ---
    PageBitmap(off) {
        key := sig "|" off "|" selG
        if (pages.Has(key))
            return pages[key]
        GdipStart()
        bmp := 0, gr := 0
        DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", pw, "Int", ph, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &bmp)
        DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", bmp, "Ptr*", &gr)
        DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", gr, "Int", 4)
        DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", gr, "Int", 5)
        DllCall("gdiplus\GdipGraphicsClear", "Ptr", gr, "UInt", ARGB(0xF6F6F6))
        font := MakeIconFont(28 * zoom)
        sf := MakeFormat()
        Loop NCOLS * NROWS {
            i := A_Index
            idx := off * NCOLS + i
            if (idx > filtered.Length)
                break
            cx := Mod(i - 1, NCOLS) * CELLP, cy := ((i - 1) // NCOLS) * CELLH
            if (filtered[idx] = selG)
                MarkCell(gr, cx, cy)
            DrawText(gr, font, sf, GlyphChar("glyph:" glyphs[filtered[idx]]["code"]), cx, cy, CELLP, CELLH, ARGB(col))
        }
        DllCall("gdiplus\GdipDeleteFont", "Ptr", font)
        DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
        hbm := 0
        DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", bmp, "Ptr*", &hbm, "UInt", ARGB(0xF6F6F6))
        DllCall("gdiplus\GdipDeleteGraphics", "Ptr", gr)
        DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp)
        pages[key] := hbm
        return hbm
    }
    ; Markierung: zart getoente Flaeche mit Rahmen in der Desktop-Farbe
    MarkCell(gr, cx, cy) {
        m := 2 * zoom, rr := 6 * zoom, lw := 2 * zoom
        FillRoundRect(gr, cx + m, cy + m, CELLP - 2 * m, CELLH - 2 * m, rr, ARGB(Mix(col, 0xF6F6F6, 16)))
        pen := 0
        DllCall("gdiplus\GdipCreatePen1", "UInt", ARGB(col), "Float", lw, "Int", 2, "Ptr*", &pen)
        path := RoundRectPath(cx + m + lw / 2, cy + m + lw / 2, CELLP - 2 * m - lw, CELLH - 2 * m - lw, rr)
        DllCall("gdiplus\GdipDrawPath", "Ptr", gr, "Ptr", pen, "Ptr", path)
        DllCall("gdiplus\GdipDeletePath", "Ptr", path)
        DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
    }
    ; Bild tauschen, ohne dass die Flaeche vorher leer aufblitzt: Neuzeichnen
    ; kurz aussetzen und danach ohne Hintergrund-Loeschen neu malen lassen.
    ShowPage() {
        SendMessage(0x000B, 0, 0, sheet)             ; WM_SETREDRAW aus
        sheet.Value := "HBITMAP:*" PageBitmap(offset)
        SendMessage(0x000B, 1, 0, sheet)             ; WM_SETREDRAW an
        DllCall("RedrawWindow", "Ptr", sheet.Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0101)  ; INVALIDATE | UPDATENOW
        SetScroll(Ceil(filtered.Length / NCOLS), NROWS, offset)
        UpdateInfo()
        SetTimer(Preload, -60)          ; Nachbarseiten im Hintergrund vorbereiten
    }
    Preload() {
        maxOff := Max(0, Ceil(filtered.Length / NCOLS) - NROWS)
        for , off in [offset + 1, offset - 1, offset + NROWS, offset - NROWS]
            if (off >= 0 && off <= maxOff)
                PageBitmap(off)
    }
    ; Zeile unter dem Raster: Name unter der Maus, sonst die Auswahl, sonst die Anzahl
    UpdateInfo() {
        if (hoverCell && offset * NCOLS + hoverCell <= filtered.Length)
            txt := glyphs[filtered[offset * NCOLS + hoverCell]]["name"]
        else if (selG)
            txt := T("iconlib.selected", glyphs[selG]["name"])
        else if (filtered.Length = 0)
            txt := T("iconlib.none")
        else
            txt := T("iconlib.count", filtered.Length)
        if (txt != lastInfo) {
            lastInfo := txt
            info.Text := txt
        }
        btnOk.Enabled := (selG > 0)
    }
    SetScroll(nRows, pageSize, pos) {
        si := Buffer(28, 0)
        NumPut("UInt", 28, "UInt", 0x17, "Int", 0, "Int", Max(0, nRows - 1), "UInt", pageSize, "Int", pos, si)
        DllCall("SetScrollInfo", "Ptr", sb.Hwnd, "Int", 2, "Ptr", si, "Int", 1)
    }
    ApplyFilter(needle) {
        needle := Trim(StrLower(needle))
        terms := (needle = "") ? [] : StrSplit(needle, "|")   ; mehrere Begriffe = ODER
        filtered := []
        for i, item in glyphs {
            hitAny := (terms.Length = 0)
            for , tm in terms {
                tm := Trim(tm)
                if (tm != "" && InStr(item["kw"], tm)) {
                    hitAny := true
                    break
                }
            }
            if (hitAny)
                filtered.Push(i)
        }
        sig := needle, offset := 0, hoverCell := 0
        ShowPage()
    }
    Scroll(deltaRows) {
        maxOff := Max(0, Ceil(filtered.Length / NCOLS) - NROWS)
        newOff := Min(Max(offset + deltaRows, 0), maxOff)
        if (newOff = offset)
            return
        offset := newOff, hoverCell := 0
        ShowPage()
    }
    ; Die markierte Zeile ins Bild rollen (beim Oeffnen)
    RevealSelection() {
        for k, gi2 in filtered
            if (gi2 = selG) {
                maxOff := Max(0, Ceil(filtered.Length / NCOLS) - NROWS)
                offset := Min(Max((k - 1) // NCOLS - NROWS // 2 + 1, 0), maxOff)
                ShowPage()
                return
            }
    }
    ; Zelle unter der Maus (1-basiert, 0 = daneben); idx = Position in filtered.
    ; Gerechnet wird direkt im Koordinatensystem des Rasters - Rahmen und
    ; Titelleiste des Fensters spielen so keine Rolle (frueher um 8/31 px versetzt).
    CellAt(&idx) {
        pt := Buffer(8, 0)
        DllCall("GetCursorPos", "Ptr", pt)
        DllCall("ScreenToClient", "Ptr", sheet.Hwnd, "Ptr", pt)
        lx := NumGet(pt, 0, "Int"), ly := NumGet(pt, 4, "Int")
        if (lx < 0 || ly < 0 || lx >= pw || ly >= ph)
            return 0
        hit := Floor(ly / CELLH) * NCOLS + Floor(lx / CELLP) + 1
        idx := offset * NCOLS + hit
        return (idx <= filtered.Length) ? hit : 0
    }
    ; Beim Ueberfahren wird NICHT neu gezeichnet (sonst blitzt die Seite), nur die
    ; Namenszeile unter dem Raster aendert sich. Keine schwebende Kurzinfo mehr -
    ; die lag unter dem Mauszeiger und schluckte Klicks.
    HoverTickLib() {
        if (!WinExist("ahk_id " g.Hwnd))
            return
        idx := 0
        hit := CellAt(&idx)
        if (hit != hoverCell) {
            hoverCell := hit
            UpdateInfo()
        }
    }
    SheetClick(*) {
        idx := 0
        if (!CellAt(&idx) || filtered[idx] = selG)
            return
        selG := filtered[idx]
        ShowPage()
    }
    SheetDoubleClick(*) {
        idx := 0
        if (!CellAt(&idx))
            return
        selG := filtered[idx]
        Apply()
    }
    Apply() {
        if (selG)
            SetGlyphIcon(num, glyphs[selG]["code"], g, Close)
    }
    OnVScroll(wParam, lParam, msg, hwnd) {
        if (lParam != sb.Hwnd)
            return
        switch (wParam & 0xFFFF) {
            case 0: Scroll(-1)
            case 1: Scroll(1)
            case 2: Scroll(-NROWS)
            case 3: Scroll(NROWS)
            case 4, 5: Scroll(((wParam >> 16) & 0xFFFF) - offset)
            case 6: Scroll(-99999)
            case 7: Scroll(99999)
        }
        return 0
    }
    OnPickerWheel(wParam, lParam, msg, hwnd) {
        if (!WinActive("ahk_id " g.Hwnd))
            return
        d := (wParam >> 16) & 0xFFFF
        if (d > 0x7FFF)
            d -= 0x10000
        Scroll(d > 0 ? -1 : 1)
        return 0
    }
    Close() {
        SetTimer(HoverTickLib, 0)
        SetTimer(Preload, 0)
        OnMessage(0x0115, OnVScroll, 0)
        OnMessage(0x020A, OnPickerWheel, 0)
        for , h in pages
            DllCall("DeleteObject", "Ptr", h)
        g.Destroy()
    }

    sheet.OnEvent("Click", SheetClick)
    sheet.OnEvent("DoubleClick", SheetDoubleClick)
    search.OnEvent("Change", (ctrl, *) => ApplyFilter(ctrl.Value))
    OnMessage(0x0115, OnVScroll)
    OnMessage(0x020A, OnPickerWheel)
    g.OnEvent("Escape", (*) => Close())
    g.OnEvent("Close", (*) => Close())
    ApplyFilter("")
    if (selG)
        RevealSelection()
    SetGuiIcon(g)
    g.Show("AutoSize Center")
    search.Focus()
    SetTimer(HoverTickLib, 70)
}

SetGlyphIcon(num, code, g, closeFn := 0, *) {
    IniSet("Icons", GetDesktopNameRaw(num), "glyph:" code)
    if (closeFn)
        closeFn()
    else
        try g.Destroy()
    RebuildAll()
}

; ------------------------------- Symbole ------------------------------------
; settings.ini [Icons] "Desktopname = Pfad ODER URL". Eine URL wird einmal geholt
; (hochaufgeloestes Seiten-Symbol) und in icons\<Desktopname>.png zwischengespeichert.
; Vorschlagssymbole: Desktops ohne eigenen Eintrag bekommen reihum eines davon,
; damit die Leiste vom ersten Start an nach etwas aussieht. Nur Anzeige - in der
; settings.ini steht nichts, jede eigene Zuweisung sticht das hier sofort aus.
DefaultGlyph(num) {
    static set := StrSplit("E7F4 E838 E715 E787 E9D2 E90F E8F1 E77B E912 E774 E8EF E8AE", " ")
    return "glyph:" set[Mod(DeskOrdinal(num), set.Length) + 1]
}

IconsDir() => A_ScriptDir "\icons"

; Dateiname aus einem Desktop-Namen (ohne verbotene Zeichen)
SafeName(s) {
    for , ch in StrSplit('<>:"/\|?*')
        s := StrReplace(s, ch, "_")
    return Trim(s)
}

IsUrl(s) => (SubStr(s, 1, 7) = "http://" || SubStr(s, 1, 8) = "https://" || RegExMatch(s, "i)^[a-z0-9\-]+(\.[a-z0-9\-]+)+(/|$)"))

; Zu zeichnende Bilddatei fuer einen Desktop ("" = keine)
IconPathFor(num) {
    raw := GetDesktopNameRaw(num)
    spec := IniLookup("Icons", raw)
    if (spec = "none")                       ; ausdruecklich entfernt: auch kein Vorschlag
        return ""
    if (spec = "")
        return (CONF["DefaultIcons"] = 2) ? "number" : CONF["DefaultIcons"] ? DefaultGlyph(num) : ""
    if (IsDrawnSpec(spec))
        return spec                      ; Bibliotheks-Symbol oder Nummer, wird direkt gezeichnet
    if (!IsUrl(spec)) {
        path := (InStr(spec, ":") || SubStr(spec, 1, 1) = "\") ? spec : A_ScriptDir "\" spec
        return FileExist(path) ? path : ""
    }
    cache := IconsDir() "\" SafeName(raw) ".png"
    if FileExist(cache)
        return cache
    FetchSiteIconOnce(spec, cache)
    return FileExist(cache) ? cache : ""
}

; Pro Sitzung nur einen Versuch je URL (sonst bremst ein toter Link jeden Neuaufbau)
FetchSiteIconOnce(url, dest) {
    global gIconFetch
    if (gIconFetch.Has(url))
        return
    gIconFetch[url] := true
    FetchSiteIcon(url, dest)
}

HttpGetBytes(url, timeoutMs := 6000) {
    global APP_VERSION
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.SetTimeouts(timeoutMs, timeoutMs, timeoutMs, timeoutMs)
        req.Open("GET", url, false)
        req.SetRequestHeader("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) DeskTabs/" APP_VERSION)
        req.Send()
        if (req.Status = 200)
            return req.ResponseBody
    }
    return 0
}

SaveBytes(bytes, path) {
    try {
        stream := ComObject("ADODB.Stream")
        stream.Type := 1
        stream.Open()
        stream.Write(bytes)
        stream.SaveToFile(path, 2)
        stream.Close()
        return FileExist(path) ? true : false
    }
    return false
}

; Holt das beste Symbol einer Webseite: erst apple-touch-icon / grosse <link rel=icon>
; aus dem HTML, dann /favicon.ico, zuletzt ein Favicon-Dienst. Ergebnis wird als PNG
; in der gewuenschten Groesse gespeichert.
FetchSiteIcon(url, dest) {
    if (SubStr(url, 1, 4) != "http")
        url := "https://" url
    if !RegExMatch(url, "i)^(https?://[^/]+)", &m)
        return false
    origin := m[1]
    cands := []
    html := ""
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.SetTimeouts(6000, 6000, 6000, 6000)
        req.Open("GET", url, false)
        req.SetRequestHeader("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) DeskTabs")
        req.Send()
        if (req.Status = 200)
            html := req.ResponseText
    }
    if (html != "") {
        pos := 1
        while (pos := RegExMatch(html, "is)<link\b[^>]*>", &lm, pos)) {
            tag := lm[0], pos += lm.Len
            if !RegExMatch(tag, 'is)rel\s*=\s*["\x27]?([^"\x27>]*)', &rm)
                continue
            rel := StrLower(rm[1])
            if !InStr(rel, "icon")
                continue
            if !RegExMatch(tag, 'is)href\s*=\s*["\x27]?([^"\x27> ]+)', &hm)
                continue
            href := hm[1]
            size := 0
            if RegExMatch(tag, "is)sizes\s*=\s*[\x22\x27]?(\d+)", &sm)
                size := Integer(sm[1])
            if (InStr(rel, "apple-touch"))
                size := Max(size, 180)
            cands.Push(Map("href", AbsUrl(href, origin, url), "size", size))
        }
    }
    ; grosse zuerst
    Loop cands.Length - 1 {
        i := A_Index
        Loop cands.Length - i {
            j := A_Index
            if (cands[j]["size"] < cands[j + 1]["size"]) {
                tmp := cands[j], cands[j] := cands[j + 1], cands[j + 1] := tmp
            }
        }
    }
    cands.Push(Map("href", origin "/favicon.ico", "size", 0))
    host := RegExReplace(origin, "i)^https?://")
    cands.Push(Map("href", "https://www.google.com/s2/favicons?sz=128&domain=" host, "size", 0))

    ; Nur (annaehernd) quadratische Bilder taugen als Tab-Symbol. Manche Seiten tragen als
    ; apple-touch-icon einfach ihr breites Logo ein (z.B. Website-Baukaesten); das wird
    ; uebersprungen und nur genommen, wenn sich gar nichts Quadratisches findet.
    DirCreate(IconsDir())
    tmpFile := IconsDir() "\_dl.tmp", wideFile := IconsDir() "\_wide.tmp", haveWide := false
    try FileDelete(wideFile)
    for cand in cands {
        bytes := HttpGetBytes(cand["href"])
        if (!bytes)
            continue
        try FileDelete(tmpFile)
        if (!SaveBytes(bytes, tmpFile))
            continue
        if (ConvertToPng(tmpFile, dest, 128, 1.25)) {   ; grosszuegig zwischenspeichern, beim Zeichnen sauber verkleinert
            try FileDelete(tmpFile)
            try FileDelete(wideFile)
            return true
        }
        if (!haveWide && ImageSize(tmpFile)) {
            try FileCopy(tmpFile, wideFile, true)
            haveWide := FileExist(wideFile) ? true : false
        }
    }
    try FileDelete(tmpFile)
    ok := haveWide && ConvertToPng(wideFile, dest, 128)
    try FileDelete(wideFile)
    return ok
}

; Breite und Hoehe einer Bilddatei als [w, h], 0 wenn GDI+ sie nicht lesen kann
ImageSize(path) {
    GdipStart()
    img := 0
    if (DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", path, "Ptr*", &img) != 0 || !img)
        return 0
    w := 0, h := 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", &w)
    DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", &h)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
    return (w && h) ? [w, h] : 0
}

; Relative Adresse auf eine vollstaendige URL bringen
AbsUrl(href, origin, pageUrl) {
    if (SubStr(href, 1, 4) = "http")
        return href
    if (SubStr(href, 1, 2) = "//")
        return "https:" href
    if (SubStr(href, 1, 1) = "/")
        return origin href
    base := RegExReplace(pageUrl, "/[^/]*$", "/")
    return base href
}

; Bilddatei (ico/png/jpg/svg-frei) als quadratisches PNG in Zielgroesse speichern.
; maxRatio > 0: Bilder, deren Seitenverhaeltnis davon weiter abweicht, werden abgelehnt.
ConvertToPng(src, dest, size, maxRatio := 0) {
    GdipStart()
    img := 0
    if (DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", src, "Ptr*", &img) != 0 || !img)
        return false
    w := 0, h := 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", &w)
    DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", &h)
    if (!w || !h || (maxRatio > 0 && Max(w, h) / Min(w, h) > maxRatio)) {
        DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
        return false
    }
    out := 0, g := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", size, "Int", size, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &out)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", out, "Ptr*", &g)
    DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", 7)   ; HighQualityBicubic
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    ; proportional einpassen
    scale := Min(size / w, size / h)
    dw := Round(w * scale), dh := Round(h * scale)
    DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", img, "Int", (size - dw) // 2, "Int", (size - dh) // 2, "Int", dw, "Int", dh)
    ok := SavePng(out, dest)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", out)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
    return ok
}

SavePng(pBitmap, path) {
    ; CLSID des PNG-Encoders
    clsid := Buffer(16, 0)
    if (DllCall("ole32\CLSIDFromString", "WStr", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", clsid) != 0)
        return false
    return DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "WStr", path, "Ptr", clsid, "Ptr", 0) = 0
}

; Bild einmal laden und im Cache halten
LoadIconBitmap(path) {
    global gIconCache
    key := path "|" (FileExist(path) ? FileGetTime(path, "M") : "")
    if (gIconCache.Has(key))
        return gIconCache[key]
    GdipStart()
    img := 0
    DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", path, "Ptr*", &img)
    ; GDI+ haelt die Datei offen, solange das Bild lebt. Deshalb in eine eigene Kopie
    ; umzeichnen und das Original freigeben - sonst liesse sich ein angezeigtes Symbol
    ; weder erneuern noch loeschen (Abruf von der Webseite schlug dann immer fehl).
    if (img) {
        w := 0, h := 0, cp := 0, g := 0
        DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", &w)
        DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", &h)
        if (w && h && DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &cp) = 0 && cp) {
            DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", cp, "Ptr*", &g)
            DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", img, "Int", 0, "Int", 0, "Int", w, "Int", h)
            DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
            DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
            img := cp
        }
    }
    gIconCache[key] := img
    return img
}

; Hauptfarbe einer Bilddatei: Pixel nach Farbton gebuendelt, der kraeftigste
; Bereich gewinnt (Weiss, Schwarz und blasse Pixel zaehlen nicht mit). Fuer
; einfarbige Logos wird ersatzweise der dunkle Mittelwert genommen. -1 = nichts gefunden.
DominantColor(path) {
    GdipStart()
    img := 0
    if (DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", path, "Ptr*", &img) != 0 || !img)
        return -1
    w := 0, h := 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", &w)
    DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", &h)
    if (!w || !h) {
        DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
        return -1
    }
    rect := Buffer(16, 0)
    NumPut("Int", 0, "Int", 0, "Int", w, "Int", h, rect)
    bd := Buffer(32, 0)
    if (DllCall("gdiplus\GdipBitmapLockBits", "Ptr", img, "Ptr", rect, "UInt", 1, "Int", 0x26200A, "Ptr", bd) != 0) {
        DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
        return -1
    }
    stride := NumGet(bd, 8, "Int"), scan := NumGet(bd, 16, "Ptr")
    step := Max(1, w // 64)                       ; grosse Bilder ausduennen
    buckets := Map(), darkW := 0, darkR := 0, darkG := 0, darkB := 0
    y := 0
    while (y < h) {
        x := 0
        while (x < w) {
            px := NumGet(scan + y * stride + x * 4, "UInt")
            a := (px >> 24) & 0xFF
            if (a >= 100) {
                r := (px >> 16) & 0xFF, gg := (px >> 8) & 0xFF, b := px & 0xFF
                hsl := RgbToHsl((r << 16) | (gg << 8) | b)
                if (hsl["l"] < 0.55) {
                    darkW += 1, darkR += r, darkG += gg, darkB += b
                }
                if (hsl["s"] >= 0.18 && hsl["l"] > 0.12 && hsl["l"] < 0.93) {
                    key := Floor(hsl["h"] * 24)
                    wgt := hsl["s"]
                    if (!buckets.Has(key))
                        buckets[key] := Map("w", 0, "r", 0, "g", 0, "b", 0)
                    bk := buckets[key]
                    bk["w"] += wgt, bk["r"] += r * wgt, bk["g"] += gg * wgt, bk["b"] += b * wgt
                }
            }
            x += step
        }
        y += step
    }
    DllCall("gdiplus\GdipBitmapUnlockBits", "Ptr", img, "Ptr", bd)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", img)

    best := 0, bestW := 0
    for , bk in buckets {
        if (bk["w"] > bestW)
            bestW := bk["w"], best := bk
    }
    if (best && bestW > 0) {
        r := Round(best["r"] / bestW), gg := Round(best["g"] / bestW), b := Round(best["b"] / bestW)
    } else if (darkW > 0) {                       ; einfarbiges Logo
        r := Round(darkR / darkW), gg := Round(darkG / darkW), b := Round(darkB / darkW)
    } else {
        return -1
    }
    ; fuer den Farbbalken auf eine gut sichtbare Helligkeit bringen
    hsl := RgbToHsl((r << 16) | (gg << 8) | b)
    l := Min(0.58, Max(0.30, hsl["l"]))
    return HslToRgb(hsl["h"], hsl["s"], l)
}

; Farbe des Desktops aus seinem Symbol uebernehmen
ColorFromIcon(num, *) {
    spec := IconPathFor(num)
    if (spec = "" || IsDrawnSpec(spec)) {
        MsgBox(T("err.color_icon"), "DeskTabs", 0x30)
        return
    }
    col := DominantColor(spec)
    if (col < 0) {
        MsgBox(T("err.color_icon"), "DeskTabs", 0x30)
        return
    }
    IniSet("Colors", GetDesktopNameRaw(num), Format("{:06X}", col))
    RebuildAll()
}

; --- Menuebefehle ---
; Eingabefeld mit festem, grauem "https://" davor - so ist sichtbar, dass die
; blosse Domain genuegt. Rueckgabe: Map("ok", true/false, "value", Text ohne Schema).
PromptUrlBox(title, prompt, default) {
    res := Map("ok", false, "value", "")
    g := Gui("+AlwaysOnTop +OwnDialogs -MinimizeBox -MaximizeBox", title)
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 16, g.MarginY := 14
    g.Add("Text", "xm ym w420", prompt)
    pre := g.Add("Text", "xm y+14 h26 +0x200 c808080", "https://")
    pw := 0
    pre.GetPos(, , &pw)
    ed := g.Add("Edit", "x+4 yp w" (420 - pw - 4) " h26", default)
    btnOk := g.Add("Button", "xm+196 y+16 w110 Default", T("dlg.ok"))
    btnCancel := g.Add("Button", "x+8 w110", T("dlg.cancel"))
    btnOk.OnEvent("Click", (*) => (res["ok"] := true, res["value"] := Trim(ed.Value), g.Destroy()))
    btnCancel.OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    g.Show("AutoSize Center")
    ed.Focus()
    WinWaitClose("ahk_id " g.Hwnd)
    return res
}

PromptIconUrl(num, *) {
    raw := GetDesktopNameRaw(num)
    cur := IniLookup("Icons", raw)
    start := IsUrl(cur) ? RegExReplace(cur, "i)^https?://") : ""
    res := PromptUrlBox(T("prompt.iconurl.title", raw), T("prompt.iconurl.text"), start)
    if (!res["ok"])
        return
    url := RegExReplace(Trim(res["value"]), "i)^https?://")   ; falls jemand das Schema doch mittippt
    if (url = "") {
        ClearIcon(num)
        return
    }
    cache := IconsDir() "\" SafeName(raw) ".png"
    try FileDelete(cache)
    ToolTip(T("icon.fetching"))
    ok := FetchSiteIcon(url, cache)
    ToolTip()
    if (!ok) {
        MsgBox(T("err.icon_fetch"), "DeskTabs", 0x30)
        return
    }
    IniSet("Icons", raw, url)
    RebuildAll()
}

PromptIconFile(num, *) {
    raw := GetDesktopNameRaw(num)
    file := FileSelect(3, , T("prompt.iconfile.title", raw), "Bilder (*.ico; *.png; *.jpg; *.jpeg; *.bmp; *.gif)")
    if (file = "")
        return
    IniSet("Icons", raw, file)
    RebuildAll()
}

SetNumberIcon(num, *) {
    raw := GetDesktopNameRaw(num)
    IniSet("Icons", raw, "number")
    try FileDelete(IconsDir() "\" SafeName(raw) ".png")
    RebuildAll()
}

ClearIcon(num, *) {
    raw := GetDesktopNameRaw(num)
    IniDelLoose("Icons", raw)
    try FileDelete(IconsDir() "\" SafeName(raw) ".png")
    if (CONF["DefaultIcons"])
        IniSet("Icons", raw, "none")         ; sonst erschiene sofort wieder das Vorschlagssymbol
    RebuildAll()
}

; ----------------------------- Kontextmenue --------------------------------
; Rechtsklick auf einen Tab: Tab-Bereich (Kuerzel, Farbe) + allgemeine
; Einstellungen. Rechtsklick auf Griff/Luecke oder Tray "Einstellungen…":
; nur die allgemeinen Einstellungen.
OnRButtonUp(wParam, lParam, msg, hwnd) {
    global MyGui, BTNS
    if (!MyGui)
        return
    if (hwnd != MyGui.Hwnd && DllCall("GetParent", "Ptr", hwnd, "Ptr") != MyGui.Hwnd)
        return
    if (si := SetAt(BarMouseX())) {
        SetTimer(SetMenu.Bind(si), -1)
        return 0
    }
    item := ItemAtX(BarMouseX())
    ; Menue nicht hier im Handler oeffnen: m.Show() blockiert, bis das Menue zu ist. Ein
    ; Rechtsklick auf den naechsten Tab kam sonst an, solange dieser Handler noch lief, und
    ; wurde verworfen (Menue ging erst beim zweiten Klick auf). So ist der Handler sofort frei.
    SetTimer(ShowContextMenu.Bind(item ? item["num"] : -1), -1)
    return 0
}

; Kopf jedes Menues: App-Symbol, "DeskTabs" fett und die Version kleiner und grau
; dahinter. Ein normaler Menue-Eintrag kann Groesse und Farbe nicht mischen, also
; wird diese eine Zeile selbst gezeichnet (owner-draw). Klick oeffnet "Ueber DeskTabs".
AddAppHeader(m) {
    static hooked := false
    if (!hooked) {
        OnMessage(0x002C, HeadMeasure)          ; WM_MEASUREITEM
        OnMessage(0x002B, HeadDraw)             ; WM_DRAWITEM
        hooked := true
    }
    m.Add("DeskTabs", ShowAbout)
    m.Add()
    mii := Buffer(80, 0)                        ; MENUITEMINFOW (64 Bit)
    NumPut("UInt", 80, "UInt", 0x100 | 0x20, "UInt", 0x100, mii)   ; MIIM_FTYPE|MIIM_DATA, MFT_OWNERDRAW
    NumPut("UPtr", 0xDE5C, mii, 48)                                ; Kennung fuer HeadMeasure/HeadDraw
    DllCall("SetMenuItemInfoW", "Ptr", m.Handle, "UInt", 0, "Int", 1, "Ptr", mii)
}

; Schriften des Menues (Windows-Menueschrift): fett fuer den Namen, kleiner fuer die Version
HeadFonts() {
    static fonts := 0
    if (fonts)
        return fonts
    ncm := Buffer(504, 0)
    NumPut("UInt", 504, ncm)
    DllCall("SystemParametersInfoW", "UInt", 0x29, "UInt", 504, "Ptr", ncm, "UInt", 0)   ; SPI_GETNONCLIENTMETRICS
    lf := Buffer(92, 0)
    DllCall("RtlMoveMemory", "Ptr", lf, "Ptr", ncm.Ptr + 224, "UPtr", 92)                ; lfMenuFont
    h := NumGet(lf, 0, "Int")
    NumPut("Int", 700, lf, 16)
    bold := DllCall("CreateFontIndirectW", "Ptr", lf, "Ptr")
    NumPut("Int", Round(h * 0.85), lf, 0)
    NumPut("Int", 400, lf, 16)
    small := DllCall("CreateFontIndirectW", "Ptr", lf, "Ptr")
    NumPut("Int", h, lf, 0)
    normal := DllCall("CreateFontIndirectW", "Ptr", lf, "Ptr")
    fonts := [bold, small, normal]
    return fonts
}

; ---------------- Menues komplett selbst zeichnen (Windows-11-Stil) ----------------
; Sobald ein Menue einen selbst gezeichneten Eintrag hat (Kopfzeile, Aktionszeile),
; zeichnet Windows den Rest im alten Stil: blauer Balken ueber die volle Breite,
; Symbol-Bildchen wirken darin ausgestanzt. Deshalb zeichnet DeskTabs alle Eintraege
; selbst: heller, abgerundeter Hover, Symbole aus der Symbolschrift, eigener Haken und
; Untermenue-Pfeil. Zustand (Haken, grau, fett) kommt beim Zeichnen von Windows.
OD_BG() => 0xF9F9F9                    ; Menue-Grund (GDI, BGR = RGB bei Grau)
OD_HOVER() => 0xEAEAEA
OwnerDrawAll(hMenu) {
    global gOd, gOdNext, gMenuGlyphs, gMenuSwatches, gMenuHints
    static bgBrush := 0
    if (!bgBrush)
        bgBrush := DllCall("CreateSolidBrush", "UInt", OD_BG(), "Ptr")
    mi := Buffer(A_PtrSize = 8 ? 40 : 28, 0)            ; MENUINFO: einheitlicher heller Grund
    NumPut("UInt", mi.Size, mi, 0), NumPut("UInt", 0x2, mi, 4)          ; MIM_BACKGROUND
    NumPut("Ptr", bgBrush, mi, A_PtrSize = 8 ? 16 : 16)
    DllCall("SetMenuInfo", "Ptr", hMenu, "Ptr", mi)
    Loop DllCall("GetMenuItemCount", "Ptr", hMenu, "Int") {
        pos := A_Index - 1
        mii := Buffer(80, 0)
        NumPut("UInt", 80, mii, 0), NumPut("UInt", 0x100 | 0x20 | 0x4 | 0x40, mii, 4)   ; FTYPE|DATA|SUBMENU|STRING
        DllCall("GetMenuItemInfoW", "Ptr", hMenu, "UInt", pos, "Int", 1, "Ptr", mii)
        ftype := NumGet(mii, 8, "UInt"), sub := NumGet(mii, 24, "Ptr")
        if (sub)
            OwnerDrawAll(sub)
        if (ftype & 0x100)                               ; schon selbst gezeichnet (Kopf, Aktion, frueherer Lauf)
            continue
        text := ""
        if (!(ftype & 0x800)) {
            cch := NumGet(mii, 64, "UInt")
            buf := Buffer((cch + 1) * 2, 0)
            NumPut("UInt", 0x40, mii, 4), NumPut("Ptr", buf.Ptr, mii, 56), NumPut("UInt", cch + 1, mii, 64)
            DllCall("GetMenuItemInfoW", "Ptr", hMenu, "UInt", pos, "Int", 1, "Ptr", mii)
            text := StrGet(buf, "UTF-16")
        }
        key := hMenu "|" text
        id := gOdNext++
        gOd[id] := Map("text", text, "sep", (ftype & 0x800) ? 1 : 0, "sub", sub ? 1 : 0
            , "glyph", gMenuGlyphs.Has(key) ? gMenuGlyphs[key] : "", "swatch", gMenuSwatches.Has(key) ? gMenuSwatches[key] : -1
            , "hint", gMenuHints.Has(key) ? gMenuHints[key] : "")
        set := Buffer(80, 0)
        NumPut("UInt", 80, set, 0), NumPut("UInt", 0x100 | 0x20, set, 4)     ; FTYPE|DATA
        NumPut("UInt", ftype | 0x100, set, 8)                                ; MFT_OWNERDRAW dazu
        NumPut("UPtr", id, set, 48)
        DllCall("SetMenuItemInfoW", "Ptr", hMenu, "UInt", pos, "Int", 1, "Ptr", set)
    }
}
OdIconFont(px) {
    static fonts := Map()
    if (!fonts.Has(px))
        fonts[px] := DllCall("CreateFontW", "Int", -px, "Int", 0, "Int", 0, "Int", 0, "Int", 400, "UInt", 0, "UInt", 0, "UInt", 0
            , "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 5, "UInt", 0, "Str", CONF["IconFont"], "Ptr")
    return fonts[px]
}
OdMeasure(lParam, rec) {
    s := A_ScreenDPI / 96
    if (rec["sep"]) {
        NumPut("UInt", Round(20 * s), lParam, 12), NumPut("UInt", Round(9 * s), lParam, 16)
        return 1
    }
    f := HeadFonts()
    hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    w := HeadTextW(hdc, f[1], rec["text"])                ; fett messen: Standard-Eintraege sind fett
    if (rec["hint"] != "")                                ; Hinweis statt Pfeilspalte (ausser bei Untermenues)
        w += HeadTextW(hdc, f[3], rec["hint"]) + Round((rec["sub"] ? 16 : 2) * s)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
    NumPut("UInt", w + Round(70 * s), lParam, 12)         ; Symbolspalte + Text + Pfeilspalte
    NumPut("UInt", Round(30 * s), lParam, 16)
    return 1
}
OdDraw(lParam, rec) {
    s := A_ScreenDPI / 96
    hdc := NumGet(lParam, 32, "Ptr"), st := NumGet(lParam, 16, "UInt")
    l := NumGet(lParam, 40, "Int"), t := NumGet(lParam, 44, "Int"), r := NumGet(lParam, 48, "Int"), b := NumGet(lParam, 52, "Int")
    sel := (st & 1) && !(st & 6), dis := (st & 6), chk := (st & 8), def := (st & 0x20)
    rc := Buffer(16, 0)
    NumPut("Int", l, "Int", t, "Int", r, "Int", b, rc)
    br := DllCall("CreateSolidBrush", "UInt", OD_BG(), "Ptr")
    DllCall("FillRect", "Ptr", hdc, "Ptr", rc, "Ptr", br)
    DllCall("DeleteObject", "Ptr", br)
    if (rec["sep"]) {
        pen := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", 0xE0E0E0, "Ptr")
        op := DllCall("SelectObject", "Ptr", hdc, "Ptr", pen, "Ptr")
        my := (t + b) // 2
        DllCall("MoveToEx", "Ptr", hdc, "Int", l + Round(8 * s), "Int", my, "Ptr", 0)
        DllCall("LineTo", "Ptr", hdc, "Int", r - Round(8 * s), "Int", my)
        DllCall("SelectObject", "Ptr", hdc, "Ptr", op), DllCall("DeleteObject", "Ptr", pen)
        return 1
    }
    if (sel) {                                           ; Hover: hell, abgerundet, eingerueckt
        br := DllCall("CreateSolidBrush", "UInt", OD_HOVER(), "Ptr")
        oB := DllCall("SelectObject", "Ptr", hdc, "Ptr", br, "Ptr")
        oP := DllCall("SelectObject", "Ptr", hdc, "Ptr", DllCall("GetStockObject", "Int", 8, "Ptr"), "Ptr")   ; NULL_PEN
        DllCall("RoundRect", "Ptr", hdc, "Int", l + Round(4 * s), "Int", t + Round(1 * s), "Int", r - Round(4 * s) + 1
            , "Int", b - Round(1 * s) + 1, "Int", Round(8 * s), "Int", Round(8 * s))
        DllCall("SelectObject", "Ptr", hdc, "Ptr", oB), DllCall("SelectObject", "Ptr", hdc, "Ptr", oP)
        DllCall("DeleteObject", "Ptr", br)
    }
    fg := dis ? 0xA0A0A0 : 0x1A1A1A
    DllCall("SetBkMode", "Ptr", hdc, "Int", 1)
    DllCall("SetTextColor", "Ptr", hdc, "UInt", fg)
    rt := Buffer(16, 0)
    gx := l + Round(10 * s), gw := Round(22 * s)
    if (rec["swatch"] >= 0) {                            ; Farbfeld (Farbmenue)
        c := rec["swatch"], bgr := ((c & 0xFF) << 16) | (c & 0xFF00) | ((c >> 16) & 0xFF)
        br := DllCall("CreateSolidBrush", "UInt", bgr, "Ptr")
        oB := DllCall("SelectObject", "Ptr", hdc, "Ptr", br, "Ptr")
        oP := DllCall("SelectObject", "Ptr", hdc, "Ptr", DllCall("GetStockObject", "Int", 8, "Ptr"), "Ptr")
        sz := Round(14 * s), sx := gx + (gw - sz) // 2, sy := t + (b - t - sz) // 2
        DllCall("RoundRect", "Ptr", hdc, "Int", sx, "Int", sy, "Int", sx + sz + 1, "Int", sy + sz + 1, "Int", Round(4 * s), "Int", Round(4 * s))
        DllCall("SelectObject", "Ptr", hdc, "Ptr", oB), DllCall("SelectObject", "Ptr", hdc, "Ptr", oP)
        DllCall("DeleteObject", "Ptr", br)
    } else if (!chk && SubStr(rec["glyph"], 1, 4) = "ico:" && (hi := OdExeIcon(SubStr(rec["glyph"], 5), Round(16 * s)))) {
        sz := Round(16 * s)                              ; Programm-Icon statt Symbolschrift
        DllCall("DrawIconEx", "Ptr", hdc, "Int", gx + (gw - sz) // 2, "Int", t + (b - t - sz) // 2, "Ptr", hi, "Int", sz, "Int", sz, "UInt", 0, "Ptr", 0, "UInt", 3)
    } else if (chk || (rec["glyph"] != "" && SubStr(rec["glyph"], 1, 4) != "ico:")) {
        old := DllCall("SelectObject", "Ptr", hdc, "Ptr", OdIconFont(Round(16 * s)), "Ptr")
        NumPut("Int", gx, "Int", t, "Int", gx + gw, "Int", b, rt)
        DllCall("DrawTextW", "Ptr", hdc, "Str", Chr(chk ? 0xE73E : Integer("0x" rec["glyph"])), "Int", 1, "Ptr", rt, "UInt", 0x25)   ; CENTER|VCENTER|SINGLELINE
        DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    }
    f := HeadFonts()
    hr := r - Round((rec["sub"] || rec["hint"] = "" ? 28 : 14) * s)   ; rechter Rand (Pfeilspalte nur bei Untermenue)
    if (rec["hint"] != "") {                             ; Kuerzel-Hinweis rechtsbuendig, blass
        old := DllCall("SelectObject", "Ptr", hdc, "Ptr", f[3], "Ptr")
        DllCall("SetTextColor", "Ptr", hdc, "UInt", dis ? 0xC8C8C8 : 0x8A8A8A)
        NumPut("Int", l, "Int", t, "Int", hr, "Int", b, rt)
        DllCall("DrawTextW", "Ptr", hdc, "Str", rec["hint"], "Int", -1, "Ptr", rt, "UInt", 0x26)  ; RIGHT|VCENTER|SINGLELINE
        hr -= HeadTextW(hdc, f[3], rec["hint"]) + Round(16 * s)
        DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
        DllCall("SetTextColor", "Ptr", hdc, "UInt", fg)
    }
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", def ? f[1] : f[3], "Ptr")
    NumPut("Int", l + Round(40 * s), "Int", t, "Int", hr, "Int", b, rt)
    DllCall("DrawTextW", "Ptr", hdc, "Str", rec["text"], "Int", -1, "Ptr", rt, "UInt", 0x8024)   ; VCENTER|SINGLELINE|END_ELLIPSIS
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    if (rec["sub"]) {                                    ; eigener Pfeil, den von Windows wegschneiden
        old := DllCall("SelectObject", "Ptr", hdc, "Ptr", OdIconFont(Round(10 * s)), "Ptr")
        NumPut("Int", r - Round(26 * s), "Int", t, "Int", r - Round(10 * s), "Int", b, rt)
        DllCall("DrawTextW", "Ptr", hdc, "Str", Chr(0xE76C), "Int", 1, "Ptr", rt, "UInt", 0x25)
        DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
        DllCall("ExcludeClipRect", "Ptr", hdc, "Int", r - Round(30 * s), "Int", t, "Int", r, "Int", b)
    }
    return 1
}

HeadTextW(hdc, font, s) {
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", font, "Ptr")
    sz := Buffer(8, 0)
    DllCall("GetTextExtentPoint32W", "Ptr", hdc, "Str", s, "Int", StrLen(s), "Ptr", sz)
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    return NumGet(sz, 0, "Int")
}

HeadMeasure(wParam, lParam, msg, hwnd) {
    global gMenuCaption, gMenuAction, gOd
    if (!IsSet(CONF) || !IsSet(gOd))                            ; beim Beenden sind die globalen Variablen schon frei
        return
    kind := NumGet(lParam, 24, "UPtr")
    if (NumGet(lParam, 0, "UInt") = 1 && gOd.Has(kind))
        return OdMeasure(lParam, gOd[kind])
    if (NumGet(lParam, 0, "UInt") != 1 || (kind != 0xDE5C && kind != 0xDE5D && kind != 0xDE5E))   ; ODT_MENU + unsere Kennung
        return
    f := HeadFonts(), s := A_ScreenDPI / 96
    if (kind = 0xDE5E) {                    ; Hauptaktion "Fenster hierher": hoch und breit
        hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
        w := HeadTextW(hdc, f[1], gMenuAction)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
        NumPut("UInt", w + Round(52 * s), lParam, 12)
        NumPut("UInt", Round(38 * s), lParam, 16)
        return 1
    }
    if (kind = 0xDE5D) {                    ; Zwischenzeile mit dem Desktop-Namen
        hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
        w := HeadTextW(hdc, f[3], gMenuCaption)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
        NumPut("UInt", w + Round(48 * s), lParam, 12)
        NumPut("UInt", Round(24 * s), lParam, 16)
        return 1
    }
    hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    w := HeadTextW(hdc, f[1], "DeskTabs") + Round(7 * s) + HeadTextW(hdc, f[2], APP_VERSION)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
    NumPut("UInt", w + Round(48 * s), lParam, 12)                  ; itemWidth (Rest macht Windows)
    NumPut("UInt", Round(30 * s), lParam, 16)                      ; itemHeight
    return 1
}

HeadDraw(wParam, lParam, msg, hwnd) {
    global gMenuCaption, gMenuAction, gMenuActionCol, gOd
    if (!IsSet(CONF) || !IsSet(gOd))                            ; beim Beenden sind die globalen Variablen schon frei
        return
    kind := NumGet(lParam, 56, "UPtr")
    if (NumGet(lParam, 0, "UInt") = 1 && gOd.Has(kind))
        return OdDraw(lParam, gOd[kind])
    if (NumGet(lParam, 0, "UInt") != 1 || (kind != 0xDE5C && kind != 0xDE5D && kind != 0xDE5E))
        return
    static icon := 0
    f := HeadFonts(), s := A_ScreenDPI / 96
    hdc := NumGet(lParam, 32, "Ptr")
    l := NumGet(lParam, 40, "Int"), t := NumGet(lParam, 44, "Int"), r := NumGet(lParam, 48, "Int"), b := NumGet(lParam, 52, "Int")
    ; Grund: die Farbe, die Windows fuer das Menue gemalt hat (rechte obere Ecke der Zeile)
    bgc := OD_BG()                                                ; derselbe Grund wie alle Eintraege (OwnerDrawAll)
    br := DllCall("CreateSolidBrush", "UInt", bgc, "Ptr")
    rc := Buffer(16, 0)
    NumPut("Int", l, "Int", t, "Int", r, "Int", b, rc)
    DllCall("FillRect", "Ptr", hdc, "Ptr", rc, "Ptr", br)
    DllCall("DeleteObject", "Ptr", br)
    if (kind = 0xDE5E) {                    ; Hauptaktion: Flaeche in der Farbe des Ziel-Desktops
        sel := NumGet(lParam, 16, "UInt") & 1           ; ODS_SELECTED = Maus darueber
        fill := sel ? Mix(0x000000, gMenuActionCol, 22) : gMenuActionCol
        fg := ReadableOn(fill)
        bgr := (v) => ((v & 0xFF) << 16) | (v & 0xFF00) | ((v >> 16) & 0xFF)   ; GDI will BGR
        br := DllCall("CreateSolidBrush", "UInt", bgr(fill), "Ptr")
        oldB := DllCall("SelectObject", "Ptr", hdc, "Ptr", br, "Ptr")
        oldP := DllCall("SelectObject", "Ptr", hdc, "Ptr", DllCall("GetStockObject", "Int", 8, "Ptr"), "Ptr")   ; NULL_PEN
        DllCall("RoundRect", "Ptr", hdc, "Int", l + Round(4 * s), "Int", t + Round(3 * s), "Int", r - Round(4 * s)
            , "Int", b - Round(3 * s), "Int", Round(8 * s), "Int", Round(8 * s))
        DllCall("SelectObject", "Ptr", hdc, "Ptr", oldB)
        DllCall("SelectObject", "Ptr", hdc, "Ptr", oldP)
        DllCall("DeleteObject", "Ptr", br)
        DllCall("SetBkMode", "Ptr", hdc, "Int", 1)
        DllCall("SetTextColor", "Ptr", hdc, "UInt", bgr(fg))
        static ifont := 0
        if (!ifont)
            ifont := DllCall("CreateFontW", "Int", -Round(15 * s), "Int", 0, "Int", 0, "Int", 0, "Int", 400, "UInt", 0, "UInt", 0, "UInt", 0
                , "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 5, "UInt", 0, "Str", CONF["IconFont"], "Ptr")
        old := DllCall("SelectObject", "Ptr", hdc, "Ptr", ifont, "Ptr")
        rt := Buffer(16, 0)
        NumPut("Int", l + Round(10 * s), "Int", t, "Int", l + Round(32 * s), "Int", b, rt)   ; Symbolspalte wie OdDraw
        DllCall("DrawTextW", "Ptr", hdc, "Str", Chr(0xE72A), "Int", 1, "Ptr", rt, "UInt", 0x24)   ; Pfeil
        DllCall("SelectObject", "Ptr", hdc, "Ptr", f[1])
        NumPut("Int", l + Round(40 * s), "Int", t, "Int", r - Round(8 * s), "Int", b, rt)
        DllCall("DrawTextW", "Ptr", hdc, "Str", gMenuAction, "Int", -1, "Ptr", rt, "UInt", 0x24)
        DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
        return 1
    }
    if (kind = 0xDE5D) {                    ; Desktop-Name: gut lesbares Mittelgrau statt blassem "deaktiviert"
        DllCall("SetBkMode", "Ptr", hdc, "Int", 1)
        old := DllCall("SelectObject", "Ptr", hdc, "Ptr", f[3], "Ptr")
        DllCall("SetTextColor", "Ptr", hdc, "UInt", 0x5C5C5C)
        rt := Buffer(16, 0)
        NumPut("Int", l + Round(40 * s), "Int", t, "Int", r, "Int", b, rt)     ; Textspalte wie OdDraw
        DllCall("DrawTextW", "Ptr", hdc, "Str", gMenuCaption, "Int", -1, "Ptr", rt, "UInt", 0x24)   ; VCENTER|SINGLELINE
        DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
        return 1
    }
    ; Symbol in der Spalte, in der auch die anderen Menue-Symbole stehen
    isz := Round(16 * s)                       ; so gross wie die Symbole der anderen Eintraege (OdDraw)
    if (!icon && FileExist(AppIconPath()))
        try icon := LoadPicture(AppIconPath(), "w" isz " h" isz " Icon1", &imgType)
    x := l + Round(10 * s) + (Round(22 * s) - isz) // 2   ; mittig in der Symbolspalte von OdDraw
    if (icon)
        DllCall("DrawIconEx", "Ptr", hdc, "Int", x, "Int", t + (b - t - isz) // 2, "Ptr", icon, "Int", isz, "Int", isz, "UInt", 0, "Ptr", 0, "UInt", 3)
    ; Texte auf gemeinsamer Grundlinie: Name fett, Version kleiner und grau
    tx := l + Round(40 * s)                    ; Textspalte wie OdDraw
    DllCall("SetBkMode", "Ptr", hdc, "Int", 1)
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", f[1], "Ptr")
    tm := Buffer(60, 0)
    DllCall("GetTextMetricsW", "Ptr", hdc, "Ptr", tm)
    asc := NumGet(tm, 4, "Int"), desc := NumGet(tm, 8, "Int")
    base := t + (b - t - asc - desc) // 2 + asc
    DllCall("SetTextAlign", "Ptr", hdc, "UInt", 24)               ; TA_BASELINE
    DllCall("SetTextColor", "Ptr", hdc, "UInt", DllCall("GetSysColor", "Int", 7, "UInt"))   ; COLOR_MENUTEXT
    DllCall("TextOutW", "Ptr", hdc, "Int", tx, "Int", base, "Str", "DeskTabs", "Int", 8)
    w1 := HeadTextW(hdc, f[1], "DeskTabs")
    DllCall("SelectObject", "Ptr", hdc, "Ptr", f[2])
    DllCall("SetTextColor", "Ptr", hdc, "UInt", 0x8A8A8A)          ; grau, ruhiger als der Name
    DllCall("TextOutW", "Ptr", hdc, "Int", tx + w1 + Round(7 * s), "Int", base, "Str", APP_VERSION, "Int", StrLen(APP_VERSION))
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    DllCall("SetTextAlign", "Ptr", hdc, "UInt", 0)
    return 1
}

ShowContextMenu(num, *) {
    fgw := WorkWindow()                     ; vor dem Menue merken, an welchem Fenster gearbeitet wird
    ToolTip(, , , 4)                        ; Namens-Kurzinfo nicht ueber dem Menue stehen lassen
    m := Menu()
    AddAppHeader(m)
    if (num >= 0) {
        raw := GetDesktopNameRaw(num)
        head := (num + 1) " · " raw
        m.Add(head, (*) => 0)
        m.Disable(head)
        global gMenuCaption := head             ; selbst gezeichnet, siehe HeadDraw
        mii := Buffer(80, 0)
        NumPut("UInt", 80, "UInt", 0x100 | 0x20, "UInt", 0x100, mii)
        NumPut("UPtr", 0xDE5D, mii, 48)
        DllCall("SetMenuItemInfoW", "Ptr", m.Handle, "UInt", 2, "Int", 1, "Ptr", mii)   ; Position 2: nach Kopf und Linie
        fpin := PinState(fgw)
        if (fgw && fpin >= 1) {
            ; Fenster bzw. App liegt auf allen Desktops: hier sichtbar und abwaehlbar (Haken weg =
            ; nur noch auf DIESEM Desktop). Setzen geht bewusst nur ueber den Griff.
            prog := TruncName(ProgName(fgw), 24)
            pl := T(fpin = 2 ? "menu.pin.app" : "menu.pin.window", prog)
            m.Add(pl, fpin = 2 ? UnpinAppTo.Bind(num, fgw) : MoveWindowTo.Bind(num, fgw))
            m.Check(pl)
            ph := T("menu.pin.untick", raw)
            m.Add(ph, (*) => 0)
            m.Disable(ph)
            if (num = GetCurrentDesktop())
                m.Add()
        }
        ; Hauptaktion nur fuer normale Fenster und fremde Desktops
        if (fgw && fpin = 0 && num != GetCurrentDesktop()) {
            mv := T("menu.tab.movehere", TruncName(ProgName(fgw), 24))   ; Programmname, nicht der (oft lange) Fenstertitel
            m.Add(mv, MoveWindowTo.Bind(num, fgw))
            ; Hauptaktion des Tab-Menues: selbst gezeichnet, gross und in der Desktop-Farbe
            global gMenuAction := mv, gMenuActionCol := DesktopColor(num)
            mii := Buffer(80, 0)
            NumPut("UInt", 80, "UInt", 0x100 | 0x20, "UInt", 0x100, mii)
            NumPut("UPtr", 0xDE5E, mii, 48)
            DllCall("SetMenuItemInfoW", "Ptr", m.Handle, "UInt", 3, "Int", 1, "Ptr", mii)   ; Position 3: nach Kopf, Linie, Name
        }
        if (num != GetCurrentDesktop()) {
            wl := Menu()
            seen := Map()
            for , w in WindowsOnDesktop(GetCurrentDesktop()) {
                lbl := TruncName(w["title"], 48) "  (" w["proc"] ")"
                while seen.Has(lbl)
                    lbl .= " "                      ; gleiche Titel: Menuepunkte muessen eindeutig sein
                seen[lbl] := true
                wl.Add(lbl, MoveWindowTo.Bind(num, w["hwnd"]))
            }
            if (seen.Count) {
                m.Add(T("menu.tab.fetch"), wl)
                MenuGlyph(m, T("menu.tab.fetch"), "E8A7")
            }
            m.Add()                                 ; Aktionen oben, Einstellungen des Tabs darunter
        }
        cm := Menu()
        cur := DesktopColor(num)
        hit := false
        for col in CONF["Palette"] {
            label := ColorName(col)
            cm.Add(label, SetColor.Bind(num, col))
            MenuSwatch(cm, label, col)
            if (col = cur && !hit) {
                cm.Default := label        ; aktuelle Farbe fett (ein Haken wuerde das Farbfeld verdecken)
                hit := true
            }
        }
        cm.Add()
        cm.Add(T("menu.color.custom"), PromptColor.Bind(num))
        if (!hit) {
            cm.Default := T("menu.color.custom")
            MenuSwatch(cm, T("menu.color.custom"), cur)
        }
        iconSpec := IconPathFor(num)
        cm.Add(T("menu.color.fromicon"), ColorFromIcon.Bind(num))
        MenuGlyph(cm, T("menu.color.fromicon"), "EF3B")
        if (iconSpec = "" || IsDrawnSpec(iconSpec))
            cm.Disable(T("menu.color.fromicon"))
        cm.Add(T("menu.color.default"), ClearColor.Bind(num))
        im := Menu()
        im.Add(T("menu.icon.library"), ShowIconLibrary.Bind(num))
        MenuGlyph(im, T("menu.icon.library"), "ECAA")
        im.Add(T("menu.icon.url"), PromptIconUrl.Bind(num))
        MenuGlyph(im, T("menu.icon.url"), "E774")
        im.Add(T("menu.icon.file"), PromptIconFile.Bind(num))
        MenuGlyph(im, T("menu.icon.file"), "E8B9")
        im.Add(T("menu.icon.number"), SetNumberIcon.Bind(num))
        if (IsNumberSpec(IniLookup("Icons", raw)))
            im.Check(T("menu.icon.number"))
        im.Add()
        im.Add(T("menu.icon.clear"), ClearIcon.Bind(num))
        if (IniLookup("Icons", raw) = "none")
            im.Disable(T("menu.icon.clear"))
        m.Add(T("menu.tab.icon"), im)
        MenuGlyph(m, T("menu.tab.icon"), "E91B")
        m.Add(T("menu.tab.color"), cm)
        MenuGlyph(m, T("menu.tab.color"), "E790")
        callLbl := CallActiveOn(num) ? T("menu.call.stop", CallDuration()) : T("menu.call.start")
        m.Add(callLbl, CallActiveOn(num) ? StopCall : StartCall.Bind(num))
        MenuGlyph(m, callLbl, "E916")
        if (CONF["CallHotkey"] != "")
            MenuHint(m, callLbl, CallHotkeyText())
        if (CONF["ClaudeCode"]) {
            m.Add(T("menu.claude.spread"), ClaudeSpread.Bind(num))
            MenuGlyph(m, T("menu.claude.spread"), ClaudeGlyph())
        }
        subCur := SubActive(num)
        subLbl := (subCur != "") ? T("menu.sub.current", subCur) : T("menu.sub")
        m.Add(subLbl, SubMenu(num))
        MenuGlyph(m, subLbl, "E8EC")
        MenuHint(m, subLbl, ClickHint(T("key.alt")))
        lm := Menu(), mode := TabMode(num), sn := ShortNameFor(num)    ; Darstellung nur dieses Tabs
        lm.Add(T("menu.tab.look.normal"), SetTabMode.Bind(num, ""))
        lbl := (sn != "") ? T("menu.tab.look.short", sn) : T("menu.tab.look.shortask")
        lm.Add(lbl, (sn != "") ? SetTabMode.Bind(num, "short") : PromptShort.Bind(num, true))
        lm.Add(T("menu.tab.look.icon"), SetTabMode.Bind(num, "icon"))
        lm.Check((mode = "icon") ? T("menu.tab.look.icon") : (mode = "short") ? lbl : T("menu.tab.look.normal"))
        lm.Add()
        slbl := T("menu.tab.short") (sn != "" ? " (" sn ")" : "")      ; aktuelles Kuerzel gleich sichtbar
        lm.Add(slbl, PromptShort.Bind(num, false))
        MenuGlyph(lm, slbl, "E8AC")
        m.Add(T("menu.tab.look"), lm)
        MenuGlyph(m, T("menu.tab.look"), "E890")
        MenuHint(m, T("menu.tab.look"), ClickHint(T("key.ctrl")))
        m.Add(T("menu.tab.rename"), PromptRename.Bind(num))
        MenuGlyph(m, T("menu.tab.rename"), "E70F")
        m.Add(T("menu.tab.home"), SetHomeDesk.Bind(num))
        MenuGlyph(m, T("menu.tab.home"), "E80F")
        if (HomeDeskNum() = num)
            m.Check(T("menu.tab.home"))
        m.Add(T("menu.tab.remove"), RemoveDesktopAsk.Bind(num))
        MenuGlyph(m, T("menu.tab.remove"), "E74D")
        if (GetDesktopCount() < 2)
            m.Disable(T("menu.tab.remove"))
        m.Add()
    }
    if (num < 0) {
        m.Add(T("menu.newdesk"), NewDesktop)
        MenuGlyph(m, T("menu.newdesk"), "E710")
        m.Add(T("menu.set.save"), SetSaveAsk)
        MenuGlyph(m, T("menu.set.save"), "E8A9")
        m.Add(T("menu.set.tidy"), DeskAlign)
        MenuGlyph(m, T("menu.set.tidy"), "E8A1")
        MenuHint(m, T("menu.set.tidy"), ClickHint(T("key.ctrl")))
        if (CONF["ClaudeCode"]) {
            m.Add(T("menu.set.even"), DeskEven)
            MenuGlyph(m, T("menu.set.even"), ClaudeGlyph())
            MenuHint(m, T("menu.set.even"), ClickHint(T("key.alt")))
        }
        m.Add()
    }
    ; Griff bzw. Luecke: gehoert keinem Desktop, also der Ort fuer "auf allen Desktops"
    if (num < 0 && fgw) {
        prog := TruncName(ProgName(fgw), 24)
        fpin := PinState(fgw)
        pw := T("menu.pin.window", prog), pa := T("menu.pin.app", prog)
        m.Add(pw, TogglePinWindow.Bind(fgw))
        MenuHint(m, pw, ClickHint(T("key.shift")))
        m.Add(pa, TogglePinApp.Bind(fgw))
        if (fpin >= 1)
            m.Check(pw)
        if (fpin = 2) {
            m.Check(pa)
            m.Disable(pw)                          ; gilt schon ueber die App
        }
        m.Add()
    }
    FillSettingsMenu(m)
    OwnerDrawAll(m.Handle)
    m.Show()
}

; Allgemeiner Teil des Einstellungsmenues; identisch im Rechtsklick auf die
; Leiste und im Tray-Menue (dort ohne Umweg ueber "Einstellungen…").
FillSettingsMenu(m) {
    ; Reihenfolgen stehen bewusst in Arrays: eine Map zaehlt ihre Schluessel
    ; alphabetisch auf, die Menues standen dadurch frueher kreuz und quer.
    ; Ansicht: erst die Stufe (was im Tab steht, von breit nach schmal),
    ; darunter Symbole, Nummern und die Schalter fuer die Optik der Leiste.
    vm := Menu()
    for , it in [["auto", T("menu.view.auto")], ["bigtext", T("level.bigtext")], ["full", T("level.full")]
               , ["short", T("level.short")], ["icon", T("level.icon")], ["big", T("level.big")]] {
        vm.Add(it[2], SetViewStr.Bind("CompactMode", it[1]))
        if (CONF["CompactMode"] = it[1])
            vm.Check(it[2])
    }
    vm.Add()
    sm := Menu()
    sm.Add(T("menu.icons.show"), ToggleView.Bind("ShowIcons"))
    if (CONF["ShowIcons"])
        sm.Check(T("menu.icons.show"))
    sm.Add()
    sm.Add(T("menu.noicon"), (*) => 0)
    sm.Disable(T("menu.noicon"))
    for , it in [[1, T("menu.noicon.suggest")], [2, T("menu.noicon.number")], [0, T("menu.noicon.none")]] {
        sm.Add(it[2], SetViewStr.Bind("DefaultIcons", it[1]))
        if (CONF["DefaultIcons"] = it[1])
            sm.Check(it[2])
    }
    vm.Add(T("menu.icons"), sm)
    MenuGlyph(vm, T("menu.icons"), "E91B")
    nm := Menu()
    nm.Add(T("menu.showindex"), ToggleView.Bind("ShowIndex"))
    if (CONF["ShowIndex"])
        nm.Check(T("menu.showindex"))
    ; Haken zeigt, ob die Badges gerade zu sehen sind; ein Klick legt es ausdruecklich fest
    nm.Add(T("menu.badge"), (*) => SetView("NumberBadge", BadgesOn() ? "off" : "on"))
    if (BadgesOn())
        nm.Check(T("menu.badge"))
    vm.Add(T("menu.numbers"), nm)
    MenuGlyph(vm, T("menu.numbers"), "E8EF")
    vm.Add(T("menu.colorcoding"), ToggleView.Bind("ColorCoding"))
    if (CONF["ColorCoding"])
        vm.Check(T("menu.colorcoding"))
    vm.Add(T("menu.dividers"), ToggleView.Bind("ShowDividers"))
    if (CONF["ShowDividers"])
        vm.Check(T("menu.dividers"))
    m.Add(T("menu.view"), vm)
    MenuGlyph(m, T("menu.view"), "E8FD")

    ; Aktiver Desktop: Hervorhebung und (dazu gehoerig) die fette Beschriftung
    am := Menu()
    for , it in [["desktop", T("menu.active.desktop")], ["accent", T("menu.active.accent")], ["soliddesk", T("menu.active.soliddesk")], ["solid", T("menu.active.solid")]] {
        am.Add(it[2], SetViewStr.Bind("ActiveStyle", it[1]))
        if (CONF["ActiveStyle"] = it[1])
            am.Check(it[2])
    }
    am.Add()
    am.Add(T("menu.shape"), (*) => 0)
    am.Disable(T("menu.shape"))
    for , it in [["tabs", T("menu.shape.tabs")], ["register", T("menu.shape.register")]] {
        am.Add(it[2], SetViewStr.Bind("TabShape", it[1]))
        if (CONF["TabShape"] = it[1])
            am.Check(it[2])
    }
    am.Add()
    am.Add(T("menu.activeshadow"), ToggleView.Bind("ActiveShadow"))
    if (CONF["ActiveShadow"])
        am.Check(T("menu.activeshadow"))
    am.Add(T("menu.activebold"), ToggleView.Bind("ActiveBold"))
    if (CONF["ActiveBold"])
        am.Check(T("menu.activebold"))
    m.Add(T("menu.active"), am)
    MenuGlyph(m, T("menu.active"), "E7C4")

    tm := Menu()
    for , it in [["auto", T("menu.theme.auto")], ["light", T("menu.theme.light")], ["dark", T("menu.theme.dark")]] {
        tm.Add(it[2], SetViewStr.Bind("ThemeMode", it[1]))
        if (CONF["ThemeMode"] = it[1])
            tm.Check(it[2])
    }
    m.Add(T("menu.theme"), tm)
    MenuGlyph(m, T("menu.theme"), "E793")

    ; Der Hauptmenue-Eintrag zeigt gleich, ob die Kuerzel an sind und welche gelten -
    ; sonst sucht man den Schalter im Untermenue und haelt die Funktion fuer kaputt.
    km := Menu()
    km.Add(T("menu.hotkeys.on"), ToggleView.Bind("Hotkeys"))
    if (CONF["Hotkeys"])
        km.Check(T("menu.hotkeys.on"))
    km.Add()
    km.Add(T("menu.hotkeys.mods"), (*) => 0)
    km.Disable(T("menu.hotkeys.mods"))
    ; Modifikatoren frei kombinieren, in der Reihenfolge der Tastatur.
    ; Ein Klick hier schaltet die Kuerzel gleich mit ein.
    for , it in [["^", T("key.ctrl")], ["+", T("key.shift")], ["!", T("key.alt")], ["#", T("key.win")]] {
        km.Add(it[2], ToggleHotkeyMod.Bind(it[1]))
        if (InStr(CONF["HotkeyMod"], it[1]))
            km.Check(it[2])
    }
    km.Add()
    modTxt := StrReplace(HotkeyLabel(CONF["HotkeyMod"]), " + 1 … 0", "")
    if (!InStr(CONF["HotkeyMod"], "+")) {
        km.Add(T("menu.hotkeys.move", HotkeyLabel(CONF["HotkeyMod"] "+")), (*) => 0)
        km.Disable(T("menu.hotkeys.move", HotkeyLabel(CONF["HotkeyMod"] "+")))
    }
    km.Add(T("menu.hotkeys.shiftclick"), (*) => 0)
    km.Disable(T("menu.hotkeys.shiftclick"))
    km.Add(T("menu.hotkeys.ctrlshiftclick"), (*) => 0)
    km.Disable(T("menu.hotkeys.ctrlshiftclick"))
    if (CanMoveDesktop()) {
        km.Add(T("menu.hotkeys.shiftdrag"), (*) => 0)
        km.Disable(T("menu.hotkeys.shiftdrag"))
    }
    km.Add(T("menu.hotkeys.back", modTxt " + " T("key.backspace")), (*) => 0)
    km.Disable(T("menu.hotkeys.back", modTxt " + " T("key.backspace")))
    km.Add()
    km.Add(T("menu.help.shortcuts"), ShowShortcuts)
    MenuGlyph(km, T("menu.help.shortcuts"), "E765")
    hkHead := T("menu.hotkeys") ": " (CONF["Hotkeys"] ? HotkeyLabel(CONF["HotkeyMod"]) : T("menu.hotkeys.off"))
    m.Add(hkHead, km)
    MenuGlyph(m, hkHead, "E961")

    lm := Menu()
    for , it in [["auto", T("menu.language.auto")], ["de", "Deutsch"], ["en", "English"]] {
        lm.Add(it[2], SetViewStr.Bind("Language", it[1]))
        if (CONF["Language"] = it[1])
            lm.Check(it[2])
    }
    m.Add(T("menu.language"), lm)
    MenuGlyph(m, T("menu.language"), "E774")

    ; Selten gebraucht: Verhalten, Zeit-Log, Reparatur
    xm := Menu()
    xm.Add(T("menu.directjump"), (*) => SetView("SwitchMethod", CONF["SwitchMethod"] = "dll" ? "native" : "dll"))
    if (CONF["SwitchMethod"] = "dll")
        xm.Check(T("menu.directjump"))
    xm.Add(T("menu.zorder"), ToggleView.Bind("RestoreZOrder"))
    if (CONF["RestoreZOrder"])
        xm.Check(T("menu.zorder"))
    xm.Add(T("menu.dragtotab"), ToggleView.Bind("DragToTab"))
    if (CONF["DragToTab"])
        xm.Check(T("menu.dragtotab"))
    xm.Add(T("menu.attention"), ToggleView.Bind("AttentionDot"))
    if (CONF["AttentionDot"])
        xm.Check(T("menu.attention"))
    xm.Add(T("menu.quietflash"), ToggleView.Bind("QuietFlash"))
    if (CONF["QuietFlash"])
        xm.Check(T("menu.quietflash"))
    if (!CONF["AttentionDot"])
        xm.Disable(T("menu.quietflash"))       ; ohne Punkt ginge der Ruf ganz verloren
    xm.Add(T("menu.switchalert"), ToggleView.Bind("SwitchAlert"))
    if (CONF["SwitchAlert"])
        xm.Check(T("menu.switchalert"))
    xm.Add(T("menu.snap"), ToggleView.Bind("SnapToTaskbar"))
    if (CONF["SnapToTaskbar"])
        xm.Check(T("menu.snap"))
    xm.Add(T("menu.update.auto"), ToggleView.Bind("UpdateCheck"))
    if (CONF["UpdateCheck"])
        xm.Check(T("menu.update.auto"))
    xm.Add(T("menu.claudecode"), ToggleView.Bind("ClaudeCode"))
    if (CONF["ClaudeCode"])
        xm.Check(T("menu.claudecode"))
    xm.Add(T("menu.paneicons"), ToggleView.Bind("ClaudePaneIcons"))
    if (CONF["ClaudePaneIcons"])
        xm.Check(T("menu.paneicons"))
    if (!CONF["ClaudeCode"])
        xm.Disable(T("menu.paneicons"))
    xm.Add(T("menu.claudef5"), ToggleView.Bind("ClaudeF5Ask"))
    if (CONF["ClaudeF5Ask"])
        xm.Check(T("menu.claudef5"))
    if (!CONF["ClaudeCode"])
        xm.Disable(T("menu.claudef5"))
    xm.Add(T("menu.chatstarter"), ToggleView.Bind("ChatStarter"))
    if (CONF["ChatStarter"])
        xm.Check(T("menu.chatstarter"))
    if (!CONF["ClaudeCode"])
        xm.Disable(T("menu.chatstarter"))
    xm.Add(T("menu.dockstart"), ToggleView.Bind("DockStart"))
    if (CONF["DockStart"])
        xm.Check(T("menu.dockstart"))
    xm.Add(T("menu.calmswitch"), ToggleView.Bind("CalmSwitch"))
    if (CONF["CalmSwitch"])
        xm.Check(T("menu.calmswitch"))
    snm := Menu()                               ; Schnee: automatisch in der Weihnachtszeit, immer oder nie
    for i, v in [1, 2, 0] {
        lbl := T(["menu.snow.auto", "menu.snow.on", "menu.snow.off"][i])
        snm.Add(lbl, SetViewStr.Bind("Snow", v))
        if (CONF["Snow"] = v)
            snm.Check(lbl)
    }
    xm.Add(T("menu.snow"), snm)
    lgm := Menu()
    lgm.Add(T("menu.report"), OpenTimeReport)
    MenuGlyph(lgm, T("menu.report"), "E9D2")
    lgm.Add()
    lgm.Add(T("menu.timelog.on"), ToggleView.Bind("TimeLog"))
    if (CONF["TimeLog"])
        lgm.Check(T("menu.timelog.on"))
    lgm.Add(T("menu.timelog.pause"), ToggleLogPause)
    if (GapIs("paused"))
        lgm.Check(T("menu.timelog.pause"))
    lgm.Add(T("menu.timelog.open"), OpenLogFolder)
    MenuGlyph(lgm, T("menu.timelog.open"), "E838")
    xm.Add(T("menu.timelog"), lgm)
    MenuGlyph(xm, T("menu.timelog"), "E823")
    xm.Add()
    xm.Add(T("menu.winfinder"), WinFinder)
    MenuGlyph(xm, T("menu.winfinder"), "E721")
    xm.Add(T("menu.zones"), SnapSettings)                 ; oeffnet ein Fenster: zu den Aktionen, nicht zu den Haken
    MenuGlyph(xm, T("menu.zones"), "E8A1")
    xm.Add(T("tray.rebuild"), (*) => RebuildAll())
    MenuGlyph(xm, T("tray.rebuild"), "E72C")
    xm.Add(T("tray.resetpos"), ResetPos)
    m.Add(T("menu.more"), xm)
    MenuGlyph(m, T("menu.more"), "E713")

    m.Add()
    m.Add(T("menu.report"), OpenTimeReport)
    MenuGlyph(m, T("menu.report"), "E9D2")
    m.Add(T("menu.help"), HelpMenu())
    MenuGlyph(m, T("menu.help"), "E897")
    if (gUpdateTag != "")
        m.Add(T("menu.update.available", gUpdateTag), UpdateNotice.Bind(true))
    m.Add(T("menu.about"), ShowAbout)
    MenuGlyph(m, T("menu.about"), "E946")
    m.Add()
    m.Add(T("tray.exit"), (*) => ExitApp())
    MenuGlyph(m, T("tray.exit"), "E7E8")
}

; Ordner mit den Zeit-Log-Dateien oeffnen, die Datei des laufenden Monats markiert
OpenLogFolder(*) {
    file := LogFile(A_Now)
    try DirCreate(LogDir())
    if FileExist(file)
        Run('explorer.exe /select,"' file '"')
    else
        Run('explorer.exe "' LogDir() '"')
}

; ---- Zeit-Auswertung: data\report.html mit den Log-Zeilen fuellen und im Browser oeffnen ----
; Die Seite rechnet alles selbst (JavaScript, offline). DeskTabs liefert nur die Rohdaten:
; alle Monatsdateien unveraendert, dazu was noch nicht in der Datei steht (wartender Eintrag,
; laufender Aufenthalt, laufende Pause), die heutigen Desktops mit Farbe, Sprache und Theme.
OpenTimeReport(*) {
    global gTheme, gLangCode
    tpl := A_ScriptDir "\data\report.html"
    if !FileExist(tpl) {
        MsgBox(T("report.missing"), "DeskTabs", "Iconx")
        return
    }
    fl := ""
    Loop Files, LogDir() "\desktop-log_*.csv" {
        try fl .= (fl = "" ? "" : ",") '{"name":' JsonStr(A_LoopFileName) ',"text":' JsonStr(FileRead(A_LoopFileFullPath, "UTF-8")) '}'
    }
    dk := ""
    Loop GetDesktopCount() {
        i := A_Index - 1
        dk .= (dk = "" ? "" : ",") '{"index":' A_Index ',"id":' JsonStr(DesktopGuid(i)) ',"name":' JsonStr(GetDesktopNameRaw(i))
            . ',"color":"#' Format("{:06X}", DesktopColor(i)) '"}'
    }
    pal := ""
    for col in CONF["Palette"]
        pal .= (pal = "" ? "" : ",") '"#' Format("{:06X}", col) '"'
    lv := ""
    for r in LiveRows()
        lv .= (lv = "" ? "" : ",") r
    json := '{"lang":' JsonStr(gLangCode) ',"theme":' JsonStr(gTheme) ',"version":' JsonStr(APP_VERSION)
        . ',"generated":' JsonStr(IsoTime(A_Now)) ',"desks":[' dk '],"palette":[' pal '],"files":[' fl '],"live":[' lv ']}'
    html := StrReplace(FileRead(tpl, "UTF-8"), "/*DESKTABS_DATA*/", json, , , 1)
    dir := A_Temp "\DeskTabs-report"
    path := dir "\DeskTabs-" (gLangCode = "de" ? "Zeit-Auswertung" : "time-report") ".html"
    try {
        DirCreate(dir)
        f := FileOpen(path, "w", "UTF-8")
        f.Write(html), f.Close()
        Run('"' path '"')
    } catch as e
        MsgBox(T("report.failed", e.Message), "DeskTabs", "Iconx")
}
; Was noch nicht in der Monatsdatei steht, als Zeilen fuer die Auswertung (nicht geschrieben)
LiveRows() {
    global gSegStart, gSegDesk, gSegName, gSegSub, gSegSrc, gSegId, gSegAct, gLogCarry, gLogPend, gGap
    rows := []
    if (!CONF["TimeLog"])
        return rows
    if (IsObject(gLogPend))
        rows.Push(LiveRow(gLogPend["start"], gLogPend["end"], gLogPend["desk"] + 1, gLogPend["name"], gLogPend["sub"]
            , "active", gLogPend["id"], gLogPend["src"], gLogPend["act"]))
    if (gSegStart != "")
        rows.Push(LiveRow(gLogCarry != "" ? gLogCarry : gSegStart, A_Now, gSegDesk + 1, gSegName, gSegSub
            , "active", gSegId, gSegSrc, gSegAct))
    if (IsObject(gGap))
        rows.Push(LiveRow(gGap["start"], A_Now, "", "", "", gGap["state"], "", gGap["info"], ""))
    return rows
}
LiveRow(start, end, idx, name, sub, state, id, src, act) => '{"start":' JsonStr(IsoTime(start)) ',"end":' JsonStr(IsoTime(end))
    . ',"desktop_index":' JsonStr(String(idx)) ',"desktop_name":' JsonStr(name) ',"subproject":' JsonStr(sub)
    . ',"state":' JsonStr(state) ',"desktop_id":' JsonStr(id) ',"source":' JsonStr(src) ',"activity":' JsonStr(act) '}'
; JSON-Zeichenkette; "<" maskiert, damit Daten den <script>-Block nicht beenden koennen
JsonStr(s) {
    s := RegExReplace(String(s), "[\x00-\x08\x0B\x0C\x0E-\x1F]")     ; uebrige Steuerzeichen waeren ungueltiges JSON
    s := StrReplace(s, "\", "\\")
    s := StrReplace(s, '"', '\"')
    s := StrReplace(s, "`r", "\r")
    s := StrReplace(s, "`n", "\n")
    s := StrReplace(s, "`t", "\t")
    s := StrReplace(s, "<", "\u003c")
    return '"' s '"'
}

; Untermenue "Hilfe": Doku, Changelog, Feedback-Wege, Update-Pruefung
HelpMenu() {
    hm := Menu()
    hm.Add(T("menu.help.shortcuts"), ShowShortcuts)
    MenuGlyph(hm, T("menu.help.shortcuts"), "E765")
    hm.Add(T("menu.help.docs"), OpenDocs)
    MenuGlyph(hm, T("menu.help.docs"), "E8F1")
    hm.Add(T("menu.help.agents"), OpenAgentsGuide)
    MenuGlyph(hm, T("menu.help.agents"), "E99A")
    hm.Add(T("menu.help.news"), (*) => ShowNews(PrevVersion(APP_VERSION)))
    MenuGlyph(hm, T("menu.help.news"), "E789")
    hm.Add(T("menu.help.changelog"), (*) => Run(APP_CHANGELOG_URL))
    hm.Add()
    hm.Add(T("menu.feedback.bug"), ReportBug)
    MenuGlyph(hm, T("menu.feedback.bug"), "E7BA")
    hm.Add(T("menu.feedback.idea"), SuggestIdea)
    MenuGlyph(hm, T("menu.feedback.idea"), "EA80")
    hm.Add(T("menu.feedback.mailbug"), MailAuthor.Bind("bug"))
    MenuGlyph(hm, T("menu.feedback.mailbug"), "E715")
    hm.Add(T("menu.feedback.mail"), MailAuthor.Bind("feedback"))
    MenuGlyph(hm, T("menu.feedback.mail"), "E715")
    hm.Add()
    hm.Add(T("menu.update.check"), (*) => CheckUpdate(true))
    MenuGlyph(hm, T("menu.update.check"), "E896")
    hm.Add(T("menu.update.auto"), ToggleView.Bind("UpdateCheck"))
    if (CONF["UpdateCheck"])
        hm.Check(T("menu.update.auto"))
    return hm
}

PromptShort(num, useIt := false, *) {
    raw := GetDesktopNameRaw(num)
    ib := InputBox(T("prompt.short.text"), T("prompt.short.title", raw), "w380 h130", ShortNameFor(num))
    if (ib.Result != "OK")
        return
    v := Trim(ib.Value)
    v = "" ? IniDel("Short", raw) : IniSet("Short", raw, v)
    if (v = "" && TabMode(num) = "short")
        IniDelLoose("Compact", raw)              ; ohne Kuerzel keine Kuerzel-Darstellung
    else if (useIt && v != "")
        IniSet("Compact", raw, "short")
    RebuildAll()
}

; Lesbarer Name einer Palettenfarbe (Sprachschluessel "color.RRGGBB"), sonst "#RRGGBB".
ColorName(col) {
    global LANG, LANG_EN
    hex := Format("{:06X}", col)
    key := "color." hex
    return (LANG.Has(key) || LANG_EN.Has(key)) ? T(key) : "#" hex
}

; Farbfeld als Menue-Icon: 16x16-Bitmap in der Farbe mit 1 px dunklerem Rand.
; "HBITMAP:*" laesst AHK eine Kopie anlegen, das Original wird sofort freigegeben.
MenuSwatch(menu, item, col) {
    global gMenuSwatches
    gMenuSwatches[menu.Handle "|" item] := col         ; gezeichnet wird in OdDraw
}

PromptColor(num, *) {
    raw := GetDesktopNameRaw(num)
    ib := InputBox(T("prompt.color.text"), T("prompt.color.title", raw), "w380 h130", Format("{:06X}", DesktopColor(num)))
    if (ib.Result != "OK")
        return
    v := StrReplace(Trim(ib.Value), "#", "")
    if !RegExMatch(v, "^[0-9A-Fa-f]{6}$") {
        MsgBox(T("err.color"), "DeskTabs", 0x30)
        return
    }
    IniSet("Colors", raw, StrUpper(v))
    RebuildAll()
}

SetColor(num, col, *) {
    IniSet("Colors", GetDesktopNameRaw(num), Format("{:06X}", col))
    RebuildAll()
}

ClearColor(num, *) {
    IniDelLoose("Colors", GetDesktopNameRaw(num))
    RebuildAll()
}

; ------------------------ Hilfe, Feedback, Update, Über ---------------------
; Alle Links zeigen auf das GitHub-Projekt (APP_*-Konstanten oben); eine spaetere
; Doku-Seite auf paehtz.de braucht nur die URLs dort.
AppIconPath() => A_IsCompiled ? A_ScriptFullPath : A_ScriptDir "\DeskTabs.ico"

OpenDocs(*) {
    global APP_DOCS_URL, gLangCode
    Run(APP_DOCS_URL.Has(gLangCode) ? APP_DOCS_URL[gLangCode] : APP_DOCS_URL["en"])
}

UrlEncode(s) {
    out := ""
    buf := Buffer(StrPut(s, "UTF-8") - 1)
    StrPut(s, buf, "UTF-8")
    Loop buf.Size {
        c := NumGet(buf, A_Index - 1, "UChar")
        out .= (c >= 0x30 && c <= 0x39 || c >= 0x41 && c <= 0x5A || c >= 0x61 && c <= 0x7A || Chr(c) ~= "[\-_.~]")
            ? Chr(c) : Format("%{:02X}", c)
    }
    return out
}

; Umgebungsangaben, die im Fehlerbericht vorausgefuellt werden
EnvSummary() {
    return "ThemeMode=" CONF["ThemeMode"] ", CompactMode=" CONF["CompactMode"]
        . ", Desktops=" GetDesktopCount() ", Screen=" A_ScreenWidth "x" A_ScreenHeight ", DPI=" A_ScreenDPI
}

ReportBug(*) {
    global APP_URL, APP_VERSION
    Run(APP_URL "/issues/new?template=bug_report.yml"
        . "&version=" UrlEncode(APP_VERSION)
        . "&windows=" UrlEncode("Windows " A_OSVersion)
        . "&run-mode=" UrlEncode(A_IsCompiled ? "Compiled DeskTabs.exe (from a release)" : "DeskTabs.ahk with AutoHotkey v2")
        . "&config=" UrlEncode(EnvSummary()))
}

SuggestIdea(*) {
    global APP_URL
    Run(APP_URL "/issues/new?template=feature_request.yml")
}

MailAuthor(kind := "feedback", *) {
    global APP_MAIL, APP_VERSION
    subject := T("feedback.mail.subject." kind, APP_VERSION)
    body := T("feedback.mail.body." kind) "`n`n--`nDeskTabs " APP_VERSION ", Windows " A_OSVersion "`n" EnvSummary()
    Run("mailto:" APP_MAIL "?subject=" UrlEncode(subject) "&body=" UrlEncode(body))
}

; --- Update-Pruefung: GitHub-Releases-API, nur die Versionsnummer wird gelesen ---
HttpGetText(url, timeoutMs := 4000) {
    global APP_VERSION
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.SetTimeouts(timeoutMs, timeoutMs, timeoutMs, timeoutMs)
        req.Open("GET", url, false)
        req.SetRequestHeader("User-Agent", "DeskTabs/" APP_VERSION)
        req.SetRequestHeader("Accept", "application/vnd.github+json")
        req.Send()
        if (req.Status = 200)
            return req.ResponseText
    }
    return ""
}

FetchLatestTag() {
    global APP_API_LATEST
    body := HttpGetText(APP_API_LATEST)
    return RegExMatch(body, '"tag_name"\s*:\s*"([^"]+)"', &m) ? m[1] : ""
}

; Vergleich zweier Versionsangaben ("v1.2.0", "1.10.1-dev"): 1 wenn a > b, -1 wenn a < b, 0 gleich
VersionCmp(a, b) {
    pa := StrSplit(RegExReplace(a, "^[vV]|-.*$"), "."), pb := StrSplit(RegExReplace(b, "^[vV]|-.*$"), ".")
    Loop Max(pa.Length, pb.Length) {
        x := (A_Index <= pa.Length) ? Integer(pa[A_Index]) : 0
        y := (A_Index <= pb.Length) ? Integer(pb[A_Index]) : 0
        if (x != y)
            return (x > y) ? 1 : -1
    }
    return 0
}

; manual=true: Ergebnis immer melden; sonst leise, Hinweis nur bei neuer Version
CheckUpdate(manual := false, *) {
    global APP_VERSION, APP_URL, gUpdateTag
    tag := FetchLatestTag()
    IniSet("State", "LastUpdateCheck", FormatTime(, "yyyyMMdd"))
    if (tag = "") {
        if (manual)
            MsgBox(T("update.error"), "DeskTabs", 0x30)
        return
    }
    IniSet("State", "LatestVersion", tag)          ; nach einem Neustart ohne erneute Abfrage zeigen
    if (VersionCmp(tag, APP_VERSION) > 0) {
        gUpdateTag := tag
        BuildTray()
        UpdateNotice(manual)                         ; Karte ueber der Taskleiste (nach X: heute nicht mehr)
    } else {
        gUpdateTag := ""
        if (manual)
            MsgBox(T("update.none", APP_VERSION), "DeskTabs", 0x40)
    }
}

; Beim Start (verzoegert) und dann stuendlich: bei GitHub hoechstens einmal pro Tag fragen.
; Schon heute gefragt: die gemerkte Version nehmen - so steht der Hinweis nach jedem
; Neustart wieder da, auch wenn er vorher weggeklickt wurde.
AutoUpdateTick() {
    global gUpdateTag, APP_VERSION
    SetTimer(AutoUpdateTick, 3600000)
    if (!CONF["UpdateCheck"])
        return
    if (IniRead(CONF["IniPath"], "State", "LastUpdateCheck", "") != FormatTime(, "yyyyMMdd"))
        return CheckUpdate(false)
    tag := IniRead(CONF["IniPath"], "State", "LatestVersion", "")
    if (tag != "" && VersionCmp(tag, APP_VERSION) > 0) {
        if (gUpdateTag != tag) {
            gUpdateTag := tag
            BuildTray()
        }
        UpdateNotice()
    }
}

; Anleitung fuer KI-Assistenten: im Programmordner (Installation) bzw. im Repo die Fassung
; fuer die Installation; sonst online
OpenAgentsGuide(*) {
    global APP_URL
    for , f in [A_ScriptDir "\package\AGENTS.md", A_ScriptDir "\AGENTS.md"]
        if FileExist(f) && (InStr(f, "\package\") || A_IsCompiled) {
            try Run('notepad.exe "' f '"')
            return
        }
    Run(APP_URL "/blob/main/package/AGENTS.md")
}

OpenReleasePage(*) {
    global APP_URL
    Run(APP_URL "/releases/latest")
}

; --- Uebersicht "Tastenkuerzel und Gesten" ---
; Alle Kuerzel, Klicks und Ziehgesten an einem Ort, mit den tatsaechlich eingestellten
; Zusatztasten; was gerade abgeschaltet ist, steht nicht drin (oder mit Hinweis).
ShowShortcuts(*) {
    global gShortcutsGui
    try gShortcutsGui.Destroy()
    mod := CONF["HotkeyMod"]
    modTxt := StrReplace(HotkeyLabel(mod), " + 1 … 0", "")
    S := T("key.shift"), C := T("key.ctrl")
    rows := []
    rows.Push([T("sc.sec.switch")])
    rows.Push([T("sc.k.click"), T("sc.d.click")])
    if (CONF["ClickActiveTaskView"])     ; (bei Desktops mit Unterprojekten oeffnet der Klick die Auswahl)
        rows.Push([T("sc.k.clickactive"), T("sc.d.clickactive")])
    if (CONF["WheelSwitch"])
        rows.Push([T("sc.k.wheel"), T("sc.d.wheel")])
    rows.Push([T("sc.k.middle"), T("sc.d.back")])
    rows.Push([modTxt " + 1 … 0", T("sc.d.jump"), "hk"])
    rows.Push([modTxt " + " T("key.backspace"), T("sc.d.back"), "hk"])
    rows.Push([T("sc.sec.windows")])
    rows.Push([T("sc.k.shiftclick", S), T("sc.d.send")])
    rows.Push([T("sc.k.ctrlshiftclick", C, S), T("sc.d.take")])
    if (!InStr(mod, "+"))
        rows.Push([modTxt " + " S " + 1 … 0", T("sc.d.send"), "hk"])
    if (CONF["DragToTab"]) {
        rows.Push([T("sc.k.dragwin"), T("sc.d.dragwin")])
        rows.Push([T("sc.k.dragwingrip"), T("sc.d.dragwingrip")])
    }
    rows.Push([T("sc.k.shiftgrip", S), T("sc.d.shiftgrip", S)])
    rows.Push([T("sc.k.ctrlgrip", C), T("sc.d.ctrlgrip")])
    if (CONF["ClaudeCode"])
        rows.Push([T("sc.k.altgrip", T("key.alt")), T("sc.d.altgrip")])
    rows.Push([T("sc.k.rtab"), T("sc.d.rtabwin")])
    rows.Push([T("sc.sec.desktops")])
    if (CanMoveDesktop())
        rows.Push([T("sc.k.dragtab"), T("sc.d.dragtab")])
    rows.Push([T("sc.k.rgrip"), T("sc.d.rgrip")])
    rows.Push([T("sc.k.rtab"), T("sc.d.rtabdesk")])
    rows.Push([T("sc.k.clickactivesub"), T("sc.d.clickactivesub")])
    rows.Push([T("sc.k.altclick", T("key.alt")), T("sc.d.altclick")])
    rows.Push([T("sc.k.ctrlclick", C), T("sc.d.ctrlclick")])
    rows.Push([T("sc.k.setclick"), T("sc.d.setclick")])
    rows.Push([T("sc.k.setshift", S), T("sc.d.setshift")])
    rows.Push([T("sc.k.setctrl", C), T("sc.d.setctrl")])
    if (CONF["ClaudeCode"])
        rows.Push([T("sc.k.setalt", T("key.alt")), T("sc.d.setalt")])
    if (CONF["CallHotkey"] != "")
        rows.Push([CallHotkeyText(), T("sc.d.call")])
    rows.Push([T("sc.sec.bar")])
    rows.Push([T("sc.k.draggrip"), T("sc.d.draggrip")])
    rows.Push([T("sc.k.ctrlwheel", C), T("sc.d.ctrlwheel")])
    rows.Push([T("sc.k.hover"), T("sc.d.hover")])

    g := Gui("+AlwaysOnTop +OwnDialogs -MinimizeBox -MaximizeBox", T("sc.title"))
    g.MarginX := 22, g.MarginY := 16
    g.SetFont("s10", "Segoe UI")
    if (!CONF["Hotkeys"]) {
        g.SetFont("s9 c8A5A00")
        g.Add("Text", "x22 y+0 w640", T("sc.hkoff"))
        g.SetFont("s10 c000000")
    }
    first := true
    for row in rows {
        if (row.Length = 1) {                        ; Abschnitt
            g.SetFont("s11 bold c1F1F1F")
            g.Add("Text", "x22 " (first ? "y+4" : "y+18") " w640", row[1])
            g.SetFont("s10 norm")
            first := false
            continue
        }
        off := (row.Length = 3 && !CONF["Hotkeys"])
        g.SetFont("s10 " (off ? "c9A9A9A" : "c1F1F1F"))
        k := g.Add("Text", "x22 y+7 w320", row[1])
        g.SetFont("s10 " (off ? "c9A9A9A" : "c5C5C5C"))
        d := g.Add("Text", "x+14 yp w390", row[2])
        ; die naechste Zeile beginnt unter der hoeheren Spalte (lange Uebersetzungen brechen um)
        k.GetPos(, &ky, , &kh), d.GetPos(, &dy, , &dh)
        g.Add("Text", "x22 y" Max(ky + kh, dy + dh) " w0 h0")
    }
    g.SetFont("s10 norm c000000")
    btn := g.Add("Button", "x22 y+22 w120 Default", T("about.close"))
    btn.OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    gShortcutsGui := g
    SetGuiIcon(g)
    g.Show("AutoSize Center")
    btn.Focus()
}

; --- "Ueber"-Dialog ---
ShowAbout(*) {
    global APP_VERSION, APP_AUTHOR, APP_AUTHOR_URL, APP_URL, gAbout
    try gAbout.Destroy()
    g := Gui("+AlwaysOnTop +OwnDialogs -MinimizeBox -MaximizeBox", T("about.title"))
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 20, g.MarginY := 16
    ico := AppIconPath()
    if FileExist(ico)
        g.Add("Picture", "x20 y18 w48 h48 Icon1", ico)
    g.SetFont("s14 bold")
    g.Add("Text", "x84 y16", "DeskTabs")
    g.SetFont("s10 norm")
    g.Add("Text", "x84 y+2", T("about.tagline"))
    g.Add("Text", "x84 y+4", T("about.version", APP_VERSION) "  ·  " T("about.author", APP_AUTHOR))
    g.Add("Text", "x20 y+18 w420", T("about.license"))
    g.Add("Text", "x20 y+2 w440", T("about.components", A_IsCompiled ? " " T("about.ahk") : ""))
    g.Add("Link", "x20 y+14", '<a href="' APP_AUTHOR_URL '">' T("about.website") '</a>    ·    '
        . '<a href="' APP_URL '">' T("about.github") '</a>    ·    '
        . '<a href="' APP_URL '/issues">' T("about.feedback") '</a>')
    btnCheck := g.Add("Button", "x20 y+18 w170", T("about.check"))
    btnCheck.OnEvent("Click", (*) => CheckUpdate(true))
    btnClose := g.Add("Button", "x+10 w120 Default", T("about.close"))
    btnClose.OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    gAbout := g
    SetGuiIcon(g)
    g.Show("AutoSize Center")
    btnClose.Focus()
}

; Fenstersymbol (Titelleiste) auf das DeskTabs-Icon setzen
SetGuiIcon(g) {
    ico := AppIconPath()
    if (A_IsCompiled || !FileExist(ico))   ; kompiliert: Fenster nutzen automatisch das exe-Icon
        return
    ; LoadImage(IMAGE_ICON=1, LR_LOADFROMFILE=0x10), WM_SETICON=0x80 (ICON_SMALL=0, ICON_BIG=1)
    for size, which in Map(16, 0, 32, 1) {
        h := DllCall("LoadImage", "Ptr", 0, "Str", ico, "UInt", 1, "Int", size, "Int", size, "UInt", 0x10, "Ptr")
        if (h)
            SendMessage(0x80, which, h, g.Hwnd)
    }
}

LogErr(err, mode) {
    try FileAppend(Format("[{1}] {2} | What={3} Line={4} Extra={5}`n"
        , A_Now, err.Message, (err.HasProp("What") ? err.What : ""), err.Line, (err.HasProp("Extra") ? err.Extra : "")), A_ScriptDir "\_error.log")
    return 1  ; Dialog unterdruecken, Thread beenden
}

VD(fn, args*) {
    return DllCall("VirtualDesktopAccessor\" fn, args*)
}

; Fenster auf alle Desktops pinnen und den Change-Hook auf die AKTUELLE Hwnd setzen.
; Muss nach jedem (Neu-)Aufbau der Leiste aufgerufen werden, da sich die Hwnd aendert.
ApplyWindowHooks() {
    global MyGui, MSG_VD_CHANGED
    ; nur anheften, wenn noetig: erneutes Anheften liess Windows die Leiste kurz neu darstellen
    if (DllCall("VirtualDesktopAccessor\IsPinnedWindow", "Ptr", MyGui.Hwnd, "Int") != 1)
        DllCall("VirtualDesktopAccessor\PinWindow", "Ptr", MyGui.Hwnd)
    static hooked := 0
    if (hooked != MyGui.Hwnd) {                             ; einmal je Fenster anmelden, nie abmelden
        DllCall("VirtualDesktopAccessor\RegisterPostMessageHook", "Ptr", MyGui.Hwnd, "Int", MSG_VD_CHANGED)
        hooked := MyGui.Hwnd
    }
}

; --------------------------- Theme-Erkennung --------------------------------
; Liest aus der Registry, ob die Taskleiste dunkel ist.
; SystemUsesLightTheme = 1 -> helle Taskleiste, 0 -> dunkel. Fehlt der Wert -> hell.
SystemIsDark() {
    try {
        v := RegRead("HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize", "SystemUsesLightTheme")
        return (v = 0)
    }
    return false
}

; Ermittelt das anzuwendende Theme aus ThemeMode (auto/light/dark).
ResolveTheme() {
    mode := CONF["ThemeMode"]
    if (mode = "light")
        return "light"
    if (mode = "dark")
        return "dark"
    return SystemIsDark() ? "dark" : "light"   ; auto
}

; Uebernimmt den passenden Farbsatz in die aktiven CONF-Schluessel.
ApplyTheme() {
    global gTheme, THEME_LIGHT, THEME_DARK
    t := ResolveTheme()
    set := (t = "dark") ? THEME_DARK : THEME_LIGHT
    for k, val in set
        CONF[k] := val
    gTheme := t
}

GetDesktopCount() => VD("GetDesktopCount", "Int")
GetCurrentDesktop() => VD("GetCurrentDesktopNumber", "Int")

GetDesktopNameRaw(num) {
    global gBuilding, gNameCache
    ; Waehrend eines Aufbaus wird jeder Name rund zehnmal gebraucht; jede Abfrage geht
    ; ueber die Windows-Schnittstelle. Deshalb nur fuer die Dauer des Aufbaus merken -
    ; ausserhalb (Abgleich, Umbenennen) wird immer frisch gefragt.
    if (gBuilding && IsObject(gNameCache) && gNameCache.Has(num))
        return gNameCache[num]
    buf := Buffer(1024, 0)
    ok := VD("GetDesktopName", "Int", num, "Ptr", buf, "Int", buf.Size, "Int")
    name := (ok ? StrGet(buf, "UTF-8") : "")
    name := (name = "") ? "Desktop " (num + 1) : name
    if (gBuilding && IsObject(gNameCache))
        gNameCache[num] := name
    return name
}

; Name auf maxLen Zeichen kuerzen (mit "…")
TruncName(name, maxLen) {
    if (StrLen(name) > maxLen)
        name := SubStr(name, 1, maxLen - 1) "…"
    return name
}

; Optionales Kuerzel pro Desktop aus settings.ini [Short] (z.B.  Acme Bakery=ACME )
ShortNameFor(num) => IniLookup("Short", GetDesktopNameRaw(num))

; Anzeige-Label je nach Kompakt-Stufe (gCompact):
;   full  -> "4 · Acme Bakery"     (MaxNameLen)
;   short -> "4 · BPH"  bzw. "4 · BauPunk…"   (Kuerzel, sonst ShortNameLen)
;   icon  -> "BPH"      bzw. "4"              (Kuerzel, sonst nur die Nummer)
LabelFor(num) {
    global gCompact
    sn := ShortNameFor(num)
    if (gCompact = "big")                     ; nur Symbol; ohne Symbol bleibt das Kuerzel
        return HasTabIcon(num) ? "" : ((sn != "") ? sn : String(num + 1))
    if (gCompact = "bigtext")                 ; grosses Symbol und Name daneben
        return (CONF["ShowIndex"] ? (num + 1) " · " : "") TruncName(GetDesktopNameRaw(num), CONF["MaxNameLen"])
    if (gCompact = "icon")
        return (sn != "") ? sn : String(num + 1)
    if (gCompact = "short")
        name := (sn != "") ? sn : TruncName(GetDesktopNameRaw(num), CONF["ShortNameLen"])
    else
        name := TruncName(GetDesktopNameRaw(num), CONF["MaxNameLen"])
    return (CONF["ShowIndex"] ? (num + 1) " · " : "") name
}

; Desktop kompakt anzeigen (Tab-Menue, settings.ini [Compact] Desktopname=1): fuer
; ruhende Projekte, die offen bleiben, aber wenig Platz brauchen sollen
IsCompactDesk(num) => (IniLookup("Compact", GetDesktopNameRaw(num)) = "1")
; Darstellung nur dieses Tabs ([Compact]): "icon" (1), "short" (Kuerzel) oder "" (wie alle Tabs)
TabMode(num) {
    v := IniLookup("Compact", GetDesktopNameRaw(num))
    return (v = "1") ? "icon" : (v = "short" && ShortNameFor(num) != "") ? "short" : ""
}
; ------------- Desktops anlegen, umbenennen, entfernen (wie die Taskansicht) -------------
; Einstellungen haengen lesbar am Desktop-Namen. Damit sie ein Umbenennen ueberleben -
; auch eins in der Windows-Taskansicht -, merkt sich [Ids] je Desktop-GUID den zuletzt
; gesehenen Namen. Aendert sich der, ziehen Farbe, Symbol, Kuerzel und Kompakt mit um.
DesktopGuid(num) {
    g := Buffer(16, 0)
    try DllCall("VirtualDesktopAccessor\GetDesktopIdByNumber", "Ptr", g, "Int", num, "Ptr")   ; GUID per verstecktem Rueckgabezeiger
    catch
        return ""
    s := Buffer(80, 0)
    DllCall("ole32\StringFromGUID2", "Ptr", g, "Ptr", s, "Int", 40)
    id := StrGet(s, "UTF-16")
    return (id = "{00000000-0000-0000-0000-000000000000}") ? "" : id
}
; Einstellungen eines Desktops auf einen neuen Namen umziehen; was der neue Name schon hat, bleibt
MoveDesktopSettings(oldName, newName) {
    if (oldName = "" || newName = "" || NormName(oldName) = NormName(newName))
        return
    for , sec in ["Colors", "Icons", "Short", "Compact", "Subprojects", "Subproject", "TimerNotes", "WindowSets", "ClaudeTags"] {
        v := IniLookup(sec, oldName)
        if (v = "" || IniLookup(sec, newName) != "")
            continue
        IniSet(sec, newName, v)
        IniDelLoose(sec, oldName)
    }
}
; Feste laufende Nummer eines Desktops: seine Stelle in [Ids] (Reihenfolge, in der DeskTabs
; die Desktops kennengelernt hat). Palette und Vorschlags-Symbole haengen daran, damit ein
; Desktop beim Umsortieren seine Farbe behaelt. Ohne Eintrag: die Position.
DeskOrdinal(num) {
    global gOrdCache
    if (gOrdCache.Has(num))
        return gOrdCache[num]
    ord := num, id := DesktopGuid(num)
    if (id != "") {
        for i, gid in IdsInFileOrder() {
            if (gid = id) {
                ord := i - 1
                break
            }
        }
    }
    gOrdCache[num] := ord
    return ord
}
; Schluessel von [Ids] in der Reihenfolge der Datei (eine Map wuerde sie sortieren)
IdsInFileOrder() {
    out := [], inSec := false
    Loop Parse, ReadIniText(), "`n", "`r" {
        line := Trim(A_LoopField)
        if (SubStr(line, 1, 1) = "[") {
            inSec := (Trim(line, "[]") = "Ids")
            continue
        }
        if (inSec && (eq := InStr(line, "=")) > 1)
            out.Push(Trim(SubStr(line, 1, eq - 1)))
    }
    return out
}
SyncDesktopIds() {
    global gOrdCache
    gOrdCache := Map()
    ids := ReadIniSection("Ids")
    Loop GetDesktopCount() {
        num := A_Index - 1
        id := DesktopGuid(num)
        if (id = "")
            continue
        name := GetDesktopNameRaw(num)
        old := ids.Has(id) ? ids[id] : ""
        if (old == name)
            continue
        ; Windows-Ersatzname ("Desktop 3") ist kein echter Name: aendert er sich, wurde nur umsortiert
        if (old != "" && name != "Desktop " (num + 1))
            MoveDesktopSettings(old, name)
        IniSet("Ids", id, name)
    }
}
SetDesktopNameUtf8(num, name) {
    buf := Buffer(StrPut(name, "UTF-8"))
    StrPut(name, buf, "UTF-8")
    return VD("SetDesktopName", "Int", num, "Ptr", buf, "Int")
}
; Hamburger-Menue: neuen Desktop anlegen, gleich benennen und hinwechseln (wie Strg+Win+D).
; Gibt es geschlossene Desktops ([ClosedDesks], siehe RemoveDesktopAsk), bietet das Fenster
; sie zum Wiederoeffnen an: gleicher Name, damit Farbe, Symbol, Kuerzel und Anordnungen, und
; wieder an der alten Stelle.
NewDesktop(*) {
    closed := ClosedDesks()
    if (!closed.Length) {
        ib := InputBox(T("prompt.newdesk.text"), T("prompt.newdesk.title"), "w380 h130")
        if (ib.Result != "OK")
            return
        return NewDesktopCreate(Trim(ib.Value))
    }
    g := Gui("+AlwaysOnTop -MinimizeBox -MaximizeBox", T("prompt.newdesk.title"))
    g.SetFont("s10", "Segoe UI")
    g.AddText("w380", T("prompt.newdesk.text"))
    ed := g.AddEdit("w380")
    g.AddButton("w185 Default", T("newdesk.create")).OnEvent("Click", NewDeskFromGui.Bind(g, ed))
    g.AddButton("x+10 w185", T("newdesk.cancel")).OnEvent("Click", (*) => g.Destroy())
    g.AddText("xm y+18 w380", T("newdesk.reopen"))
    for c in closed
        g.AddButton("xm w380 Left", "  " StrReplace(c.name, "&", "&&") "     · " T("newdesk.closedon", c.date))
            .OnEvent("Click", ReopenDesktop.Bind(g, c.name, c.pos))
    g.OnEvent("Escape", (*) => g.Destroy())
    g.Show()
}
NewDeskFromGui(g, ed, *) {
    name := Trim(ed.Value)
    g.Destroy()
    NewDesktopCreate(name)
}
; neuen Desktop anlegen und benennen; Rueckgabe: seine Nummer (-1 = fehlgeschlagen)
NewDesktopCreate(name, go := true) {
    idx := VD("CreateDesktop", "Int")
    if (idx < 0)
        return -1
    if (name != "")
        SetDesktopNameUtf8(idx, name)
    SyncDesktopIds()
    RebuildAll()
    if (go)
        SwitchToDesktop(idx)
    return idx
}
; Geschlossene Desktops, zuletzt geschlossene zuerst; ohne die, die es gerade wieder gibt
ClosedDesks() {
    open := Map(), out := []
    Loop GetDesktopCount()
        open[NormName(GetDesktopNameRaw(A_Index - 1))] := true
    for name, v in ReadIniSection("ClosedDesks") {
        if (open.Has(NormName(name)))
            continue
        p := StrSplit(v, "|")
        d := (p.Length > 1) ? p[2] : ""
        out.Push({name: name, pos: Integer(p[1]), when: d
            , date: (StrLen(d) = 8) ? SubStr(d, 7, 2) "." SubStr(d, 5, 2) "." SubStr(d, 1, 4) : "?"})
    }
    SortBy(out, (a1, a2) => StrCompare(a2.when, a1.when))
    return out
}
ReopenDesktop(g, name, pos, *) {
    g.Destroy()
    idx := NewDesktopCreate(name, false)
    if (idx < 0)
        return
    pos := Max(0, Min(pos, GetDesktopCount() - 1))
    if (pos != idx && CanMoveDesktop() && VD("MoveDesktop", "Int", idx, "Int", pos, "Int") = 1) {
        RemapAfterMove(idx, pos)
        idx := pos
        SyncDesktopIds()
        RebuildAll()
    }
    IniDelLoose("ClosedDesks", name)
    SwitchToDesktop(idx)
}
; Tab-Menue: umbenennen, Einstellungen ziehen mit
PromptRename(num, *) {
    old := GetDesktopNameRaw(num)
    ib := InputBox(T("prompt.rename.text"), T("prompt.rename.title", old), "w380 h130", old)
    if (ib.Result != "OK")
        return
    neu := Trim(ib.Value)
    if (neu = "" || neu == old)
        return
    SetDesktopNameUtf8(num, neu)
    MoveDesktopSettings(old, neu)          ; auch wenn der alte Name nur der Ersatzname war
    SyncDesktopIds()
    RebuildAll()
}
; Standard-Desktop: Sammelstelle fuer Fenster ohne eigenen Platz (beim Entfernen eines Desktops,
; beim Verteilen von Claude-Chats ohne passenden Desktop). [View] HomeDesk=Name; ohne Eintrag
; ein Desktop namens "Standard". -1 = keiner.
HomeDeskNum() {
    name := ""
    try name := IniRead(CONF["IniPath"], "View", "HomeDesk", "")
    if (name = "")
        name := "Standard"
    Loop GetDesktopCount()
        if (NormName(GetDesktopNameRaw(A_Index - 1)) = NormName(name))
            return A_Index - 1
    return -1
}
SetHomeDesk(num, *) {
    IniSet("View", "HomeDesk", GetDesktopNameRaw(num))
    ToastShow(num, T("home.set", GetDesktopNameRaw(num)), 0xE80F)
}
; Tab-Menue: Desktop entfernen. Windows schliesst dabei keine Fenster, sondern schiebt sie
; auf den Nachbarn - deshalb vorher klar sagen, wie viele wohin wandern. Die Einstellungen
; bleiben in der settings.ini: ein neuer Desktop gleichen Namens bekommt sie zurueck.
RemoveDesktopAsk(num, *) {
    cnt := GetDesktopCount()
    if (cnt < 2 || num < 0 || num >= cnt)
        return
    fb := (num > 0) ? num - 1 : 1
    if ((home := HomeDeskNum()) >= 0 && home != num)
        fb := home                                  ; Fenster wandern auf den Standard-Desktop
    name := GetDesktopNameRaw(num), fbName := GetDesktopNameRaw(fb)
    wins := WindowsOnDesktop(num).Length
    txt := wins ? T("ask.remove.windows", name, wins, fbName) : T("ask.remove.empty", name)
    if (MsgBox(txt, "DeskTabs", 0x34 | 0x100 | 0x40000) != "Yes")   ; Ja/Nein, "Nein" vorgewaehlt, im Vordergrund
        return
    ; Buch fuehren: "Neuer Desktop" bietet ihn spaeter zum Wiederoeffnen an. Farbe und Symbol,
    ; die nur aus der Reihenfolge kamen, werden festgeschrieben, damit sie zurueckkommen.
    if (name != "" && !RegExMatch(name, "^Desktop \d+$")) {
        if (IniLookup("Colors", name) = "")
            IniSet("Colors", name, Format("{:06X}", DesktopColor(num)))
        if (IniLookup("Icons", name) = "" && CONF["DefaultIcons"] = 1)
            try IniSet("Icons", name, DefaultGlyph(num))
        IniSet("ClosedDesks", name, num "|" A_YYYY A_MM A_DD)
    }
    ; Den Desktop, auf dem man gerade ist, erst verlassen: Entfernte Windows ihn unter uns, lief
    ; der eigene Wechsel-Hinweis mitten in den Neuaufbau, und die Leiste blieb haengen.
    if (num = GetCurrentDesktop()) {
        SwitchToDesktop(fb)
        Sleep(400)
    }
    VD("RemoveDesktop", "Int", num, "Int", fb, "Int")
    SetTimer(RebuildAll, -400)                      ; erst, wenn der Explorer fertig ist
}

; Woraus ein Tab gebaut wurde; aendert sich das, muss die Leiste neu vermessen werden
; ---------------- Unterprojekte (Sammel-Desktops) ----------------
; Ein Desktop fuer mehrere kleine Projekte ("Webprojekte") bekommt eine Liste von
; Unterprojekten; eins davon (oder keins) ist aktiv. Es steht klein unter dem Namen im
; Tab und als eigene Spalte im Zeit-Log; ein Wechsel beginnt dort eine neue Zeile.
; settings.ini: [Subprojects] Desktopname=A|B|C  und  [Subproject] Desktopname=A
SubList(num) {
    out := []
    for , s in StrSplit(IniLookup("Subprojects", GetDesktopNameRaw(num)), "|")
        if ((s := Trim(s)) != "")
            out.Push(s)
    return out
}
SubActive(num) {
    a := IniLookup("Subproject", GetDesktopNameRaw(num))
    for , s in SubList(num)
        if (s = a)
            return s
    return ""
}
SetSub(num, val, *) {
    global gCurrent, gSegDesk
    raw := GetDesktopNameRaw(num)
    if (val = "")
        IniDelLoose("Subproject", raw)
    else
        IniSet("Subproject", raw, val)
    global gLogPaused
    if (num = gCurrent && num = gSegDesk && CONF["TimeLog"] && !gLogPaused) {   ; Zeit-Log: neue Zeile ab jetzt
        LogClose("", false)
        LogOpen(num, "subproject")
    }
    RebuildAll()
}
AddSub(num, *) {
    raw := GetDesktopNameRaw(num)
    ib := InputBox(T("prompt.sub.text"), T("prompt.sub.title", raw), "w380 h130")
    if (ib.Result != "OK" || (v := Trim(StrReplace(ib.Value, "|", "/"))) = "")
        return
    list := SubList(num)
    for , s in list
        if (s = v)
            return SetSub(num, s)
    list.Push(v)
    IniSet("Subprojects", raw, JoinList(list))
    SetSub(num, v)
}
RemoveSub(num, val, *) {
    raw := GetDesktopNameRaw(num)
    list := []
    for , s in SubList(num)
        if (s != val)
            list.Push(s)
    if (list.Length)
        IniSet("Subprojects", raw, JoinList(list))
    else
        IniDelLoose("Subprojects", raw)
    if (SubActive(num) = "" || IniLookup("Subproject", raw) = val)
        SetSub(num, "")
    else
        RebuildAll()
}
JoinList(list) {
    s := ""
    for , v in list
        s .= (s = "" ? "" : "|") v
    return s
}
; Untermenue "Unterprojekt" (Tab-Menue und Alt+Klick)
; full = false: schlanke Auswahl (Klick auf den aktiven Tab) - nur keins und die Liste,
; ohne Anlegen und Entfernen
SubMenu(num, full := true) {
    sm := Menu()
    cur := SubActive(num)
    sm.Add(T("menu.sub.none"), SetSub.Bind(num, ""))
    if (cur = "")
        sm.Check(T("menu.sub.none"))
    list := SubList(num)
    if (list.Length)
        sm.Add()
    for , s in list {
        sm.Add(s, SetSub.Bind(num, s))
        if (s = cur)
            sm.Check(s)
    }
    if (!full)
        return sm
    sm.Add()
    sm.Add(T("menu.sub.add"), AddSub.Bind(num))
    MenuGlyph(sm, T("menu.sub.add"), "E710")
    if (list.Length) {
        rm := Menu()
        for , s in list
            rm.Add(s, RemoveSub.Bind(num, s))
        sm.Add(T("menu.sub.remove"), rm)
    }
    return sm
}
; Alt+Klick auf einen Tab: Unterprojekt direkt waehlen
; Das Menue erscheint sofort beim Klick. Ein Loslassen von Alt wuerde ein offenes Menue
; aber schliessen (Windows wertet Alt als "Menue verlassen"). Deshalb gilt Alt fuer das
; System schon jetzt als losgelassen, und die echte Alt-Taste wird abgefangen, bis sie
; physisch losgelassen ist - so bleibt das Menue offen, bis etwas gewaehlt ist.
ShowSubMenu(num, full := true, *) {
    ToolTip(, , , 4)
    if (GetKeyState("Alt", "P")) {
        AltSwallow(true)
        Send("{Blind}{vkE8}{LAlt up}{RAlt up}")       ; vkE8: kein Menueleisten-Effekt im Vordergrund-Programm
        SetTimer(AltReleaseWatch, 50)
    }
    sm := SubMenu(num, full)
    OwnerDrawAll(sm.Handle)
    sm.Show()
}
AltSwallow(on) {
    static noop := (*) => 0
    for , k in ["*LAlt", "*RAlt", "*LAlt Up", "*RAlt Up"]
        try Hotkey(k, noop, on ? "On" : "Off")
}
AltReleaseWatch() {
    if (GetKeyState("Alt", "P"))
        return
    SetTimer(AltReleaseWatch, 0)
    AltSwallow(false)
}

; ------------- Unterprojekt-Auswahl am aktiven Tab ---------------------------
; Klick auf den aktiven Tab eines Desktops mit Unterprojekten: Ueber dem Tab gleitet eine
; Flaeche im Grau der Leiste heraus, als wuechse die Leiste dort nach oben (in der
; Desktop-Farbe waere sie bei grellen Farben zu laut und schlecht lesbar). Die Farbe
; markiert nur das aktive Unterprojekt. Nur Auswahl, kein Anlegen/Entfernen (das bleibt
; bei Alt + Klick). Schliesst bei Auswahl, Klick daneben, Esc oder Desktop-Wechsel.
; Eigenes Schichtfenster (UpdateLayeredWindow): runde Ecken mit Kantenglaettung.
SubPanelOpen(num, *) {
    global gSP, MyGui, BTNS, gLayout
    if (gSP || !MyGui || !gLayout)
        return
    item := 0
    for it in BTNS
        if (it["num"] = num)
            item := it
    list := SubList(num)
    if (!item || !list.Length)
        return
    ToolTip(, , , 4)
    col := (CONF["ActiveStyle"] = "accent" || CONF["ActiveStyle"] = "solid") ? CONF["ColActiveBg"] : DesktopColor(num)
    fill := CONF["ColBarBg"], tx := CONF["ColInactiveTx"]
    darkFill := (ReadableOn(fill) = 0xFFFFFF)
    ; Zeilen: die Unterprojekte, darunter (am Tab) "ohne Unterprojekt"
    vals := []
    for , s in list
        vals.Push(s)
    vals.Push("")
    cur := SubActive(num)
    rowH := px(30), padY := px(6), padX := px(14), divH := px(9)
    GdipStart()
    mBmp := 0, mG := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", 1, "Int", 1, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &mBmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mBmp, "Ptr*", &mG)
    fB := MakeFont(true), sf := MakeFormat()
    tw := 0
    for , v in vals
        tw := Max(tw, MeasureText(mG, fB, sf, (v = "") ? T("sub.panel.none") : v))
    DllCall("gdiplus\GdipDeleteFont", "Ptr", fB), DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", mG), DllCall("gdiplus\GdipDisposeImage", "Ptr", mBmp)
    w := Max(item["w"], tw + 2 * padX + px(8))
    rows := [], y := padY
    for i, v in vals {
        if (v = "")
            y += divH                              ; Trennlinie vor "ohne Unterprojekt"
        rows.Push(Map("y", y, "val", v))
        y += rowH
    }
    h := y + padY
    bx := 0, by := 0
    WinGetPos(&bx, &by, , , MyGui.Hwnd)
    left := bx + item["x"]
    bottom := by                                    ; Oberkante der Leiste
    if (left + w > A_ScreenWidth)
        left := Max(0, A_ScreenWidth - w)
    pg := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08080000 -DPIScale")   ; NOACTIVATE | LAYERED
    pg.Show(Format("NA x{1} y{2} w1 h1", left, bottom - 1))
    gSP := Map("num", num, "gui", pg, "x", left, "bottom", bottom, "w", w, "h", h, "tabW", item["w"]
        , "rows", rows, "rowH", rowH, "padX", padX, "cur", cur, "fill", fill, "tx", tx, "dark", darkFill, "col", col
        , "hover", -1, "dc", 0, "hbm", 0, "obm", 0, "shown", 0)
    SubPanelPaint()
    ; herausgleiten: das Fenster waechst nach oben, der Inhalt schiebt sich aus dem Tab
    Loop 8 {
        if (!gSP)
            return
        f8 := A_Index / 8                           ; (nicht "t": AHK-Namen sind case-insensitiv, T() ist die Uebersetzung)
        SubPanelShow(Max(1, Round(h * (1 - (1 - f8) ** 3))))
        Sleep(12)
    }
    SetTimer(SubPanelTick, 30)
    try Hotkey("Esc", SubPanelClose, "On")
}

; Inhalt neu zeichnen (einmal beim Oeffnen, dann bei Hover-Wechsel)
SubPanelPaint() {
    global gSP
    sp := gSP, w := sp["w"], h := sp["h"]
    if (!sp["dc"]) {
        bi := Buffer(40, 0)
        NumPut("UInt", 40, bi, 0), NumPut("Int", w, bi, 4), NumPut("Int", -h, bi, 8)
        NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
        sp["dc"] := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
        bits := 0
        sp["hbm"] := DllCall("CreateDIBSection", "Ptr", sp["dc"], "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
        sp["obm"] := DllCall("SelectObject", "Ptr", sp["dc"], "Ptr", sp["hbm"], "Ptr")
    }
    g := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", sp["dc"], "Ptr*", &g)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 4)   ; AntiAliasGridFit (Fenster mit Alphakanal)
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", 0)
    r := px(CONF["CornerRadius"]), d := r * 2
    ; Form: oben rund, unten eckig (sitzt auf der Leiste)
    path := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", 0, "Float", 0, "Float", d, "Float", d, "Float", 180, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", w - d, "Float", 0, "Float", d, "Float", d, "Float", 270, "Float", 90)
    DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", w, "Float", r, "Float", w, "Float", h)
    DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", w, "Float", h, "Float", 0, "Float", h)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", path)
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(sp["fill"]), "Ptr*", &brush)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush), DllCall("gdiplus\GdipDeletePath", "Ptr", path)
    ; Zeilen
    font := MakeFont(), fontB := MakeFont(true), sf := MakeFormat()
    DllCall("gdiplus\GdipSetStringFormatAlign", "Ptr", sf, "Int", 0)     ; linksbuendig
    hov := Mix(CONF["ColHoverBg"], sp["fill"], CONF["HoverPct"])   ; wie der Hover der Tabs
    ix := px(5), iw := w - 2 * ix, rowH := sp["rowH"]
    for i, row in sp["rows"] {
        y := row["y"], v := row["val"]
        if (v = "") {                              ; Trennlinie
            FillRoundRect(g, sp["padX"], y - px(5), w - 2 * sp["padX"], Max(1, px(1)), 0, 0x30000000 | (sp["tx"] & 0xFFFFFF))
        }
        act := (v == sp["cur"])
        if (act || i - 1 = sp["hover"])
            FillRoundRect(g, ix, y + px(1), iw, rowH - px(2), px(5), ARGB(hov))
        if (act)                                   ; Markierung in der Desktop-Farbe, wie in Windows-Listen
            FillRoundRect(g, ix + px(2), y + rowH // 2 - px(7), px(3), px(14), px(1.5), ARGB(sp["col"]))
        txt := (v = "") ? T("sub.panel.none") : v
        a := (v = "" && !act) ? 0xA0000000 : 0xFF000000
        DrawText(g, act ? fontB : font, sf, txt, sp["padX"], y, w - 2 * sp["padX"], rowH, a | (sp["tx"] & 0xFFFFFF))
    }
    DllCall("gdiplus\GdipDeleteFont", "Ptr", font), DllCall("gdiplus\GdipDeleteFont", "Ptr", fontB)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    if (sp["shown"])
        SubPanelShow(sp["shown"])
}

; die oberen hh Pixel des Bildes zeigen, Unterkante an der Oberkante des Tabs
SubPanelShow(hh) {
    global gSP
    sp := gSP
    sp["shown"] := hh
    pt := Buffer(8, 0), sz := Buffer(8, 0), src := Buffer(8, 0)
    NumPut("Int", sp["x"], "Int", sp["bottom"] - hh, pt)
    NumPut("Int", sp["w"], "Int", hh, sz)
    DllCall("UpdateLayeredWindow", "Ptr", sp["gui"].Hwnd, "Ptr", 0, "Ptr", pt, "Ptr", sz, "Ptr", sp["dc"]
        , "Ptr", src, "UInt", 0, "UInt*", 0x01FF0000, "UInt", 2)   ; AC_SRC_ALPHA, ULW_ALPHA
}

SubPanelRowAt(&mx := 0, &my := 0) {
    global gSP
    sp := gSP
    pt := Buffer(8, 0)
    DllCall("GetCursorPos", "Ptr", pt)
    mx := NumGet(pt, 0, "Int"), my := NumGet(pt, 4, "Int")
    top := sp["bottom"] - sp["h"]
    if (mx < sp["x"] || mx >= sp["x"] + sp["w"] || my < top || my >= sp["bottom"])
        return -2                                   ; ausserhalb
    ly := my - top
    for i, row in sp["rows"]
        if (ly >= row["y"] && ly < row["y"] + sp["rowH"])
            return i - 1
    return -1
}

SubPanelTick() {
    global gSP, gSPClosed
    if (!gSP)
        return SetTimer(SubPanelTick, 0)
    i := SubPanelRowAt()
    if (GetCurrentDesktop() != gSP["num"])
        return SubPanelClose()
    if ((GetKeyState("LButton", "P") || GetKeyState("RButton", "P")) && i = -2)
        return SubPanelClose()                      ; Klick daneben
    hv := Max(i, -1)
    if (hv != gSP["hover"]) {
        gSP["hover"] := hv
        SubPanelPaint()
    }
}

; Klick in die Auswahl (WM_LBUTTONUP, eigene Kette neben OnLButtonUp)
SubPanelUp(wParam, lParam, msg, hwnd) {
    global gSP
    if (!gSP || hwnd != gSP["gui"].Hwnd)
        return
    i := SubPanelRowAt()
    if (i < 0)
        return 0
    num := gSP["num"], v := gSP["rows"][i + 1]["val"]
    SubPanelClose()
    if (v !== SubActive(num))
        SetSub(num, v)
    return 0
}

SubPanelClose(*) {
    global gSP, gSPClosed
    if (!gSP)
        return
    sp := gSP, gSP := 0, gSPClosed := A_TickCount
    SetTimer(SubPanelTick, 0)
    try Hotkey("Esc", "Off")
    try sp["gui"].Destroy()
    if (sp["dc"]) {
        DllCall("SelectObject", "Ptr", sp["dc"], "Ptr", sp["obm"])
        DllCall("DeleteObject", "Ptr", sp["hbm"])
        DllCall("DeleteDC", "Ptr", sp["dc"])
    }
    RenderBar(true)                                 ; Tab wieder rund
}
TabSource(num) => LabelFor(num) "|" TabMode(num) "|" SubActive(num)
; Strg + Klick: nur Symbol -> Kuerzel (falls festgelegt) -> wie alle Tabs -> nur Symbol ...
ToggleCompact(num, *) {
    mode := TabMode(num)
    SetTabMode(num, (mode = "") ? "icon" : (mode = "icon" && ShortNameFor(num) != "") ? "short" : "")
}
SetTabMode(num, mode, *) {
    raw := GetDesktopNameRaw(num)
    if (mode = "")
        IniDelLoose("Compact", raw)
    else
        IniSet("Compact", raw, mode = "icon" ? 1 : "short")
    RebuildAll()
}

; Hat dieser Desktop ein Symbol (und sind Symbole eingeschaltet)?
HasTabIcon(num) => (CONF["ShowIcons"] && IconPathFor(num) != "")

; Naechstkleinere / naechstgroessere Stufe ("" = keine)
; Reihenfolge von breit nach schmal; "big"/"bigtext" sind feste Wuensche und
; werden vom Auto-Modus nicht angesteuert, im Strg+Mausrad-Durchlauf aber schon.
LevelChain() => ["bigtext", "full", "short", "icon", "big"]
SmallerLevel(lv) {
    ch := LevelChain()
    for i, v in ch
        if (v = lv)
            return (i < ch.Length) ? ch[i + 1] : ""
    return ""
}
LargerLevel(lv) {
    ch := LevelChain()
    for i, v in ch
        if (v = lv)
            return (i > 1) ? ch[i - 1] : ""
    return ""
}
; Breiten-Budget der Leiste: angedockt bis kurz vor den Start-Knopf, sonst ein Anteil der Taskleiste
BarBudget() => gDockR ? gDockR - px(8) : gTaskbarW * CONF["MaxBarWidthPct"] / 100
; Linke Kante des Start-Knopfs der Haupt-Taskleiste (UI Automation, AutomationId "StartButton"),
; -1 wenn nicht gefunden. Das Element bleibt gemerkt, das Nachlesen der Lage kostet dann nichts.
DockStartLeft() {
    static uia := 0, cond := 0, el := 0, tray := 0
    if (ExplorerQuiet()) {                                  ; Taskleiste entsteht gerade neu
        if (el)
            try ObjRelease(el)
        el := 0
        return -1
    }
    try {
        hTray := DllCall("FindWindow", "Str", "Shell_TrayWnd", "Ptr", 0, "Ptr")
        if (!hTray)
            return -1
        if (el && hTray != tray)                    ; Explorer neu gestartet: neu suchen
            ObjRelease(el), el := 0
        if (!uia) {
            uia := ComObject("{e22ad333-b25f-460c-83d0-0581107395c9}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
            v := Buffer(24, 0), NumPut("UShort", 8, v, 0)                              ; VT_BSTR
            NumPut("Ptr", DllCall("OleAut32\SysAllocString", "Str", "StartButton", "Ptr"), v, 8)
            ComCall(23, uia, "Int", 30011, "Ptr", v, "Ptr*", &cond)                     ; CreatePropertyCondition(AutomationId)
        }
        if (!el) {
            root := 0
            ComCall(6, uia, "Ptr", hTray, "Ptr*", &root)                                ; ElementFromHandle
            ComCall(5, root, "Int", 4, "Ptr", cond, "Ptr*", &el)                        ; FindFirst(Descendants)
            ObjRelease(root), tray := hTray
            if (!el)
                return -1
        }
        rc := Buffer(16, 0)
        ComCall(43, el, "Ptr", rc)                                                      ; CurrentBoundingRectangle
        l := NumGet(rc, 0, "Int"), r := NumGet(rc, 8, "Int")
        if (r > l)
            return l
        ObjRelease(el), el := 0
    } catch {
        try ObjRelease(el)
        el := 0
    }
    return -1
}
; Ziel der rechten Leistenkante beim Andocken, 0 = nicht andocken (aus, kein Start-Knopf, oder
; Taskleiste links ausgerichtet: dann ist links vom Start-Knopf kein Platz)
DockCalc() {
    if (!CONF["DockStart"])
        return 0
    l := DockStartLeft()
    if (l < px(240))
        return 0
    return l - px(10)
}
; Waechter: wandert der Start-Knopf (Symbole kommen dazu oder gehen), rueckt die Leiste mit
DockWatch() {
    global gDockR, gBuilding
    if (!CONF["DockStart"] && !gDockR)
        return
    if (ExplorerQuiet())
        return
    if (gBuilding)
        return
    nr := DockCalc()
    if (Abs(nr - gDockR) > 1) {
        BuildBar()
        UpdateStripe()
    }
}
; Der Auto-Modus schaltet nur zwischen den Textstufen herunter
AutoSmaller(lv) => (lv = "bigtext") ? "full" : (lv = "full") ? "short" : (lv = "short") ? "icon" : ""

; Farbe fuer den Akzentbalken eines Desktops. Palette nach Index, optional per
; settings.ini [Colors] mit Desktop-Name ueberschreibbar (z.B.  Miller & Sons=E5471D )
DesktopColor(num) {
    raw := GetDesktopNameRaw(num)
    ov := IniLookup("Colors", raw)
    if (ov != "")
        return Integer("0x" StrReplace(ov, "0x", ""))
    pal := CONF["Palette"]
    return pal[Mod(DeskOrdinal(num), pal.Length) + 1]     ; am Desktop, nicht an der Position
}

px(v) => Round(v * SCALE)     ; logische px -> physische px

; --------------------------- Leiste aufbauen --------------------------------
; Waehlt die Kompakt-Stufe und baut die Leiste. Bei CompactMode=auto wird mit
; "full" begonnen und so lange eine Stufe runtergeschaltet, bis die Leiste
; ins Breiten-Budget (MaxBarWidthPct der Taskleistenbreite) passt.
; Innenabstand der Tabs: grosszuegig (PadXMax), solange Platz ist; wird die Leiste
; zu breit, schrumpft er in Schritten bis PadX - erst danach eine Stufe kleiner.
BuildBar() {
    global gBuilding, gCompact, GUIW, gTaskbarW, gPadX
    if (gBuilding)              ; verschachtelten Neuaufbau verhindern (Geometrie-Race)
        return
    global gSP
    if (gSP)
        SubPanelClose()
    gBuilding := true
    crit := A_IsCritical            ; Aufbau nicht unterbrechen lassen (siehe RenderBar)
    Critical
    global gNameCache := Map()       ; Desktop-Namen fuer die Dauer des Aufbaus merken
    global gDockR := DockCalc()
    mode := CONF["CompactMode"]
    level := (mode = "auto") ? "bigtext" : mode   ; grosszuegig anfangen, dann bei Platzmangel herunter
    pads := []
    p := Max(CONF["PadXMax"], CONF["PadX"])
    while (p > CONF["PadX"])
        pads.Push(p), p -= 3
    pads.Push(CONF["PadX"])
    Loop {
        gCompact := level
        for i, pad in pads {
            gPadX := pad
            BuildBarAt()
            if (!gTaskbarW || i = pads.Length || GUIW <= BarBudget())
                break
        }
        if (mode != "auto" || !gTaskbarW)
            break
        budget := BarBudget()
        next := AutoSmaller(level)
        if (GUIW <= budget || next = "")
            break
        level := next               ; zu breit -> eine Stufe kleiner, nochmal bauen
    }
    global gBarReused, gBarPos, MyGui
    if (gBarReused) {               ; vorhandenes Fenster: erst das neue Bild fertig zeichnen,
        RenderBar(2)                ; dann in einem Schritt auf die neue Groesse - sonst fuellte
        DllCall("SetWindowPos", "Ptr", MyGui.Hwnd, "Ptr", 0, "Int", gBarPos[1], "Int", gBarPos[2]   ; Windows die neue Flaeche
            , "Int", GUIW, "Int", GUIH, "UInt", 0x0114)                                            ; kurz mit dem alten (Zucken)
        BarBlit()                                                                                  ; NOZORDER|NOACTIVATE|NOCOPYBITS
    }
    gNameCache := 0
    gBuilding := false
    Critical(crit)
}

BuildBarAt() {
    global MyGui, BTNS, GUIW, GUIH, gTaskbarW, gLayout, gOrdCache
    global gBarReused, gBarPos
    gOrdCache := Map()
    ; Das vorhandene Fenster wird weiterverwendet: nur neu vermessen, verschieben und
    ; zeichnen. Frueher wurde es zerstoert und neu angelegt - die Leiste verschwand dabei
    ; jedes Mal kurz (Unterprojekt wechseln, Kompakt, Ansicht, Umbenennen).
    gBarReused := MyGui ? true : false
    ; Kein Ab- und Wiederanmelden der Desktop-Benachrichtigung mehr: Abmelden wartet in der DLL auf
    ; deren Benachrichtigungs-Thread, und der haengt nach einem Explorer-Neustart beim Wiederverbinden
    ; fest - DeskTabs stand dann fuer immer (27.11., per Wartekette nachgewiesen). Das Fenster bleibt
    ; dasselbe, die Anmeldung also gueltig.
    BTNS := []

    if (!gBarReused) {
        ; NOACTIVATE (0x08000000): Klicks klauen nicht den Fokus vom Arbeitsfenster
        MyGui := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08000000 -DPIScale")
        MyGui.SetFont("s" CONF["FontSizePt"] " c" Fmt(CONF["ColInactiveTx"]), CONF["FontName"])
    }
    if (!gBarReused || MyGui.BackColor != Format("{:06X}", CONF["ColBarBg"]))
        MyGui.BackColor := CONF["ColBarBg"]      ; Setzen loest ein Neuzeichnen aus: nur bei echter Aenderung

    ; Taskleisten-Geometrie holen (Hoehe + untere Kante als Standard-Y)
    hTray := DllCall("FindWindow", "Str", "Shell_TrayWnd", "Ptr", 0, "Ptr")
    tbX := 0, tbY := 0, tbW := 0, tbH := 0
    if (hTray) {
        rc := Buffer(16, 0)
        DllCall("GetWindowRect", "Ptr", hTray, "Ptr", rc)
        tbX := NumGet(rc, 0, "Int"), tbY := NumGet(rc, 4, "Int")
        tbW := NumGet(rc, 8, "Int") - tbX, tbH := NumGet(rc, 12, "Int") - tbY
    } else {
        tbH := px(48), tbY := A_ScreenHeight - tbH
    }
    gTaskbarW := tbW

    margin := px(CONF["TabMargin"])
    btnH := tbH - 2 * margin
    if (btnH < px(20))
        btnH := px(20)

    cnt := GetDesktopCount()
    if (cnt < 1)
        cnt := 1
    global gPrevCount := cnt

    ; Layout: Breiten der Tabs per GDI+ messen (die Leiste wird komplett gezeichnet,
    ; siehe RenderBar), Positionen in BTNS merken
    GdipStart()
    mBmp := 0, mG := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", 1, "Int", 1, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &mBmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mBmp, "Ptr*", &mG)
    font := MakeFont(), sf := MakeFormat(), fontSub := MakeFont(false, CONF["FontSizePt"] - 2)
    gap := px(CONF["Gap"])
    x := px(CONF["GripW"]) + gap
    iconSize := px(CONF["IconSize"]), iconGap := px(CONF["IconGap"])
    bigSize := Min(px(CONF["IconOnlySize"]), btnH - px(8))
    Loop cnt {
        num := A_Index - 1
        label := LabelFor(num)
        icon := CONF["ShowIcons"] ? IconPathFor(num) : ""
        big := (icon != "" && (gCompact = "big" || gCompact = "bigtext"))   ; Symbol in Taskleisten-Groesse
        if (icon != "" && gCompact = "icon")
            label := ""                          ; kleinste Stufe: nur das Symbol, klein
        if (IsCompactDesk(num))                  ; ruhendes Projekt: nur Symbol, sonst Kuerzel/Nummer
            label := (icon != "") ? "" : ((ShortNameFor(num) != "") ? ShortNameFor(num) : String(num + 1))
        else if (TabMode(num) = "short")         ; nur dieser Tab mit Kuerzel
            label := ShortNameFor(num)
        iw := (icon != "") ? (big ? bigSize : iconSize) : 0
        tw := (label != "") ? MeasureText(mG, font, sf, label) : 0
        sub := (label != "") ? SubActive(num) : ""              ; nur in Stufen mit Text (Symbol-Tabs: Kurzinfo)
        if (sub != "")
            tw := Max(tw, MeasureText(mG, fontSub, sf, sub))
        w := px(gPadX) * 2 + iw + tw + ((iw && tw) ? iconGap : 0)
        if (iw && label = "")
            w := Max(btnH, iw + px(12) * 2)       ; quadratische Kachel wie die Taskleisten-Buttons
        badge := BadgeText(num, icon, label)
        if (badge != "" && iw && label != "")
            w += px(5)                            ; das Abzeichen ragt links uebers Symbol: dort etwas mehr Luft
        BTNS.Push(Map("num", num, "label", label, "icon", icon, "iw", iw, "x", x, "w", w, "hover", false, "badge", badge
            , "src", TabSource(num), "sub", sub))
        x += w
        if (A_Index < cnt)
            x += gap
    }
    DllCall("gdiplus\GdipDeleteFont", "Ptr", font)
    DllCall("gdiplus\GdipDeleteFont", "Ptr", fontSub)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", mG)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", mBmp)
    global gSetCount := Map(), gSetNames := Map()
    setX := 0, setW := 0, setN := 0
    if (SetsAny() || CTile()) {                ; Fensteranordnungen: ein Symbol je Anordnung rechts neben den Tabs
        Loop cnt {                             ; (mit Claude-Code-Funktionen vorneweg die Claude-Kachel)
            names := []
            for s in SetsLoad(GetDesktopNameRaw(A_Index - 1))
                names.Push(s["name"])
            gSetNames[A_Index - 1] := names, gSetCount[A_Index - 1] := names.Length
            setN := Max(setN, names.Length + CTile())
        }
        setN := Max(setN, 1)
        x += gap * 2, setX := x, setW := setN * btnH, x += setW
    }
    x += gap                                   ; etwas Luft am rechten Rand
    dockX := 0
    if (gDockR)                                ; angedockt: Trennstrich zum Start-Knopf
        dockX := x + px(2), x += px(6)

    GUIW := x
    GUIH := tbH
    gLayout := Map("margin", margin, "btnH", btnH, "gripW", px(CONF["GripW"]), "gap", gap
        , "radius", px(CONF["CornerRadius"]), "accH", px(CONF["AccentBarH"])
        , "iconSize", iconSize, "iconGap", iconGap, "setX", setX, "setW", setW, "setN", setN, "dockX", dockX)

    ; Position: aus settings.ini, sonst Standard = unten links auf der Taskleiste.
    defX := tbX + px(CONF["OffsetX"])
    defY := tbY
    posX := IniGet("Position", "X", defX)
    posY := IniGet("Position", "Y", defY)
    posX := ClampX(posX), posY := ClampY(posY, GUIH)
    if (gDockR)                                ; angedockt: rechte Kante links vom Start-Knopf, auf der Taskleiste
        posX := Max(0, gDockR - GUIW), posY := tbY + (tbH - GUIH) // 2
    ; Startposition vertikal auf die Taskleiste einrasten (wie beim Ziehen)
    if (CONF["SnapToTaskbar"]) {
        snapY := tbY + (tbH - GUIH) // 2
        if (((posY < tbY + tbH) && (posY + GUIH > tbY)) || (Abs(posY - snapY) <= px(CONF["SnapDistance"])))
            posY := snapY
    }

    ; Eigenes Zeichnen: WM_PAINT blittet das Pufferbild, WM_ERASEBKGND wird
    ; unterdrueckt -> kein Flackern bei Hover/Refresh
    OnMessage(0x000F, OnPaint)        ; WM_PAINT
    OnMessage(0x0014, OnEraseBkgnd)   ; WM_ERASEBKGND
    gBarPos := [posX, posY]
    if (!gBarReused) {
        RenderBar(2)
        MyGui.Show(Format("x{1} y{2} w{3} h{4} NoActivate", posX, posY, GUIW, GUIH))
    }                                  ; sonst: BuildBar verschiebt und zeichnet einmal am Ende
    UpdateStripe()

    ; Maus: Ziehen am Griff (LBUTTONDOWN), Tab-Klick (LBUTTONUP)
    OnMessage(0x0201, OnLButtonDown)  ; WM_LBUTTONDOWN
    OnMessage(0x0202, OnLButtonUp)    ; WM_LBUTTONUP
    OnMessage(0x0202, SubPanelUp)     ; ... und in der Unterprojekt-Auswahl
    OnMessage(0x0020, OnSetCursor)    ; WM_SETCURSOR -> Verschiebe-Zeiger ueber dem Griff
}

; --------------------------- Zeichnen (GDI+) --------------------------------
; Die Leiste ist ein einziges Bild: Griff, abgerundete Tabs, Text, Farbbalken.
; Zustaende (aktiv/hover) aendern nur das Bild, keine Controls.
GdipStart() {
    global gGdipToken
    if (gGdipToken)
        return
    DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
    si := Buffer(24, 0), NumPut("UInt", 1, si)
    tok := 0
    DllCall("gdiplus\GdiplusStartup", "Ptr*", &tok, "Ptr", si, "Ptr", 0)
    gGdipToken := tok
}

ARGB(rgb, a := 255) => (a << 24) | (rgb & 0xFFFFFF)

; fg mit pct % Deckkraft ueber bg mischen (Toenung auf opakem Grund)
Mix(fg, bg, pct) {
    r := ((fg >> 16 & 0xFF) * pct + (bg >> 16 & 0xFF) * (100 - pct)) // 100
    g := ((fg >> 8 & 0xFF) * pct + (bg >> 8 & 0xFF) * (100 - pct)) // 100
    b := ((fg & 0xFF) * pct + (bg & 0xFF) * (100 - pct)) // 100
    return (r << 16) | (g << 8) | b
}

; --- Farbton-Rechnung: dieselbe Farbe, andere Helligkeit (statt Mischen mit Grau,
; das bunte Toene schmutzig macht) ---
RgbToHsl(rgb) {
    r := (rgb >> 16 & 0xFF) / 255, g := (rgb >> 8 & 0xFF) / 255, b := (rgb & 0xFF) / 255
    mx := Max(r, g, b), mn := Min(r, g, b), l := (mx + mn) / 2
    if (mx = mn)
        return Map("h", 0, "s", 0, "l", l)
    d := mx - mn
    s := (l > 0.5) ? d / (2 - mx - mn) : d / (mx + mn)
    if (mx = r)
        h := (g - b) / d + (g < b ? 6 : 0)
    else if (mx = g)
        h := (b - r) / d + 2
    else
        h := (r - g) / d + 4
    return Map("h", h / 6, "s", s, "l", l)
}

Hue2Rgb(p, q, t) {
    if (t < 0)
        t += 1
    if (t > 1)
        t -= 1
    if (t < 1/6)
        return p + (q - p) * 6 * t
    if (t < 1/2)
        return q
    if (t < 2/3)
        return p + (q - p) * (2/3 - t) * 6
    return p
}

HslToRgb(h, s, l) {
    if (s = 0) {
        v := Round(l * 255)
        return (v << 16) | (v << 8) | v
    }
    q := (l < 0.5) ? l * (1 + s) : l + s - l * s
    p := 2 * l - q
    r := Round(Hue2Rgb(p, q, h + 1/3) * 255)
    g := Round(Hue2Rgb(p, q, h) * 255)
    b := Round(Hue2Rgb(p, q, h - 1/3) * 255)
    return (r << 16) | (g << 8) | b
}

; Kennwerte eines Bild-Symbols (einmal gemessen, dann gemerkt): mittlere Farbe der
; sichtbaren Pixel und Anteil durchsichtiger Flaeche. Dient der Entscheidung, ob das
; Symbol auf einer kraeftigen Fuellung noch zu erkennen ist.
IconStats(path) {
    static cache := Map()
    if (cache.Has(path))
        return cache[path]
    res := Map("mean", -1, "transp", 0, "detail", 0)
    cache[path] := res
    GdipStart()
    img := 0
    if (DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", path, "Ptr*", &img) != 0 || !img)
        return res
    w := 0, h := 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", &w)
    DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", &h)
    rect := Buffer(16, 0)
    NumPut("Int", 0, "Int", 0, "Int", w, "Int", h, rect)
    bd := Buffer(32, 0)
    if (!w || !h || DllCall("gdiplus\GdipBitmapLockBits", "Ptr", img, "Ptr", rect, "UInt", 1, "Int", 0x26200A, "Ptr", bd) != 0) {
        DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
        return res
    }
    stride := NumGet(bd, 8, "Int"), scan := NumGet(bd, 16, "Ptr")
    step := Max(1, w // 48)
    n := 0, clear := 0, sr := 0, sg := 0, sb := 0, sw := 0, pxs := []
    y := 0
    while (y < h) {
        x := 0
        while (x < w) {
            p := NumGet(scan + y * stride + x * 4, "UInt")
            a := (p >> 24) & 0xFF
            n += 1
            if (a < 60)
                clear += 1
            else {
                wt := a / 255, pxs.Push(p)
                sr += ((p >> 16) & 0xFF) * wt, sg += ((p >> 8) & 0xFF) * wt, sb += (p & 0xFF) * wt, sw += wt
            }
            x += step
        }
        y += step
    }
    DllCall("gdiplus\GdipBitmapUnlockBits", "Ptr", img, "Ptr", bd)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
    if (sw > 0) {
        mr := sr / sw, mg := sg / sw, mb := sb / sw, far := 0
        res["mean"] := (Round(mr) << 16) | (Round(mg) << 8) | Round(mb)
        for p in pxs                                     ; weit weg vom Mittel: Zeichnung im Logo
            if (Abs(((p >> 16) & 0xFF) - mr) + Abs(((p >> 8) & 0xFF) - mg) + Abs((p & 0xFF) - mb) > 150)
                far += 1
        res["detail"] := far / pxs.Length
    }
    res["transp"] := n ? clear / n : 0
    return res
}

; Kontrastverhaeltnis zweier Farben nach WCAG (1 = gleich, 21 = schwarz/weiss)
ContrastRatio(c1, c2) {
    l1 := RelLum(c1), l2 := RelLum(c2)
    return (Max(l1, l2) + 0.05) / (Min(l1, l2) + 0.05)
}
RelLum(c) {
    ch(v) {
        v := v / 255
        return (v <= 0.03928) ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4
    }
    return 0.2126 * ch(c >> 16 & 0xFF) + 0.7152 * ch(c >> 8 & 0xFF) + 0.0722 * ch(c & 0xFF)
}

; Bild als einfarbige Silhouette zeichnen: jede sichtbare Stelle in rgb, die
; Durchsichtigkeit bleibt (Farbmatrix: RGB fest, Alpha unveraendert).
; rgb = -1: stattdessen Graustufen hell/dunkel umgekehrt (dunkle Kachel wird hell).
DrawImageTinted(g, img, x, y, size, rgb) {
    ia := 0
    DllCall("gdiplus\GdipCreateImageAttributes", "Ptr*", &ia)
    m := Buffer(100, 0)                          ; 5x5 Float
    NumPut("Float", 1, m, (3 * 5 + 3) * 4)       ; Alpha behalten
    if (rgb = -1) {
        for i, wgt in [0.299, 0.587, 0.114]      ; Ausgabe = 1 - Helligkeit, in allen drei Kanaelen
            Loop 3
                NumPut("Float", -wgt, m, ((i - 1) * 5 + A_Index - 1) * 4)
        Loop 3
            NumPut("Float", 1, m, (4 * 5 + A_Index - 1) * 4)
    } else {
        NumPut("Float", (rgb >> 16 & 0xFF) / 255, m, (4 * 5 + 0) * 4)
        NumPut("Float", (rgb >> 8 & 0xFF) / 255, m, (4 * 5 + 1) * 4)
        NumPut("Float", (rgb & 0xFF) / 255, m, (4 * 5 + 2) * 4)
    }
    NumPut("Float", 1, m, (4 * 5 + 4) * 4)
    DllCall("gdiplus\GdipSetImageAttributesColorMatrix", "Ptr", ia, "Int", 0, "Int", 1, "Ptr", m, "Ptr", 0, "Int", 0)
    w := 0, h := 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", &w)
    DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", &h)
    DllCall("gdiplus\GdipDrawImageRectRectI", "Ptr", g, "Ptr", img, "Int", x, "Int", y, "Int", size, "Int", size
        , "Int", 0, "Int", 0, "Int", w, "Int", h, "Int", 2, "Ptr", ia, "Ptr", 0, "Ptr", 0)   ; 2 = UnitPixel
    DllCall("gdiplus\GdipDisposeImageAttributes", "Ptr", ia)
}

; Lesbare Textfarbe auf einer Fuellfarbe: weiss auf dunkel, fast schwarz auf hell
ReadableOn(col) {
    lum := 0.299 * (col >> 16 & 0xFF) + 0.587 * (col >> 8 & 0xFF) + 0.114 * (col & 0xFF)
    return (lum > 160) ? 0x1F1F1F : 0xFFFFFF
}

; Helle Variante einer Farbe (gleicher Farbton), fuer Symbole auf dunkler Toenung
LightTone(col) {
    hsl := RgbToHsl(col)
    return HslToRgb(hsl["h"], Min(1, hsl["s"]), 0.74)
}

; Fuellfarbe des aktiven Tabs: Farbton der Desktop-Farbe, Helligkeit aus dem Theme
TintFill(col) {
    hsl := RgbToHsl(col)
    return HslToRgb(hsl["h"], Min(1, hsl["s"] * CONF["TintS"] / 100), CONF["TintL"] / 100)
}

MakeFont(bold := false, sizePt := 0) {
    fam := 0, font := 0
    DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", CONF["FontName"], "Ptr", 0, "Ptr*", &fam)
    if (!fam)
        DllCall("gdiplus\GdipGetGenericFontFamilySansSerif", "Ptr*", &fam)
    sizePx := (sizePt ? sizePt : CONF["FontSizePt"]) * SCALE * 96 / 72
    DllCall("gdiplus\GdipCreateFont", "Ptr", fam, "Float", sizePx, "Int", bold ? 1 : 0, "Int", 2, "Ptr*", &font)  ; Unit 2 = Pixel
    DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
    return font
}

MakeFormat() {
    sf := 0
    DllCall("gdiplus\GdipCreateStringFormat", "Int", 0x1000 | 0x4000, "Int", 0, "Ptr*", &sf)  ; NoWrap | NoClip
    DllCall("gdiplus\GdipSetStringFormatAlign", "Ptr", sf, "Int", 1)       ; horizontal zentriert
    DllCall("gdiplus\GdipSetStringFormatLineAlign", "Ptr", sf, "Int", 1)   ; vertikal zentriert
    DllCall("gdiplus\GdipSetStringFormatTrimming", "Ptr", sf, "Int", 0)
    return sf
}

MeasureText(g, font, sf, s) {
    layout := Buffer(16, 0), bound := Buffer(16, 0)
    NumPut("Float", 0, "Float", 0, "Float", 10000, "Float", 1000, layout)
    DllCall("gdiplus\GdipMeasureString", "Ptr", g, "Str", s, "Int", -1, "Ptr", font, "Ptr", layout, "Ptr", sf, "Ptr", bound, "Ptr", 0, "Ptr", 0)
    return Ceil(NumGet(bound, 8, "Float"))
}

DrawText(g, font, sf, s, x, y, w, h, argb) {
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", &brush)
    rect := Buffer(16, 0)
    NumPut("Float", x, "Float", y, "Float", w, "Float", h, rect)
    DllCall("gdiplus\GdipDrawString", "Ptr", g, "Str", s, "Int", -1, "Ptr", font, "Ptr", rect, "Ptr", sf, "Ptr", brush)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
}

; ------------------------------ Nummern -------------------------------------
; Sind die Nummern-Badges gerade an? "auto" folgt den Tastenkuerzeln: nur dann
; hat die Zahl am Symbol einen Zweck (sie zeigt die Taste, die man drueckt).
BadgesOn() => (CONF["NumberBadge"] = "on") || (CONF["NumberBadge"] = "auto" && CONF["Hotkeys"])

; Text des Badges fuer einen Tab ("" = keins). Nur an echten Symbolen (nicht, wenn
; die Nummer selbst das Symbol ist) und nicht, wenn die Nummer schon im Text steht.
; Mit Tastenkuerzeln zeigt es die Taste: Desktop 10 = "0", ab 11 gibt es keine.
BadgeText(num, icon, label) {
    if (!BadgesOn() || icon = "" || IsNumberSpec(icon))
        return ""
    if (CONF["ShowIndex"] && label != "")
        return ""
    if (CONF["Hotkeys"])
        return (num < 9) ? String(num + 1) : (num = 9) ? "0" : ""
    return String(num + 1)
}

; Kleiner gefuellter Kreis mit Zahl, halb ueber der oberen linken Ecke des Symbols.
; Ein schmaler Ring in der Farbe des Untergrunds stanzt ihn vom Symbol frei.
DrawBadge(g, s, ix, iy, iw, fill, fg, under) {
    d := Max(px(12), Round(iw * 0.6))
    bw := (StrLen(s) > 1) ? Round(d * 1.45) : d          ; zweistellig: Pille statt Kreis
    bx := ix - Round(d * 0.38), by := iy - Round(d * 0.38)
    ring := Max(1, px(1.5))
    FillRoundRect(g, bx - ring, by - ring, bw + 2 * ring, d + 2 * ring, (d + 2 * ring) / 2, ARGB(under))
    FillRoundRect(g, bx, by, bw, d, d / 2, ARGB(fill))
    digits := DigitPath(s, d * 0.72, bx + bw / 2, by + d / 2)
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(fg), "Ptr*", &brush)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", digits)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
    DllCall("gdiplus\GdipDeletePath", "Ptr", digits)
}

; Nummer als Symbol: gefuellter Kreis, die Ziffern sind echte Loecher (Pfad mit
; Alternate-Fuellung), damit Toenung und Verlauf des Tabs durchscheinen.
; knockout = false: Ziffern weiss auf den Kreis (fuer dunklen Grund).
DrawNumberDisc(g, s, x, y, size, rgb, knockout := true) {
    d := size * 0.92, off := (size - d) / 2
    path := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path)       ; 0 = Alternate
    DllCall("gdiplus\GdipAddPathEllipse", "Ptr", path, "Float", x + off, "Float", y + off, "Float", d, "Float", d)
    digits := DigitPath(s, d * ((StrLen(s) > 1) ? 0.52 : 0.64), x + size / 2, y + size / 2)
    if (knockout)
        DllCall("gdiplus\GdipAddPathPath", "Ptr", path, "Ptr", digits, "Int", 0)   ; Ziffern im selben Pfad = Loecher
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(rgb), "Ptr*", &brush)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
    if (!knockout) {
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(0xFFFFFF), "Ptr*", &brush)
        DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", digits)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
    }
    DllCall("gdiplus\GdipDeletePath", "Ptr", digits)
    DllCall("gdiplus\GdipDeletePath", "Ptr", path)
}

; Ziffern als Pfad, genau auf (cx, cy) zentriert. Gemessen wird die tatsaechliche
; Form der Ziffern, nicht das Textfeld - das hat links Innenabstand und oben
; Platz fuer Akzente, die Zahl saesse sonst ein, zwei Pixel daneben.
DigitPath(s, em, cx, cy) {
    fam := 0
    DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", CONF["FontName"], "Ptr", 0, "Ptr*", &fam)
    if (!fam)
        DllCall("gdiplus\GdipGetGenericFontFamilySansSerif", "Ptr*", &fam)
    path := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path)
    sf := MakeFormat()
    rect := Buffer(16, 0)
    NumPut("Float", 0, "Float", 0, "Float", em * 4, "Float", em * 4, rect)
    DllCall("gdiplus\GdipAddPathString", "Ptr", path, "WStr", s, "Int", -1, "Ptr", fam, "Int", 1
        , "Float", em, "Ptr", rect, "Ptr", sf)                          ; 1 = fett
    b := Buffer(16, 0)
    DllCall("gdiplus\GdipGetPathWorldBounds", "Ptr", path, "Ptr", b, "Ptr", 0, "Ptr", 0)
    dx := cx - (NumGet(b, 0, "Float") + NumGet(b, 8, "Float") / 2)
    dy := cy - (NumGet(b, 4, "Float") + NumGet(b, 12, "Float") / 2)
    m := 0
    DllCall("gdiplus\GdipCreateMatrix2", "Float", 1, "Float", 0, "Float", 0, "Float", 1, "Float", dx, "Float", dy, "Ptr*", &m)
    DllCall("gdiplus\GdipTransformPath", "Ptr", path, "Ptr", m)
    DllCall("gdiplus\GdipDeleteMatrix", "Ptr", m)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", fam)
    return path
}

RoundRectPath(x, y, w, h, r) {
    path := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path)
    d := Min(r * 2, w, h)
    if (d <= 0) {
        DllCall("gdiplus\GdipAddPathRectangle", "Ptr", path, "Float", x, "Float", y, "Float", w, "Float", h)
        return path
    }
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", x + w - d, "Float", y, "Float", d, "Float", d, "Float", 270, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", x + w - d, "Float", y + h - d, "Float", d, "Float", d, "Float", 0, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", x, "Float", y + h - d, "Float", d, "Float", d, "Float", 90, "Float", 90)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", path)
    return path
}

; Gefuellter Tab mit senkrechtem Verlauf: oben heller, unten dunkler (Fluent-Optik).
; pct = Gesamtspreizung in Prozent; 0 faellt auf eine flache Fuellung zurueck.
FillRoundRectGrad(g, x, y, w, h, r, fill, pct) {
    if (pct <= 0) {
        FillRoundRect(g, x, y, w, h, r, fill)
        return
    }
    rgb := fill & 0xFFFFFF
    top := ARGB(Mix(0xFFFFFF, rgb, pct))          ; oben etwas heller
    bot := ARGB(Mix(0x000000, rgb, Round(pct * 0.6)))  ; unten etwas dunkler
    rect := Buffer(16, 0)
    NumPut("Int", x, "Int", y - 1, "Int", w, "Int", h + 2, rect)   ; 1 px Luft gegen Kantenartefakte
    brush := 0
    DllCall("gdiplus\GdipCreateLineBrushFromRectI", "Ptr", rect, "UInt", top, "UInt", bot
        , "Int", 1, "Int", 0, "Ptr*", &brush)      ; 1 = LinearGradientModeVertical
    if (!brush) {
        FillRoundRect(g, x, y, w, h, r, fill)
        return
    }
    path := RoundRectPath(x, y, w, h, r)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    DllCall("gdiplus\GdipDeletePath", "Ptr", path)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
}

FillRoundRect(g, x, y, w, h, r, argb) {
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", &brush)
    path := RoundRectPath(x, y, w, h, r)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    DllCall("gdiplus\GdipDeletePath", "Ptr", path)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
}

; Leiste komplett neu in den Puffer zeichnen und das Fenster neu blitten lassen.
; Ohne force nur, wenn sich der sichtbare Zustand geaendert hat.
RenderBar(force := false) {
    global BTNS, GUIW, GUIH, MyGui, gCurrent, gTheme, gLayout, gBarDC, gBarBmp, gRenderSig, gGripHover
    global gAlertNum, gAlertPhase, gAttention, gDragTipNum, gDragHwnd, gConfirmNum, gConfirmPhase
    if (!MyGui || !gLayout)
        return
    global gBuilding
    if (gBuilding && force != 2)    ; mitten im Aufbau (halbfertige Tab-Liste): nur BuildBar zeichnet, ganz am Ende
        return
    global gReorderFrom
    global gSetHover, gSetCount
    sig := gSetHover "|" (gSetCount.Has(gCurrent) ? gSetCount[gCurrent] : 0) "|" gReorderFrom "|" RegisterOn() "|" gCurrent "|" gTheme "|" CONF["ActiveStyle"] "|" CONF["ColorCoding"] "|" CONF["ShowDividers"] "|" gGripHover "|" gAlertNum "|" gAlertPhase "|" AttentionSig() "|" (gDragHwnd ? gDragTipNum : -1) "|" gConfirmNum "|" gConfirmPhase "|" SnowOn()
    for item in BTNS
        sig .= (item["hover"] ? "h" : "-") item["icon"]
    if (!force && sig = gRenderSig)
        return
    gRenderSig := sig
    ; nicht unterbrechbar: ein Menue-Aufruf (Unterprojekt waehlen) baute sonst mitten in ein
    ; laufendes Zeichnen hinein die Leiste neu, und das unterbrochene Zeichnen setzte danach
    ; das alte Bild obendrauf (Name zuckte, neuer Stand erschien erst beim naechsten Hover)
    crit := A_IsCritical
    Critical
    L := gLayout
    W := GUIW, H := GUIH     ; Achtung: AHK-Namen sind case-insensitiv - die Tab-Schleife unten ueberschreibt
                             ; W/H mit w/h des jeweiligen Tabs. Nach der Schleife GUIW/GUIH nehmen!
    pBmp := 0, g := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", W, "Int", H, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &pBmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pBmp, "Ptr*", &g)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)         ; AntiAlias
    DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 5)     ; ClearTypeGridFit (opaker Grund)
    DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", 7)   ; HighQualityBicubic (Symbole)
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    bg := CONF["ColBarBg"]
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", ARGB(bg))
    font := MakeFont(), fontBold := MakeFont(true), sf := MakeFormat(), fontSub := MakeFont(false, CONF["FontSizePt"] - 2)
    y := L["margin"], h := L["btnH"], r := L["radius"]

    ; Griff (beim Drueberfahren leicht hervorgehoben)
    if (gGripHover)
        FillRoundRect(g, px(1), y, L["gripW"] - px(2), h, L["radius"]
            , ARGB(Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"])))
    ; Fenster wird auf den Griff gezogen (= auf allen Desktops anzeigen) bzw. gerade dort angeheftet
    if ((gDragHwnd && gDragTipNum = -2) || (gConfirmNum = -2 && (gConfirmPhase & 1)))
        FillRoundRect(g, px(1), y, L["gripW"] - px(2), h, L["radius"]
            , ((gDragHwnd ? 0x90 : 0xC0) << 24) | CONF["ColActiveBg"])
    DrawText(g, font, sf, "≡", 0, y, L["gripW"], h
        , ARGB(gGripHover ? CONF["ColInactiveTx"] : CONF["ColGripTx"]))

    style := CONF["ActiveStyle"]
    grad := CONF["GradientPct"]
    reg := RegisterOn()
    for item in RenderOrder() {
        x := item["x"], w := item["w"]
        col := DesktopColor(item["num"])
        active := (item["num"] = gCurrent)
        tx := CONF["ColInactiveTx"]
        ; kraeftig gefuellt: in der Akzentfarbe ("solid") oder in der eigenen Desktop-Farbe ("soliddesk")
        solid := (style = "solid" || style = "soliddesk")
        solidBg := (style = "soliddesk") ? col : CONF["ColActiveBg"]
        if (active) {
            ; Register: der Tab reicht bis zur Oberkante (die oberen Ecken liegen ausserhalb
            ; und werden abgeschnitten) und haengt so glatt an der farbigen Kante
            ay := reg ? -r : y, ah := reg ? y + h + r : h
            ; leicht abgehoben: kleiner, harter Schatten nach unten (im dunklen Thema kraeftiger,
            ; sonst verschwindet er auf der dunklen Leiste)
            if (CONF["ActiveShadow"] && gReorderFrom < 0) {
                sd := Max(2, px(2))
                FillRoundRect(g, x + Max(1, px(1)), ay + sd, w, ah, r, (gTheme = "dark") ? 0xA0000000 : 0x4A000000)
            }
            if (solid) {
                FillRoundRectGrad(g, x, ay, w, ah, r, ARGB(solidBg), grad)
                tx := (style = "soliddesk") ? ReadableOn(col) : CONF["ColActiveTx"]
            } else {
                base := (style = "accent") ? CONF["ColActiveBg"] : col
                FillRoundRectGrad(g, x, ay, w, ah, r, ARGB(TintFill(base)), grad)
            }
            if (SnowOn() && gReorderFrom < 0)
                SnowCap(g, x, reg ? StripeH() : ay, w, r)   ; Register: unter der farbigen Kante
        } else if (item["hover"]) {
            ; wie der Windows-Taskleisten-Hover: der Tab wird HELLER, mit leichtem Verlauf
            FillRoundRectGrad(g, x, y, w, h, r, ARGB(Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"])), grad)
        }
        ; Fenster wird auf diesen Tab gezogen (Rahmen folgt weiter unten) bzw. wurde gerade
        ; hierher verschoben (kurzes Bestaetigungsblinken): Flaeche in der Desktop-Farbe
        if (gDragHwnd && item["num"] = gDragTipNum)
            FillRoundRect(g, x, y, w, h, r, 0x70000000 | col)
        if (item["num"] = gConfirmNum && (gConfirmPhase & 1))
            FillRoundRect(g, x, y, w, h, r, 0xC0000000 | col)
        ; Symbol links, Text daneben (bzw. nur eins von beidem)
        iw := item["iw"]
        tx0 := x + px(gPadX), tw := w - 2 * px(gPadX)
        if (iw && item["label"] != "" && item["badge"] != "")
            tx0 += px(5), tw -= px(5)             ; Platz fuers Abzeichen links (siehe BuildBarAt)
        if (iw && item["label"] = "")
            tx0 := x + (w - iw) // 2              ; nur Symbol: mittig in der Kachel
        if (iw) {
            iy := y + (h - iw) // 2 - px(1)
            if (IsNumberSpec(item["icon"])) {
                ; Nummer als Symbol: gefuellter Kreis, Zahl ausgestanzt (der Tab scheint durch)
                ; im dunklen Schema waeren ausgestanzte Ziffern zu dunkel: dort weisse Ziffern
                DrawNumberDisc(g, String(item["num"] + 1), tx0, iy, iw, (active && solid) ? tx : col
                    , (gTheme != "dark") || (active && solid))
            } else if (IsGlyphSpec(item["icon"])) {
                ; Bibliotheks-Symbol in der Desktop-Farbe; auf kraeftig gefuelltem
                ; Grund stattdessen in der Textfarbe, sonst verschwindet es darin
                ; im dunklen Schema ginge es auf der gleichfarbigen Toenung des aktiven Tabs
                ; unter: dort in einer hellen Variante derselben Farbe
                DrawGlyph(g, item["icon"], tx0, iy, iw, (active && solid) ? tx
                    : (active && gTheme = "dark") ? LightTone(col) : col)
            } else {
                img := LoadIconBitmap(item["icon"])
                ; auf kraeftiger Fuellung: Logo mit zu wenig Kontrast umfaerben, damit es sichtbar bleibt
                st := (img && active && solid) ? IconStats(item["icon"]) : 0
                low := (img && st && st["mean"] >= 0 && ContrastRatio(st["mean"], solidBg) < 2.0)
                if (low && (st["transp"] < 0.15 || st["detail"] >= 0.12)) {   ; auch Kachel-Logos (kapierbar): Umkehren sah schlecht aus
                    ; Logo mit Innenzeichnung (Tragemami, 28.11.): als Silhouette nur ein Klecks -
                    ; stattdessen unveraendert auf ein helles Plaettchen
                    FillRoundRect(g, tx0 - 1, iy - 1, iw + 2, iw + 2, Max(2, iw // 4), ARGB(0xFFFFFF, 235))
                    DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", img, "Int", tx0 + 1
                        , "Int", iy + 1, "Int", iw - 2, "Int", iw - 2)
                } else if (low)
                    DrawImageTinted(g, img, tx0, iy, iw, tx)          ; schlichtes freigestelltes Logo: weisse Silhouette
                else if (img)
                    DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", img, "Int", tx0
                        , "Int", iy, "Int", iw, "Int", iw)
                else
                    iw := 0
            }
            if (iw && item["badge"] != "") {
                ; Grund, auf dem das Badge liegt: dieselbe Farbe wie der Tab dort
                under := active ? (solid ? solidBg : TintFill((style = "accent") ? CONF["ColActiveBg"] : col)) : item["hover"] ? Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"]) : bg
                if (active && solid)
                    DrawBadge(g, item["badge"], tx0, iy, iw, tx, solidBg, under)   ; umgekehrt: weiss mit farbiger Zahl
                else if (active && gTheme = "dark")
                    DrawBadge(g, item["badge"], tx0, iy, iw, LightTone(col), 0x1F1F1F, under)   ; hebt sich von der dunklen Toenung ab
                else
                    DrawBadge(g, item["badge"], tx0, iy, iw, col, 0xFFFFFF, under)
            }
            tx0 += iw ? iw + L["iconGap"] : 0
            tw -= iw ? iw + L["iconGap"] : 0
        }
        if (item["label"] != "" && item.Has("sub") && item["sub"] != "") {
            ; zwei Zeilen: Name oben, Unterprojekt klein darunter (63 % Deckkraft der Textfarbe)
            nH := Round(CONF["FontSizePt"] * SCALE * 96 / 72 * 1.25), sH := Round((CONF["FontSizePt"] - 2) * SCALE * 96 / 72 * 1.25)
            ty := y + (h - nH - sH) // 2 + px(1)
            DrawText(g, (active && CONF["ActiveBold"]) ? fontBold : font, sf, item["label"], tx0, ty, tw, nH, ARGB(tx))
            DrawText(g, fontSub, sf, item["sub"], tx0, ty + nH - px(1), tw, sH, 0xA0000000 | (tx & 0xFFFFFF))
        } else if (item["label"] != "")
            DrawText(g, (active && CONF["ActiveBold"]) ? fontBold : font, sf, item["label"], tx0, y, tw, h, ARGB(tx))
        ; Farbbalken unten im Tab (abgerundet, eingerueckt)
        if (CONF["ColorCoding"]) {
            iconOnly := (item["label"] = "" && iw)
            inset := iconOnly ? px(5) : px(10)
            ah := L["accH"] + (iconOnly ? px(1) : 0)   ; Symbol-Stufe: deutlicher Streifen als Kennung
            if (active) {
                ah += px(CONF["ActiveBarBoost"])    ; aktiver Desktop: dickerer, breiterer Streifen
                inset := Max(px(2), inset - px(4))
            }
            FillRoundRect(g, x + inset, y + h - ah - px(3), w - 2 * inset, ah, ah / 2
                , (active && style = "soliddesk") ? (0xB0000000 | tx) : ARGB(col))   ; auf eigener Farbe unsichtbar -> in Textfarbe
        }
        ; Fenster wird auf diesen Tab gezogen: kraeftig getoent mit Rahmen in der Desktop-Farbe
        if (gDragHwnd && item["num"] = gDragTipNum)
            StrokeRoundRect(g, x, y, w, h, r, ARGB(col), Max(2, px(2)))
        ; Programm auf diesem Desktop blinkt in der Taskleiste: blauer Punkt oben rechts. Bewusst
        ; anders als die runden Claude-Signale (rot/gelb/grau): andere Farbe, andere Form, und
        ; steht ein Claude-Signal da, rueckt der blaue Punkt links daneben
        if (gAttention.Has(item["num"]) && !active) {
            dr := Max(3, px(4)), dcx := x + w - px(10), dcy := y + px(9), rg := Max(1, px(1.5))
            if (ClaudeSignal(item["num"]) != "" && item["label"] != "")
                dcx -= px(14)
            FillRoundRect(g, dcx - dr - rg, dcy - dr - rg, 2 * (dr + rg), 2 * (dr + rg), dr + rg, ARGB(item["hover"] ? Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"]) : bg))
            FillRoundRect(g, dcx - dr, dcy - dr, 2 * dr, 2 * dr, dr, ARGB(0x1E6FD9))
        }
        ; Claude-Sitzungen dieses Desktops: Zahlen oben rechts, nur bei vollem Namen im Tab
        if ((csig := ClaudeSignal(item["num"])) != "") {
            if (csig = "w")                             ; Rueckfrage: deutlich, auch bei Symbol- und Kuerzel-Tabs
                StrokeRoundRect(g, x, y, w, h, r, ARGB(0xE5242B), Max(2, px(2)))
            if (item["label"] != "" && InStr(item["label"], GetDesktopNameRaw(item["num"])))
                DrawClaudeSignal(g, csig, x + w - px(6), y + px(5), active ? (solid ? solidBg : TintFill((style = "accent") ? CONF["ColActiveBg"] : col)) : item["hover"] ? Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"]) : bg)
        }
        ; fremder Wechsel: Tab blinkt orange, danach bleibt ein oranger Rahmen
        if (item["num"] = gAlertNum) {
            if (gAlertPhase & 1)
                FillRoundRect(g, x, y, w, h, r, 0x99F5A524)
            StrokeRoundRect(g, x, y, w, h, r, ARGB(0xF5A524), Max(2, px(2)))
        }
        ; optionaler Trennstrich in der Luecke danach
        if (CONF["ShowDividers"] && A_Index < BTNS.Length && gReorderFrom < 0) {
            dw := Max(1, px(1)), divH := h - 2 * px(CONF["DividerInsetY"])
            if (divH < px(8))
                divH := h
            FillRoundRect(g, x + w + (L["gap"] - dw) / 2, y + (h - divH) / 2, dw, divH, 0, ARGB(CONF["ColDivider"]))
        }
        ; Umsortieren: der gegriffene Tab haengt obenauf an der Maus, mit Rahmen in der Akzentfarbe
        if (item["num"] = gReorderFrom)
            StrokeRoundRect(g, x, y, w, h, r, ARGB(CONF["ColActiveBg"]), Max(2, px(2)))
    }
    if (L["dockX"]) {                              ; angedockt: senkrechter Strich, hier beginnt die Taskleiste
        dw := Max(2, px(2)), dh := L["btnH"] - 2 * px(6)
        FillRoundRect(g, L["dockX"], L["margin"] + (L["btnH"] - dh) / 2, dw, dh, dw / 2, ARGB(CONF["ColActiveBg"]))
    }
    if (L["setW"]) {                               ; Fensteranordnungen: Kachel mit Kuerzel je Anordnung
        global gSetNames
        names := gSetNames.Has(gCurrent) ? gSetNames[gCurrent] : []
        sby := L["margin"], sbh := L["btnH"], kc := (gCurrent >= 0) ? DesktopColor(gCurrent) : CONF["ColActiveBg"]
        fM := MakeFont(true, CONF["FontSizePt"] - 1)
        dvw := Max(1, px(1)), dvh := sbh - 2 * px(6)
        if (names.Length || CTile())               ; Trennstrich Tabs | Anordnungen, nur wenn hier Kacheln stehen
            FillRoundRect(g, L["setX"] - L["gap"] - dvw / 2, sby + (sbh - dvh) / 2, dvw, dvh, 0, ARGB(CONF["ColGripTx"]))
        Loop L["setN"] {
            sbx := L["setX"] + (A_Index - 1) * sbh
            if (gSetHover = A_Index)
                FillRoundRect(g, sbx + px(2), sby, sbh - px(4), sbh, L["radius"], ARGB(Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"])))
            ks := Round(sbh * 0.56), kx := sbx + (sbh - ks) / 2, ky := sby + (sbh - ks) / 2
            if (IsClaudeTile(A_Index)) {           ; Claude-Kachel: Icon der Claude-App
                if (cb := ClaudeTileBitmap(ks))
                    DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", cb, "Int", Round(kx), "Int", Round(ky), "Int", ks, "Int", ks)
                else {
                    FillRoundRect(g, kx, ky, ks, ks, px(5), ARGB(0xD97757))
                    DrawText(g, fM, sf, "C", kx, ky, ks, ks, ARGB(0xFFFFFF))
                }
                FillRoundRect(g, kx + ks * 0.25, ky + ks + px(3), ks * 0.5, Max(2, px(2)), px(1), ARGB(CONF["ColGripTx"]))
                continue
            }
            ni := A_Index - CTile()
            if (ni > names.Length)
                continue
            FillRoundRect(g, kx, ky, ks, ks, px(5), ARGB(kc))
            DrawText(g, fM, sf, SetInitials(names[ni]), kx, ky, ks, ks, ARGB(ReadableOn(kc)))
            FillRoundRect(g, kx + ks * 0.25, ky + ks + px(3), ks * 0.5, Max(2, px(2)), px(1), ARGB(CONF["ColGripTx"]))   ; Strich wie unter Taskleisten-Programmen
        }
        DllCall("gdiplus\GdipDeleteFont", "Ptr", fM)
    }
    if (reg)                                       ; die Kante laeuft auch ueber die Leiste
        FillRoundRect(g, 0, 0, GUIW, StripeH(), 0, ARGB(ActiveEdgeColor()))
    hbm := 0
    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", pBmp, "Ptr*", &hbm, "UInt", ARGB(bg))
    if (!gBarDC)
        gBarDC := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    DllCall("SelectObject", "Ptr", gBarDC, "Ptr", hbm, "Ptr")
    if (gBarBmp)
        DllCall("DeleteObject", "Ptr", gBarBmp)
    gBarBmp := hbm
    ; Zweigleisig auf den Bildschirm: sofort direkt zeichnen (ein Neuzeichnen-Wunsch aus
    ; einem Timer ging sonst manchmal verloren, sichtbar als haengende Markierung beim
    ; Ziehen eines Fensters auf einen Tab) UND Windows neu zeichnen lassen - waehrend
    ; eines Desktop-Wechsels landet das direkte Zeichnen im Leeren, dann greift WM_PAINT.
    if (!gBuilding)                 ; im Aufbau: nur das Pufferbild, BuildBar bringt es nach dem Groessenwechsel
        BarBlit()                   ; auf den Schirm (sonst landete das neue Bild kurz im alten Fenster: Zucken)
    DllCall("gdiplus\GdipDeleteFont", "Ptr", font)
    DllCall("gdiplus\GdipDeleteFont", "Ptr", fontBold)
    DllCall("gdiplus\GdipDeleteFont", "Ptr", fontSub)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", pBmp)
    Critical(crit)
}

; ------------------ Hinweis-Karten ueber der Taskleiste ----------------------
; Kleine Flaechen im Grau der Leiste, die ganz links aus der Oberkante der Taskleiste
; herausgleiten (wie die Unterprojekt-Auswahl am Tab): der Update-Hinweis und
; "Neu in dieser Version". Sie liegen auf allen Desktops und bleiben, bis man sie
; schliesst (X) bzw. etwas anklickt. Eigenes Schichtfenster (UpdateLayeredWindow).
CardOpen(kind, data := "") {
    global gCard
    if (gCard)
        CardClose()
    c := Map("kind", kind, "data", data, "state", "", "hover", "", "dc", 0, "hbm", 0, "obm", 0, "shown", 0)
    gCard := c
    CardLayout(c)
    tb := TaskbarRect()
    c["x"] := (tb ? tb[1] : 0) + px(12)
    c["bottom"] := (tb && tb[2] > A_ScreenHeight // 2) ? tb[2] : A_ScreenHeight
    g := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08080000 -DPIScale")   ; NOACTIVATE | LAYERED
    g.Show(Format("NA x{1} y{2} w1 h1", c["x"], c["bottom"] - 1))
    c["gui"] := g
    try DllCall("VirtualDesktopAccessor\PinWindow", "Ptr", g.Hwnd)          ; auf allen Desktops
    CardPaint()
    Loop 10 {                                      ; herausgleiten
        if (gCard != c)
            return
        f10 := A_Index / 10
        CardShow(Max(1, Round(c["h"] * (1 - (1 - f10) ** 3))))
        Sleep(14)
    }
    SetTimer(CardTick, 40)
}

CardClose(*) {
    global gCard
    if (!gCard)
        return
    c := gCard, gCard := 0
    SetTimer(CardTick, 0)
    try c["gui"].Destroy()
    if (c["dc"]) {
        DllCall("SelectObject", "Ptr", c["dc"], "Ptr", c["obm"])
        DllCall("DeleteObject", "Ptr", c["hbm"])
        DllCall("DeleteDC", "Ptr", c["dc"])
    }
}

; Groesse und Klickflaechen (zones: Name -> [x, y, w, h]) berechnen
CardLayout(c) {
    GdipStart()
    mBmp := 0, mG := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", 1, "Int", 1, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &mBmp)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mBmp, "Ptr*", &mG)
    fB := MakeFont(true), fS := MakeFont(false, CONF["FontSizePt"] - 1), sf := MakeFormat()
    fSB := MakeFont(true, CONF["FontSizePt"] - 1)
    z := Map(), xs := px(30)
    if (c["kind"] = "update") {
        c["l1"] := (c["state"] = "load") ? T("upd.loading") : (c["state"] = "err") ? T("upd.failed") : T("upd.title", c["data"])
        if (!c.Has("setup"))
            c["setup"] := IsSetupInstall()          ; nur dann geht das Update mit einem Klick
        c["l2"] := (c["state"] = "load") ? T("upd.loading.sub") : (c["state"] = "err") ? T("upd.failed.sub")
            : c["setup"] ? T("upd.sub") : T("upd.sub.page")
        c["btn"] := (c["state"] = "load") ? "" : (c["state"] = "err" || !c["setup"]) ? T("upd.btn.page") : T("upd.btn")
        tw := Max(MeasureText(mG, fB, sf, c["l1"]), MeasureText(mG, fS, sf, c["l2"]))
        bw := (c["btn"] != "") ? MeasureText(mG, fB, sf, c["btn"]) + px(28) : 0
        h := px(60), tx := px(54)
        w := tx + tw + px(20) + bw + (bw ? px(10) : 0) + xs + px(10)
        if (bw)
            z["btn"] := [w - px(10) - xs - px(10) - bw, (h - px(32)) // 2, bw, px(32)]
        z["body"] := [0, 0, w, h]
    } else {                                       ; "news": Neu in dieser Version
        w := px(460), padX := px(18), bx := padX + px(16), bodyW := w - bx - padX
        y := px(16), rows := []
        rows.Push(["title", T("news.title", APP_VERSION), padX, y, w - 2 * padX - xs, px(24)])
        y += px(32)
        groups := c["data"]
        for gi, grp in groups {
            if (groups.Length > 1) {
                rows.Push(["ver", grp[1], padX, y, bodyW, px(18)])
                y += px(22)
            }
            for , item in grp[2] {
                rl := RichLayout(mG, fS, fSB, item, bodyW)
                rows.Push(["item", rl, bx, y, bodyW, rl["h"]])
                y += rl["h"] + px(6)
            }
            y += px(4)
        }
        y += px(2)
        rows.Push(["link", T("news.all"), padX, y, MeasureText(mG, fS, sf, T("news.all")) + px(4), px(20)])
        z["link"] := [padX, y, MeasureText(mG, fS, sf, T("news.all")) + px(4), px(20)]
        h := y + px(20) + px(14)
        c["rows"] := rows
        tb := TaskbarRect()
        avail := ((tb && tb[2] > A_ScreenHeight // 2) ? tb[2] : A_ScreenHeight) - px(24)
        c["hdr"] := px(48)                         ; Titelzeile: scrollt nicht mit
        if (h > avail) {
            c["full"] := h, h := avail
            if (!c.Has("sy"))
                c["sy"] := 0
        }
    }
    z["x"] := [w - px(8) - xs, (c["kind"] = "update") ? (h - xs) // 2 : px(10), xs, xs]
    c["w"] := w, c["h"] := h, c["zones"] := z
    DllCall("gdiplus\GdipDeleteFont", "Ptr", fB), DllCall("gdiplus\GdipDeleteFont", "Ptr", fS), DllCall("gdiplus\GdipDeleteFont", "Ptr", fSB)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sf)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", mG), DllCall("gdiplus\GdipDisposeImage", "Ptr", mBmp)
}

; Text mit **fett** markierten Stellen, an Wortgrenzen auf width umbrochen.
; Ergebnis: runs = [Text, fett, x, y, Breite] je Stueck, lh = Zeilenhoehe, h = Gesamthoehe
RichLayout(g, fN, fB, s, width) {
    sf := RichFormat()
    spaceW := RichW(g, fN, " ")
    fh := 0
    DllCall("gdiplus\GdipGetFontHeight", "Ptr", fN, "Ptr", g, "Float*", &fh)
    lh := Ceil(fh * 1.12)
    runs := [], x := 0, y := 0, bold := false
    for , word in StrSplit(s, " ") {
        if (word = "")
            continue
        wr := [], ww := 0
        for i, part in StrSplit(word, "**") {
            if (i > 1)
                bold := !bold                        ; jedes ** schaltet um
            if (part = "")
                continue
            pw := RichW(g, bold ? fB : fN, part)
            wr.Push([part, bold, ww, pw]), ww += pw
        }
        if (!wr.Length)
            continue
        if (x > 0 && x + ww > width)
            x := 0, y += lh
        for , rn in wr
            runs.Push([rn[1], rn[2], x + rn[3], y, rn[4]])
        x += ww + spaceW
    }
    return Map("runs", runs, "lh", lh, "h", y + lh)
}
; Typografisches Format (ohne den Zusatzrand von GDI+), damit Stuecke nahtlos aneinanderpassen
RichFormat() {
    static sf := 0
    if (!sf) {
        tmp := 0
        DllCall("gdiplus\GdipStringFormatGetGenericTypographic", "Ptr*", &tmp)
        DllCall("gdiplus\GdipCloneStringFormat", "Ptr", tmp, "Ptr*", &sf)
        DllCall("gdiplus\GdipSetStringFormatFlags", "Ptr", sf, "Int", 0x4 | 0x800 | 0x1000 | 0x4000)   ; NoFitBlackBox | MeasureTrailingSpaces | NoWrap | NoClip
    }
    return sf
}
RichW(g, font, s) {
    layout := Buffer(16, 0), bound := Buffer(16, 0)
    NumPut("Float", 0, "Float", 0, "Float", 10000, "Float", 1000, layout)
    DllCall("gdiplus\GdipMeasureString", "Ptr", g, "Str", s, "Int", -1, "Ptr", font, "Ptr", layout, "Ptr", RichFormat(), "Ptr", bound, "Ptr", 0, "Ptr", 0)
    return NumGet(bound, 8, "Float")
}

CardPaint() {
    global gCard
    c := gCard, w := c["w"], h := c["h"]
    if (c["dc"] && (c["dcW"] != w || c["dcH"] != h)) {     ; Groesse geaendert (anderer Zustand)
        DllCall("SelectObject", "Ptr", c["dc"], "Ptr", c["obm"]), DllCall("DeleteObject", "Ptr", c["hbm"]), DllCall("DeleteDC", "Ptr", c["dc"])
        c["dc"] := 0
    }
    if (!c["dc"]) {
        bi := Buffer(40, 0)
        NumPut("UInt", 40, bi, 0), NumPut("Int", w, bi, 4), NumPut("Int", -h, bi, 8)
        NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
        c["dc"] := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
        bits := 0
        c["hbm"] := DllCall("CreateDIBSection", "Ptr", c["dc"], "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
        c["obm"] := DllCall("SelectObject", "Ptr", c["dc"], "Ptr", c["hbm"], "Ptr")
        c["dcW"] := w, c["dcH"] := h
    }
    g := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", c["dc"], "Ptr*", &g)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", 0)
    bg := CONF["ColBarBg"], fg := CONF["ColInactiveTx"], r := px(8), d := r * 2
    hov := Mix(CONF["ColHoverBg"], bg, CONF["HoverPct"])
    ; Grund: oben rund, unten eckig (sitzt auf der Taskleiste); feiner Rand oben und seitlich
    path := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", 0, "Float", 0, "Float", d, "Float", d, "Float", 180, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", w - d, "Float", 0, "Float", d, "Float", d, "Float", 270, "Float", 90)
    DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", w, "Float", r, "Float", w, "Float", h)
    DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", w, "Float", h, "Float", 0, "Float", h)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", path)
    brush := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(bg), "Ptr*", &brush)
    DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
    pen := 0
    DllCall("gdiplus\GdipCreatePen1", "UInt", 0x28000000 | (fg & 0xFFFFFF), "Float", 1, "Int", 2, "Ptr*", &pen)
    DllCall("gdiplus\GdipDrawPath", "Ptr", g, "Ptr", pen, "Ptr", path)
    DllCall("gdiplus\GdipDeletePen", "Ptr", pen), DllCall("gdiplus\GdipDeletePath", "Ptr", path)
    fB := MakeFont(true), fS := MakeFont(false, CONF["FontSizePt"] - 1), fT := MakeFont(true, CONF["FontSizePt"] + 1)
    fSB := MakeFont(true, CONF["FontSizePt"] - 1)
    sfL := MakeFormat()
    DllCall("gdiplus\GdipSetStringFormatAlign", "Ptr", sfL, "Int", 0)
    sfC := MakeFormat()
    z := c["zones"]
    if (c["kind"] = "update") {
        isz := px(26), iy := (h - isz) // 2
        bmp := CardAppIcon(isz)
        if (bmp)
            DllCall("gdiplus\GdipDrawImageRectI", "Ptr", g, "Ptr", bmp, "Int", px(16), "Int", iy, "Int", isz, "Int", isz)
        if (c["hover"] = "body" || c["hover"] = "btn")
            FillRoundRect(g, px(4), px(4), z["x"][1] - px(8), h - px(8), px(6), ARGB(hov))
        lh := Round(CONF["FontSizePt"] * SCALE * 96 / 72 * 1.3)
        DrawText(g, fB, sfL, c["l1"], px(54), h // 2 - lh, w, lh, ARGB(fg))
        DrawText(g, fS, sfL, c["l2"], px(54), h // 2, w, lh, 0xA0000000 | (fg & 0xFFFFFF))
        if (z.Has("btn")) {
            b := z["btn"], acc := CONF["ColActiveBg"]
            FillRoundRect(g, b[1], b[2], b[3], b[4], px(6), ARGB(c["hover"] = "btn" ? Mix(0x000000, acc, 15) : acc))
            DrawText(g, fB, sfC, c["btn"], b[1], b[2], b[3], b[4], ARGB(ReadableOn(acc)))
        }
    } else {
        clipped := false
        scr := c.Has("full"), sy := scr ? c["sy"] : 0
        for , row in c["rows"] {
            kindR := row[1], s := row[2], x := row[3], y := row[4], rw := row[5], rh := row[6]
            if (kindR != "title") {
                if (scr && y - sy + rh < c["hdr"] || y - sy > h)
                    continue                       ; ausserhalb des sichtbaren Bereichs
                if (scr && !clipped) {
                    DllCall("gdiplus\GdipSetClipRectI", "Ptr", g, "Int", 0, "Int", c["hdr"], "Int", w, "Int", h - c["hdr"] - px(4), "Int", 0)
                    clipped := true
                }
                y -= sy
            }
            if (kindR = "title")
                DrawText(g, fT, sfL, s, x, y, rw, rh, ARGB(fg))
            else if (kindR = "ver")
                DrawText(g, fS, sfL, s, x, y, rw, rh, 0x99000000 | (fg & 0xFFFFFF))
            else if (kindR = "item") {
                FillRoundRect(g, x - px(12), y + s["lh"] / 2 - px(2.5), px(5), px(5), px(2.5), ARGB(CONF["ColActiveBg"]))
                for , rn in s["runs"]
                    DrawText(g, rn[2] ? fSB : fS, RichFormat(), rn[1], x + rn[3], y + rn[4], rn[5] + px(20), s["lh"], ARGB(fg))
            } else if (kindR = "link")
                DrawText(g, fS, sfL, s, x, y, rw + px(40), rh, ARGB(c["hover"] = "link" ? fg : CONF["ColActiveBg"]))
        }
        if (clipped)
            DllCall("gdiplus\GdipResetClip", "Ptr", g)
        if (scr) {                                 ; schmaler Balken rechts, wie in Windows 11
            trackY := c["hdr"], trackH := h - c["hdr"] - px(10)
            thumbH := Max(px(24), Round(trackH * h / c["full"]))
            thumbY := trackY + Round((trackH - thumbH) * sy / (c["full"] - h))
            FillRoundRect(g, w - px(8), thumbY, px(3), thumbH, px(1.5), 0x60000000 | (fg & 0xFFFFFF))
        }
    }
    ; Schliessen (X)
    xb := z["x"]
    if (c["hover"] = "x")
        FillRoundRect(g, xb[1], xb[2], xb[3], xb[4], px(6), ARGB(hov))
    pen := 0, cx := xb[1] + xb[3] / 2, cy := xb[2] + xb[4] / 2, k := px(5)
    DllCall("gdiplus\GdipCreatePen1", "UInt", ARGB(fg), "Float", Max(1, px(1.3)), "Int", 2, "Ptr*", &pen)
    DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", pen, "Float", cx - k, "Float", cy - k, "Float", cx + k, "Float", cy + k)
    DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", pen, "Float", cx - k, "Float", cy + k, "Float", cx + k, "Float", cy - k)
    DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
    for , f in [fB, fS, fT, fSB]
        DllCall("gdiplus\GdipDeleteFont", "Ptr", f)
    DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sfL), DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", sfC)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    if (c["shown"])
        CardShow(c["h"])
}

; Programmsymbol als GDI+-Bild (einmal geladen)
CardAppIcon(size) {
    static cache := Map()
    if (cache.Has(size))
        return cache[size]
    bmp := 0
    try {
        hIco := LoadPicture(AppIconPath(), "w" size " h" size " Icon1", &imgType)
        if (hIco)
            DllCall("gdiplus\GdipCreateBitmapFromHICON", "Ptr", hIco, "Ptr*", &bmp)
    }
    cache[size] := bmp
    return bmp
}

CardShow(hh) {
    global gCard
    c := gCard
    c["shown"] := hh
    pt := Buffer(8, 0), sz := Buffer(8, 0), src := Buffer(8, 0)
    NumPut("Int", c["x"], "Int", c["bottom"] - hh, pt)
    NumPut("Int", c["w"], "Int", hh, sz)
    DllCall("UpdateLayeredWindow", "Ptr", c["gui"].Hwnd, "Ptr", 0, "Ptr", pt, "Ptr", sz, "Ptr", c["dc"]
        , "Ptr", src, "UInt", 0, "UInt*", 0x01FF0000, "UInt", 2)
}

; Klickflaeche unter der Maus ("" = keine, "out" = ausserhalb)
CardZoneAt() {
    global gCard
    c := gCard
    pt := Buffer(8, 0)
    DllCall("GetCursorPos", "Ptr", pt)
    lx := NumGet(pt, 0, "Int") - c["x"], ly := NumGet(pt, 4, "Int") - (c["bottom"] - c["h"])
    if (lx < 0 || ly < 0 || lx >= c["w"] || ly >= c["h"])
        return "out"
    for , name in ["x", "btn", "link", "body"]
        if (c["zones"].Has(name)) {
            r := c["zones"][name]
            ry := r[2]
            if (name = "link" && c.Has("full")) {
                ry -= c["sy"]
                if (ly < c["hdr"])
                    continue                       ; unter die Titelzeile gescrollt
            }
            if (lx >= r[1] && ly >= ry && lx < r[1] + r[3] && ly < ry + r[4])
                return name
        }
    return ""
}

CardTick() {
    global gCard
    if (!gCard)
        return SetTimer(CardTick, 0)
    zn := CardZoneAt()
    zn := (zn = "out") ? "" : zn
    if (zn != gCard["hover"]) {
        gCard["hover"] := zn
        CardPaint()
    }
}

CardUp(wParam, lParam, msg, hwnd) {
    global gCard, gNoticeDismissed
    if (!gCard || hwnd != gCard["gui"].Hwnd)
        return
    zn := CardZoneAt(), kind := gCard["kind"]
    if (zn = "x") {
        if (kind = "update")
            gNoticeDismissed := FormatTime(, "yyyyMMdd")   ; heute nicht mehr; nach Neustart wieder
        CardClose()
    } else if (kind = "update" && (zn = "btn" || zn = "body")) {
        if (gCard["state"] = "err") {
            CardClose(), OpenReleasePage()
        } else if (gCard["state"] = "")
            UpdateStart()
    } else if (kind = "news" && zn = "link") {
        CardClose(), Run(APP_CHANGELOG_URL)
    }
    return 0
}

CardWheel(wParam, lParam, msg, hwnd) {
    global gCard
    if (!gCard || hwnd != gCard["gui"].Hwnd || !gCard.Has("full"))
        return
    delta := (wParam >> 16) & 0xFFFF
    if (delta >= 0x8000)
        delta -= 0x10000
    gCard["sy"] := Max(0, Min(gCard["full"] - gCard["h"], gCard["sy"] - Round(delta / 120 * px(60))))
    CardPaint()
    return 0
}

CardSetCursor(wParam, lParam, msg, hwnd) {
    global gCard
    if (!gCard || hwnd != gCard["gui"].Hwnd)
        return
    zn := CardZoneAt()
    if (zn = "x" || zn = "btn" || zn = "link" || (zn = "body" && gCard["kind"] = "update" && gCard["state"] != "load")) {
        DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32649, "Ptr"))   ; IDC_HAND
        return 1
    }
}

; --------------------------- Update mit einem Klick --------------------------
; Mit dem Setup installiert (Eintrag in "Apps & Features" zeigt auf diesen Ordner):
; Setup der neuen Version laden, gegen SHA256SUMS.txt pruefen, ohne Assistent starten;
; es installiert und startet DeskTabs wieder (/restart=1, siehe installer\DeskTabs.iss).
; Sonst (ZIP, Skript) oeffnet der Hinweis die Download-Seite.
IsSetupInstall() {
    if (!A_IsCompiled)
        return false
    try loc := RegRead("HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\{8B5D6C21-3E4A-4F1B-9C77-1D2E3F4A5B6C}_is1", "InstallLocation")
    catch
        return false
    return (RTrim(loc, "\") = RTrim(A_ScriptDir, "\"))
}

UpdateStart() {
    global gCard
    if (!IsSetupInstall()) {
        CardClose(), OpenReleasePage()
        return
    }
    gCard["state"] := "load", gCard["hover"] := ""
    CardRelayout()
    SetTimer(UpdateRun, -60)                       ; erst den neuen Zustand zeigen, dann laden
}

CardRelayout() {
    global gCard
    CardLayout(gCard)
    CardPaint()
    CardShow(gCard["h"])
}

UpdateRun() {
    global gCard, APP_URL
    if (!gCard || gCard["kind"] != "update")
        return
    tag := gCard["data"]
    dir := A_Temp "\DeskTabs-update"
    exeName := "DeskTabs-Setup-" tag ".exe"
    ok := false
    try {
        DirCreate(dir)
        base := APP_URL "/releases/download/" tag "/"
        Download(base "SHA256SUMS.txt", dir "\SHA256SUMS.txt")
        Download(base exeName, dir "\" exeName)
        want := ""
        Loop Parse, FileRead(dir "\SHA256SUMS.txt"), "`n", "`r"
            if (RegExMatch(A_LoopField, "i)^([0-9a-f]{64})\s+\*?" StrReplace(exeName, ".", "\.") "$", &m))
                want := m[1]
        ok := (want != "" && FileSha256(dir "\" exeName) = StrLower(want))
    }
    if (!ok) {
        if (gCard) {
            gCard["state"] := "err"
            CardRelayout()
        }
        return
    }
    ; Setup starten und DeskTabs beenden, damit es seine Dateien ersetzen kann
    Run('"' dir "\" exeName '" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /restart=1')
    ExitApp()
}

FileSha256(path) {
    data := FileRead(path, "RAW")
    hAlg := 0, hash := Buffer(32, 0)
    DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", &hAlg, "Str", "SHA256", "Ptr", 0, "UInt", 0)
    DllCall("bcrypt\BCryptHash", "Ptr", hAlg, "Ptr", 0, "UInt", 0, "Ptr", data, "UInt", data.Size, "Ptr", hash, "UInt", 32)
    DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", hAlg, "UInt", 0)
    hex := ""
    Loop 32
        hex .= Format("{:02x}", NumGet(hash, A_Index - 1, "UChar"))
    return hex
}

; Update-Hinweis zeigen (nicht, wenn heute schon weggeklickt - ausser auf Nachfrage)
UpdateNotice(force := false, *) {
    global gUpdateTag, gNoticeDismissed, gCard
    if (gUpdateTag = "")
        return
    if (!force && gNoticeDismissed = FormatTime(, "yyyyMMdd"))
        return
    if (gCard && gCard["kind"] = "update")
        return
    CardOpen("update", gUpdateTag)
}

; --------------------------- Neu in dieser Version ---------------------------
; data\changelog.<sprache>.md:  "## 1.1.13" und darunter "- Punkt" je Neuerung.
; Gezeigt werden alle Versionen nach der zuletzt gesehenen, neueste oben. Wird die Karte
; hoeher als der Platz ueber der Taskleiste, scrollt der Inhalt (Mausrad, Balken rechts).
NewsFor(fromVer, toVer) {
    global gLangCode
    file := A_ScriptDir "\data\changelog." gLangCode ".md"
    if !FileExist(file)
        file := A_ScriptDir "\data\changelog.en.md"
    if !FileExist(file)
        return []
    groups := [], cur := 0
    Loop Parse, FileRead(file, "UTF-8"), "`n", "`r" {
        line := Trim(A_LoopField)
        if RegExMatch(line, "^##\s*v?([\d.]+)", &m) {
            cur := (VersionCmp(m[1], toVer) <= 0 && (fromVer = "" || VersionCmp(m[1], fromVer) > 0)) ? [m[1], []] : 0
            if (cur)
                groups.Push(cur)
        } else if (cur && RegExMatch(line, "^[-*]\s+(.+)", &m))
            cur[2].Push(StrReplace(m[1], "``", ""))          ; **fett** bleibt, RichLayout setzt es um
    }
    out := []
    for , grp in groups
        if (grp[2].Length)
            out.Push(grp)
    return out
}

ShowNews(fromVer := "", *) {
    global APP_VERSION
    news := NewsFor(fromVer, APP_VERSION)
    if (!news.Length)
        news := NewsFor(PrevVersion(APP_VERSION), APP_VERSION)
    if (news.Length)
        CardOpen("news", news)
}
PrevVersion(v) {                                   ; "1.1.13" -> "1.1.12" (fuer "nur diese Version")
    p := StrSplit(v, ".")
    p[p.Length] := Max(0, Integer(p[p.Length]) - 1)
    s := ""
    for i, n in p
        s .= (i > 1 ? "." : "") n
    return s
}

; Beim Start: erstes Mal nach einem Update? Dann einmal zeigen, was neu ist.
NewsAfterUpdate() {
    global APP_VERSION, gWasWelcomed
    ; vom Ein-Klick-Update geladenes Setup wegraeumen (das Setup ist laengst beendet)
    if DirExist(A_Temp "\DeskTabs-update")
        try DirDelete(A_Temp "\DeskTabs-update", true)
    seen := IniRead(CONF["IniPath"], "State", "SeenVersion", "")
    IniSet("State", "SeenVersion", APP_VERSION)
    if (seen = "") {
        if (gWasWelcomed != "1")
            return                                  ; ganz neue Installation: nichts "Neues"
        seen := PrevVersion(APP_VERSION)            ; Update von einer Version ohne diese Funktion
    }
    if (VersionCmp(APP_VERSION, seen) > 0)
        ShowNews(seen)
}

BarBlit() {
    global MyGui, GUIW, GUIH, gBarDC
    wdc := DllCall("GetDC", "Ptr", MyGui.Hwnd, "Ptr")
    DllCall("BitBlt", "Ptr", wdc, "Int", 0, "Int", 0, "Int", GUIW, "Int", GUIH, "Ptr", gBarDC, "Int", 0, "Int", 0, "UInt", 0x00CC0020)
    DllCall("ReleaseDC", "Ptr", MyGui.Hwnd, "Ptr", wdc)
    DllCall("InvalidateRect", "Ptr", MyGui.Hwnd, "Ptr", 0, "Int", 0)   ; ohne Loeschen
    DllCall("UpdateWindow", "Ptr", MyGui.Hwnd)
}

OnPaint(wParam, lParam, msg, hwnd) {
    global MyGui, GUIW, GUIH, gBarDC
    if (!MyGui || hwnd != MyGui.Hwnd || !gBarDC)
        return
    ps := Buffer(72, 0)
    hdc := DllCall("BeginPaint", "Ptr", hwnd, "Ptr", ps, "Ptr")
    DllCall("BitBlt", "Ptr", hdc, "Int", 0, "Int", 0, "Int", GUIW, "Int", GUIH, "Ptr", gBarDC, "Int", 0, "Int", 0, "UInt", 0x00CC0020)  ; SRCCOPY
    DllCall("EndPaint", "Ptr", hwnd, "Ptr", ps)
    return 0
}

OnEraseBkgnd(wParam, lParam, msg, hwnd) {
    global MyGui
    if (MyGui && hwnd = MyGui.Hwnd)
        return 1                        ; Hintergrund nicht loeschen (WM_PAINT deckt alles)
}

; Ueber dem Griff zeigt Windows den Verschiebe-Zeiger (Vierfachpfeil), damit
; sichtbar ist, dass man die Leiste dort anfassen kann.
OnSetCursor(wParam, lParam, msg, hwnd) {
    global MyGui, gLayout
    if (!MyGui || !gLayout || hwnd != MyGui.Hwnd)
        return
    lx := BarMouseX()
    if (lx < 0 || lx >= gLayout["gripW"])
        return
    DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32646, "Ptr"))   ; IDC_SIZEALL
    return 1
}

; Tab an einer X-Position (Fensterkoordinaten), sonst 0
ItemAtX(lx) {
    global BTNS
    for item in BTNS
        if (lx >= item["x"] && lx < item["x"] + item["w"])
            return item
    return 0
}

; Mausposition relativ zur Leiste (-1 = nicht ueber der Leiste)
BarMouseX() {
    global MyGui
    CoordMode("Mouse", "Screen")
    MouseGetPos(&mx, &my, &winId)
    if (!MyGui || winId != MyGui.Hwnd)
        return -1
    wx := 0, wy := 0
    MyGui.GetPos(&wx, &wy)
    return mx - wx
}

ClampX(x) {
    global GUIW
    if (x < 0)
        x := 0
    if (x + GUIW > A_ScreenWidth)
        x := A_ScreenWidth - GUIW
    return x
}
ClampY(y, h) {
    if (y < 0)
        y := 0
    if (y + h > A_ScreenHeight)
        y := A_ScreenHeight - h
    return y
}

; ------------------------------ Aktionen ------------------------------------
; Wechselt zu einem Desktop. "native" bildet Strg+Win+Pfeil nach -> Fenster
; bleiben stabil auf ihren Desktops (kein Mitwandern wie bei GoToDesktopNumber).
SwitchToDesktop(target, direct := false) {
    global gSwitching, MyGui
    cur := GetCurrentDesktop()
    cnt := GetDesktopCount()
    if (target < 0 || target >= cnt || target = cur)
        return
    tid := DesktopGuid(target)    ; jetzt, solange der Explorer frei ist: danach wartet jede Rueckfrage 200-400 ms
    if (CONF["RestoreZOrder"]) {
        SetTimer(ZSnapCurrent, 0)
        ZSnapCurrent()            ; Reihenfolge des Desktops festhalten, den wir verlassen
        global gZBlockUntil := A_TickCount + 5000
    }
    gSwitching := true            ; sperrt Rebuilds + Mausrad-Folgeticks waehrend des Wechsels
    global gSelfTick := A_TickCount
    if (CONF["SwitchMethod"] = "native" && !direct) {   ; direct: ruhiger Wechsel, sonst loeste Send die eigene Taste aus
        steps := Abs(target - cur)
        key := (target > cur) ? "{Right}" : "{Left}"
        Loop steps {
            Send("#^" key)            ; Win+Strg+Pfeil
            if (A_Index < steps)      ; nur ZWISCHEN Schritten warten, nicht nach dem letzten -> snappy
                Sleep(80)
        }
    } else {
        ; Direktsprung in einem Schritt (~100 ms, keine Zwischen-Desktops).
        ; Sicherheitsnetz: Auf manchen Builds landet GoToDesktopNumber intern bei
        ; switch_desktop_and_move_foreground_view und nimmt das Vordergrundfenster
        ; mit. Gemessen auf 25H2/26200 passiert das nicht; falls doch, schieben wir
        ; das Fenster sofort auf seinen Desktop zurueck.
        fg := DllCall("GetForegroundWindow", "Ptr")
        barHwnd := MyGui ? MyGui.Hwnd : 0
        fgDesk := (fg && fg != barHwnd && PinState(fg) = 0) ? VD("GetWindowDesktopNumber", "Ptr", fg, "Int") : -1
        VD("GoToDesktopNumber", "Int", target)
        ; Mitgenommen waere es hier sichtbar; ein zurueckgelassenes ist "cloaked". Erst dann den
        ; Explorer fragen: direkt nach dem Wechsel kostet jede Rueckfrage dort 150-350 ms.
        if (fgDesk >= 0 && !ZCloaked(fg) && VD("GetWindowDesktopNumber", "Ptr", fg, "Int") != fgDesk)
            VD("MoveWindowToDesktopNumber", "Ptr", fg, "Int", fgDesk)
        ArriveDesk(tid)           ; sofort: Reihenfolge des Ziels, bevor man das Fenster sieht, das Windows gewaehlt hat
    }
    gSwitching := false
    gSelfTick := A_TickCount
    UpdateHighlight(CONF["SwitchMethod"] = "native" ? -1 : target)   ; Ziel ist bekannt: ohne Rueckfrage beim Explorer
}

; Nach einem Wechsel das oberste Fenster des Ziel-Desktops nach vorne holen. Windows laesst
; den Fokus sonst gern an einem unsichtbaren Fenster des alten Desktops haengen; Programme
; mit Fenstern auf mehreren Desktops (Firefox, Chrome) versuchen dann nach vorne zu kommen,
; werden abgewiesen und blinken - samt Taskleisten-Knopf auf fremden Desktops.
; ------------- Fensterreihenfolge je Desktop -------------------------------
; Windows fuehrt EINE Z-Reihenfolge fuer alle Desktops. Ein Fenster, das auf allen Desktops
; liegt und auf Desktop B nach vorne geholt wurde, liegt deshalb auch auf A vorn. DeskTabs
; merkt sich je Desktop, wie seine Fenster uebereinander lagen (alle Monitore, bis 24), und
; setzt das beim Zurueckkommen in EINEM Schritt (DeferWindowPos) wieder ein - nur wenn es
; nicht ohnehin schon stimmt. Positionen und Groessen aendern sich beim Wechsel nicht.
ZCandidate(hwnd) {
    global MyGui, gStripe, gCard, gSP
    if ((MyGui && hwnd = MyGui.Hwnd) || (gStripe && hwnd = gStripe.Hwnd))
        return false
    if ((gCard && hwnd = gCard["gui"].Hwnd) || (gSP && hwnd = gSP["gui"].Hwnd))
        return false
    if (DllCall("IsHungAppWindow", "Ptr", hwnd))     ; haengendes Programm nie anfassen: Umsortieren wartet sonst
        return false                                  ; auf seine Antwort und DeskTabs steht mit (WhatsApp, 24.11.)
    try {
        if !(WinGetStyle("ahk_id " hwnd) & 0x10000000) || WinGetMinMax("ahk_id " hwnd) = -1
            return false
        ex := WinGetExStyle("ahk_id " hwnd)
        if ((ex & 0x80) && !(ex & 0x40000)) || (ex & 0x08000000)     ; Werkzeug-/Nicht-aktivierbare Fenster
            return false
        if (DllCall("GetWindow", "Ptr", hwnd, "UInt", 4, "Ptr"))         ; Dialog mit Besitzer
            return false
        if (WinGetTitle("ahk_id " hwnd) = "" || InStr(",Shell_TrayWnd,Shell_SecondaryTrayWnd,Progman,WorkerW,", "," WinGetClass("ahk_id " hwnd) ","))
            return false
        return true
    }
    return false
}
; Fenster des aktuellen Desktops (inkl. der auf allen Desktops) in Z-Reihenfolge, oberstes zuerst
ZOrderCurrent(limit := 24) {
    out := []
    for hwnd in WinGetList() {
        if !ZCandidate(hwnd)
            continue
        if (ZCloaked(hwnd) || ZTopmost(hwnd))   ; anderer Desktop (schnell, ohne Explorer) bzw. "immer im Vordergrund"
            continue
        out.Push(hwnd)
        if (out.Length >= limit)
            break
    }
    return out
}
ZSnapCurrent() {
    global gZSnap, gSwitching, gZBlockUntil, gCurrent
    if (gSwitching || !CONF["RestoreZOrder"])
        return
    if (A_TickCount < gZBlockUntil || GetCurrentDesktop() != gCurrent) {
        SetTimer(ZSnapCurrent, -400)          ; Wechsel noch nicht verarbeitet: spaeter nochmal
        return
    }
    id := DesktopGuid(GetCurrentDesktop())
    if (id != "")
        gZSnap[id] := ZOrderCurrent()
}
; Angekommen auf einem Desktop: gemerkte Reihenfolge wiederherstellen, dann Fokus
; Angekommen auf einem Desktop: gemerkte Reihenfolge in einem Schritt einsetzen, Fokus auf das
; oberste. Bewusst schlank (kein Abgleich, keine Fensterabfragen): Windows hat beim Wechsel
; schon ein Fenster nach vorne geholt, je schneller das korrigiert ist, desto weniger sieht man.
; Unveraenderte Reihenfolge einzusetzen aendert sichtbar nichts.
ArriveDesk(id := "") {
    global gZSnap, gZBlockUntil
    SetWinDelay(-1)                           ; ohne die Pause, die AutoHotkey sonst nach WinActivate einlegt
    t0 := A_TickCount
    try ArriveDeskRun(t0, id)
    gZBlockUntil := A_TickCount + 300         ; danach darf wieder gemerkt werden ...
    SetTimer(ZSnapCurrent, -500)              ; ... und der wiederhergestellte Stand wird das neue Abbild
}
; Sichtbares Fenster dieses Desktops (nicht verborgen, nicht minimiert, nicht "immer oben")?
ZVisibleHere(h) {
    if (!DllCall("IsWindowVisible", "Ptr", h) || DllCall("IsIconic", "Ptr", h))
        return false
    if (DllCall("GetWindowLongPtr", "Ptr", h, "Int", -20, "Ptr") & 0x8)   ; WS_EX_TOPMOST (u. a. die Leiste)
        return false
    cloaked := 0
    DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 14, "UInt*", &cloaked, "UInt", 4)   ; DWMWA_CLOAKED
    return !cloaked
}
ArriveDeskRun(t0, id := "") {
    global gZSnap
    if (!CONF["RestoreZOrder"])
        return FocusTopWindow()
    if (id = "")
        id := DesktopGuid(GetCurrentDesktop())
    if (id = "" || !gZSnap.Has(id))
        return FocusTopWindow()
    want := [], pos := Map()
    ; was es noch gibt, nicht minimiert ist und noch auf diesem Desktop liegt: ein Fenster, das
    ; inzwischen auf einen anderen Desktop gewandert ist, wuerde beim Fokussieren Windows
    ; dorthin zurueckwechseln lassen (Klick auf Standard sprang so sofort zurueck)
    ; Schnell per DWM: Fenster anderer Desktops sind "cloaked". Keine Rueckfrage beim Explorer:
    ; direkt nach einem Wechsel wartet die erste davon 250-650 ms (gemessen 27.10.2026).
    ; Fenster "immer im Vordergrund" nie einsortieren: wer hinter ein solches gelegt wird, wird
    ; laut Windows selbst "immer im Vordergrund" (so wurden am 27.10.2026 alle Fenster topmost)
    for hwnd in gZSnap[id]
        if (DllCall("IsWindow", "Ptr", hwnd) && !DllCall("IsIconic", "Ptr", hwnd) && !ZCloaked(hwnd) && !ZTopmost(hwnd)
            && !DllCall("IsHungAppWindow", "Ptr", hwnd))
            want.Push(hwnd), pos[hwnd] := want.Length
    if (!want.Length)
        return FocusTopWindow()
    fg0 := DllCall("GetForegroundWindow", "Ptr")
    ; Wie tief muss eingegriffen werden? Von oben durch die Z-Reihenfolge gehen: jedes gemerkte
    ; Fenster, das nicht an seiner Stelle liegt oder ueber dem ein fremdes sichtbares liegt,
    ; muss mit allem darueber neu einsortiert werden. Meist sind das zwei, drei Fenster.
    need := 0, stranger := false, found := 0
    h := DllCall("GetTopWindow", "Ptr", 0, "Ptr")
    while (h && found < want.Length) {
        if (pos.Has(h)) {
            found++                           ; das wievielte gemerkte Fenster von oben
            if (pos[h] != found || stranger)
                need := Max(need, pos[h], found)
        } else if (!stranger && ZVisibleHere(h) && ZCandidate(h))
            stranger := true                  ; ab hier liegt ein fremdes Fenster ueber gemerkten
        h := DllCall("GetWindow", "Ptr", h, "UInt", 2, "Ptr")   ; GW_HWNDNEXT
    }
    need := Min(need, 10)                     ; mehr als die obersten zehn sieht man nicht; jedes kostet ~8 ms
    if (need) {
        hdwp := DllCall("BeginDeferWindowPos", "Int", need, "Ptr")
        after := 0                            ; HWND_TOP fuer das oberste, dann jeweils darunter
        Loop need {
            h := want[A_Index]
            if (hdwp)
                hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", after
                    , "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x0213, "Ptr")   ; NOSIZE|NOMOVE|NOACTIVATE|NOOWNERZORDER
            after := h
        }
        if (hdwp)
            DllCall("EndDeferWindowPos", "Ptr", hdwp)
    }
    if (DllCall("GetForegroundWindow", "Ptr") != want[1])        ; want[] ist schon auf "nicht cloaked" gefiltert
        if !DllCall("SetForegroundWindow", "Ptr", want[1])
            try WinActivate("ahk_id " want[1])
}
ZTopmost(h) => (DllCall("GetWindowLongPtr", "Ptr", h, "Int", -20, "Ptr") & 0x8) != 0   ; WS_EX_TOPMOST
ZCloaked(h) {
    cloaked := 0
    DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 14, "UInt*", &cloaked, "UInt", 4)   ; DWMWA_CLOAKED
    return cloaked != 0
}

FocusTopWindow() {
    global MyGui, gStripe
    fg := DllCall("GetForegroundWindow", "Ptr")
    if (fg && (!MyGui || fg != MyGui.Hwnd)) {
        onCur := 0
        try onCur := VD("IsWindowOnCurrentVirtualDesktop", "Ptr", fg, "Int")
        if (onCur = 1 && !VD("IsPinnedWindow", "Ptr", fg, "Int"))
            return                        ; Fokus liegt schon auf einem Fenster dieses Desktops
    }
    for hwnd in WinGetList() {            ; Z-Reihenfolge, oberstes zuerst
        if ((MyGui && hwnd = MyGui.Hwnd) || (gStripe && hwnd = gStripe.Hwnd) || DllCall("IsHungAppWindow", "Ptr", hwnd))
            continue
        try {
            if !(WinGetStyle("ahk_id " hwnd) & 0x10000000) || WinGetMinMax("ahk_id " hwnd) = -1
                continue
            ex := WinGetExStyle("ahk_id " hwnd)
            if ((ex & 0x80) && !(ex & 0x40000)) || (ex & 0x08000000)     ; Werkzeug-/Nicht-aktivierbare Fenster
                continue
            if (DllCall("GetWindow", "Ptr", hwnd, "UInt", 4, "Ptr"))         ; Dialog mit Besitzer
                continue
            if (WinGetTitle("ahk_id " hwnd) = "" || InStr(",Shell_TrayWnd,Shell_SecondaryTrayWnd,Progman,WorkerW,", "," WinGetClass("ahk_id " hwnd) ","))
                continue
            if (VD("IsWindowOnCurrentVirtualDesktop", "Ptr", hwnd, "Int") != 1 || VD("IsPinnedWindow", "Ptr", hwnd, "Int") = 1)
                continue
            WinActivate("ahk_id " hwnd)
            return
        }
    }
}

; ---- Fensteranordnungen: benannte Schnappschuesse der Fenster eines Desktops ----
; [WindowSets] <Desktop>=<Name>{GS}<exe>{US}<Titel>{US}<hwnd>{RS}<...>{SEP}<Name>{GS}...
; (Trennzeichen U+241D/U+241C/U+241E/U+241F, die in Titeln nicht vorkommen). Der Knopf rechts
; neben den Tabs holt die Fenster einer Anordnung in der gemerkten Reihenfolge nach vorne;
; Position und Groesse bleiben, wie sie sind. "Aufraeumen" setzt sie je Bildschirm buendig
; nebeneinander, gleich breit, volle Hoehe. Fenster erkennt DeskTabs an der Kennung, sonst
; an Programm und Titel (Claude-Chatfenster tragen den Chatnamen).
SetSep(k) => Chr([0x241D, 0x241C, 0x241E, 0x241F][k])
SetClean(s) => RegExReplace(s, "[\x{241C}-\x{241F}\r\n]", " ")
SetsLoad(desk) {
    out := []
    for , s in StrSplit(IniLookup("WindowSets", desk), SetSep(1)) {
        p := InStr(s, SetSep(2))
        if (!p)
            continue
        wins := []
        for , w in StrSplit(SubStr(s, p + 1), SetSep(3)) {
            f := StrSplit(w, SetSep(4))
            if (f.Length < 2)
                continue
            h := 0
            try h := (f.Length >= 3 && f[3] != "") ? Integer("0x" f[3]) : 0
            wins.Push(Map("exe", f[1], "title", f[2], "hwnd", h))
        }
        out.Push(Map("name", SubStr(s, 1, p - 1), "wins", wins))
    }
    return out
}
SetsSave(desk, sets) {
    parts := []
    for s in sets {
        ws := ""
        for w in s["wins"]
            ws .= (ws = "" ? "" : SetSep(3)) w["exe"] SetSep(4) w["title"] SetSep(4) Format("{:X}", w["hwnd"])
        parts.Push(s["name"] SetSep(2) ws)
    }
    v := ""
    for p in parts
        v .= (v = "" ? "" : SetSep(1)) p
    if (v = "")
        IniDelLoose("WindowSets", desk)
    else
        IniSet("WindowSets", desk, v)
}
SetsAny() {
    for k, v in ReadIniSection("WindowSets")
        if (v != "")
            return true
    return false
}
; Platz (1..n) der Anordnungs-Kachel unter lx, sonst 0
SetAt(lx) {
    global gLayout
    if (!gLayout || !gLayout.Has("setW") || !gLayout["setW"] || lx < gLayout["setX"] || lx >= gLayout["setX"] + gLayout["setW"])
        return 0
    return (lx - gLayout["setX"]) // gLayout["btnH"] + 1
}
SetNameAt(i) {                                   ; aus dem Stand beim Aufbau der Leiste (ohne Rueckfrage beim Explorer)
    global gSetNames, gCurrent
    names := gSetNames.Has(gCurrent) ? gSetNames[gCurrent] : []
    i -= CTile()                                 ; Platz 1 ist ggf. die Claude-Kachel
    return (i >= 1 && i <= names.Length) ? names[i] : ""
}
; Claude-Kachel (mit Claude-Code-Funktionen auf jedem Desktop vorneweg): Klick holt alle
; Claude-Chats dieses Desktops nach vorne, Alt + Klick ordnet sie, Strg + Klick richtet buendig aus
CTile() => CONF["ClaudeCode"] ? 1 : 0
IsClaudeTile(i) => (CTile() && i = 1)
ClaudeTileBitmap(size) {
    static cache := Map()
    if (cache.Has(size))
        return cache[size]
    g := ClaudeGlyph(), bmp := 0
    if (SubStr(g, 1, 4) != "ico:")
        return 0                                 ; Claude laeuft nicht: spaeter noch einmal versuchen
    try {
        hIco := LoadPicture(SubStr(g, 5), "w" size " h" size " Icon1", &imgType)
        if (hIco)
            DllCall("gdiplus\GdipCreateBitmapFromHICON", "Ptr", hIco, "Ptr*", &bmp)
    }
    cache[size] := bmp
    return bmp
}
; das Claude-Hauptfenster (auf allen Desktops angeheftet) und die Chats dieses Desktops nach
; vorne. Liegen auf dem Bildschirm des Hauptfensters Einzel-Chats, bleibt es dahinter (dort wird
; es nicht genutzt). Jedes Fenster wird aktiviert und kurz abgewartet: Die Claude-App braucht
; einen Moment, ohne Warten blieben einzelne Chats hinten.
ClaudeFront(*) {
    num := GetCurrentDesktop()
    chats := ClaudeDeskChats(num), used := Map(), wins := []
    for h in chats
        if (!DllCall("IsIconic", "Ptr", h))
            used[DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")] := true
    for h in ClaudeMainWins()                       ; zuerst, damit die Chats darueber liegen
        if (!used.Has(DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")))
            wins.Push(h)
    for h in chats
        wins.Push(h)
    if (!wins.Length)
        return ToastShow(num, T("desk.evennone"), 0xE8A9)
    SetWinDelay(-1)
    for h in wins {
        if (DllCall("IsIconic", "Ptr", h))
            DllCall("ShowWindow", "Ptr", h, "Int", 9)  ; SW_RESTORE
        try {
            WinActivate("ahk_id " h)
            WinWaitActive("ahk_id " h, , 0.2)
        }
    }
}
; die Hauptfenster der Claude-App: sichtbar, ohne eigenen Desktop (auf allen angeheftet), dazu
; die Hauptfenster weiterer Instanzen, die auf dem aktuellen Desktop liegen
ClaudeMainWins() {
    out := [], dhw := A_DetectHiddenWindows, cur := GetCurrentDesktop()
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe") {
        if (!(WinGetStyle(h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
            continue
        if (PinState(h) >= 1 || (ClaudeIsMain(h) && VD("GetWindowDesktopNumber", "Ptr", h, "Int") = cur))
            out.Push(h)
    }
    DetectHiddenWindows(dhw)
    return out
}
ClaudeTileMenu() {
    ToolTip(, , , 5)                                ; Kachel-Tooltip weg, sonst steht er hinter dem Menue
    m := Menu()
    m.Add(T("menu.claude.front"), ClaudeFront)
    MenuGlyph(m, T("menu.claude.front"), ClaudeGlyph())
    MenuHint(m, T("menu.claude.front"), ClickHint())
    m.Default := T("menu.claude.front")
    SetMenuDesk(m)
    m.Add(T("menu.claude.spread"), ClaudeSpread.Bind(GetCurrentDesktop()))
    MenuGlyph(m, T("menu.claude.spread"), ClaudeGlyph())
    MenuHint(m, T("menu.claude.spread"), ClickHint(T("key.ctrl") " + " T("key.shift")))
    m.Add(T("menu.claude.gather"), ClaudeGather.Bind(GetCurrentDesktop()))
    MenuGlyph(m, T("menu.claude.gather"), ClaudeGlyph())
    m.Add(T("menu.claude.close"), ClaudeCloseChats)
    MenuGlyph(m, T("menu.claude.close"), "E711")
    m.Add(T("menu.claude.plugin"), ClaudePluginWrite)
    MenuGlyph(m, T("menu.claude.plugin"), "EA86")
    tl := ""
    for tg in ClaudeTagList(GetDesktopNameRaw(GetCurrentDesktop()), GetCurrentDesktop())
        tl .= (tl = "" ? "" : ", ") tg
    tl := StrReplace(tl, "&", "&&")                 ; "T&K" sonst als Tastenkuerzel gelesen
    m.Add(T("menu.claude.tags", tl), ClaudeTagPrompt.Bind(GetCurrentDesktop()))
    MenuGlyph(m, T("menu.claude.tags", tl), "E8EC")
    m.Add()
    m.Add(T("menu.set.save"), SetSaveAsk)
    MenuGlyph(m, T("menu.set.save"), "E710")
    OwnerDrawAll(m.Handle)
    m.Show()
}
; zwei Zeichen fuer die Kachel: Anfangsbuchstaben der ersten zwei Woerter, sonst die ersten zwei
SetInitials(name) {
    w := StrSplit(Trim(RegExReplace(name, "[^\p{L}\p{N} ]", " ")), " ", " ")
    out := ""
    for x in w
        if (x != "" && StrLen(out) < 2)
            out .= SubStr(x, 1, 1)
    if (StrLen(out) < 2 && w.Length)
        out := SubStr(w[1], 1, 2)
    return StrUpper(out)
}
SetHoverTip(i) {
    ToolTip(, , , 5)
    if (IsClaudeTile(i))
        return (ToolTip(T("claude.tile.tip"), , , 5), SetTimer(() => ToolTip(, , , 5), -3000))
    name := i ? SetNameAt(i) : ""
    if (name != "")
        ToolTip(name "`n" T("set.tip"), , , 5), SetTimer(() => ToolTip(, , , 5), -3000)
}
; sichtbare Fenster dieses Desktops in Stapelreihenfolge, oberstes zuerst: ohne minimierte, ohne
; "immer im Vordergrund" und ohne Fenster, die kaum zu sehen sind (weniger als die Haelfte UND
; weniger als ein Fuenftel ihres Bildschirms: ein Streifen eines Mailprogramms hinter den Chats). Sichtbar = sein
; Rahmen minus die Rahmen aller hoeheren Fenster (GDI-Regionen, echte Pixel je Monitor).
SetCapture() {
    wins := []
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
    above := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", 0, "Int", 0, "Ptr")
    rest := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", 0, "Int", 0, "Ptr")
    for hwnd in ZOrderCurrent(24) {
        fr := SetFrame(hwnd)
        rg := DllCall("CreateRectRgn", "Int", fr[1], "Int", fr[2], "Int", fr[3], "Int", fr[4], "Ptr")
        vis := DllCall("CombineRgn", "Ptr", rest, "Ptr", rg, "Ptr", above, "Int", 4) > 1   ; RGN_DIFF: mehr als NULLREGION
        full := (fr[3] - fr[1]) * (fr[4] - fr[2])
        if (vis && full > 0) {
            seen := RgnArea(rest)
            ; mitgenommen wird, was zur Haelfte zu sehen ist ODER sichtbar ein Fuenftel seines
            ; Bildschirms fuellt (ein Vollbild-Notion hinter zwei Chats: ein Drittel zu sehen, gehoert dazu)
            if (seen * 2 < full && seen * 5 < MonArea(hwnd))
                vis := false
        }
        DllCall("CombineRgn", "Ptr", above, "Ptr", above, "Ptr", rg, "Int", 2)           ; RGN_OR
        DllCall("DeleteObject", "Ptr", rg)
        if (!vis)
            continue
        exe := "", title := ""
        try exe := WinGetProcessName("ahk_id " hwnd), title := WinGetTitle("ahk_id " hwnd)
        if (exe != "")
            wins.Push(Map("exe", exe, "title", SetClean(title), "hwnd", hwnd))
    }
    DllCall("DeleteObject", "Ptr", above), DllCall("DeleteObject", "Ptr", rest)
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    return wins
}
SetFind(w, used) {
    h := w["hwnd"]
    if (h && !used.Has(h) && DllCall("IsWindow", "Ptr", h) && !ZCloaked(h)) {
        exe := ""
        try exe := WinGetProcessName("ahk_id " h)
        if (exe = w["exe"])
            return h
    }
    try for h2 in WinGetList("ahk_exe " w["exe"]) {
        if (used.Has(h2) || ZCloaked(h2))
            continue
        t := ""
        try t := WinGetTitle("ahk_id " h2)
        if (SetClean(t) = w["title"])
            return h2
    }
    return 0
}
SetGet(name, &desk := "", &num := 0) {
    num := GetCurrentDesktop(), desk := GetDesktopNameRaw(num)
    for s in SetsLoad(desk)
        if (s["name"] = name)
            return s
    return 0
}
SetFound(set) {
    found := [], used := Map()
    for w in set["wins"]
        if (h := SetFind(w, used))
            found.Push(h), used[h] := true
    ; Claude-Code-Funktionen: dazu alle Claude-Chats dieses Desktops mit demselben Kuerzel
    ; (umbenannte und neue Chats gehoeren so automatisch zur Anordnung)
    if (CONF["ClaudeCode"]) {
        tags := Map()
        for w in set["wins"]
            if (w["exe"] = "claude.exe" && RegExMatch(w["title"], "\[([^\]]+)\]", &m))
                tags[m[1]] := true
        for tg in tags
            for h in ClaudeWins(tg)
                if (!used.Has(h) && !ZCloaked(h))
                    found.Push(h), used[h] := true
    }
    return found
}
; Klick auf eine Kachel: nach vorne holen; Umschalt + Klick: aktuellen Stand als neue Anordnung
; dieser Kachel speichern. Leerer Platz: Menue zum Speichern.
; Strg + Klick (auch auf einen leeren Platz): alle Fenster des Desktops buendig ausrichten;
; Alt + Klick: die Claude-Chats jedes Bildschirms verteilen; Strg + Umschalt + Klick: alle Chats
; des Desktops auf die Bildschirme verteilen
SetClick(i, shift := false, ctrl := false, alt := false) {
    if (ctrl && shift && CONF["ClaudeCode"])
        return ClaudeSpread(GetCurrentDesktop())
    if (ctrl)
        return DeskAlign()
    if (alt && CONF["ClaudeCode"])
        return DeskEven()
    if (IsClaudeTile(i))
        return ClaudeFront()
    name := SetNameAt(i)
    if (name = "")
        return SetMenu(i)
    if (shift)
        return SetOverwrite(name)
    SetRestore(name)
}
; Rechtsklick: Menue der Kachel (bzw. nur "speichern" auf einem leeren Platz)
SetMenu(i := 0) {
    if (IsClaudeTile(i))
        return ClaudeTileMenu()
    name := SetNameAt(i)
    m := Menu()
    if (name != "") {
        m.Add(T("menu.set.front", name), SetRestore.Bind(name))
        MenuGlyph(m, T("menu.set.front", name), "E8A9")
        MenuHint(m, T("menu.set.front", name), ClickHint())
        m.Default := T("menu.set.front", name)
        m.Add(T("menu.set.overwrite"), SetOverwrite.Bind(name))
        MenuGlyph(m, T("menu.set.overwrite"), "E72C")
        MenuHint(m, T("menu.set.overwrite"), ClickHint(T("key.shift")))
        m.Add(T("menu.set.pick"), SetPickDialog.Bind(name))
        MenuGlyph(m, T("menu.set.pick"), "E762")
        SetMenuDesk(m)
        m.Add(T("menu.set.rename"), SetRenameAsk.Bind(name))
        MenuGlyph(m, T("menu.set.rename"), "E70F")
        m.Add(T("menu.set.delete"), SetDeleteAsk.Bind(name))
        MenuGlyph(m, T("menu.set.delete"), "E74D")
        m.Add()
    } else {                                        ; leerer Platz: Ausrichten geht auch ohne Anordnung
        SetMenuDesk(m)
        m.Add()
    }
    m.Add(T("menu.set.save"), SetSaveAsk)
    MenuGlyph(m, T("menu.set.save"), "E710")
    OwnerDrawAll(m.Handle)                          ; selbst zeichnen, sonst fehlen die Symbole
    m.Show()
}
; die beiden Eintraege fuer den ganzen Desktop (Strg + Klick, Alt + Klick)
SetMenuDesk(m) {
    m.Add(T("menu.set.tidy"), DeskAlign)
    MenuGlyph(m, T("menu.set.tidy"), "E8A1")
    MenuHint(m, T("menu.set.tidy"), ClickHint(T("key.ctrl")))
    if (CONF["ClaudeCode"]) {
        m.Add(T("menu.set.even"), DeskEven)
        MenuGlyph(m, T("menu.set.even"), ClaudeGlyph())
        MenuHint(m, T("menu.set.even"), ClickHint(T("key.alt")))
    }
}
; Neue Anordnung: Schnappschuss aller gerade sichtbaren Fenster, nur der Name wird gefragt
; (ausschliessen laesst sich spaeter ueber "Fenster auswaehlen...")
SetSaveAsk(*) {
    num := GetCurrentDesktop(), desk := GetDesktopNameRaw(num)
    wins := SetCapture()
    if (!wins.Length)
        return MsgBox(T("set.none"), "DeskTabs", "Iconi")
    sets := SetsLoad(desk)
    ib := InputBox(T("set.nameq", wins.Length, desk), T("set.title"), "w440 h140", T("set.defname", sets.Length + 1))
    name := SetClean(Trim(ib.Value))
    if (ib.Result != "OK" || name = "")
        return
    done := false
    for i, s in sets
        if (s["name"] = name)
            sets[i] := Map("name", name, "wins", wins), done := true
    if (!done)
        sets.Push(Map("name", name, "wins", wins))
    SetsSave(desk, sets)
    RebuildAll()
    ToastShow(num, T("set.saved", name, wins.Length), 0xE8A9)
}
; Auswahl, welche sichtbaren Fenster zur Anordnung gehoeren: Name oben, darunter alle
; sichtbaren Fenster dieses Desktops zum Anhaken (oberstes zuerst). name = "" -> neue Anordnung.
SetPickDialog(name := "", *) {
    global gSetPick
    num := GetCurrentDesktop(), desk := GetDesktopNameRaw(num)
    wins := SetCapture()
    if (!wins.Length)
        return MsgBox(T("set.none"), "DeskTabs", "Iconi")
    sets := SetsLoad(desk), cur := 0
    for s in sets
        if (s["name"] = name)
            cur := s
    ; vorausgewaehlt: bei einer bestehenden Anordnung ihre Fenster, sonst die Fenster
    ; desselben Programms wie das oberste (meist genau die, die man gerade angeordnet hat)
    pre := Map()
    if (cur) {
        used := Map()
        for w in cur["wins"]
            if (h := SetFind(w, used))
                used[h] := true, pre[h] := true
    } else
        for w in wins
            if (w["exe"] = wins[1]["exe"])
                pre[w["hwnd"]] := true
    try gSetPick.Destroy()
    g := Gui("+AlwaysOnTop -MinimizeBox -MaximizeBox", T("set.title"))
    gSetPick := g
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 20, g.MarginY := 16
    g.Add("Text", "xm w560", T("set.pickname", desk))
    ed := g.Add("Edit", "xm y+6 w560 r1", cur ? name : T("set.defname", sets.Length + 1))
    g.Add("Text", "xm y+14 w560", T("set.picklist"))
    lv := g.Add("ListView", "xm y+6 w560 r12 Checked -Multi NoSortHdr", [T("set.col.title"), T("set.col.exe")])
    for w in wins
        lv.Add(pre.Has(w["hwnd"]) ? "Check" : "", w["title"], RegExReplace(w["exe"], "i)\.exe$"))
    lv.ModifyCol(1, 400), lv.ModifyCol(2, 130)
    ok := g.Add("Button", "xm y+16 w130 Default", T("timer.note.save"))
    no := g.Add("Button", "x+10 yp w130", T("set.cancel"))
    ok.OnEvent("Click", Save)
    no.OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    SetGuiIcon(g)
    g.Show("AutoSize Center")
    ed.Focus()

    Save(*) {
        nn := SetClean(Trim(ed.Value))
        if (nn = "")
            return
        picked := [], row := 0
        while (row := lv.GetNext(row, "Checked"))
            picked.Push(wins[row])
        if (!picked.Length)
            return
        g.Destroy()
        out := [], placed := false
        for s in SetsLoad(desk) {
            if (s["name"] = name && name != "") {           ; bestehende Anordnung (evtl. umbenannt)
                out.Push(Map("name", nn, "wins", picked)), placed := true
            } else if (s["name"] = nn) {                     ; gleicher Name: ersetzen
                if (!placed)
                    out.Push(Map("name", nn, "wins", picked)), placed := true
            } else
                out.Push(s)
        }
        if (!placed)
            out.Push(Map("name", nn, "wins", picked))
        SetsSave(desk, out)
        RebuildAll()
        ToastShow(num, T("set.saved", nn, picked.Length), 0xE8A9)
    }
}

; Umschalt + Klick: Schnappschuss neu, alles, was jetzt sichtbar ist, in seiner Stapelreihenfolge
SetOverwrite(name, *) {
    num := GetCurrentDesktop(), desk := GetDesktopNameRaw(num)
    wins := SetCapture()
    if (!wins.Length)
        return MsgBox(T("set.none"), "DeskTabs", "Iconi")
    sets := SetsLoad(desk)
    for i, s in sets
        if (s["name"] = name)
            sets[i]["wins"] := wins
    SetsSave(desk, sets)
    ToastShow(num, T("set.updated", name, wins.Length), 0xE72C)
}
SetRenameAsk(name, *) {
    desk := GetDesktopNameRaw(GetCurrentDesktop())
    ib := InputBox(T("set.renameq", name), T("set.title"), "w420 h130", name)
    nn := SetClean(Trim(ib.Value))
    if (ib.Result != "OK" || nn = "" || nn == name)
        return
    sets := SetsLoad(desk), out := []
    for s in sets
        if (s["name"] = name)
            s["name"] := nn, out.Push(s)
        else if (s["name"] != nn)
            out.Push(s)
    SetsSave(desk, out)
    RebuildAll()
}
SetDeleteAsk(name, *) {
    desk := GetDesktopNameRaw(GetCurrentDesktop())
    if (MsgBox(T("set.deleteq", name), "DeskTabs", "YesNo Icon? Default2") != "Yes")
        return
    out := []
    for s in SetsLoad(desk)
        if (s["name"] != name)
            out.Push(s)
    SetsSave(desk, out)
    RebuildAll()
}
; Fenster der Anordnung nach vorne: von unten nach oben jeweils ganz nach oben, minimierte
; ohne Aktivieren zurueck, zuletzt das oberste in den Vordergrund. HWND_TOP macht nichts
; "immer im Vordergrund" (anders als ein Einsortieren hinter ein solches Fenster).
SetRestore(name, *) {
    set := SetGet(name, &desk, &num)
    if (!set)
        return
    found := SetFound(set)
    if (!found.Length)
        return ToastShow(num, T("set.nonefound", name), 0xE8A9)
    ; Die Leiste ist nie im Vordergrund (sie soll dem Arbeitsfenster den Fokus nicht nehmen),
    ; deshalb ignoriert Windows ein blosses Nach-oben-Schieben anderer Fenster gern. WinActivate
    ; setzt sich ueber diese Sperre hinweg: jedes Fenster von unten nach oben einmal aktivieren.
    SetWinDelay(-1)
    i := found.Length
    while (i >= 1) {
        try WinActivate("ahk_id " found[i])
        i--
    }
    if (found.Length < set["wins"].Length)
        ToastShow(num, T("set.partial", name, found.Length, set["wins"].Length), 0xE8A9)
}
; Buendig ausrichten: nur die letzten Pixel Handarbeit. Die Fenster liegen schon grob, wo sie
; hin sollen; jede Kante rueckt hoechstens um TIDY_TOL der Bildschirmbreite bzw. -hoehe:
; an den Rand des Arbeitsbereichs, wenn sie so nah dran ist, und an die gegenueberliegende
; Kante eines Nachbarfensters (Spalt oder Ueberlappung, beide treffen sich in der Mitte).
; Alles, was weiter weg ist, bleibt, wie es ist. Maximierte, minimierte und zu mehr als der
; Haelfte von anderen Fenstern der Anordnung verdeckte Fenster (etwa ein breites Fenster im
; Hintergrund) fasst es nicht an. Gerechnet wird mit dem sichtbaren Rahmen
; (DWMWA_EXTENDED_FRAME_BOUNDS), in echten Pixeln je Bildschirm.
SetTidy(name, *) {
    set := SetGet(name, &desk, &num)
    if (!set)
        return
    found := SetFound(set)
    if (!found.Length)
        return ToastShow(num, T("set.nonefound", name), 0xE8A9)
    cnt := AlignWins(found, &mc)
    SetRestore(name)
    if (!cnt)
        return ToastShow(num, T("set.tidynone", name), 0xE8A1)
    ToastShow(num, T("set.tidied", name, cnt, mc), 0xE8A1)
}
; Kern von SetTidy: die Fenster (oben zuerst) buendig nachrichten. Rueckgabe: Zahl der
; bewegten Fenster, &mc: Zahl der Bildschirme
AlignWins(found, &mc := 0) {
    static TIDY_TOL := 0.05
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")   ; PER_MONITOR_AWARE_V2
    cnt := 0, mons := Map()
    try {
        items := [], above := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", 0, "Int", 0, "Ptr")
        for h in found {                                            ; found[1] liegt oben
            fr := SetFrame(h)
            rg := DllCall("CreateRectRgn", "Int", fr[1], "Int", fr[2], "Int", fr[3], "Int", fr[4], "Ptr")
            vis := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", 0, "Int", 0, "Ptr")
            DllCall("CombineRgn", "Ptr", vis, "Ptr", rg, "Ptr", above, "Int", 4)      ; RGN_DIFF
            va := RgnArea(vis), fa := (fr[3] - fr[1]) * (fr[4] - fr[2])
            DllCall("CombineRgn", "Ptr", above, "Ptr", above, "Ptr", rg, "Int", 2)    ; RGN_OR
            DllCall("DeleteObject", "Ptr", rg), DllCall("DeleteObject", "Ptr", vis)
            if (DllCall("IsZoomed", "Ptr", h) || DllCall("IsIconic", "Ptr", h) || fa <= 0 || va < fa / 2)
                continue
            mon := DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")
            mi := Buffer(40, 0), NumPut("UInt", 40, mi)
            DllCall("GetMonitorInfo", "Ptr", mon, "Ptr", mi)
            wl := NumGet(mi, 20, "Int"), wt := NumGet(mi, 24, "Int"), wr := NumGet(mi, 28, "Int"), wb := NumGet(mi, 32, "Int")
            items.Push({h: h, mon: mon, l: fr[1], t: fr[2], r: fr[3], b: fr[4]
                , nl: fr[1], nt: fr[2], nr: fr[3], nb: fr[4]
                , wl: wl, wt: wt, wr: wr, wb: wb, tx: (wr - wl) * TIDY_TOL, ty: (wb - wt) * TIDY_TOL})
        }
        DllCall("DeleteObject", "Ptr", above)
        for a in items {                                            ; an den Rand des Arbeitsbereichs
            if (Abs(a.l - a.wl) <= a.tx)
                a.nl := a.wl
            if (Abs(a.r - a.wr) <= a.tx)
                a.nr := a.wr
            if (Abs(a.t - a.wt) <= a.ty)
                a.nt := a.wt
            if (Abs(a.b - a.wb) <= a.ty)
                a.nb := a.wb
        }
        usedL := Map(), usedT := Map()
        for a in items {                                            ; rechte an linke, untere an obere Kante
            bx := 0, dx := a.tx + 1, by := 0, dy := a.ty + 1
            for b in items {
                if (b = a || b.mon != a.mon)
                    continue
                if (!usedL.Has(b.h) && Abs(a.r - b.l) < dx && Min(a.b, b.b) - Max(a.t, b.t) > Min(a.b - a.t, b.b - b.t) / 2)
                    bx := b, dx := Abs(a.r - b.l)
                if (!usedT.Has(b.h) && Abs(a.b - b.t) < dy && Min(a.r, b.r) - Max(a.l, b.l) > Min(a.r - a.l, b.r - b.l) / 2)
                    by := b, dy := Abs(a.b - b.t)
            }
            if (bx)
                m := Round((a.r + bx.l) / 2), a.nr := m, bx.nl := m, usedL[bx.h] := true
            if (by)
                m := Round((a.b + by.t) / 2), a.nb := m, by.nt := m, usedT[by.h] := true
        }
        for a in items {
            if (a.nl = a.l && a.nt = a.t && a.nr = a.r && a.nb = a.b)
                continue
            wrc := Buffer(16, 0)
            DllCall("GetWindowRect", "Ptr", a.h, "Ptr", wrc)
            dl := a.l - NumGet(wrc, 0, "Int"), dt := a.t - NumGet(wrc, 4, "Int")
            dr := NumGet(wrc, 8, "Int") - a.r, db := NumGet(wrc, 12, "Int") - a.b
            DllCall("SetWindowPos", "Ptr", a.h, "Ptr", 0, "Int", a.nl - dl, "Int", a.nt - dt
                , "Int", (a.nr - a.nl) + dl + dr, "Int", (a.nb - a.nt) + dt + db, "UInt", 0x0214)   ; NOZORDER|NOACTIVATE
            cnt++, mons[a.mon] := true
        }
    }
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    mc := mons.Count
    return cnt
}
; Griff: Strg + Klick richtet alle sichtbaren Fenster des Desktops buendig aus (ohne Anordnung)
DeskAlign(*) {
    num := GetCurrentDesktop()
    cnt := AlignWins(ZOrderCurrent(40), &mc)
    ToastShow(num, cnt ? T("desk.aligned", cnt, mc) : T("desk.alignnone"), 0xE8A1)
}
; Griff: Alt + Klick verteilt die Claude-Chats jedes Bildschirms (wie Alt + Klick auf eine Kachel)
DeskEven(*) {
    num := GetCurrentDesktop()
    cl := NotMinimized(ClaudeDeskChats(num, &panes, &mains))  ; maximierte Chats werden mit eingeordnet
    if (!cl.Length)
        return ToastShow(num, T("desk.evennone"), 0xE8A9)
    ClaudeMainsFront(mains, num)                     ; Hauptfenster weiterer Instanzen: maximiert, vorne (Chats kommen darueber)
    ClaudePanesBack(panes)
    cnt := TileEven(cl, true, &mc)
    SetWinDelay(-1)
    for h in cl
        try WinActivate("ahk_id " h)
    ToastShow(num, T("desk.evened", cnt, mc), 0xECA5)
}
; Gleich breit verteilen (nur mit Claude-Code-Funktionen): die Claude-Fenster der Anordnung und
; alle uebrigen Claude-Chats des Desktops (damit alle gleichzeitig sichtbar sind) grob in
; die gewuenschte Reihenfolge ziehen (uebereinander = halbe Hoehe), TileEven macht den Rest.
; Andere Programme, Vollbild-Fenster (maximiert oder fast bildschirmgross) und minimierte
; bleiben, wie sie sind.
SetEven(name, *) {
    set := SetGet(name, &desk, &num)
    if (!set)
        return
    found := SetFound(set)
    if (!found.Length)
        return ToastShow(num, T("set.nonefound", name), 0xE8A9)
    cl := [], seen := Map()                                     ; nur die Claude-Fenster
    for h in found
        try if (WinGetProcessName("ahk_id " h) = "claude.exe" && !ClaudeIsMain(h) && !ClaudePaneWin(h))
            cl.Push(h), seen[h] := true
    for h in ClaudeDeskChats(num, &panes, &mains)               ; dazu alle uebrigen Chats des Desktops
        if (!seen.Has(h))
            cl.Push(h), seen[h] := true
    ClaudeMainsFront(mains, num)
    ClaudePanesBack(panes)
    cnt := TileEven(NotMinimized(cl), true, &mc)          ; maximierte Chats werden mit eingeordnet
    SetRestore(name)
    ToastShow(num, T("set.evened", name, cnt, mc), 0xECA5)
}
NotMinimized(list) {
    out := []
    for h in list
        if (!DllCall("IsIconic", "Ptr", h))
            out.Push(h)
    return out
}
; Gleich verteilen, je Bildschirm dort, wo die Fenster gerade liegen (kein Fenster wechselt
; den Bildschirm; das maximierte Claude-Hauptfenster bleibt dahinter): nebeneinander in der
; Reihenfolge von links nach rechts, volle Hoehe, buendig. Uebereinander (halbe Hoehe) kommt ein
; Fenster, das man unter ein anderes gezogen hat (Oberkante in der unteren Haelfte, waagerecht
; zur Haelfte deckungsgleich), sonst nur im Notfall: Je Bildschirm passen hoechstens so viele
; Spalten, wie
; TileMinW(true) (Pixel bei 100 %) erlaubt (3440 -> 5, 2560 -> 4, 1920 -> 3); sind es mehr, werden
; die beiden schmalsten Nachbarspalten (von rechts) zusammengelegt.
; force: maximierte/minimierte Fenster erst normal machen statt sie auszulassen.
; Rueckgabe: Zahl der verteilten Fenster, &mc: Zahl der Bildschirme
TileEven(list, force, &mc := 0) {
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")   ; PER_MONITOR_AWARE_V2
    mons := Map(), cnt := 0
    try {
        for h in list {
            if (DllCall("IsIconic", "Ptr", h) || DllCall("IsZoomed", "Ptr", h)) {
                if (!force)
                    continue
                DllCall("ShowWindow", "Ptr", h, "Int", 9)          ; SW_RESTORE: aus maximiert/minimiert erst normal
            }
            mon := DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")
            if (!mons.Has(mon))
                mons[mon] := {own: []}
            fr := SetFrame(h)
            mons[mon].own.Push({h: h, l: fr[1], t: fr[2], r: fr[3], b: fr[4]})
        }
        for mon, grp in mons {
            mi := Buffer(40, 0), NumPut("UInt", 40, mi)
            DllCall("GetMonitorInfo", "Ptr", mon, "Ptr", mi)
            wl := NumGet(mi, 20, "Int"), wt := NumGet(mi, 24, "Int"), wr := NumGet(mi, 28, "Int"), wb := NumGet(mi, 32, "Int")
            items := grp.own                                    ; jedes Fenster eine Spalte, links vor rechts;
            SortBy(items, (a1, a2) => (a1.l - a2.l) || (a1.t - a2.t))
            cols := [], lower := []                             ; Spalten: {l, r, wins}
            for it in items                                     ; Oberkante in der unteren Haelfte: gehoert
                (it.t >= wt + (wb - wt) * 0.45 ? lower : cols).Push(it)   ; unter das Fenster darueber
            for i, it in cols
                cols[i] := {l: it.l, r: it.r, wins: [it]}
            for it in lower {
                hit := 0, best := 0
                for c in cols {
                    ov := Min(c.r, it.r) - Max(c.l, it.l)
                    if (ov > best && ov >= Min(c.r - c.l, it.r - it.l) / 2)
                        hit := c, best := ov
                }
                if (hit)
                    hit.wins.Push(it)
                else
                    cols.Push({l: it.l, r: it.r, wins: [it]})
            }
            SortBy(cols, (c1, c2) => c1.l - c2.l)
            dpi := 96, dpy := 96
            try DllCall("shcore\GetDpiForMonitor", "Ptr", mon, "Int", 0, "UInt*", &dpi, "UInt*", &dpy)
            maxc := Max(1, Floor((wr - wl) * 96 / dpi / TileMinW(true)))   ; hier von Hand hingezogen: enger erlaubt
            while (cols.Length > maxc) {                        ; Notfall: Nachbarn stapeln
                bi := 0, bn := 0
                Loop cols.Length - 1 {
                    i := cols.Length - A_Index                  ; von rechts
                    n := cols[i].wins.Length + cols[i + 1].wins.Length
                    if (!bi || n < bn)
                        bi := i, bn := n
                }
                for it in cols[bi + 1].wins
                    cols[bi].wins.Push(it)
                cols.RemoveAt(bi + 1)
            }
            ; Breite: bei wenigen Fenstern hoechstens ein Drittel (auf jedem Bildschirm), ab drei
            ; fuellen sie den Bildschirm, erst ab vier werden sie schmaler. Ein Chat mit offenem
            ; Seitenbrowser zaehlt doppelt; steht er allein auf einem seitlichen Bildschirm, bekommt
            ; er die ganze Breite. Begonnen wird an der Seite zum Hauptbildschirm: dort und darueber
            ; links, auf einem linken Bildschirm rechts.
            ; Auf dem Hauptbildschirm (und darueber) bekommen neben einem Chat mit Seitenbrowser die
            ; anderen Chats nur die kleinste Spaltenbreite (1/maxc), der Rest geht an den Seitenbrowser.
            nc := cols.Length, k := Max(1, Min(3, maxc - 1)), sumw := 0, np := 0
            for c in cols {
                c.w := 1
                for it in c.wins
                    if (ClaudeSidePane(it.h))
                        c.w := 2
                sumw += c.w, np += (c.w = 2)
            }
            MonitorGetWorkArea(MonitorGetPrimary(), &pl, &pt, &pr, &pb)
            side := (wl >= pr || wr <= pl)
            if (!side && np && np < nc && nc - np < maxc) {
                small := (wr - wl) / maxc, big := ((wr - wl) - small * (nc - np)) / np
                for c in cols
                    c.px := (c.w = 2) ? big : small
                sx := wl
            } else {
                cw := (side && nc = 1 && cols[1].w = 2) ? (wr - wl) / 2 : (wr - wl) / Max(sumw, k)
                for c in cols
                    c.px := cw * c.w
                sx := (wr <= pl) ? wr - cw * sumw : wl
            }
            acc := sx
            for ci, c in cols {
                x0 := Round(acc), acc += c.px, x1 := Round(acc)
                nr := c.wins.Length
                for ri, it in c.wins {
                    y0 := wt + Round((wb - wt) * (ri - 1) / nr), y1 := wt + Round((wb - wt) * ri / nr)
                    PlaceFrame(it.h, x0, y0, x1, y1), cnt++
                }
            }
        }
    }
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    mc := mons.Count
    return cnt
}
; Ein einzelnes Fenster auf einem Bildschirm bekommt nur eine Spaltenbreite statt der ganzen
; Breite, an der Innenseite zum Hauptbildschirm: rechts von ihm am linken Rand, links von ihm
; am rechten Rand; auf dem Hauptbildschirm (und darueber/darunter) mittig.
; wl/wr: Arbeitsbereich, maxc: Spalten
SingleSlot(wl, wr, maxc, &x0, &x1) {
    w := Round((wr - wl) / Max(1, maxc))
    MonitorGetWorkArea(MonitorGetPrimary(), &pl, &pt, &pr, &pb)
    if (wl >= pr)
        x0 := wl, x1 := wl + w
    else if (wr <= pl)
        x0 := wr - w, x1 := wr
    else
        x0 := wl + (wr - wl - w) // 2, x1 := x0 + w
}

; ---------------------------- Claude-Code-Funktionen ----------------------------
; Abschaltbar (Weitere Einstellungen, Standard aus). Die Chat-Fenster der Claude-App tragen
; den Projektkuerzel in eckigen Klammern im Titel, z. B. "🧭 [ACME] 1. Website"; daran
; erkennt DeskTabs sie, auch nach dem Umbenennen und bei neuen Chats.
; Kuerzel eines Desktops: [ClaudeTags] in settings.ini, sonst (mit num) das haeufigste Kuerzel
; der Chats, die gerade dort liegen, sonst das haeufigste in seinen Anordnungen, sonst der
; Desktop-Name. Ohne num (Desktop zu einem Kuerzel suchen) zaehlen nur Einstellung und Anordnungen.
; Menue-Symbol der Claude-Funktionen: das Icon der Claude-App (Pfad aus einem laufenden
; Claude-Fenster), sonst ein Symbol aus der Schrift
ClaudeGlyph() {
    static path := ""
    if (path = "") {
        dhw := A_DetectHiddenWindows
        DetectHiddenWindows(true)
        try for h in WinGetList("ahk_exe claude.exe")
            if (path := ProcessGetPath(WinGetPID(h)))
                break
        DetectHiddenWindows(dhw)
    }
    return path != "" ? "ico:" path : "ECA5"
}
; Icon einer Programmdatei in Groesse sz (je Pfad und Groesse einmal geladen); 0 = keins
OdExeIcon(path, sz) {
    static cache := Map()
    k := path "|" sz
    if (!cache.Has(k)) {
        hi := 0
        try hi := LoadPicture(path, "w" sz " h" sz " Icon1", &ty)
        cache[k] := hi
    }
    return cache[k]
}
; Alle Kuerzel eines Desktops: in der Einstellung durch Komma oder Semikolon getrennt (ein
; Desktop kann mehrere Projekte tragen, etwa "Standard" fuer private Projekte), sonst das eine
; ermittelte Kuerzel
ClaudeTagList(desk, num := -1) {
    v := IniLookup("ClaudeTags", desk), out := []
    for tg in StrSplit(v, [",", ";"], " `t")
        if (tg != "")
            out.Push(tg)
    if (!out.Length)
        out.Push(ClaudeTag(desk, num))
    return out
}
; Traegt der Titel eines der Kuerzel in eckigen Klammern?
ClaudeTitleHasTag(title, tags) {
    for tg in tags
        if (InStr(title, "[" tg "]"))
            return true
    return false
}
; Alle ausgedockten Claude-Fenster schliessen (Chats und Bereiche, auf allen Desktops, jeder
; Instanz), nur die Hauptfenster bleiben. Danach startet die Claude-App nicht mehr mit einem
; Schwall alter Fenster auf einem Desktop. Mit Rueckfrage, die Chats selbst bleiben in der App.
ClaudeCloseChats(*) {
    list := [], dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)                       ; Fenster anderer Desktops gelten sonst als versteckt
    try for h in WinGetList("ahk_exe claude.exe") {
        if (!(WinGetStyle(h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr")
            || (WinGetExStyle(h) & 0x80))           ; unsichtbar, Unterfenster, Werkzeugfenster
            continue
        if (ClaudeIsMain(h) || PinState(h) >= 1)    ; Hauptfenster bleiben
            continue
        list.Push(h)
    }
    cur := GetCurrentDesktop()
    if (!list.Length) {
        DetectHiddenWindows(dhw)
        return ToastShow(cur, T("claude.closenone"), 0xE8A9)
    }
    if (MsgBox(T("claude.closeask", list.Length), "DeskTabs", 0x24) != "Yes") {
        DetectHiddenWindows(dhw)
        return
    }
    for h in list
        try PostMessage(0x10, 0, 0, , "ahk_id " h)  ; WM_CLOSE, wie das X des Fensters
    DetectHiddenWindows(dhw)
    ToastShow(cur, T("claude.closed", list.Length), 0xECA5)
}
; Status der Claude-Sitzungen je Desktop. Die Seitenleiste jedes Claude-Hauptfensters (jede
; Instanz hat eins) nennt zu jeder Sitzung ihren Zustand am Ende des Namens, z. B.
; "🏢 [visuplus] 10. GEO Warte auf Eingabe". Das Auslesen (UI Automation, ~0,4 s) laeuft in
; einem eigenen Hilfsprozess (DeskTabs /claudestat), damit die Leiste dabei nicht stockt; er
; schickt alle 10 s je Kuerzel die Zahlen w (wartet auf Eingabe), r (laeuft), u (ungelesen).
; Nur mit eingeschalteten Claude-App-Funktionen. Ausgedockte Fenster braucht es dafuer nicht.
ClaudeStatStart() {
    static pid := 0
    if (!CONF["ClaudeCode"] || (pid && ProcessExist(pid)))
        return
    try Run(A_IsCompiled ? '"' A_ScriptFullPath '" /claudestat ' A_ScriptHwnd
        : '"' A_AhkPath '" "' A_ScriptFullPath '" /claudestat ' A_ScriptHwnd, , , &pid)
}
ClaudeStatHelper(parent) {
    DetectHiddenWindows(true)
    try WinSetTitle("DeskTabs Claude-Status", "ahk_id " A_ScriptHwnd)   ; damit ihn ein Neustart nicht fuer die Leiste haelt
    uia := ComObject("{e22ad333-b25f-460c-83d0-0581107395c9}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
    v := Buffer(24, 0), NumPut("UShort", 3, v, 0), NumPut("Int", 50000, v, 8)   ; Button
    cond := 0
    ComCall(23, uia, "Int", 30003, "Ptr", v, "Ptr*", &cond)
    last := "-"
    Loop {
        if (!parent || !WinExist("ahk_id " parent))
            ExitApp
        if (IniRead(CONF["IniPath"], "View", "ClaudeCode", "0") != "1")
            ExitApp                                          ; Funktionen aus: nichts mehr lesen
        seen := Map()
        try for h in WinGetList("ahk_exe claude.exe") {
            if (WinGetTitle(h) != "Claude" || !(WinGetStyle(h) & 0x10000000))
                continue
            el := 0, arr := 0, n := 0
            ComCall(6, uia, "Ptr", h, "Ptr*", &el)
            ComCall(6, el, "Int", 4, "Ptr", cond, "Ptr*", &arr)
            ComCall(3, arr, "Int*", &n)
            Loop n {
                e := 0, nm := 0
                ComCall(4, arr, "Int", A_Index - 1, "Ptr*", &e)
                ComCall(23, e, "Ptr*", &nm)
                s := nm ? StrGet(nm, "UTF-16") : ""
                if (nm)
                    DllCall("OleAut32\SysFreeString", "Ptr", nm)
                ObjRelease(e)
                if (!RegExMatch(s, "^(.*?)\s+(Warte auf Eingabe|Waiting for input|Läuft|Running)$", &m) || seen.Has(m[1]))
                    continue
                seen[m[1]] := (m[2] = "Läuft" || m[2] = "Running") ? "r" : "w"
            }
            ObjRelease(arr), ObjRelease(el)
        }
        msg := ""                                            ; je Sitzung: Name, w (wartet) oder r (laeuft)
        for nm2, st in seen
            msg .= nm2 "`t" st "`n"
        if (msg != last) {
            cds := Buffer(A_PtrSize * 3, 0)
            NumPut("UPtr", 0x44545354, cds, 0), NumPut("UInt", (StrLen(msg) + 1) * 2, cds, A_PtrSize)
            NumPut("Ptr", StrPtr(msg), cds, A_PtrSize * 2)
            try {
                SendMessage(0x4A, 0, cds.Ptr, , "ahk_id " parent, , , , 3000)
                last := msg
            }
        }
        Sleep(10000)
    }
}
; Ergebnis des Hilfsprozesses auswerten. Zuordnung (Hennings Regel): Hat eine Sitzung ein
; ausgedocktes Fenster, gehoert sie zu dessen Desktop; lebt sie nur im Hauptfenster, zum
; Standard-Desktop. Je Desktop zaehlt w (wartet auf Eingabe) und r (laeuft). Laeuft auf einem
; Desktop nichts mehr, nachdem dort etwas lief, merkt sich gClaudeDone das, bis man ihn besucht.
ClaudeStatApply(msg) {
    global gClaudeStat, gClaudeDone, gCurrent, gClaudeWho
    stat := Map(), who := Map()
    if (CONF["ClaudeCode"]) {
        winDesk := Map(), dhw := A_DetectHiddenWindows, home := HomeDeskNum()
        DetectHiddenWindows(true)
        try for h in WinGetList("ahk_exe claude.exe") {
            if (!(WinGetStyle(h) & 0x10000000) || (WinGetExStyle(h) & 0x80) || ClaudeIsMain(h))
                continue
            winDesk[WinTitleSafe(h)] := VD("GetWindowDesktopNumber", "Ptr", h, "Int")
        }
        DetectHiddenWindows(dhw)
        Loop Parse, msg, "`n" {
            f := StrSplit(A_LoopField, "`t")
            if (f.Length < 2)
                continue
            d := winDesk.Has(f[1]) ? winDesk[f[1]] : home
            if (d < 0)
                continue
            if (!stat.Has(d))
                stat[d] := {w: 0, q: 0, r: 0}, who[d] := []
            k := (f[2] = "r" || f[2] = "q") ? f[2] : "w"
            if (k = "r")
                stat[d].r += 1
            else if (k = "q")
                stat[d].q += 1
            else
                stat[d].w += 1
            who[d].Push({title: f[1], st: k})
        }
    }
    for d, old in gClaudeStat                           ; war dort etwas am Laufen und ist jetzt alles still?
        if (old.r > 0 && (!stat.Has(d) || stat[d].r = 0) && d != gCurrent)
            gClaudeDone[d] := true
    for d, st in stat
        if (st.r > 0 && gClaudeDone.Has(d))
            gClaudeDone.Delete(d)                       ; laeuft wieder
    gClaudeStat := stat, gClaudeWho := who
    ClaudePulseUpdate()
    RenderBar(true)
}
; ------------------------- Claude-Status per Plugin (Hooks) -------------------------
; Statt die Seitenleiste auszulesen, meldet Claude Code selbst: Das Plugin "desktabs-status"
; startet bei jedem Ereignis "DeskTabs /hook" (asynchron, Claude wartet nicht). Der Hook liest
; das Ereignis von stdin, schreibt den Stand der Sitzung in eine kleine Datei und meldet ihn der
; laufenden Leiste. Die Leiste findet ueber die Sitzungsdateien der Claude-App den Titel der
; Sitzung (= Fenstertitel) und damit den Desktop. Laeuft das Plugin, schweigt der Hilfsprozess.
ClaudeHookDir() => EnvGet("LOCALAPPDATA") "\DeskTabs\claude-status"
ClaudeHookMain() {
    OnError((*) => (ExitApp(), 1))                     ; ein Hook zeigt nie ein Fehlerfenster
    js := ""
    try js := FileOpen("*", "r", "UTF-8").Read()
    sid := JsonField(js, "session_id"), ev := JsonField(js, "hook_event_name"), tool := JsonField(js, "tool_name")
    if (sid = "" || !RegExMatch(sid, "^[\w-]+$"))
        ExitApp
    st := (ev = "UserPromptSubmit" || ev = "PostToolUse" || ev = "PostToolUseFailure") ? "r"
        : (ev = "PermissionRequest" || (ev = "PreToolUse" && tool = "AskUserQuestion")) ? "w"
        : (ev = "Stop" || ev = "StopFailure") ? "d" : (ev = "SessionEnd") ? "x" : ""
    if (st = "")
        ExitApp
    ; Fertig, aber die letzte Antwort endet mit einer Frage ("Soll ich ... umstellen?"): eine offene
    ; Frage ohne Dialog (Henning 24.11.: orange, rot bleibt echten Dialogen vorbehalten)
    if (st = "d" && RegExMatch(Trim(StrReplace(JsonField(js, "last_assistant_message"), "*", ""), " `t`r`n"), "\?\s*$"))
        st := "q"
    stamp := A_Now Format("{:03}", A_MSec), dir := ClaudeHookDir(), f := dir "\" sid ".txt"
    try DirCreate(dir)
    old := ""
    try old := FileRead(f, "UTF-8")
    p := StrSplit(old, "|")
    if (p.Length > 1 && StrCompare(p[2], stamp) > 0)  ; spaeter gestartetes Ereignis war schneller: nichts tun
        ExitApp
    try FileOpen(f, "w", "UTF-8-RAW").Write(st "|" stamp)
    if (h := OtherInstance()) {
        msg := sid "`t" st "`t" stamp
        cds := Buffer(A_PtrSize * 3, 0)
        NumPut("UPtr", 0x4448484B, cds, 0), NumPut("UInt", (StrLen(msg) + 1) * 2, cds, A_PtrSize)
        NumPut("Ptr", StrPtr(msg), cds, A_PtrSize * 2)
        try SendMessage(0x4A, 0, cds.Ptr, , "ahk_id " h, , , , 1000)
    }
    ExitApp
}
; besitzergreifende Quantoren: sonst laeuft PCRE bei langen Texten (letzte Antwort) in sein
; Rekursionslimit (Fehler -21, gemeldet 23.11.)
JsonField(js, key) => RegExMatch(js, '"' key '"\s*:\s*"((?:[^"\\]++|\\.)*+)"', &m) ? JsonUnescape(m[1]) : ""
JsonUnescape(s) {
    while RegExMatch(s, "\\u([0-9a-fA-F]{4})", &m)
        s := StrReplace(s, m[0], Chr(Integer("0x" m[1])), , , 1)
    return StrReplace(StrReplace(StrReplace(StrReplace(s, '\"', '"'), "\/", "/"), "\n", " "), "\\", "\")
}
; Leiste: Stand je Sitzung aus den Dateien (beim Start) und aus den Meldungen der Hooks
ClaudeHookLoad() {
    global gHookSess, gHookActive
    Loop Files ClaudeHookDir() "\*.txt" {
        p := StrSplit(FileRead(A_LoopFileFullPath, "UTF-8"), "|")
        if (p.Length > 1)
            gHookSess[SubStr(A_LoopFileName, 1, -4)] := {st: p[1], t: p[2]}
        gHookActive := true
    }
    if (gHookActive)
        ClaudeHookOn()
}
ClaudeHookMsg(s) {
    global gHookSess
    f := StrSplit(s, "`t")
    if (f.Length < 3)
        return
    if (gHookSess.Has(f[1]) && StrCompare(gHookSess[f[1]].t, f[3]) > 0)
        return
    gHookSess[f[1]] := {st: f[2], t: f[3]}
    ClaudeHookOn()
    ClaudeHookRecalc()
}
; Plugin aktiv: Hilfsprozess beenden, Stand regelmaessig neu zuordnen (Fenster wandern zwischen Desktops)
ClaudeHookOn() {
    global gHookActive := true
    dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try WinClose("DeskTabs Claude-Status ahk_class AutoHotkey")
    DetectHiddenWindows(dhw)
    SetTimer(ClaudeHookRecalc, 15000)
    SetTimer(() => ClaudeHookRecalc(), -1500)       ; gleich einmal, nicht erst nach 15 s
}
ClaudeHookRecalc() {
    global gHookSess
    if (!CONF["ClaudeCode"])
        return ClaudeStatApply("")
    msg := "", now := A_Now
    ; Die Dateien sind massgeblich, die Meldungen nur der schnelle Weg: Ging eine verloren (Leiste
    ; beschaeftigt oder haengend, 1 s Zeitlimit), stand ein Punkt sonst bis zu 90 Minuten falsch
    ; (grau auf visuplus, 24.11.). Nur Dateien der letzten 12 Stunden, das sind wenige.
    try Loop Files ClaudeHookDir() "\*.txt" {
        if (DateDiff(now, A_LoopFileTimeModified, "Hours") > 12)
            continue
        sid := SubStr(A_LoopFileName, 1, -4), p := ""
        try p := StrSplit(FileRead(A_LoopFileFullPath, "UTF-8"), "|")
        if (IsObject(p) && p.Length > 1 && (!gHookSess.Has(sid) || StrCompare(p[2], gHookSess[sid].t) > 0))
            gHookSess[sid] := {st: p[1], t: p[2]}
    }
    for sid, v in gHookSess {
        if (v.st != "r" && v.st != "w" && v.st != "q")
            continue
        age := DateDiff(now, SubStr(v.t, 1, 14), "Minutes")
        if ((v.st = "r" && age > 90) || ((v.st = "w" || v.st = "q") && age > 720))
            continue                                    ; haengengeblieben (App geschlossen, Absturz)
        if ((title := ClaudeSessionTitle(sid)) != "" && !ClaudeSessionHidden(sid))
            msg .= title "`t" v.st "`n"
    }
    ClaudeStatApply(msg)
}
; Titel einer Sitzung aus den Sitzungsdateien der Claude-App (je Instanz ein Profilordner)
ClaudeSessionTitle(sid) {
    static cache := Map(), scanned := 0
    if (A_TickCount - scanned > 600000)                 ; alle 10 Minuten frisch (Umbenennen)
        cache := Map(), scanned := 0
    if (cache.Has(sid))
        return cache[sid]
    if (scanned && A_TickCount - scanned < 20000)
        return ""
    scanned := A_TickCount
    for dir in ClaudeSessionDirs()
        Loop Files dir "\*.json", "R" {
            head := ""
            try {
                fo := FileOpen(A_LoopFileFullPath, "r", "UTF-8")
                head := fo.Read(4000), fo.Close()
            }
            if (RegExMatch(head, '"cliSessionId"\s*:\s*"([^"]+)"', &a) && RegExMatch(head, '"title"\s*:\s*"((?:[^"\\]++|\\.)*+)"', &b))
                cache[a[1]] := JsonUnescape(b[1]), ClaudeSessionPath(a[1], A_LoopFileFullPath)
        }
    return cache.Has(sid) ? cache[sid] : ""
}
; Pfad der Sitzungsdatei merken bzw. abfragen (fuer ClaudeSessionHidden)
ClaudeSessionPath(sid, path := "") {
    static paths := Map()
    if (path != "")
        return paths[sid] := path
    return paths.Has(sid) ? paths[sid] : ""
}
; Steht die Sitzung nicht als offener Chat in der Seitenleiste? Laeufe geplanter Aufgaben (nur unter
; "Scheduled") und archivierte Chats zeigen keinen Punkt (Henning 24.11.: Punkte nur fuer Chats, die er
; vor sich hat). Je Sitzung hoechstens alle 5 Minuten gelesen, Archivieren kann sich aendern.
ClaudeSessionHidden(sid) {
    static seen := Map()
    if (seen.Has(sid) && A_TickCount - seen[sid].t < 300000)
        return seen[sid].v
    p := ClaudeSessionPath(sid), txt := ""
    if (p = "")
        return false
    try txt := FileRead(p, "UTF-8")
    v := RegExMatch(txt, '"scheduledTaskId"\s*:\s*"[^"]+"') > 0 || RegExMatch(txt, '"isArchived"\s*:\s*true') > 0
    seen[sid] := {v: v, t: A_TickCount}
    return v
}
ClaudeSessionDirs() {
    out := [EnvGet("APPDATA") "\Claude\claude-code-sessions"], seen := Map(), dhw := A_DetectHiddenWindows
    seen[out[1]] := true
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe")
        if (ClaudeIsMain(h) && (inst := ClaudeInstance(h)) != "" && !seen.Has(d := inst "\claude-code-sessions"))
            out.Push(d), seen[d] := true
    DetectHiddenWindows(dhw)
    return out
}
; Menue der Claude-Kachel: Plugin-Dateien erzeugen (mit den Pfaden dieser DeskTabs-Installation)
ClaudePluginWrite(*) {
    base := EnvGet("LOCALAPPDATA") "\DeskTabs\claude-plugin", pl := base "\desktabs-status"
    J(s) => StrReplace(StrReplace(s, "\", "\\"), '"', '\"')
    cmd := A_IsCompiled ? A_ScriptFullPath : A_AhkPath
    args := A_IsCompiled ? '["/hook"]' : '["' J(A_ScriptFullPath) '", "/hook"]'
    hk := '{ "type": "command", "command": "' J(cmd) '", "args": ' args ', "async": true, "timeout": 10 }'
    ev := ""
    for e in ["UserPromptSubmit", "PermissionRequest", "PostToolUse", "PostToolUseFailure", "Stop", "StopFailure", "SessionEnd"]
        ev .= '    "' e '": [ { "hooks": [ ' hk ' ] } ],`n'
    ev .= '    "PreToolUse": [ { "matcher": "AskUserQuestion", "hooks": [ ' hk ' ] } ]`n'
    try {
        DirCreate(pl "\.claude-plugin"), DirCreate(pl "\hooks"), DirCreate(base "\.claude-plugin")
        FileOpen(base "\.claude-plugin\marketplace.json", "w", "UTF-8-RAW").Write('{`n  "name": "desktabs",`n  "owner": { "name": "DeskTabs" },`n  "plugins": [ { "name": "desktabs-status", "source": "./desktabs-status", "description": "Reports the state of Claude Code sessions to DeskTabs" } ]`n}`n')
        FileOpen(pl "\.claude-plugin\plugin.json", "w", "UTF-8-RAW").Write('{`n  "name": "desktabs-status",`n  "version": "1.0.0",`n  "description": "Reports the state of Claude Code sessions (running, waiting for you, finished) to DeskTabs, which shows it on the desktop tabs."`n}`n')
        FileOpen(pl "\hooks\hooks.json", "w", "UTF-8-RAW").Write('{`n  "hooks": {`n' ev '  }`n}`n')
    } catch as e
        return MsgBox(T("plugin.fail", e.Message), "DeskTabs", 0x30)
    ClaudePluginDialog(base)
}
; Fenster nach dem Anlegen: Befehle zum Markieren und Kopieren, oder gleich installieren (in einer
; sichtbaren Konsole, damit man sieht, was passiert; gilt fuer die Standard-Instanz von Claude)
ClaudePluginDialog(base) {
    cmds := 'claude plugin marketplace add "' base '"`r`nclaude plugin install desktabs-status@desktabs'
    g := Gui("+AlwaysOnTop -MinimizeBox -MaximizeBox", "DeskTabs")
    g.SetFont("s10", "Segoe UI")
    g.AddText("w520", T("plugin.intro", base))
    g.SetFont("s10", "Consolas")
    g.AddEdit("w520 r3 ReadOnly -Wrap", cmds)
    g.SetFont("s10", "Segoe UI")
    g.AddText("w520 y+10", T("plugin.after"))
    g.AddButton("w170 Default", T("plugin.install")).OnEvent("Click", (*) => (g.Destroy(), Run(A_ComSpec ' /k claude plugin marketplace add "' base '" && claude plugin install desktabs-status@desktabs && echo. && echo ' T("plugin.restart"))))
    g.AddButton("x+10 w170", T("plugin.copy")).OnEvent("Click", (*) => (A_Clipboard := cmds, ToolTip(T("plugin.copied")), SetTimer(() => ToolTip(), -1500)))
    g.AddButton("x+10 w160", T("plugin.close")).OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.Show()
}
; Ein Signal oben rechts im Tab, nach Wichtigkeit: rot = eine Sitzung wartet auf Deine
; Entscheidung (dazu ein roter Rahmen um den Tab), gelb = hier lief etwas und ist fertig
; (bis Du den Desktop besuchst), gruen = es laeuft etwas (Normalzustand, dezent).
ClaudeSignal(num) {
    global gClaudeStat, gClaudeDone
    st := gClaudeStat.Has(num) ? gClaudeStat[num] : 0
    return (st && st.w > 0) ? "w" : (st && st.HasOwnProp("q") && st.q > 0) ? "q" : gClaudeDone.Has(num) ? "d" : (st && st.r > 0) ? "r" : ""
}
DrawClaudeSignal(g, sig, right, top, under) {
    global gClaudePulse
    d := Max(6, px(9)), rg := Max(1, px(1.5)), a := 255
    col := (sig = "w") ? 0xE5242B : (sig = "q") ? 0xF06A1E : (sig = "d") ? 0xF2B600 : 0x8A857C
    if (sig = "r")                                      ; laeuft: grauer Punkt, der wie in der Claude-App pulsiert
        d := Max(5, px(7)), a := gClaudePulse ? 255 : 90
    FillRoundRect(g, right - d - rg, top - rg, d + 2 * rg, d + 2 * rg, d / 2 + rg, ARGB(under))   ; Freistellung
    FillRoundRect(g, right - d, top, d, d, d / 2, ARGB(col, a))
}
; Takt fuer das Pulsieren, nur solange irgendwo etwas laeuft; ohne Windows-Animationen ruhig
ClaudePulseTick() {
    global gClaudePulse := !gClaudePulse
    RenderBar(true)
}
ClaudePulseUpdate() {
    global gClaudeStat, gClaudePulse
    any := false
    for d, st in gClaudeStat
        any := any || (st.r > 0 && ClaudeSignal(d) = "r")
    anim := 1
    DllCall("SystemParametersInfo", "UInt", 0x1042, "UInt", 0, "Int*", &anim, "UInt", 0)   ; SPI_GETCLIENTAREAANIMATION
    if (any && anim)
        SetTimer(ClaudePulseTick, 700)
    else
        SetTimer(ClaudePulseTick, 0), gClaudePulse := true
}
; Kuerzel der Chats, die auf Desktop num liegen, mit Anzahl, die haeufigsten zuerst
ClaudeTagsFound(num) {
    cnt := Map(), out := []
    for h in ClaudeDeskChats(num)
        if (RegExMatch(WinGetTitle("ahk_id " h), "\[([^\]]+)\]", &m))
            cnt[m[1]] := (cnt.Has(m[1]) ? cnt[m[1]] : 0) + 1
    for k, n in cnt
        out.Push({tag: k, n: n})
    SortBy(out, (a1, a2) => a2.n - a1.n)
    return out
}
; Kuerzel eines Desktops per Eingabe festlegen (leer = wieder automatisch ermitteln)
ClaudeTagPrompt(num := -1, *) {
    if (num < 0)
        num := GetCurrentDesktop()
    raw := GetDesktopNameRaw(num), cur := IniLookup("ClaudeTags", raw)
    ; Vorschlag aus den Chats, die gerade hier liegen: alle Kuerzel in eckigen Klammern,
    ; das haeufigste zuerst. Ist schon etwas eingetragen, steht der Vorschlag nur im Hinweis.
    found := ClaudeTagsFound(num), sug := "", info := ""
    for f in found
        sug .= (sug = "" ? "" : ", ") f.tag, info .= (info = "" ? "" : ", ") f.tag " (" f.n ")"
    if (cur = "")
        cur := (sug != "") ? sug : ClaudeTag(raw, num)
    txt := T("prompt.ctag.text") (info != "" ? "`n`n" T("prompt.ctag.found", info) : "")
    ib := InputBox(txt, T("prompt.ctag.title", raw), "w460 h" (info != "" ? 190 : 150), cur)
    if (ib.Result != "OK")
        return
    v := Trim(RegExReplace(ib.Value, "\s*[,;]\s*", ", "), " ,")
    v = "" ? IniDelLoose("ClaudeTags", raw) : IniSet("ClaudeTags", raw, v)
}
ClaudeTag(desk, num := -1) {
    v := IniLookup("ClaudeTags", desk)
    if (v != "")
        return Trim(StrSplit(v, [",", ";"])[1])
    cnt := Map(), best := "", bn := 0
    if (num >= 0) {                                             ; zuerst die Chats, die gerade dort liegen
        for h in ClaudeDeskChats(num)
            if (RegExMatch(WinGetTitle("ahk_id " h), "\[([^\]]+)\]", &m))
                cnt[m[1]] := (cnt.Has(m[1]) ? cnt[m[1]] : 0) + 1
        for k, n in cnt
            if (n > bn)
                best := k, bn := n
        if (best != "")
            return best
    }
    for s in SetsLoad(desk)
        for w in s["wins"]
            if (w["exe"] = "claude.exe" && RegExMatch(w["title"], "\[([^\]]+)\]", &m))
                cnt[m[1]] := (cnt.Has(m[1]) ? cnt[m[1]] : 0) + 1
    for k, n in cnt
        if (n > bn)
            best := k, bn := n
    return best != "" ? best : desk
}
; Ausgedocktes Artefakt-Fenster der Claude-App (heisst immer nur "Artefakte")
ClaudeIsArt(ti) => (ti == "Artefakte" || ti == "Artifacts")
; Projektkuerzel eines Artefakt-Fensters (Henning 11.12.: nach dem Neustart der App lagen sie alle
; auf einem Desktop). Die App notiert in session-popouts.json je Artefakt-Fenster den Chat, aus
; dem es kam, und den Titel des Artefakts. Kuerzel: aus dem Artefakt-Titel ("[Hain] ..."), sonst aus
; dem Titel des Chats. Haben alle Artefakt-Fenster der Instanz dasselbe Kuerzel, gilt es fuer jedes;
; sonst entscheidet die gespeicherte Fensterlage, und ist die nicht eindeutig, bleibt es "".
ClaudeArtTag(h) {
    list := ClaudeArtEntries(ClaudeInstance(h))
    tags := Map()
    for e in list
        if (e.tag != "")
            tags[e.tag] := true
    if (tags.Count = 1)
        for t1 in tags
            return t1
    if (tags.Count = 0)
        return ""
    wp := Buffer(44, 0), NumPut("UInt", 44, wp, 0)
    if (!DllCall("GetWindowPlacement", "Ptr", h, "Ptr", wp))
        return ""
    l := NumGet(wp, 28, "Int"), tp := NumGet(wp, 32, "Int"), w := NumGet(wp, 36, "Int") - l, hh := NumGet(wp, 40, "Int") - tp
    best := "", bd := 1 << 30, second := 1 << 30
    for e in list {
        dd := Abs(e.x - l) + Abs(e.y - tp) + Abs(e.w - w) + Abs(e.h - hh)
        if (dd < bd)
            second := bd, bd := dd, best := e.tag
        else if (dd < second)
            second := dd
    }
    return (bd < 40 && second - bd > 20) ? best : ""
}
; Artefakt-Fenster laut session-popouts.json einer Instanz: [{tag, x, y, w, h}], je Datei nur nach Aenderung
ClaudeArtEntries(inst) {
    static cache := Map()
    f := (inst = "" ? EnvGet("APPDATA") "\Claude" : inst) "\session-popouts.json", mt := ""
    try mt := FileGetTime(f, "M")
    if (cache.Has(f) && cache[f].mt = mt)
        return cache[f].v
    out := [], txt := ""
    try txt := FileRead(f, "UTF-8")
    titles := Map()                                             ; Chat-Titel je Sitzung
    try for r in ChatList()
        titles[r.sid] := r.title
    pos := 1
    try while (pos := RegExMatch(txt, '"kind":"pane","key":"\[\\"(local_[^\\"]+)\\",\\"artifact#[^\\"]*\\"\]","view":"((?:[^"\\]++|\\.)*+)","frame":\{"bounds":\{"x":(-?\d+),"y":(-?\d+),"width":(\d+),"height":(\d+)', &m, pos)) {
        pos += m.Len
        view := JsonUnescape(m[2]), tag := ""
        if (RegExMatch(view, '"slug":"((?:[^"\\]++|\\.)*+)"', &sl) && RegExMatch(JsonUnescape(sl[1]), "\[([^\]]+)\]", &tm))
            tag := tm[1]
        else if (titles.Has(m[1]) && RegExMatch(titles[m[1]], "\[([^\]]+)\]", &tm))
            tag := tm[1]
        out.Push({tag: tag, x: Integer(m[3]), y: Integer(m[4]), w: Integer(m[5]), h: Integer(m[6])})
    }
    cache[f] := {mt: mt, v: out}
    return out
}
; alle Chat-Fenster der Claude-App mit [tag] im Titel, auf allen Desktops (dazu passende Artefakte)
ClaudeWins(tag) {
    out := [], dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe") {
        if (!(WinGetStyle(h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
            continue                                                ; unsichtbar oder Unterfenster
        ti := WinGetTitle(h)
        if (InStr(ti, "[" tag "]") || (ClaudeIsArt(ti) && ClaudeArtTag(h) = tag))
            out.Push(h)
    }
    DetectHiddenWindows(dhw)
    return out
}
; alle Chat-Fenster der Claude-App auf Desktop num, mit oder ohne [Kuerzel] im Titel (das
; Hauptfenster ist auf allen Desktops angeheftet, hat also keinen eigenen Desktop und faellt raus)
; Ausgedockte Bereiche (Browser, Dateien, ...) sind keine Chats: sie kommen nach &panes.
; Hauptfenster einer weiteren Claude-Instanz (eigenes Profil, --user-data-dir) liegen nicht
; auf allen Desktops, sondern auf einem; auch sie sind keine Chats: sie kommen nach &mains.
ClaudeDeskChats(num, &panes := 0, &mains := 0) {
    out := [], panes := [], mains := [], dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe") {
        if (!(WinGetStyle(h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
            continue
        if (VD("GetWindowDesktopNumber", "Ptr", h, "Int") = num)
            (ClaudeIsMain(h) ? mains : ClaudePaneWin(h) ? panes : out).Push(h)
    }
    DetectHiddenWindows(dhw)
    return out
}
; Titel eines Fensters, das sich gerade schliessen kann ("" statt Fehler)
WinTitleSafe(h) {
    try return WinGetTitle("ahk_id " h)
    return ""
}
; Hauptfenster der Claude-App (jeder Instanz): Titel genau "Claude", Chats tragen ihren Namen
ClaudeIsMain(h) {
    try return WinGetTitle("ahk_id " h) == "Claude"
    return false
}
; Ist das ein ausgedockter Bereich der Claude-App (Browser, Dateien, ...) statt eines Chats?
; Erkennbar am Knopf "Im Sitzungsfenster oeffnen" (UI Automation). Chats mit [Kuerzel] im
; Titel gar nicht erst pruefen; ein Fenster auf einem anderen Desktop zeigt keinen Inhalt und
; wird erst wieder geprueft, wenn es sichtbar ist.
ClaudePaneWin(h) {
    static uia := 0, conds := [], seen := Map()
    if (seen.Has(h))
        return seen[h]
    try if (InStr(WinGetTitle("ahk_id " h), "["))
        return seen[h] := false
    try {
        if (!uia) {
            uia := ComObject("{e22ad333-b25f-460c-83d0-0581107395c9}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
            for nm in ["Im Sitzungsfenster öffnen", "Open in session window"] {
                v := Buffer(24, 0), NumPut("UShort", 8, v, 0)                           ; VT_BSTR
                NumPut("Ptr", DllCall("OleAut32\SysAllocString", "Str", nm, "Ptr"), v, 8)
                c := 0
                ComCall(23, uia, "Int", 30005, "Ptr", v, "Ptr*", &c)                    ; CreatePropertyCondition(Name)
                conds.Push(c)
            }
        }
        el := 0, hit := 0
        ComCall(6, uia, "Ptr", h, "Ptr*", &el)                                          ; ElementFromHandle
        for c in conds {
            f := 0
            ComCall(5, el, "Int", 4, "Ptr", c, "Ptr*", &f)                              ; FindFirst(Descendants)
            if (f)
                ObjRelease(f), hit := 1
            if (hit)
                break
        }
        ObjRelease(el)
        if (hit)
            return seen[h] := true
        if (!ZCloaked(h))                                                               ; sichtbar und kein Knopf: ein Chat
            seen[h] := false
    }
    return false
}
; Ausgedockte Bereiche nicht einordnen: maximiert hinter die anderen Fenster
ClaudePanesBack(panes) {
    for h in panes {
        if (DllCall("IsIconic", "Ptr", h))
            continue
        if (!DllCall("IsZoomed", "Ptr", h))
            DllCall("ShowWindow", "Ptr", h, "Int", 3)                                   ; SW_MAXIMIZE
        DllCall("SetWindowPos", "Ptr", h, "Ptr", 1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x0013)   ; HWND_BOTTOM
    }
}
; Hauptfenster einer weiteren Instanz: maximiert auf seinem Bildschirm und nach vorne geholt.
; Die Chats werden danach aktiviert und liegen so darueber; ohne Chats auf seinem Bildschirm
; bleibt es dort vorne.
; Auf dem Standard-Desktop (Hennings Regel 22.11.): die Hauptfenster ALLER Instanzen, auch das
; angeheftete, maximiert auf den Hauptbildschirm; die Chats kommen auf die Nebenbildschirme.
; Zwischen den Hauptfenstern schaltet man selbst um.
ClaudeMainsFront(mains, num := -1) {
    SetWinDelay(-1)
    cur := GetCurrentDesktop()
    home := (num >= 0 && num = cur && num = HomeDeskNum() && MonitorGetCount() > 1)
    if (home) {
        dhw := A_DetectHiddenWindows
        DetectHiddenWindows(true)
        try for h in WinGetList("ahk_exe claude.exe")           ; angeheftete Hauptfenster dazu
            if ((WinGetStyle(h) & 0x10000000) && !DllCall("IsIconic", "Ptr", h) && ClaudeIsMain(h)
                && PinState(h) && !DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
                ClaudeMainToPrimary(h)
        DetectHiddenWindows(dhw)
    }
    for h in mains {
        if (DllCall("IsIconic", "Ptr", h) || VD("GetWindowDesktopNumber", "Ptr", h, "Int") != cur)
            continue                                    ; auf einem anderen Desktop: Aktivieren wuerde dorthin springen
        if (home)
            ClaudeMainToPrimary(h)
        else if (!DllCall("IsZoomed", "Ptr", h))
            DllCall("ShowWindow", "Ptr", h, "Int", 3)                                   ; SW_MAXIMIZE
        try {
            WinActivate("ahk_id " h)
            WinWaitActive("ahk_id " h, , 0.2)
        }
    }
}
; Fenster auf den Hauptbildschirm holen und dort maximieren
ClaudeMainToPrimary(h) {
    MonitorGetWorkArea(MonitorGetPrimary(), &l, &t, &r, &b)
    hm := DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")
    hp := DllCall("MonitorFromPoint", "Int64", ((t + b) // 2) << 32 | (((l + r) // 2) & 0xFFFFFFFF), "UInt", 2, "Ptr")
    if (hm != hp) {
        DllCall("ShowWindow", "Ptr", h, "Int", 4)                                       ; SW_SHOWNOACTIVATE: erst normal
        try WinMove(l + 40, t + 40, (r - l) - 80, (b - t) - 80, "ahk_id " h)
    }
    if (!DllCall("IsZoomed", "Ptr", h))
        DllCall("ShowWindow", "Ptr", h, "Int", 3)                                       ; SW_MAXIMIZE
}
; Zu welcher Claude-Instanz gehoert das Fenster? "" = Standardprofil, sonst der Profilordner
; (--user-data-dir). Je Prozess einmal nachgesehen.
ClaudeInstance(h) {
    static cache := Map()
    pid := 0
    try pid := WinGetPID("ahk_id " h)
    if (!pid)
        return ""
    if (!cache.Has(pid)) {
        v := ""
        try for p in ComObjGet("winmgmts:").ExecQuery("select CommandLine from Win32_Process where ProcessId=" pid)
            if (RegExMatch(p.CommandLine, "i)--user-data-dir=(`"[^`"]+`"|\S+)", &m))
                v := Trim(m[1], "`"")
        cache[pid] := v
    }
    return cache[pid]
}
; Hat ein Claude-Chatfenster den Seitenbrowser offen? Dann enthaelt es (laut UI Automation)
; zwei grosse Webinhalte statt einem: den Chat und die Seite. Kleine Einblendungen zaehlen nicht.
ClaudeSidePane(h) {
    static uia := 0, cond := 0
    try {
        if (!uia) {
            uia := ComObject("{e22ad333-b25f-460c-83d0-0581107395c9}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
            v := Buffer(24, 0), NumPut("UShort", 3, v, 0), NumPut("Int", 50030, v, 8)   ; VT_I4, Document
            ComCall(23, uia, "Int", 30003, "Ptr", v, "Ptr*", &cond)                      ; CreatePropertyCondition(ControlType)
        }
        el := 0, arr := 0, n := 0, big := 0, wh := 0
        WinGetPos(, , , &wh, "ahk_id " h)
        ComCall(6, uia, "Ptr", h, "Ptr*", &el)                                          ; ElementFromHandle
        ComCall(6, el, "Int", 4, "Ptr", cond, "Ptr*", &arr)                             ; FindAll(Descendants)
        ComCall(3, arr, "Int*", &n)
        Loop n {
            dE := 0, rc := Buffer(16, 0)
            ComCall(4, arr, "Int", A_Index - 1, "Ptr*", &dE)
            ComCall(43, dE, "Ptr", rc)                                                  ; CurrentBoundingRectangle
            ; nur fast fensterhohe Inhalte: eingebettete Widgets im Chatverlauf (Visualisierung, 706x346)
            ; zaehlten sonst als Seitenbrowser, der Chat bekam doppelte Breite (Hain 01, 01.12.)
            if (NumGet(rc, 8, "Int") - NumGet(rc, 0, "Int") >= 300 && NumGet(rc, 12, "Int") - NumGet(rc, 4, "Int") >= Max(300, wh * 0.6))
                big++
            ObjRelease(dE)
        }
        ObjRelease(arr), ObjRelease(el)
        return big >= 2
    }
    return false
}
; Desktop zu einem Kuerzel (oder Desktop-Namen); -1 = keiner
; Erst Desktop-Namen und fest hinterlegte Kuerzel, erst danach die geschaetzten (aus den Chats bzw.
; gespeicherten Anordnungen eines Desktops ohne Kuerzel): sonst gewann ein frueherer Desktop mit
; alten Hain-Chats in einer Anordnung gegen BauPunkt Hain (Henning 11.12.)
ClaudeDeskFor(tag) {
    Loop GetDesktopCount() {
        di := A_Index - 1                                       ; merken: A_Index zaehlt gleich die Kuerzel
        nm := GetDesktopNameRaw(di)
        if (nm = tag)
            return di
        v := IniLookup("ClaudeTags", nm)
        for tg in StrSplit(v, [",", ";"], " `t")                ; ein Desktop kann mehrere Kuerzel tragen
            if (tg != "" && tg = tag)
                return di
    }
    Loop GetDesktopCount() {
        nm := GetDesktopNameRaw(A_Index - 1)
        if (IniLookup("ClaudeTags", nm) = "" && ClaudeTag(nm) = tag)
            return A_Index - 1
    }
    return -1
}
; Strg+Alt+Klick auf einen Tab: die Claude-Chats des AKTUELLEN Desktops, die das Kuerzel des
; angeklickten Desktops tragen, dorthin schicken und dort verteilen. Man bleibt, wo man ist -
; so raeumt man nach dem Start der Claude-App (alle Chats landen auf einem Desktop) Tab fuer Tab auf.
ClaudeSendTo(num, *) {
    cur := GetCurrentDesktop()
    if (num = cur)
        return ClaudeGather(num)
    tags := ClaudeTagList(GetDesktopNameRaw(num)), tag := tags[1], moved := 0
    wins := ClaudeDeskChats(cur, &panes)
    for p in panes                                  ; Artefakt-Fenster ziehen mit (Henning 11.12.)
        wins.Push(p)
    for h in wins {
        ti := WinTitleSafe(h)
        hit := ClaudeIsArt(ti) ? ((at := ClaudeArtTag(h)) != "" && ClaudeTitleHasTag("[" at "]", tags))
            : ClaudeTitleHasTag(ti, tags)
        if (hit)
            VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", num), moved++
    }
    if (!moved)
        return ToastShow(num, T("claude.none", tag), 0xE8A9)
    chats := ClaudeDeskChats(num, &panes, &mains)
    SpreadWins(chats, &mc, tag, panes, num)
    ClaudeRecloak(num, chats, panes, mains)
    ToastShow(num, T("claude.sent", moved, tag), 0xECA5)
}
; Strg+Alt+Klick auf den Griff: alle Claude-Chats des aktuellen Desktops auf die Desktops ihrer
; Projektkuerzel schicken. Chats ohne passenden Desktop bleiben hier; Chats auf anderen Desktops
; werden nicht angefasst.
ClaudeDistribute(*) {
    cur := GetCurrentDesktop(), targets := Map(), moved := 0, home := HomeDeskNum()
    wins := ClaudeDeskChats(cur, &panes)
    for p in panes                                  ; Artefakt-Fenster ziehen mit ihrem Projekt um
        if (ClaudeIsArt(WinTitleSafe(p)))
            wins.Push(p)
    for h in wins {
        ti := WinTitleSafe(h)
        if (ClaudeIsArt(ti)) {                      ; Kuerzel aus dem Artefakt bzw. seinem Chat
            if ((tag := ClaudeArtTag(h)) = "" || (d := ClaudeDeskFor(tag)) < 0 || d = cur)
                continue                            ; unbekannt: bleibt, wo es ist
            VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", d), moved++
            targets[d] := tag
            continue
        }
        tag := RegExMatch(ti, "\[([^\]]+)\]", &m) ? m[1] : ""
        d := (tag != "") ? ClaudeDeskFor(tag) : -1
        if (d < 0)                                  ; kein passender Desktop: auf den Standard-Desktop
            d := home, tag := (home >= 0) ? ClaudeTag(GetDesktopNameRaw(home), home) : ""
        if (d < 0 || d = cur)
            continue
        VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", d), moved++
        targets[d] := tag
    }
    if (cur = home)                                 ; Standard-Desktop: Hauptfenster auf den Hauptbildschirm,
        ClaudeSpread(cur)                           ; verbliebene Chats auf die Nebenbildschirme
    if (!moved)
        return ToastShow(cur, T("claude.distnone"), 0xE8A9)
    for d, tag in targets {
        chats := ClaudeDeskChats(d, &panes, &mains)
        SpreadWins(chats, &mc, tag, panes, d)
        ClaudeRecloak(d, chats, panes, mains)
    }
    ToastShow(cur, T("claude.distributed", moved, targets.Count), 0xECA5)
}
; Alle Claude-Fenster des Projekts auf Desktop num holen, gleich breit verteilen und, wenn
; es der aktuelle Desktop ist, nach vorne holen. Rueckgabe: Bericht fuer die Schnittstelle
ClaudeGather(num, *) {
    desk := GetDesktopNameRaw(num), tags := ClaudeTagList(desk), tag := tags[1]
    wins := [], seen := Map()
    for tg in tags                                              ; alle Kuerzel des Desktops
        for h in ClaudeWins(tg)
            if (!seen.Has(h))
                wins.Push(h), seen[h] := true
    if (tags.Length > 1) {                                      ; in Meldungen alle nennen
        tag := ""
        for tg in tags
            tag .= (tag = "" ? "" : ", ") tg
    }
    if (!wins.Length) {
        ToastShow(num, T("claude.none", tag), 0xE8A9)
        return "error: no Claude windows with [" tag "]"
    }
    moved := 0
    for h in wins
        if (VD("GetWindowDesktopNumber", "Ptr", h, "Int") != num)
            VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", num), moved++
    chats := ClaudeDeskChats(num, &panes, &mains)
    ClaudeMainsFront(mains, num)
    SpreadWins(chats, &mc, tag, panes, num)                     ; mit allen Chats des Desktops nach Nummer verteilen
    ClaudeRecloak(num, chats, panes, mains)
    if (num = GetCurrentDesktop()) {
        SetWinDelay(-1)
        for h in wins
            try WinActivate("ahk_id " h)
    }
    ToastShow(num, T("claude.gathered", wins.Length, tag, moved), 0xECA5)
    rep := "ok: " wins.Length " windows [" tag "] on desktop " (num + 1) " (" desk "), " moved " moved here`n"
    for h in wins
        try rep .= WinGetTitle("ahk_id " h) "`n"          ; Fenster kann inzwischen zu sein
    return rep
}
; Claude-Chats eines Projekts nach der Nummer im Titel ("[Kuerzel] 3. ...") ueber die
; Bildschirme verteilen: erst der Hauptbildschirm, dann die rechts daneben, dann die links
; daneben (Bildschirme ueber oder unter dem Hauptbildschirm bleiben frei). Je Bildschirm so
; viele Spalten, wie TileMinW() erlaubt. Sind zwei Bildschirme voll, zaehlt statt der Nummer die letzte
; Aktivitaet: die aktiven Chats auf den Hauptbildschirm, gestapelt wird seitlich mit den aeltesten
; (SpreadSlots, SpreadByActivity). Rueckgabe: Bericht fuer die Schnittstelle
ClaudeSpread(num, *) {
    desk := GetDesktopNameRaw(num), tag := ClaudeTag(desk, num)
    ; Ist beim Ausloesen ein Claude-Hauptfenster vorne (Henning 28.11., Projekt im Hauptfenster von B):
    ; es bleibt maximiert auf seinem Bildschirm, die Chats verteilen sich auf die anderen Bildschirme.
    keep := 0
    try {
        a := WinExist("A")
        if (a && ClaudeIsMain(a) && !DllCall("IsIconic", "Ptr", a) && MonitorGetCount() > 1
            && (PinState(a) || VD("GetWindowDesktopNumber", "Ptr", a, "Int") = num))
            keep := a
    }
    wins := ClaudeDeskChats(num, &panes, &mains)                ; alle Chats des Desktops, Projekt zuerst
    if (keep) {
        rest := []
        for h in mains
            if (h != keep)
                rest.Push(h)
        mains := rest
        if (!DllCall("IsZoomed", "Ptr", keep))
            DllCall("ShowWindow", "Ptr", keep, "Int", 3)                                ; SW_MAXIMIZE, wo es ist
    }
    ClaudeMainsFront(mains, num)
    if (!wins.Length) {
        ClaudePanesBack(panes)
        ToastShow(num, T("claude.none", tag), 0xE8A9)
        return "error: no Claude windows with [" tag "] on desktop " (num + 1)
    }
    order := SpreadWins(wins, &mc, tag, panes, num, keep)
    if (num = GetCurrentDesktop()) {
        SetWinDelay(-1)
        for h in order
            try WinActivate("ahk_id " h)
        if (keep)
            try WinActivate("ahk_id " keep)                     ; das Hauptfenster bleibt das aktive
    }
    ToastShow(num, T("claude.spread", wins.Length, tag, mc), 0xECA5)
    rep := "ok: " wins.Length " windows [" tag "] spread over " mc " screen(s)`n"
    for h in order
        try rep .= WinGetTitle("ahk_id " h) "`n"          ; Fenster kann inzwischen zu sein
    return rep
}
; kleinste Spaltenbreite in Pixeln bei 100 %: automatisch verteilt 660 (seitlich 3 Spalten),
; auf dem eigenen Bildschirm angeordnet (stay) 640 (seitlich 4 Spalten)
TileMinW(stay := false) => stay ? 640 : 660
; Fenster nach ihrer Nummer sortiert auf die Bildschirme legen (siehe ClaudeSpread).
; Rueckgabe: die Fenster in Reihenfolge, &mc: Zahl der benutzten Bildschirme
; Nach dem Verschieben auf einen ANDEREN Desktop: Windows fuehrt manche Fenster schon unter dem
; Ziel-Desktop, blendet sie auf dem aktuellen aber nicht aus (gemessen 22.11.: zwei Chats auf dem
; rechten Bildschirm, DWMWA_CLOAKED = 0; ein Klick sprang erst zum Ziel-Desktop). Einmal hierher und
; wieder zurueck verschoben, blendet Windows sie aus. Zwei Durchgaenge, weil Windows verzoegert reagiert.
ClaudeRecloak(d, lists*) {
    cur := GetCurrentDesktop()
    if (d < 0 || d = cur)
        return
    Loop 2 {
    Sleep(A_Index = 1 ? 80 : 300)                               ; Windows setzt den Zustand verzoegert
    for lst in lists {
        if (!IsObject(lst))
            continue
        for h in lst {
            if (!WinExist("ahk_id " h) || PinState(h))
                continue
            if (VD("GetWindowDesktopNumber", "Ptr", h, "Int") != d)
                continue
            cl := 0
            try DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 14, "UInt*", &cl, "UInt", 4)   ; DWMWA_CLOAKED
            if (cl)
                continue                                        ; ordentlich ausgeblendet
            VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", cur)
            VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", d)
        }
    }
    }
}
SpreadWins(wins, &mc := 0, tag := "", panes := 0, num := -1, keep := 0) {
    items := []
    for h in wins {
        ti := ""
        try ti := WinGetTitle("ahk_id " h)                    ; Fenster kann inzwischen zu sein
        k := "~" ti                                             ; ohne Nummer ans Ende
        if (RegExMatch(ti, "\]\s*(\d+)(?:\.(\d+))?", &m))
            k := Format("{:06}.{:06} ", m[1], m[2] = "" ? 0 : m[2]) ti
        if (tag != "")                                          ; Projekt-Chats vor fremden, diese nach Kuerzel
            k := InStr(ti, "[" tag "]") ? "0 " k : "1 " (RegExMatch(ti, "\[([^\]]+)\]", &m2) ? m2[1] : "") " " k
        inst := ClaudeInstance(h)                               ; Chats einer Instanz bleiben beieinander
        k := (inst = "" ? "0|" : "1|" inst "|") k
        items.Push({h: h, k: k})
    }
    Loop items.Length - 1 {
        j := A_Index + 1
        while (j > 1 && StrCompare(items[j].k, items[j - 1].k) < 0)
            t0 := items[j], items[j] := items[j - 1], items[j - 1] := t0, j--
    }
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")   ; PER_MONITOR_AWARE_V2
    mc := 0
    try {
        for it in items
            if (DllCall("IsIconic", "Ptr", it.h) || DllCall("IsZoomed", "Ptr", it.h))
                DllCall("ShowWindow", "Ptr", it.h, "Int", 4)       ; SW_SHOWNOACTIVATE: erst normal
        mons := SpreadMonitors()                                ; das maximierte Hauptfenster bleibt dahinter
        if (keep && mons.Length > 1) {                          ; Bildschirm des vorne gehaltenen Hauptfensters frei
            hk := DllCall("MonitorFromWindow", "Ptr", keep, "UInt", 2, "Ptr"), free := []
            for mo in mons
                if (mo.hm != hk)
                    free.Push(mo)
            if (free.Length)
                mons := free
        }
        ; Chats mit offenem Seitenbrowser bekommen je einen seitlichen Bildschirm fuer sich allein,
        ; links zuerst (von innen nach aussen), dann rechts; der Hauptbildschirm bleibt den anderen
        solo := [], rest := []
        if (mons.Length > 1) {
            sides := []
            for mo in mons
                if (A_Index > 1 && mo.l < mons[1].l)
                    sides.Push(mo)
            for mo in mons
                if (A_Index > 1 && mo.l >= mons[1].l)
                    sides.Push(mo)
            for it in items
                (solo.Length < sides.Length && !ClaudeIsLead(WinTitleSafe(it.h)) && ClaudeSidePane(it.h) ? solo : rest).Push(it)
            ; Einen ganzen Bildschirm gibt es nur, solange die uebrigen Chats auf den uebrigen
            ; Bildschirmen nebeneinander passen (Henning 09.12.: Chat mit Artefakt bekam links
            ; einen Bildschirm, die anderen stapelten sich auf dem Hauptbildschirm)
            while (solo.Length) {
                capR := 0
                for mo in mons
                    if (!SpreadIsSide(mo, sides, solo.Length))
                        capR += mo.capS
                if (capR >= items.Length - solo.Length)
                    break
                rest.Push(solo.Pop())
            }
            if (solo.Length) {
                for i, it in solo {
                    mo := sides[i], mo.solo := true, mc++
                    PlaceFrame(it.h, mo.l, mo.t, mo.r, mo.b)
                }
                free := []
                for mo in mons
                    if (!mo.HasOwnProp("solo"))
                        free.Push(mo)
                mons := free
                for it in solo                                  ; in der Rueckgabe hinter die anderen
                    rest.Push(it)
                items := rest
            }
        }
        ; Ausgedockte Bereiche (Browser, Dateien): je ein eigener seitlicher Bildschirm, rechts zuerst,
        ; maximiert - aber nur, solange die uebrigen Bildschirme fuer die Chats in einer Reihe reichen.
        ; Sonst bleiben sie maximiert hinter den anderen Fenstern.
        back := []
        if (panes) {
            for p in panes {
                if (DllCall("IsIconic", "Ptr", p))
                    continue
                pick := 0, capRest := 0
                for mo in mons                                  ; rechts vor links, von innen nach aussen
                    if (A_Index > 1 && mo.l >= mons[1].l && !pick)
                        pick := mo
                for mo in mons
                    if (A_Index > 1 && mo.l < mons[1].l && !pick)
                        pick := mo
                for mo in mons
                    if (mo != pick)
                        capRest += mo.capS                      ; auch mit schmaleren Spalten: kein Stapeln
                if (pick && capRest >= items.Length - solo.Length) {
                    DllCall("ShowWindow", "Ptr", p, "Int", 9)   ; SW_RESTORE, damit es den Bildschirm wechseln kann
                    PlaceFrame(p, pick.l, pick.t, pick.r, pick.b)
                    DllCall("ShowWindow", "Ptr", p, "Int", 3)   ; SW_MAXIMIZE
                    free := [], mc++
                    for mo in mons
                        if (mo != pick)
                            free.Push(mo)
                    mons := free
                } else
                    back.Push(p)
            }
            ClaudePanesBack(back)
        }
        ; Standard-Desktop: der Hauptbildschirm gehoert dem Claude-Hauptfenster, die Chats kommen
        ; auf die Nebenbildschirme (Hennings Regel; gibt es keinen, bleibt alles wie sonst)
        if (num >= 0 && num = HomeDeskNum() && mons.Length > 1) {
            side := []
            for mo in mons
                if (!mo.prim)
                    side.Push(mo)
            if (side.Length)
                mons := side
        }
        rem := items.Length - solo.Length
        plan := SpreadSlots(rem, mons)
        first := []
        Loop rem
            first.Push(items[A_Index])
        if (plan.busy)                                          ; voll: nach letzter Aktivitaet statt nach Nummer
            first := SpreadByActivity(first)
        for k, it in SpreadLeadFirst(first)
            items[k] := it
        for k, r in plan.slots
            PlaceFrame(items[k].h, r[1], r[2], r[3], r[4])
        mc += plan.mc
    }
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    out := []
    for it in items
        out.Push(it.h)
    return out
}
; Bildschirme fuer SpreadWins: Hauptbildschirm, dann rechts daneben (von innen nach aussen),
; dann links daneben; je {l, t, r, b} (Arbeitsbereich) und cap (Spalten)
; Plaetze fuer n Chats, der wichtigste zuerst: {slots: [[x0, y0, x1, y1], ...], busy, mc}.
; Solange nicht zwei Bildschirme voll sind, wie gehabt: Hauptbildschirm, rechts, links, je von links nach
; rechts (Chats nach Nummer). Sonst busy (Henning 16.12.), der Aufrufer sortiert dann nach Aktivitaet:
; erst der Hauptbildschirm, dann die seitlichen von innen nach aussen. Passt nicht alles in eine Reihe,
; stapeln die seitlichen Bildschirme, aussen beginnend; der Hauptbildschirm bleibt in voller Hoehe, bis
; seitlich ueberall zwei uebereinander liegen. Volle Hoehe bekommen die vorderen Chats, Stapel die letzten.
SpreadSlots(n, mons) {
    tot := 0, two := 0
    for mo in mons {
        tot += mo.cap
        if (A_Index <= 2)
            two += mo.cap
    }
    busy := (mons.Length > 1 && n >= two) || n > tot
    if (n > tot) {                                              ; erst die engere Spaltenbreite (seitlich 4 statt 3)
        tot := 0
        for mo in mons
            mo.cap := Max(mo.cap, mo.capS), tot += mo.cap
    }
    cols := [], rem := Min(n, tot), mc := 0
    for mo in mons {
        c := Min(rem, mo.cap), rem -= c
        if (!c)
            continue
        mc++
        Loop c {
            ci := (busy && mo.left) ? c - A_Index + 1 : A_Index ; linker Bildschirm: innen ist rechts
            x0 := mo.l + Round((mo.r - mo.l) * (ci - 1) / c), x1 := mo.l + Round((mo.r - mo.l) * ci / c)
            if (c = 1 && n <= tot)
                SingleSlot(mo.l, mo.r, mo.cap, &x0, &x1)
            cols.Push({x0: x0, x1: x1, t: mo.t, b: mo.b, prim: mo.prim, rows: 1})
        }
    }
    extra := n - cols.Length, sideCols := [], mainCols := []
    Loop cols.Length {                                          ; von aussen nach innen
        co := cols[cols.Length - A_Index + 1]
        (co.prim ? mainCols : sideCols).Push(co)
    }
    while (extra > 0 && cols.Length)
        for grp in [sideCols, mainCols]
            for co in grp
                if (extra > 0)
                    co.rows++, extra--
    out := [], top := 1
    for co in cols
        top := Max(top, co.rows)
    Loop top {                                                  ; volle Hoehe zuerst, dann die Stapel
        nr := A_Index
        for co in cols
            if (co.rows = nr)
                Loop nr
                    out.Push([co.x0, co.t + Round((co.b - co.t) * (A_Index - 1) / nr), co.x1, co.t + Round((co.b - co.t) * A_Index / nr)])
    }
    return {slots: out, busy: busy, mc: mc}
}
; Chat 0 eines Projekts (Orchestrator) hat seinen festen Platz: immer zuerst, also ganz links auf dem
; Hauptbildschirm, auch wenn er lange ruht (Henning 16.12.). Die uebrigen behalten ihre Reihenfolge.
SpreadLeadFirst(items) {
    lead := [], rest := []
    for it in items
        (ClaudeIsLead(WinTitleSafe(it.h)) ? lead : rest).Push(it)
    for it in rest
        lead.Push(it)
    return lead
}
; "[Acme] 00. ...", "[Acme]B 0. ...", "[Acme] Relaunch 00. ..."
ClaudeIsLead(ti) => RegExMatch(ti, "\]\s*(?:[^\s\d]+\s+)?0+\.(?!\d)") > 0
; Chats nach letzter Aktivitaet: laufende und auf eine Entscheidung wartende zuerst, dann die zuletzt
; aktiven. Unbekannte (kein Eintrag in den Sitzungsdateien) ans Ende, untereinander in alter Reihenfolge.
SpreadByActivity(items) {
    recs := Map()
    try for r in ChatList()
        if (!recs.Has(r.inst "|" r.title))                      ; neueste zuerst: bei gleichem Titel gilt sie
            recs[r.inst "|" r.title] := r
    keys := ""
    for k, it in items {
        ts := 0, hot := 0
        try {
            key := ClaudeInstance(it.h) "|" WinTitleSafe(it.h)
            if (recs.Has(key)) {
                ts := recs[key].t, st := ChatState(recs[key].cli)
                hot := (st = "r" || st = "w") ? 1 : 0
            }
        }
        keys .= hot Format("{:016}", ts) Format("{:04}", 9999 - k) "`t" k "`n"
    }
    out := []
    for line in StrSplit(Sort(RTrim(keys, "`n"), "R"), "`n")
        if (line != "")
            out.Push(items[Integer(StrSplit(line, "`t")[2])])
    return out
}
; Ist mo einer der ersten n seitlichen Bildschirme (die an Chats mit Seitenbrowser gehen)?
SpreadIsSide(mo, sides, n) {
    Loop Min(n, sides.Length)
        if (sides[A_Index] = mo)
            return true
    return false
}
SpreadMonitors() {
    all := []
    Loop MonitorGetCount() {
        MonitorGetWorkArea(A_Index, &wl, &wt, &wr, &wb)
        hm := DllCall("MonitorFromPoint", "Int64", ((wt + wb) // 2) << 32 | (((wl + wr) // 2) & 0xFFFFFFFF), "UInt", 2, "Ptr")
        dpi := 96, dpy := 96
        try DllCall("shcore\GetDpiForMonitor", "Ptr", hm, "Int", 0, "UInt*", &dpi, "UInt*", &dpy)
        all.Push({hm: hm, l: wl, t: wt, r: wr, b: wb, cap: Max(1, Floor((wr - wl) * 96 / dpi / TileMinW()))
            , capS: Max(1, Floor((wr - wl) * 96 / dpi / TileMinW(true))), n: 0, left: false, prim: A_Index = MonitorGetPrimary()})
    }
    p := 0
    for mo in all
        if (mo.prim)
            p := mo
    if (!p)
        p := all[1]
    right := [], left := []
    for mo in all {
        if (mo = p || Min(mo.b, p.b) - Max(mo.t, p.t) <= 0)    ; nur neben dem Hauptbildschirm
            continue
        (mo.l >= p.l) ? right.Push(mo) : left.Push(mo)
    }
    SortBy(right, (m1, m2) => m1.l - m2.l)
    SortBy(left, (m1, m2) => m2.r - m1.r)
    out := [p]
    for mo in right
        out.Push(mo)
    for mo in left
        mo.left := true, out.Push(mo)
    return out
}
SortBy(arr, cmp) {
    Loop arr.Length - 1 {
        j := A_Index + 1
        while (j > 1 && cmp(arr[j], arr[j - 1]) < 0)
            t0 := arr[j], arr[j] := arr[j - 1], arr[j - 1] := t0, j--
    }
}
; Fenster so setzen, dass sein sichtbarer Rahmen genau x0,y0 - x1,y1 einnimmt
; ------------- Fensterbereiche: Strg+Alt+Ziffernblock und Drag'n'Go (Ersatz fuer WinSplit) -------------
; Je Ziffernblock-Taste eine Folge von Stufen; ein wiederholter Druck auf dieselbe Taste schaltet weiter.
; Stufe "a-b" = Breite von a bis b Prozent des Arbeitsbereichs (volle Hoehe), "a-b@c-d" mit Hoehe c bis d.
; Gespeichert in settings.ini, Abschnitt [Snap], Schluessel 1 bis 9. Ein Hook in fremde Fenster ist nicht
; noetig: verschoben wird nur auf Tastendruck bzw. am Ende eines Ziehens.
SnapDefault(k) {
    static d := Map(1, "0-50@50-100", 2, "0-100@50-100", 3, "50-100@50-100"
        , 4, "0-50; 0-33.33; 0-66.67", 5, "25-75; 12.5-87.5; 33.33-66.67", 6, "50-100; 66.67-100; 33.33-100"
        , 7, "0-50@0-50", 8, "0-100@0-50", 9, "50-100@0-50")
    return d[k]
}
SnapText(k) {
    v := ""
    try v := IniRead(CONF["IniPath"], "Snap", k, "")
    return Trim(v) != "" ? v : SnapDefault(k)
}
; "0-25; 20-80@0-50" -> [[0,25,0,100], [20,80,0,50]]; bad := erste ungueltige Stufe
SnapParse(txt, &bad := "") {
    out := [], bad := ""
    if (Trim(txt) = "-")                                    ; Taste bewusst ohne Stufe
        return out
    num := "(\d+(?:[.,]\d+)?)"
    for part in StrSplit(txt, ";") {
        part := Trim(part)
        if (part = "")
            continue
        if (!RegExMatch(part, "^" num "\s*-\s*" num "(?:\s*@\s*" num "\s*-\s*" num ")?$", &m)) {
            bad := part
            return []
        }
        f := (i) => Number(StrReplace(m[i], ",", "."))
        x0 := f(1), x1 := f(2), y0 := m[3] = "" ? 0 : f(3), y1 := m[4] = "" ? 100 : f(4)
        if (x1 <= x0 || y1 <= y0 || x1 > 100 || y1 > 100) {
            bad := part
            return []
        }
        out.Push([x0, x1, y0, y1])
    }
    return out
}
ApplySnapKeys() {
    names := Map(1, "End", 2, "Down", 3, "PgDn", 4, "Left", 5, "Clear", 6, "Right", 7, "Home", 8, "Up", 9, "PgUp")
    st := CONF["SnapKeys"] ? "On" : "Off"
    for k, alt in names {
        try Hotkey("^!Numpad" k, SnapKey.Bind(k), st)
        try Hotkey("^!Numpad" alt, SnapKey.Bind(k), st)          ; Num-Taste aus
    }
    try Hotkey("^!PgDn", SnapMinimize, st)
    try Hotkey("^!PgUp", SnapRestore, st)
}
; ---------------------------------------------------------------------------------------------
; Chat-Starter (Henning 27.11.): Strg+Alt+Ziffernblock 0 oeffnet eine Suche ueber die Claude-Code-Chats
; (neueste Aktivitaet zuerst, ohne Archivierte und Laeufe geplanter Aufgaben). Enter oeffnet den
; Chat ueber den Link claude://; ist er geschlossen, landet er in der linken Spalte des Hauptfensters.
; Strg+Enter oeffnet ihn als eigenes Fenster ueber das Menue der Seitenleiste ("Oeffnen in" >
; "Neues Fenster", per UI Automation, ohne Maus), so wird kein Chat aus der Spalte verdraengt.
; Der Link startet immer die Standard-Instanz; Chats weiterer Instanzen gehen nur ueber das Menue.
; ---------------------------------------------------------------------------------------------
; ---------------------------------------------------------------------------------------------
; Fenstersuche (Henning 02.12., Idee von Tom): Strg+Alt+Ziffernblock-Plus listet alle offenen
; Fenster aller Desktops mit Programm und Desktop, Tippen filtert. Enter springt zum Fenster
; (wechselt den Desktop), Strg+Enter holt es auf den aktuellen Desktop.
; ---------------------------------------------------------------------------------------------
ApplyWinFinder() {
    st := CONF["WinFinder"] ? "On" : "Off"
    try Hotkey("^!NumpadAdd", WinFinder, st)                    ; nicht Komma: Strg+Alt+Entf ruft den Windows-Sicherheitsbildschirm
}
; Alle Fenster, die in einer Taskleiste stehen koennten, in Z-Reihenfolge (zuletzt benutzte zuerst)
WinFinderList() {
    global MyGui
    static names := Map()
    out := [], dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)                                   ; Fenster anderer Desktops sind versteckt (cloaked)
    try for h in WinGetList() {
        try {
            if !(WinGetStyle("ahk_id " h) & 0x10000000)
                continue
            if (MyGui && h = MyGui.Hwnd)
                continue
            ex := WinGetExStyle("ahk_id " h)
            if (((ex & 0x80) && !(ex & 0x40000)) || (ex & 0x08000000))
                continue                                        ; Werkzeug- und nicht aktivierbare Fenster
            if (DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr") && !(ex & 0x40000))
                continue                                        ; Dialog mit Besitzer
            ti := WinGetTitle("ahk_id " h)
            if (ti = "" || InStr(",Shell_TrayWnd,Shell_SecondaryTrayWnd,Progman,WorkerW,", "," WinGetClass("ahk_id " h) ","))
                continue
            cl := 0
            DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 14, "UInt*", &cl, "UInt", 4)
            if (cl && cl != 2)                                  ; 2 = auf einem anderen Desktop; sonst verborgen
                continue
            pin := PinState(h)
            d := pin ? -2 : VD("GetWindowDesktopNumber", "Ptr", h, "Int")
            if (d = -1)
                continue
            path := "", exe := ""
            try path := WinGetProcessPath("ahk_id " h)
            SplitPath(path, &exe, , , &prog)
            if (!names.Has(path))
                names[path] := ProgName(h)
            out.Push({h: h, title: ti, exe: exe, prog: names[path], path: path, d: d
                , min: WinGetMinMax("ahk_id " h) = -1})
        }
    }
    DetectHiddenWindows(dhw)
    return out
}
WinFinderDesk(d) {
    if (d = -2)
        return T("cs.alldesks")
    nm := GetDesktopNameRaw(d)
    return (d + 1) (nm != "" ? " · " nm : "")
}
; Ein Suchfenster mit zwei Reitern (Henning 02.12.): "Fenster" (Strg+Alt+Ziffernblock-Plus) und
; "Claude-Chats" (Strg+Alt+Ziffernblock 0). Jedes Kuerzel oeffnet dasselbe Fenster auf seinem Reiter.
WinFinder(*) => SearchWin(1)
SearchWin(tab) {
    global gSW
    if (IsSet(gSW) && IsObject(gSW) && gSW.g) {
        gSW.tabs.Value := tab
        SearchTabChange()
        try WinActivate("ahk_id " gSW.g.Hwnd)
        return
    }
    g := Gui("+AlwaysOnTop -MinimizeBox +Resize +MinSize600x380", T("sw.title"))
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 12, g.MarginY := 10
    tabs := g.Add("Tab3", "w870 h600", [T("sw.tab.win"), T("sw.tab.chat"), T("sw.tab.desk")])
    tabs.UseTab()
    gSW := {g: g, tabs: tabs, built: Map()}
    tabs.Value := tab
    tabs.OnEvent("Change", (*) => SearchTabChange())
    g.OnEvent("Size", SearchLayout)
    g.OnEvent("Close", (*) => SearchClose())
    g.OnEvent("Escape", (*) => SearchClose())
    SearchTabChange()                                           ; gewuenschten Reiter fertig bauen, dann zeigen
    g.Show("Hide AutoSize Center")
    pos := ""
    try pos := IniRead(CONF["IniPath"], "Search", "Pos", "")
    if (RegExMatch(pos, "^(-?\d+),(-?\d+),(\d+),(\d+)$", &m)
        && DllCall("MonitorFromPoint", "Int64", ((Integer(m[2]) + 20) << 32) | ((Integer(m[1]) + Integer(m[3]) // 2) & 0xFFFFFFFF), "UInt", 0, "Ptr"))
        WinMove(Integer(m[1]), Integer(m[2]), Integer(m[3]), Integer(m[4]), g.Hwnd)    ; gemerkte Lage, wenn sichtbar
    g.Show()
    SearchFocus()
    SetTimer(SearchBuildOther, -50)                             ; die anderen Reiter unsichtbar nachbauen
    static keysOn := false
    if (!keysOn) {
        keysOn := true
        HotIf((*) => WinFinderActive())
        for k in ["Enter", "NumpadEnter"] {
            Hotkey(k, (*) => WinFinderGo(false))
            Hotkey("^" k, (*) => WinFinderGo(true))
        }
        Hotkey("Up", (*) => WinFinderStep(-1))
        Hotkey("Down", (*) => WinFinderStep(1))
        Hotkey("PgUp", (*) => WinFinderStep(-10))
        Hotkey("PgDn", (*) => WinFinderStep(10))
        HotIf((*) => ChatStarterActive())
        for k in ["Enter", "NumpadEnter"] {
            Hotkey(k, (*) => ChatStarterGo(false))
            Hotkey("^" k, (*) => ChatStarterGo(true))
        }
        Hotkey("Up", (*) => ChatStarterStep(-1))
        Hotkey("Down", (*) => ChatStarterStep(1))
        Hotkey("PgUp", (*) => ChatStarterStep(-10))
        Hotkey("PgDn", (*) => ChatStarterStep(10))
        HotIf((*) => DeskClaudeActive())
        for k in ["Enter", "NumpadEnter", "^Enter", "^NumpadEnter"]
            Hotkey(k, (*) => DeskClaudeGo())
        Hotkey("Up", (*) => DeskClaudeStep(-1))
        Hotkey("Down", (*) => DeskClaudeStep(1))
        Hotkey("PgUp", (*) => DeskClaudeStep(-10))
        Hotkey("PgDn", (*) => DeskClaudeStep(10))
        HotIf()
        OnMessage(0x6, SearchActivate)                          ; WM_ACTIVATE: Klick daneben schliesst
    }
}
SearchBuildOther() {
    global gSW
    Critical()                                                  ; nicht mittendrin schliessen (Fehler "control is destroyed")
    if (!IsSet(gSW) || !IsObject(gSW) || !gSW.g)
        return
    if (A_TimeIdlePhysical < 700)                               ; erst wenn niemand tippt: "11", Enter soll nicht stocken
        return SetTimer(SearchBuildOther, -300)
    for tab in [1, 3, 2]
        if (!gSW.built.Has(tab)) {
            SearchBuildTab(tab)
            SetTimer(SearchBuildOther, -100)                    ; einer je Durchlauf
            return
        }
}
SearchFocus() {
    global gSW, gWF, gCS, gDC
    try (gSW.tabs.Value = 1 ? gWF : gSW.tabs.Value = 2 ? gCS : gDC).ed.Focus()
}
; Reiter erst bei Bedarf aufbauen: der gewuenschte vor dem Zeigen, der andere danach unsichtbar
; (Henning 02.12.: leeres Fenster, das sich erst fuellt, sah schlecht aus)
SearchBuildTab(tab) {
    global gSW
    if (gSW.built.Has(tab))
        return
    gSW.built[tab] := true
    gSW.tabs.UseTab(tab)
    (tab = 1) ? WinFinderBuild(gSW.g) : (tab = 2) ? ChatStarterBuild(gSW.g) : DeskClaudeBuild(gSW.g)
    gSW.tabs.UseTab()
    if (DllCall("IsWindowVisible", "Ptr", gSW.g.Hwnd)) {
        gSW.g.GetClientPos(, , &cw, &ch)
        SearchLayout(gSW.g, 0, cw, ch)
    }
}
SearchTabChange() {
    global gSW, gWF, gCS
    if (!IsSet(gSW) || !IsObject(gSW) || !gSW.g)
        return
    SearchBuildTab(gSW.tabs.Value)
    SearchFocus()
}
SearchActivate(wp, lp, msg, hwnd) {
    global gSW
    if (IsSet(gSW) && IsObject(gSW) && gSW.g && hwnd = gSW.g.Hwnd && !(wp & 0xFFFF))
        SetTimer(SearchClose, -1)
}
SearchClose(*) {
    global gSW, gWF, gCS, gDC
    if (!IsSet(gSW) || !IsObject(gSW) || !gSW.g)
        return
    g := gSW.g, gSW.g := 0
    try gDC.g := 0
    try gWF.g := 0
    try gCS.g := 0
    try {                                                       ; Lage und Groesse fuer das naechste Mal
        if (!DllCall("IsIconic", "Ptr", g.Hwnd) && !DllCall("IsZoomed", "Ptr", g.Hwnd)) {
            WinGetPos(&x, &y, &w, &h, g.Hwnd)
            IniWrite(x "," y "," w "," h, CONF["IniPath"], "Search", "Pos")
        }
    }
    try g.Destroy()
}
SearchLayout(g, mm, w, h) {
    global gSW
    if (mm = -1 || !IsSet(gSW) || !IsObject(gSW) || !gSW.g)
        return
    gSW.tabs.Move(, , w - 2 * g.MarginX, h - 2 * g.MarginY)
    gSW.tabs.GetPos(&tx, &ty, &tw, &th)
    if (gSW.built.Has(1))
        WinFinderLayout(tx + tw - 12, ty + th - 10)
    if (gSW.built.Has(2))
        ChatStarterLayout(tx + tw - 12, ty + th - 10)
    if (gSW.built.Has(3))
        DeskClaudeLayout(tx + tw - 12, ty + th - 10)
}
WinFinderBuild(g) {
    global gWF
    g.SetFont("s10 cDefault", "Segoe UI")
    ed := g.Add("Edit", "Section w840")
    lv := g.Add("ListView", "xs w840 r18 -Multi NoSort +0x40 +LV0x10000", [T("wf.col.title"), T("wf.col.prog"), T("wf.col.desk"), ""])
    g.SetFont("s9 c808080")
    hn := g.Add("Text", "xs w840", T("wf.hint"))
    gWF := {g: g, ed: ed, lv: lv, hn: hn, all: WinFinderList(), shown: [], sortCol: 0, sortDesc: false, cur: GetCurrentDesktop()}
    lv.SetImageList(WinFinderImageList(), 1)
    lv.OnNotify(-12, WinFinderDraw)
    ed.OnEvent("Change", (*) => WinFinderFill())
    lv.OnEvent("DoubleClick", (*) => WinFinderGo(GetKeyState("Ctrl")))
    lv.OnEvent("Click", (l, row) => (row && LVHitSub(l) = 3) ? WinFinderGo(GetKeyState("Ctrl"), row) : 0)
    LVColOrder(lv, [3, 0, 1, 2])                                ; Sprungpfeil ganz vorn
    lv.OnEvent("ColClick", WinFinderSort)
    WinFinderFill()
}
WinFinderImageList() => ChatIconList()
ListIconSize() => Max(SysGet(49), Round(20 * A_ScreenDPI / 96))
; Symbol eines Fensters wie in der Taskleiste: erst das Fenster selbst (kurz, haengende Programme
; werden uebergangen), dann die Fensterklasse, zuletzt die Programmdatei
WinFinderIconFor(r) {
    static byIcon := Map(), byPath := Map(), byWin := Map()
    if (byWin.Has(r.h))                                         ; je Fenster gemerkt: keine Nachfrage mehr
        return byWin[r.h]
    return byWin[r.h] := WinFinderIconFetch(r, byIcon, byPath)
}
WinFinderIconFetch(r, byIcon, byPath) {
    hic := 0
    if (!DllCall("IsHungAppWindow", "Ptr", r.h))
        for t in [1, 2, 0] {                                    ; ICON_BIG, ICON_SMALL2, ICON_SMALL
            if (hic)
                break
            DllCall("SendMessageTimeoutW", "Ptr", r.h, "UInt", 0x7F, "Ptr", t, "Ptr", 0, "UInt", 0x2, "UInt", 50, "Ptr*", &hic)
        }
    if (!hic)
        hic := DllCall("GetClassLongPtrW", "Ptr", r.h, "Int", -14, "Ptr")     ; GCLP_HICON
    if (!hic)
        hic := DllCall("GetClassLongPtrW", "Ptr", r.h, "Int", -34, "Ptr")     ; GCLP_HICONSM
    if (hic) {
        if (byIcon.Has(hic))
            return byIcon[hic]
        n := 0
        try n := IL_Add(ChatIconList(), "HICON:*" hic)          ; * : das Symbol gehoert dem Fenster
        if (n)
            return byIcon[hic] := n
    }
    if (r.path = "")
        return 1
    if (byPath.Has(r.path))
        return byPath[r.path]
    n := 0
    try n := IL_Add(ChatIconList(), r.path)
    return byPath[r.path] := (n ? n : 1)
}
WinFinderActive() {
    global gSW, gWF
    return IsSet(gSW) && IsObject(gSW) && gSW.g && gSW.tabs.Value = 1 && gSW.built.Has(1) && WinActive("ahk_id " gSW.g.Hwnd)
}
WinFinderActivate(wp, lp, msg, hwnd) => SearchActivate(wp, lp, msg, hwnd)
WinFinderClose(*) => SearchClose()
WinFinderFill() {
    global gWF
    words := StrSplit(Trim(gWF.ed.Value), " ", " `t")
    list := []
    for r in gWF.all {
        ok := true
        for w in words
            if (w != "" && !InStr(r.title, w) && !InStr(r.prog, w) && !InStr(WinFinderDesk(r.d), w)) {
                ok := false
                break
            }
        if (ok)
            list.Push(r)
    }
    if (gWF.sortCol) {
        keys := ""
        for i, r in list
            keys .= (gWF.sortCol = 1 ? r.title : gWF.sortCol = 2 ? r.prog " " r.title
                : Format("{:04}", r.d + 3) " " r.title) "`t" i "`n"
        sorted := []
        for line in StrSplit(Sort(RTrim(keys, "`n"), gWF.sortDesc ? "R" : ""), "`n")
            if (line != "")
                sorted.Push(list[Integer(SubStr(line, InStr(line, "`t", , -1) + 1))])
        list := sorted
    }
    gWF.shown := [], lv := gWF.lv
    lv.Opt("-Redraw"), lv.Delete()
    for r in list {
        gWF.shown.Push(r)
        ti := r.title
        if (Ord(ti) >= 0x2000 && (sp := InStr(ti, " ")))       ; fuehrendes Emoji (Claude-Chats) als Symbol
            ico := ChatEmojiIcon(SubStr(ti, 1, sp - 1)), ti := LTrim(SubStr(ti, sp + 1))
        else
            ico := WinFinderIconFor(r)
        lv.Add((gWF.shown.Length = 1 ? "Select Focus " : "") "Icon" ico
            , ti, r.prog, "● " WinFinderDesk(r.d) (r.min ? "   (minimiert)" : ""), "➜")
    }
    lv.Opt("+Redraw")
}
; Fenster des aktuellen Desktops (und angeheftete) dunkel, die anderen grau
WinFinderDraw(ctl, lp) {
    global gWF
    stage := NumGet(lp, 24, "UInt")
    if (stage = 1 || stage = 0x10001)
        return 0x20                                             ; je Zeile, dann je Spalte melden
    if (stage = 0x30001) {
        i := NumGet(lp, 56, "UPtr") + 1, sub := NumGet(lp, 88, "Int")
        if (IsSet(gWF) && IsObject(gWF) && i <= gWF.shown.Length) {
            r := gWF.shown[i], here := (r.d = gWF.cur || r.d = -2)
            if (sub = 0)
                c := here ? 0x1A1A1A : 0x4A4A4A
            else if (sub = 3)                                   ; Sprungpfeil
                c := 0x1A7AFF
            else if (sub = 1)
                c := 0x787878
            else if (r.d = -2)
                c := 0x787878
            else {                                              ; Desktop in seiner Farbe, etwas dunkler
                rgb := Mix(DesktopColor(r.d), 0x000000, 78)
                c := ((rgb & 0xFF) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 0xFF)
            }
            NumPut("UInt", c, lp, 80)
        }
    }
    return 0
}
WinFinderSort(lv, col) {
    global gWF
    if (col = 4)
        return
    if (gWF.sortCol = col)
        gWF.sortDesc := !gWF.sortDesc
    else
        gWF.sortCol := col, gWF.sortDesc := false
    WinFinderFill()
}
WinFinderStep(d) {
    global gWF
    n := gWF.shown.Length
    if (!n)
        return
    row := gWF.lv.GetNext(0)
    row := Min(Max((row ? row : 1) + d, 1), n)
    gWF.lv.Modify(0, "-Select")
    gWF.lv.Modify(row, "Select Focus Vis")
}
WinFinderGo(here, row := 0) {
    global gWF
    if (!gWF.shown.Length)
        return
    if (!row)
        row := gWF.lv.GetNext(0)
    r := gWF.shown[row ? row : 1]
    WinFinderClose()
    h := r.h
    if (!DllCall("IsWindow", "Ptr", h))
        return
    cur := GetCurrentDesktop()
    if (here && r.d >= 0 && r.d != cur)                         ; Strg+Enter: hierher holen
        VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", cur)
    else if (r.d >= 0 && r.d != cur)                            ; Enter: zum Fenster wechseln
        SwitchToDesktop(r.d)
    if (DllCall("IsIconic", "Ptr", h))
        DllCall("ShowWindow", "Ptr", h, "Int", 9)               ; SW_RESTORE
    try WinActivate("ahk_id " h)
    SetTimer(WinFinderFlash.Bind(h), -450)                      ; nach dem Wechsel: zeigen, welches Fenster es ist
}
; Gefundenes Fenster zeigen (Henning 02.12.): ein orangefarbener Rahmen blinkt viermal um das Fenster
; und um seine Schaltflaeche in der Taskleiste, damit man auf mehreren Bildschirmen sofort sieht, wo es
; liegt. FlashWindowEx half nicht: Windows laesst die Schaltflaeche des aktiven Fensters nicht blinken.
WinFinderFlash(h) {
    if (!DllCall("IsWindow", "Ptr", h))
        return
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")   ; echte Pixel, auch bei gemischter Skalierung
    rects := []
    try {
        rc := Buffer(16, 0)
        if (DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 9, "Ptr", rc, "UInt", 16) = 0)   ; sichtbarer Rahmen
            rects.Push([NumGet(rc, 0, "Int"), NumGet(rc, 4, "Int"), NumGet(rc, 8, "Int"), NumGet(rc, 12, "Int"), 5])
        if (IsObject(b := TaskbarButtonRect(h)))
            rects.Push([b[1] - 2, b[2] - 2, b[3] + 2, b[4] + 2, 3])
        HighlightFrames(rects)
    }
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
}
; Lage der Taskleisten-Schaltflaeche eines Fensters (UI Automation: AutomationId "Window: 0x<hwnd>",
; auf allen Taskleisten). Rueckgabe [l, t, r, b] oder 0. Haengt der Explorer, wird nichts gefragt.
TaskbarButtonRect(h) {
    static uia := 0
    if (!uia)
        uia := ComObject("{e22ad333-b25f-460c-83d0-0581107395c9}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
    v := Buffer(24, 0), NumPut("UShort", 8, v, 0)                                       ; VT_BSTR
    NumPut("Ptr", DllCall("OleAut32\SysAllocString", "Str", Format("Window: 0x{:x}", h), "Ptr"), v, 8)
    cond := 0, out := 0
    ComCall(23, uia, "Int", 30011, "Ptr", v, "Ptr*", &cond)                             ; CreatePropertyCondition(AutomationId)
    DllCall("OleAut32\VariantClear", "Ptr", v)
    trays := []
    for cls in ["Shell_TrayWnd", "Shell_SecondaryTrayWnd"]
        for tw in WinGetList("ahk_class " cls)
            trays.Push(tw)
    for tw in trays {
        if (DllCall("IsHungAppWindow", "Ptr", tw))
            continue
        el := 0, f := 0
        try {
            ComCall(6, uia, "Ptr", tw, "Ptr*", &el)                                      ; ElementFromHandle
            ComCall(5, el, "Int", 4, "Ptr", cond, "Ptr*", &f)                           ; FindFirst(Descendants)
            if (f) {
                r := Buffer(16, 0)
                ComCall(43, f, "Ptr", r)                                                ; CurrentBoundingRectangle
                l := NumGet(r, 0, "Int"), tp := NumGet(r, 4, "Int")
                out := [l, tp, NumGet(r, 8, "Int"), NumGet(r, 12, "Int")]
            }
        }
        if (f)
            ObjRelease(f)
        if (el)
            ObjRelease(el)
        if (IsObject(out))
            break
    }
    ObjRelease(cond)
    return out
}
; Rahmen (je [l, t, r, b, Staerke], Bildschirm-Pixel) viermal aufblinken lassen, durchklickbar
HighlightFrames(rects) {
    if (!rects.Length)
        return
    gs := []
    for rc in rects {
        w := rc[3] - rc[1], hh := rc[4] - rc[2], th := rc[5]
        if (w < 2 * th + 2 || hh < 2 * th + 2)
            continue
        g := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08000020 -DPIScale")          ; nicht aktivierbar, durchklickbar
        g.BackColor := "FF7A1A"
        g.Show("Hide NA x" rc[1] " y" rc[2] " w" w " h" hh)
        o := DllCall("CreateRectRgn", "Int", 0, "Int", 0, "Int", w, "Int", hh, "Ptr")
        i := DllCall("CreateRectRgn", "Int", th, "Int", th, "Int", w - th, "Int", hh - th, "Ptr")
        DllCall("CombineRgn", "Ptr", o, "Ptr", o, "Ptr", i, "Int", 4)                  ; RGN_DIFF: nur der Rand
        DllCall("DeleteObject", "Ptr", i)
        DllCall("SetWindowRgn", "Ptr", g.Hwnd, "Ptr", o, "Int", 0)                      ; gehoert danach dem Fenster
        gs.Push(g)
    }
    step := 0
    tick() {
        step++
        for g in gs
            try (Mod(step, 2) ? g.Show("NA") : g.Hide())
        if (step >= 8) {                                        ; viermal (Henning 02.12.)
            for g in gs
                try g.Destroy()
            return
        }
        SetTimer(tick, -260)
    }
    tick()
}
WinFinderLayout(R, B) {
    global gWF
    if (!IsSet(gWF) || !IsObject(gWF) || !gWF.g)
        return
    gWF.ed.GetPos(&ex)
    iw := R - ex
    gWF.ed.Move(, , iw)
    gWF.lv.GetPos(, &ly)
    gWF.hn.GetPos(, , , &hh)
    hy := B - hh
    gWF.lv.Move(, , iw, Max(80, hy - 6 - ly))
    gWF.hn.Move(, hy, iw)
    rc := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", gWF.lv.Hwnd, "Ptr", rc)
    sc := A_ScreenDPI / 96, cw := NumGet(rc, 8, "Int")
    wP := Round(150 * sc), wD := Round(170 * sc), wJ := Round(28 * sc)
    gWF.lv.ModifyCol(1, Max(Round(150 * sc), cw - wP - wD - wJ - 4)), gWF.lv.ModifyCol(2, wP), gWF.lv.ModifyCol(3, wD)
    gWF.lv.ModifyCol(4, wJ " Center")
}

; F5 in einem Fenster der Claude-App laedt die ganze App neu, alle Fenster springen dabei auf den
; Hauptbildschirm (Henning 02.12., gemeint war der Browser). Deshalb erst nachfragen. Nur F5 und
; Strg+F5; ob Strg+R ebenso neu laedt, ist nicht geprueft.
ApplyClaudeF5() {
    st := (CONF["ClaudeF5Ask"] && CONF["ClaudeCode"]) ? "On" : "Off"
    HotIf(ClaudeAppActive)                                      ; dieselbe Funktion: sonst legt jedes
    try Hotkey("$F5", ClaudeF5Ask, st)
    try Hotkey("$^F5", ClaudeF5Ask, st)
    HotIf()
}
ClaudeAppActive(*) => WinActive("ahk_exe claude.exe")         ; Umschalten eine neue Variante an
ClaudeF5Ask(hk) {
    h := WinExist("A")
    if (MsgBox(T("claude.f5ask"), "DeskTabs", "YesNo Icon? Default2 Owner" h) != "Yes")
        return
    try WinActivate("ahk_id " h)
    try WinWaitActive("ahk_id " h, , 1)
    Send(InStr(hk, "^") ? "^{F5}" : "{F5}")
}
; Spalte (0-basiert) unter der Maus in einer ListView, -1 = keine (LVM_SUBITEMHITTEST)
LVHitSub(lv) {
    pt := Buffer(8, 0)
    DllCall("GetCursorPos", "Ptr", pt)
    DllCall("ScreenToClient", "Ptr", lv.Hwnd, "Ptr", pt)
    hi := Buffer(24, 0)
    NumPut("Int", NumGet(pt, 0, "Int"), "Int", NumGet(pt, 4, "Int"), hi, 0)
    if (SendMessage(0x1039, 0, hi.Ptr, lv.Hwnd) < 0)
        return -1
    return NumGet(hi, 16, "Int")
}
; Anzeigereihenfolge der Spalten (0-basierte Spaltennummern)
LVColOrder(lv, order) {
    co := Buffer(order.Length * 4)
    for i, v in order
        NumPut("Int", v, co, (i - 1) * 4)
    SendMessage(0x103A, order.Length, co.Ptr, lv.Hwnd)          ; LVM_SETCOLUMNORDERARRAY
}
; ---------------------------------------------------------------------------------------------
; Eigene Taskleisten-Symbole fuer Nebenfenster der Claude-App (Henning 09.12.): ausgedockte
; Artefakte, Browser und Dokumente sehen in der Taskleiste sonst aus wie jeder Chat. Sie bekommen
; ein Symbol in der Farbe ihrer Instanz (A Claude-Orange, B Blau) mit 🧩, 🌐 oder 📄 (WM_SETICON,
; wie der Helfer fuer die blauen Symbole von B). Setzt die App ihr Symbol zurueck, setzt der
; naechste Durchlauf es wieder.
; ---------------------------------------------------------------------------------------------
ClaudePaneIconTick() {
    global gPaneKind
    if (!CONF["ClaudeCode"] || !CONF["ClaudePaneIcons"] || ExplorerQuiet())
        return
    if (!IsSet(gPaneKind) || !IsObject(gPaneKind))
        gPaneKind := PaneKindLoad()
    changed := false
    for h, v in gPaneKind.Clone()
        if (!DllCall("IsWindow", "Ptr", h))
            gPaneKind.Delete(h), changed := true
    dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe") {
        try {
            if (!(WinGetStyle("ahk_id " h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
                continue
            if (DllCall("IsHungAppWindow", "Ptr", h))
                continue
            kind := ClaudeWinKind(h)
            ; Browser und Dokumente erkennt DeskTabs nur, wenn sie sichtbar sind: frueher Erkanntes gilt weiter,
            ; auch nach einem Neustart von DeskTabs (sonst blieb ihr Symbol schwarz, Henning 16.12.)
            if (kind = "" && gPaneKind.Has(h))
                kind := gPaneKind[h]
            if (kind = "")
                continue
            if (!gPaneKind.Has(h) || gPaneKind[h] != kind)
                gPaneKind[h] := kind, changed := true
            ico := ClaudeKindIcons(kind, ClaudeInstance(h) = "")
            if (!ico.small || !ico.big)
                continue
            cur := 0                                            ; schon unser Symbol? Dann nichts tun
            DllCall("SendMessageTimeoutW", "Ptr", h, "UInt", 0x7F, "Ptr", 1, "Ptr", 0, "UInt", 0x2, "UInt", 50, "Ptr*", &cur)
            if (cur = ico.big)
                continue
            DllCall("SendMessageTimeoutW", "Ptr", h, "UInt", 0x80, "Ptr", 0, "Ptr", ico.small, "UInt", 0x2, "UInt", 100, "Ptr", 0)
            DllCall("SendMessageTimeoutW", "Ptr", h, "UInt", 0x80, "Ptr", 1, "Ptr", ico.big, "UInt", 0x2, "UInt", 100, "Ptr", 0)
        }
    }
    DetectHiddenWindows(dhw)
    if (changed)
        PaneKindSave()
}
; Erkannte Nebenfenster (Fenster und Prozess), damit ein Neustart von DeskTabs sie wiederfindet
PaneKindFile() => EnvGet("LOCALAPPDATA") "\DeskTabs\claude-panes.txt"
PaneKindLoad() {
    out := Map(), txt := "", dhw := A_DetectHiddenWindows
    try txt := FileRead(PaneKindFile(), "UTF-8")
    DetectHiddenWindows(true)
    for line in StrSplit(txt, "`n", "`r") {
        f := StrSplit(line, "|")
        if (f.Length < 3 || !IsInteger(f[1]))
            continue
        try if (WinGetPID("ahk_id " Integer(f[1])) = Integer(f[2]) && InStr(WinGetProcessName("ahk_id " Integer(f[1])), "claude"))
            out[Integer(f[1])] := f[3]
    }
    DetectHiddenWindows(dhw)
    return out
}
PaneKindSave() {
    global gPaneKind
    txt := "", dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    for h, kind in gPaneKind
        try txt .= h "|" WinGetPID("ahk_id " h) "|" kind "`n"
    DetectHiddenWindows(dhw)
    try {
        DirCreate(EnvGet("LOCALAPPDATA") "\DeskTabs")
        fo := FileOpen(PaneKindFile(), "w", "UTF-8"), fo.Write(txt), fo.Close()
    }
}
; Beim Beenden das App-Symbol zurueckgeben: unsere Symbole verschwinden mit dem Prozess, die Taskleiste
; zeigte sonst ein schwarzes Quadrat, bis DeskTabs wieder laeuft
PaneIconsReset() {
    global gPaneKind
    if (!IsSet(gPaneKind) || !IsObject(gPaneKind))
        return
    for h, kind in gPaneKind
        for which in [0, 1]
            DllCall("SendMessageTimeoutW", "Ptr", h, "UInt", 0x80, "Ptr", which, "Ptr", 0, "UInt", 0x2, "UInt", 100, "Ptr", 0)
}
; Art eines Claude-Fensters: "art" Artefakte, "doc" ausgedocktes Dokument, "web" Browser, sonst ""
ClaudeWinKind(h) {
    ti := ""
    try ti := WinGetTitle("ahk_id " h)
    if (ti == "Artefakte" || ti == "Artifacts")
        return "art"
    if (ti == "Browser")
        return "web"
    if (ti = "" || ti == "Claude" || InStr(ti, "["))
        return ""
    if (!ClaudePaneWin(h))                                      ; erkennbar am Knopf "Im Sitzungsfenster oeffnen"
        return ""
    return RegExMatch(ti, "i)\.(md|markdown|txt|pdf|html?|json|csv|ya?ml|log|docx?|xlsx?)\b") ? "doc" : "web"
}
; Symbolpaar (klein und gross) je Art und Instanz, einmal gezeichnet und dann behalten
ClaudeKindIcons(kind, instA) {
    static cache := Map()
    key := kind (instA ? "A" : "B")
    if (cache.Has(key))
        return cache[key]
    emo := kind = "art" ? "🧩" : kind = "doc" ? "📄" : "🌐"
    bg := instA ? 0xD97757 : 0x3B7DD8
    pair := {small: BadgeIcon(emo, bg, SysGet(49)), big: BadgeIcon(emo, bg, Max(32, SysGet(11)))}
    if (pair.small && pair.big)
        cache[key] := pair
    return pair
}
; Farbiges Plaettchen mit Emoji als HICON (Direct2D und DirectWrite, Farbschrift)
; Zeichenbefehle ohne Rueckgabewert (SetDpi, BeginDraw, Clear, Fill..., DrawText) brauchen bei ComCall den
; Rueckgabetyp "Int": sonst prueft AutoHotkey einen Zufallswert als HRESULT und bricht manchmal ab.
BadgeIcon(emo, bg, sz) {
    static d2 := 0, dw := 0, rt := 0, fmts := Map(), warm := false
    if (!warm) {                                                ; das allererste Bild bleibt leer: einmal wegwerfen
        warm := true
        try DllCall("DestroyIcon", "Ptr", BadgeIcon(emo, bg, sz))
    }
    hdc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    bi := Buffer(40, 0)
    NumPut("UInt", 40, bi, 0), NumPut("Int", sz, bi, 4), NumPut("Int", -sz, bi, 8)
    NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
    bits := 0, drawn := false
    hbm := DllCall("CreateDIBSection", "Ptr", hdc, "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", hbm, "Ptr")
    try {
        if (!d2) {
            DllCall("LoadLibrary", "Str", "d2d1.dll", "Ptr")    ; fest laden: DllCall entlaedt sie sonst gleich wieder
            DllCall("LoadLibrary", "Str", "dwrite.dll", "Ptr")
            iid := Buffer(16)
            DllCall("ole32\IIDFromString", "Str", "{06152247-6f50-465a-9245-118bfd3b6007}", "Ptr", iid)
            DllCall("d2d1\D2D1CreateFactory", "Int", 0, "Ptr", iid, "Ptr", 0, "Ptr*", &d2, "HRESULT")
            DllCall("ole32\IIDFromString", "Str", "{b859ee5a-d838-4b5b-a2e8-1adc7d93db48}", "Ptr", iid)
            DllCall("dwrite\DWriteCreateFactory", "Int", 0, "Ptr", iid, "Ptr*", &dw, "HRESULT")
            pr := Buffer(28, 0)
            NumPut("UInt", 87, pr, 4), NumPut("UInt", 1, pr, 8)  ; B8G8R8A8, vormultipliziertes Alpha
            ComCall(16, d2, "Ptr", pr, "Ptr*", &rt)              ; CreateDCRenderTarget
            ComCall(51, rt, "Float", 96.0, "Float", 96.0, "Int")        ; SetDpi: 1 DIP = 1 Pixel
        }
        if (!fmts.Has(sz)) {
            fmt := 0
            ComCall(15, dw, "Str", "Segoe UI Emoji", "Ptr", 0, "Int", 400, "Int", 0, "Int", 5
                , "Float", sz * 0.6, "Str", "de-de", "Ptr*", &fmt)                               ; CreateTextFormat
            ComCall(3, fmt, "Int", 2), ComCall(4, fmt, "Int", 2)                                 ; zentriert
            fmts[sz] := fmt
        }
        {
            rc := Buffer(16, 0), NumPut("Int", sz, rc, 8), NumPut("Int", sz, rc, 12)
            ComCall(57, rt, "Ptr", hdc, "Ptr", rc)                                              ; BindDC
            col := Buffer(16, 0)
            NumPut("Float", ((bg >> 16) & 0xFF) / 255, "Float", ((bg >> 8) & 0xFF) / 255, "Float", (bg & 0xFF) / 255, "Float", 1.0, col)
            br := 0, wb := 0
            ComCall(8, rt, "Ptr", col, "Ptr", 0, "Ptr*", &br)                                   ; Flaeche
            NumPut("Float", 1.0, "Float", 1.0, "Float", 1.0, "Float", 1.0, col)
            ComCall(8, rt, "Ptr", col, "Ptr", 0, "Ptr*", &wb)                                   ; fuer DrawText
            ComCall(48, rt, "Int")                                                                     ; BeginDraw
            ComCall(47, rt, "Ptr", Buffer(16, 0), "Int")                                               ; Clear: durchsichtig
            rr := Buffer(24, 0), m := sz * 0.04
            NumPut("Float", m, "Float", m, "Float", sz - m, "Float", sz - m, "Float", sz * 0.22, "Float", sz * 0.22, rr)
            ComCall(19, rt, "Ptr", rr, "Ptr", br, "Int")                                               ; FillRoundedRectangle
            lr := Buffer(16, 0), NumPut("Float", sz, lr, 8), NumPut("Float", sz, lr, 12)
            ComCall(27, rt, "Str", emo, "UInt", StrLen(emo), "Ptr", fmts[sz], "Ptr", lr, "Ptr", wb
                , "Int", 4, "Int", 0, "Int")                                                           ; DrawText, Farbschrift
            ComCall(49, rt, "Ptr", 0, "Ptr", 0)                                                 ; EndDraw
            ObjRelease(br), ObjRelease(wb)
        }
        drawn := true
    } catch as e
        try FileAppend(Format("[{1}] Taskleisten-Symbol: {2} (Zeile {3})`n", A_Now, e.Message, e.Line), A_ScriptDir "\_error.log")
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    DllCall("DeleteDC", "Ptr", hdc)
    if (!drawn) {                                               ; nie ein leeres Symbol setzen: die Taskleiste
        DllCall("DeleteObject", "Ptr", hbm)                     ; zeichnet es als schwarzes Quadrat (16.12.)
        return 0
    }
    mask := DllCall("CreateBitmap", "Int", sz, "Int", sz, "UInt", 1, "UInt", 1, "Ptr", 0, "Ptr")
    ii := Buffer(32, 0)
    NumPut("Int", 1, ii, 0), NumPut("Ptr", mask, ii, 16), NumPut("Ptr", hbm, ii, 24)
    hic := DllCall("CreateIconIndirect", "Ptr", ii, "Ptr")
    DllCall("DeleteObject", "Ptr", mask), DllCall("DeleteObject", "Ptr", hbm)
    return hic
}
; ---------------------------------------------------------------------------------------------
; Dritter Reiter (Henning 16.12.): die Claude-Fenster dieses Desktops. Strg+Alt+Ziffernblock 0,
; Nummer tippen ("11"), Enter: Das Suchfenster geht zu, und um das Fenster blinkt der Rahmen. Auch
; ein einfacher Klick auf die Zeile genuegt, hier gibt es nichts auszuwaehlen.
; ---------------------------------------------------------------------------------------------
DeskClaudeList() {
    out := [], cur := GetCurrentDesktop(), dhw := A_DetectHiddenWindows, recs := Map()
    try for r in ChatList()
        if (!recs.Has(r.inst "|" r.title))
            recs[r.inst "|" r.title] := r
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe") {
        try {
            if (!(WinGetStyle("ahk_id " h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
                continue
            if (!PinState(h) && VD("GetWindowDesktopNumber", "Ptr", h, "Int") != cur)
                continue
            ti := WinGetTitle("ahk_id " h), inst := ClaudeInstance(h), path := ""
            if (ti = "")
                continue
            try path := WinGetProcessPath("ahk_id " h)
            r := {h: h, title: ti, inst: inst, path: path, ts: 0, st: "", num: ClaudeTitleNum(ti), scr: DeskClaudeScreen(h)}
            if (recs.Has(inst "|" ti))
                r.ts := recs[inst "|" ti].t, r.st := ChatState(recs[inst "|" ti].cli)
            if (ti == "Claude")
                r.title := T("dc.mainwin")
            out.Push(r)
        }
    }
    DetectHiddenWindows(dhw)
    return out
}
; Chat-Nummer aus dem Titel: "[Acme] 05. ..." -> "5", "[Acme]B 1.2 ..." -> "1.2", "14b." -> "14b"
ClaudeTitleNum(ti) => RegExMatch(ti, "\]\s*[A-Z]?\s*0*(\d+(?:\.\d+)*[a-zA-Z]?)\b", &m) ? StrLower(m[1]) : ""
; Bildschirm eines Fensters vom Hauptbildschirm aus gesehen
DeskClaudeScreen(h) {
    if (DllCall("IsIconic", "Ptr", h))
        return T("dc.min")
    hm := DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")
    hp := DllCall("MonitorFromPoint", "Int64", 0, "UInt", 1, "Ptr")                     ; Hauptbildschirm enthaelt 0,0
    if (hm = hp)
        return T("dc.main")
    a := Buffer(40, 0), b := Buffer(40, 0), NumPut("UInt", 40, a), NumPut("UInt", 40, b)
    DllCall("GetMonitorInfoW", "Ptr", hm, "Ptr", a), DllCall("GetMonitorInfoW", "Ptr", hp, "Ptr", b)
    if (NumGet(a, 16, "Int") <= NumGet(b, 8, "Int"))
        return T("dc.up")
    if (NumGet(a, 8, "Int") >= NumGet(b, 16, "Int"))
        return T("dc.down")
    return NumGet(a, 4, "Int") < NumGet(b, 4, "Int") ? T("dc.left") : T("dc.right")
}
; 0 = passt nicht, 1 = Text passt, 2 = die getippte Nummer ist genau die Chat-Nummer
DeskClaudeMatch(r, words) {
    rank := 1
    for w in words {
        if (w = "")
            continue
        if (r.num != "" && RegExMatch(w, "i)^0*(\d+(?:\.\d+)*[a-z]?)\.?$", &m) && StrLower(m[1]) == r.num)
            rank := 2
        else if (!InStr(r.title, w) && !InStr(r.scr, w))
            return 0
    }
    return rank
}
DeskClaudeBuild(g) {
    global gDC
    g.SetFont("s10 cDefault", "Segoe UI")
    ed := g.Add("Edit", "Section w840")
    lv := g.Add("ListView", "xs w840 r18 -Multi NoSort +0x40 +LV0x10000", [T("cs.col.title"), "", T("dc.col.screen"), T("cs.col.time"), ""])
    g.SetFont("s9 c808080")
    hn := g.Add("Text", "xs w840", T("dc.hint"))
    gDC := {g: g, ed: ed, lv: lv, hn: hn, all: DeskClaudeList(), shown: [], sortCol: 1, sortDesc: false}
    lv.SetImageList(ChatIconList(), 1)
    lv.OnNotify(-12, DeskClaudeDraw)
    LVColOrder(lv, [4, 1, 0, 2, 3])                             ; Sprungpfeil, Status-Punkt, dann der Titel
    ed.OnEvent("Change", (*) => DeskClaudeFill())
    lv.OnEvent("Click", (l, row) => row ? DeskClaudeGo(row) : 0)
    lv.OnEvent("ColClick", DeskClaudeSort)
    DeskClaudeFill()
}
DeskClaudeFill() {
    global gDC
    words := StrSplit(Trim(gDC.ed.Value), " ", " `t"), keys := "", sc := gDC.sortCol
    for k, r in gDC.all {
        rank := DeskClaudeMatch(r, words)
        if (!rank)
            continue
        ts := Format("{:016}", r.ts)
        if (sc = 1) {                                           ; Projekt, dann Nummer als Zahl ("2" vor "11")
            nk := ""
            for part in StrSplit(r.num, ".")
                nk .= (RegExMatch(part, "^(\d+)(\w*)$", &m) ? Format("{:05}", Integer(m[1])) m[2] : part) "."
            key := (RegExMatch(r.title, "\[([^\]]+)\]", &m) ? "0" m[1] : "1") "|" (nk = "" ? "~" : nk) "|" r.title
        } else
            key := sc = 2 ? (r.st = "w" ? 3 : r.st = "q" ? 2 : r.st = "r" ? 1 : 0) ts : sc = 3 ? r.scr "|" r.title : ts
        keys .= rank "`t" key "`t" k "`n"
    }
    gDC.shown := [], lv := gDC.lv
    lv.Opt("-Redraw"), lv.Delete()
    for rank in ["2", "1"] {                                    ; genaue Nummer immer oben
        part := ""
        for line in StrSplit(keys, "`n")
            if (SubStr(line, 1, 1) = rank)
                part .= SubStr(line, 3) "`n"
        for line in StrSplit(Sort(RTrim(part, "`n"), gDC.sortDesc ? "R" : ""), "`n") {
            if (line = "")
                continue
            r := gDC.all[Integer(SubStr(line, InStr(line, "`t", , -1) + 1))]
            gDC.shown.Push(r)
            name := r.title
            if (Ord(name) >= 0x2000 && (sp := InStr(name, " ")))
                ico := ChatEmojiIcon(SubStr(name, 1, sp - 1)), name := LTrim(SubStr(name, sp + 1))
            else
                ico := WinFinderIconFor(r)
            lv.Add((gDC.shown.Length = 1 ? "Select Focus " : "") "Icon" ico, name
                , (r.st = "w" || r.st = "q" || r.st = "r") ? "●" : "", r.scr, ChatAgo(r.ts), "➜")
        }
    }
    lv.Opt("+Redraw")
}
DeskClaudeSort(lv, col) {
    global gDC
    if (col = 5)
        return
    if (gDC.sortCol = col)
        gDC.sortDesc := !gDC.sortDesc
    else                                                        ; Status und Zuletzt: Groesstes zuerst
        gDC.sortCol := col, gDC.sortDesc := (col = 2 || col = 4)
    DeskClaudeFill()
}
DeskClaudeDraw(ctl, lp) {
    global gDC
    stage := NumGet(lp, 24, "UInt")
    if (stage = 1 || stage = 0x10001)
        return 0x20
    if (stage = 0x30001) {
        i := NumGet(lp, 56, "UPtr") + 1, sub := NumGet(lp, 88, "Int")
        if (IsSet(gDC) && IsObject(gDC) && i <= gDC.shown.Length) {
            r := gDC.shown[i]
            NumPut("UInt", sub = 0 ? (r.inst = "" ? 0x3D62C8 : 0xC86A2C) : sub = 4 ? 0x1A7AFF
                : sub = 1 ? (r.st = "w" ? 0x2B2BE0 : r.st = "q" ? 0x1E6AF0 : 0xA0A0A0) : 0x505050, lp, 80)
        }
    }
    return 0
}
DeskClaudeActive() {
    global gSW
    return IsSet(gSW) && IsObject(gSW) && gSW.g && gSW.tabs.Value = 3 && gSW.built.Has(3) && WinActive("ahk_id " gSW.g.Hwnd)
}
DeskClaudeStep(d) {
    global gDC
    if (!(n := gDC.shown.Length))
        return
    row := gDC.lv.GetNext(0), row := Min(Max((row ? row : 1) + d, 1), n)
    gDC.lv.Modify(0, "-Select"), gDC.lv.Modify(row, "Select Focus Vis")
}
DeskClaudeGo(row := 0) {
    global gDC
    if (!gDC.shown.Length)
        return
    if (!row)
        row := gDC.lv.GetNext(0)
    h := gDC.shown[row ? row : 1].h
    SearchClose()
    if (!DllCall("IsWindow", "Ptr", h))
        return
    if (DllCall("IsIconic", "Ptr", h))
        DllCall("ShowWindow", "Ptr", h, "Int", 9)               ; SW_RESTORE
    try WinActivate("ahk_id " h)
    SetTimer(WinFinderFlash.Bind(h), -150)
}
DeskClaudeLayout(R, B) {
    global gDC
    if (!IsSet(gDC) || !IsObject(gDC) || !gDC.g)
        return
    gDC.ed.GetPos(&ex), iw := R - ex
    gDC.ed.Move(, , iw)
    gDC.lv.GetPos(, &ly), gDC.hn.GetPos(, , , &hh)
    hy := B - hh
    gDC.lv.Move(, , iw, Max(80, hy - 6 - ly)), gDC.hn.Move(, hy, iw)
    rc := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", gDC.lv.Hwnd, "Ptr", rc)
    sc := A_ScreenDPI / 96, cw := NumGet(rc, 8, "Int")
    wS := Round(26 * sc), wM := Round(110 * sc), wT := Round(110 * sc), wJ := Round(28 * sc)
    gDC.lv.ModifyCol(1, Max(Round(150 * sc), cw - wS - wM - wT - wJ - 4))
    gDC.lv.ModifyCol(2, wS), gDC.lv.ModifyCol(3, wM), gDC.lv.ModifyCol(4, wT), gDC.lv.ModifyCol(5, wJ " Center")
}
ApplyChatStarter() {
    st := (CONF["ChatStarter"] && CONF["ClaudeCode"]) ? "On" : "Off"
    try Hotkey("^!Numpad0", ChatStarter, st)
    try Hotkey("^!NumpadIns", ChatStarter, st)                  ; Num-Taste aus
}
; Alle offenen Chats aller Instanzen, neueste zuerst. Die Sitzungsdateien sind gross (bis ueber 1 MB):
; nur Anfang (Titel, Zeit, Archiv) und Ende (geplante Aufgabe, Kurzfassung) lesen, je Datei nur nach
; Aenderung. Ordner, Spalten im Hauptfenster und Sterne kommen aus der Einstellungsdatei der App.
ChatList() {
    static cache := Map()
    recs := [], keys := ""
    for dir in ClaudeSessionDirs() {
        inst := ChatInstOf(dir), meta := ChatAppMeta(inst)
        Loop Files dir "\local_*.json", "R" {
            path := A_LoopFileFullPath, m := A_LoopFileTimeModified
            if (!cache.Has(path) || cache[path].m != m) {
                head := "", tail := ""
                try {
                    fo := FileOpen(path, "r", "UTF-8")
                    head := fo.Read(4000)
                    if (fo.Length > 60000)
                        fo.Pos := fo.Length - 60000
                    tail := fo.Read(), fo.Close()
                }
                ; halbe Ersatzzeichenpaare (Emoji am Schnitt) machen PCRE ungueltig (Fehler -10)
                if (head != "" && (o := NumGet(StrPtr(head), (StrLen(head) - 1) * 2, "UShort")) >= 0xD800 && o <= 0xDBFF)
                    head := SubStr(head, 1, -1)
                r := {sid: "", cli: "", title: "", t: 0, inst: inst, hide: true, sum: "", act: ""
                    , grp: "", col: 0, star: false, st: ""}
                if (RegExMatch(head, '"sessionId"\s*:\s*"(local_[^"]+)"', &a))
                    r.sid := a[1]
                if (RegExMatch(head, '"cliSessionId"\s*:\s*"([^"]+)"', &a))
                    r.cli := a[1]
                if (RegExMatch(head, '"title"\s*:\s*"((?:[^"\\]++|\\.)*+)"', &b))
                    r.title := JsonUnescape(b[1])
                if (RegExMatch(head, '"lastActivityAt"\s*:\s*(\d+)', &c))
                    r.t := Integer(c[1])
                ; Das Ende beginnt mitten in der Datei, evtl. mitten in einem Zeichen: dort nie PCRE ueber
                ; den ganzen Rest (Fehler -10), nur ueber Ausschnitte ab einem gefundenen Schluessel.
                sched := (q := InStr(tail, '"scheduledTaskId"')) && RegExMatch(SubStr(tail, q, 80), '^"scheduledTaskId"\s*:\s*"[^"]+"')
                if (q := InStr(tail, '"postTurnSummary"')) {
                    seg := SubStr(tail, q, 4000)
                    if (RegExMatch(seg, '"status_detail"\s*:\s*"((?:[^"\\]++|\\.)*+)"', &d))
                        r.sum := JsonUnescape(d[1])
                    if (RegExMatch(seg, '"needs_action"\s*:\s*"((?:[^"\\]++|\\.)*+)"', &d))
                        r.act := JsonUnescape(d[1])
                }
                r.hide := (r.sid = "" || r.title = "" || RegExMatch(head, '"isArchived"\s*:\s*true') || sched)
                cache[path] := {m: m, r: r}
            }
            r := cache[path].r
            if (r.hide)
                continue
            r.grp := meta.grp.Has(r.sid) && meta.names.Has(meta.grp[r.sid]) ? meta.names[meta.grp[r.sid]] : ""
            r.col := meta.cols.Has(r.sid) ? meta.cols[r.sid] : 0
            r.star := meta.star.Has(r.sid)
            recs.Push(r)
            keys .= Format("{:016}", r.t) "`t" recs.Length "`n"
        }
    }
    out := []
    for line in StrSplit(Sort(RTrim(keys, "`n"), "R"), "`n")
        if (line != "")
            out.Push(recs[Integer(StrSplit(line, "`t")[2])])
    return out
}
ChatAgo(ms) {
    if (!ms)
        return ""
    sec := (DateDiff(A_NowUTC, "19700101000000", "Seconds") * 1000 - ms) // 1000
    if (sec < 3600)
        return T("cs.min", Max(1, sec // 60))
    if (sec < 86400)
        return T("cs.hour", sec // 3600)
    lt := DateAdd("19700101000000", ms // 1000, "Seconds")
    lt := DateAdd(lt, DateDiff(A_Now, A_NowUTC, "Minutes"), "Minutes")       ; UTC -> Ortszeit (nicht "t": kollidiert mit T())
    if (SubStr(lt, 1, 8) = FormatTime(DateAdd(A_Now, -1, "Days"), "yyyyMMdd"))
        return T("cs.yesterday") ", " FormatTime(lt, "HH:mm")
    return FormatTime(lt, "dd.MM.yy")
}
ChatStarter(*) => SearchWin(3)                                  ; zuerst die Claude-Fenster dieses Desktops, alle Chats per Reiter
ChatStarterBuild(g) {
    global gCS
    all := ChatList(), folders := [], seenF := Map()
    for r in all
        r.st := ChatState(r.cli)
    for dir in ClaudeSessionDirs() {                            ; Ordner in der Reihenfolge der Seitenleiste
        meta := ChatAppMeta(ChatInstOf(dir))
        for id in meta.order
            if (!seenF.Has(nm := meta.names[id]))
                folders.Push(nm), seenF[nm] := true
    }
    choices := [T("cs.folder.all")]
    for nm in folders
        choices.Push(nm)
    choices.Push(T("cs.folder.none"))
    g.SetFont("s10 cDefault", "Segoe UI")
    ed := g.Add("Edit", "Section w840")
    dd := g.Add("DropDownList", "xs w260 r20 Choose1", choices)
    cbO := g.Add("CheckBox", "x+18 yp+4", T("cs.onlyopen"))
    cbW := g.Add("CheckBox", "x+18 yp", T("cs.onlywait"))
    lv := g.Add("ListView", "xs w840 r16 -Multi NoSort +0x40 +LV0x10000"                          ; LVS_EX_DOUBLEBUFFER
        , [T("cs.col.title"), "", T("cs.col.folder"), T("cs.col.open"), T("cs.col.time"), ""])
    g.SetFont("s9 c404040")
    sm := g.Add("Text", "xs w840 r1 -Wrap", "")
    g.SetFont("s9 c808080")
    hn := g.Add("Text", "xs w840", T("cs.hint"))
    gCS := {g: g, ed: ed, dd: dd, cbO: cbO, cbW: cbW, lv: lv, sm: sm, hn: hn, all: all, shown: []
        , open: ChatOpenMap(), folders: folders, sortCol: 0, sortDesc: true}
    lv.SetImageList(ChatIconList(), 1)
    lv.OnNotify(-12, ChatStarterDraw)                           ; NM_CUSTOMDRAW: Farben je Instanz und Status
    LVColOrder(lv, [5, 1, 0, 2, 3, 4])                          ; Sprungpfeil, Status-Punkt, dann der Titel
    lv.OnEvent("Click", (l, row) => (row && LVHitSub(l) = 5) ? ChatStarterGo(GetKeyState("Ctrl"), row) : 0)
    ed.OnEvent("Change", (*) => ChatStarterFill())
    dd.OnEvent("Change", (*) => ChatStarterFill())
    cbO.OnEvent("Click", (*) => ChatStarterFill())
    cbW.OnEvent("Click", (*) => ChatStarterFill())
    lv.OnEvent("DoubleClick", (*) => ChatStarterGo(GetKeyState("Ctrl")))
    lv.OnEvent("ColClick", ChatStarterSort)
    lv.OnEvent("ItemFocus", (*) => ChatStarterSum())
    ChatStarterFill()
}
ChatStarterActive() {
    global gSW, gCS
    return IsSet(gSW) && IsObject(gSW) && gSW.g && gSW.tabs.Value = 2 && gSW.built.Has(2) && WinActive("ahk_id " gSW.g.Hwnd)
}
ChatStarterActivate(wp, lp, msg, hwnd) => SearchActivate(wp, lp, msg, hwnd)
ChatStarterClose(*) => SearchClose()
ChatStarterFill() {
    global gCS
    words := StrSplit(Trim(gCS.ed.Value), " ", " `t")
    fsel := gCS.dd.Value, nf := gCS.folders.Length
    fname := (fsel > 1 && fsel <= nf + 1) ? gCS.folders[fsel - 1] : ""
    none := (fsel = nf + 2)
    list := []
    for r in gCS.all {
        ok := true
        for w in words {
            if (w = "")
                continue
            if (SubStr(w, 1, 1) = "#")                          ; #ordner: nach Ordner filtern
                ok := StrLen(w) = 1 || InStr(r.grp, SubStr(w, 2))
            else
                ok := InStr(r.title, w)
            if (!ok)
                break
        }
        if (ok && ((fname != "" && r.grp != fname) || (none && r.grp != "")))
            ok := false
        if (ok && gCS.cbO.Value && !(r.col || gCS.open.Has(r.inst "|" r.title)))
            ok := false
        if (ok && gCS.cbW.Value && !(r.st = "w" || r.st = "q"))
            ok := false
        if (ok)
            list.Push(r)
    }
    if (gCS.sortCol) {                                          ; Klick auf einen Spaltenkopf
        keys := ""
        for i, r in list
            keys .= ChatSortKey(r, gCS.sortCol) "`t" i "`n"
        sorted := []
        for line in StrSplit(Sort(RTrim(keys, "`n"), gCS.sortDesc ? "R" : ""), "`n")
            if (line != "")
                sorted.Push(list[Integer(SubStr(line, InStr(line, "`t", , -1) + 1))])
        list := sorted
    }
    gCS.shown := [], lv := gCS.lv
    lv.Opt("-Redraw"), lv.Delete()
    for r in list {
        gCS.shown.Push(r)
        name := r.title, ico := 1                               ; Symbol 1: leer
        if (Ord(name) >= 0x2000 && (sp := InStr(name, " ")))   ; fuehrendes Emoji als farbiges Symbol
            ico := ChatEmojiIcon(SubStr(name, 1, sp - 1)), name := LTrim(SubStr(name, sp + 1))
        if (r.star)
            name := "★ " name
        dk := gCS.open.Has(r.inst "|" r.title) ? "● " gCS.open[r.inst "|" r.title] : (r.col ? T("cs.column", r.col) : "")
        lv.Add((gCS.shown.Length = 1 ? "Select Focus " : "") "Icon" ico, name
            , (r.st = "w" || r.st = "q" || r.st = "r") ? "●" : "", r.grp, dk, ChatAgo(r.t), "➜")
        if (gCS.shown.Length >= 400)
            break
    }
    lv.Opt("+Redraw")
    ChatStarterSum()
}
; Offene Chat-Fenster: "Instanz|Titel" -> Desktop (Name, sonst Nummer). Chats in den Spalten des
; Hauptfensters sind von aussen nicht zu erkennen (das Fenster heisst nur "Claude").
ChatOpenMap() {
    out := Map(), dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)                                   ; Fenster auf anderen Desktops
    try for h in WinGetList("ahk_exe claude.exe") {
        ti := WinGetTitle("ahk_id " h)
        if (ti = "" || ti == "Claude" || !(WinGetStyle("ahk_id " h) & 0x10000000))
            continue
        if (PinState(h))
            dk := T("cs.alldesks")
        else {
            n := VD("GetWindowDesktopNumber", "Ptr", h, "Int")
            if (n < 0)
                continue
            dk := GetDesktopNameRaw(n)
            dk := (n + 1) (dk != "" ? " · " dk : "")
        }
        out[ClaudeInstance(h) "|" ti] := dk
    }
    DetectHiddenWindows(dhw)
    return out
}
ChatStarterDraw(ctl, lp) {
    global gCS
    stage := NumGet(lp, 24, "UInt")
    if (stage = 1 || stage = 0x10001)                           ; CDDS_PREPAINT, CDDS_ITEMPREPAINT
        return 0x20                                             ; CDRF_NOTIFYITEMDRAW / NOTIFYSUBITEMDRAW
    if (stage = 0x30001) {                                      ; CDDS_ITEMPREPAINT | CDDS_SUBITEM
        i := NumGet(lp, 56, "UPtr") + 1, sub := NumGet(lp, 88, "Int")
        if (IsSet(gCS) && IsObject(gCS) && i <= gCS.shown.Length) {
            r := gCS.shown[i]
            if (sub = 0)                                        ; Titel: A Claude-Orange, B Blau (BGR)
                c := r.inst = "" ? 0x3D62C8 : 0xC86A2C
            else if (sub = 5)                                   ; Sprungpfeil
                c := 0x1A7AFF
            else if (sub = 1)                                   ; Status wie die Punkte der Leiste
                c := r.st = "w" ? 0x2B2BE0 : r.st = "q" ? 0x1E6AF0 : 0xA0A0A0
            else
                c := 0x505050
            NumPut("UInt", c, lp, 80)
        }
    }
    return 0
}
; Profilordner einer Instanz zu ihrem Sitzungsordner ("" = Standardprofil)
ChatInstOf(dir) => (dir = EnvGet("APPDATA") "\Claude\claude-code-sessions") ? "" : SubStr(dir, 1, -StrLen("\claude-code-sessions"))
; Aus der Einstellungsdatei der App: Ordner der Seitenleiste (Name, Reihenfolge, Zuordnung der Chats),
; die Chats in den Spalten des Hauptfensters und die angehefteten Chats. Je Datei nur nach Aenderung.
ChatAppMeta(inst) {
    static cache := Map()
    cfg := (inst = "" ? EnvGet("APPDATA") "\Claude" : inst) "\claude_desktop_config.json", mt := ""
    try mt := FileGetTime(cfg, "M")
    if (cache.Has(cfg) && cache[cfg].mt = mt)
        return cache[cfg].v
    v := {names: Map(), order: [], grp: Map(), cols: Map(), star: Map()}
    txt := ""
    try txt := FileRead(cfg, "UTF-8")
    try {
        pos := 1
        while (pos := RegExMatch(txt, '"id"\s*:\s*"(cg-[^"]+)"\s*,\s*"name"\s*:\s*"((?:[^"\\]++|\\.)*+)"', &m, pos)) {
            if (!v.names.Has(m[1]))
                v.names[m[1]] := JsonUnescape(m[2]), v.order.Push(m[1])
            pos += m.Len
        }
        pos := 1
        while (pos := RegExMatch(txt, '"code:(local_[^"]+)"\s*:\s*"(cg-[^"]+)"', &m, pos))
            v.grp[m[1]] := m[2], pos += m.Len
        if (q := InStr(txt, '"desktop-frame.paneStore.v1"')) {
            seg := SubStr(txt, q, 8000)
            if (RegExMatch(seg, '"lastPrimaryCodeSession"\s*:\s*\{\s*"id"\s*:\s*"(local_[^"]+)"', &m))
                v.cols[m[1]] := 1
            pos := 1
            while (pos := RegExMatch(seg, '"id"\s*:\s*"(local_[^"]+)"\s*\}\s*,\s*"pos"\s*:\s*\{\s*"col"\s*:\s*(\d+)', &m, pos))
                v.cols[m[1]] := Integer(m[2]) + 1, pos += m.Len
        }
        if (q := InStr(txt, '"starred-local-code-sessions"')) {
            seg := SubStr(txt, q, InStr(txt, "]", , q) - q), pos := 1
            while (pos := RegExMatch(seg, '"(local_[^"]+)"', &m, pos))
                v.star[m[1]] := true, pos += m.Len
        }
    }
    cache[cfg] := {mt: mt, v: v}
    return v
}
; Status eines Chats wie an den Tabs: w wartet (Dialog), q Frage offen, r laeuft, sonst ""
ChatState(cli) {
    global gHookSess
    if (cli = "")
        return ""
    st := "", tt := ""
    if (IsSet(gHookSess) && IsObject(gHookSess) && gHookSess.Has(cli))
        st := gHookSess[cli].st, tt := gHookSess[cli].t
    else {
        p := ""
        try p := StrSplit(FileRead(ClaudeHookDir() "\" cli ".txt", "UTF-8"), "|")
        if (IsObject(p) && p.Length > 1)
            st := p[1], tt := p[2]
    }
    if (tt = "" || !(st = "w" || st = "q" || st = "r"))
        return ""
    age := 0
    try age := DateDiff(A_Now, SubStr(tt, 1, 14), "Minutes")
    if ((st = "r" && age > 90) || age > 720)                    ; haengengeblieben (App zu, Absturz)
        return ""
    return st
}
ChatSortKey(r, col) {
    tk := Format("{:016}", r.t)
    switch col {
        case 1:
            ti := r.title
            if (Ord(ti) >= 0x2000 && (sp := InStr(ti, " ")))
                ti := LTrim(SubStr(ti, sp + 1))
            return ti " " tk
        case 2: return (r.st = "w" ? 3 : r.st = "q" ? 2 : r.st = "r" ? 1 : 0) tk
        case 3: return (r.grp = "" ? "~" : r.grp) " " tk
        case 4: return (r.col || gCS.open.Has(r.inst "|" r.title) ? 1 : 0) tk
    }
    return tk
}
ChatStarterSort(lv, col) {
    global gCS
    if (col = 6)
        return
    if (gCS.sortCol = col)
        gCS.sortDesc := !gCS.sortDesc
    else                                                        ; Status, Offen, Zuletzt: Groesstes zuerst
        gCS.sortCol := col, gCS.sortDesc := (col = 2 || col = 4 || col = 5)
    ChatStarterFill()
}
; Kurzfassung des letzten Schritts des markierten Chats unten im Fenster
ChatStarterSum() {
    global gCS
    if (!IsSet(gCS) || !IsObject(gCS) || !gCS.g)
        return
    row := gCS.lv.GetNext(0, "F")
    txt := ""
    if (row && row <= gCS.shown.Length) {
        r := gCS.shown[row], txt := r.sum
        if (r.act != "")
            txt .= (txt != "" ? "   ·   " : "") T("cs.todo", r.act)
    }
    gCS.sm.Value := txt
}
ChatStarterLayout(R, B) {
    global gCS
    if (!IsSet(gCS) || !IsObject(gCS) || !gCS.g)
        return
    gCS.ed.GetPos(&ex)
    iw := R - ex
    gCS.ed.Move(, , iw)
    gCS.lv.GetPos(, &ly)
    gCS.hn.GetPos(, , , &hh), gCS.sm.GetPos(, , , &sh)
    hy := B - hh, sy := hy - 4 - sh
    gCS.lv.Move(, , iw, Max(80, sy - 6 - ly))
    gCS.sm.Move(, sy, iw), gCS.hn.Move(, hy, iw)
    rc := Buffer(16, 0)
    DllCall("GetClientRect", "Ptr", gCS.lv.Hwnd, "Ptr", rc)
    sc := A_ScreenDPI / 96, cw := NumGet(rc, 8, "Int")
    wS := Round(26 * sc), wF := Round(180 * sc), wO := Round(130 * sc), wT := Round(100 * sc), wJ := Round(28 * sc)
    gCS.lv.ModifyCol(1, Max(Round(150 * sc), cw - wS - wF - wO - wT - wJ - 4))
    gCS.lv.ModifyCol(6, wJ " Center")
    gCS.lv.ModifyCol(2, wS), gCS.lv.ModifyCol(3, wF), gCS.lv.ModifyCol(4, wO), gCS.lv.ModifyCol(5, wT)
}
; Eine Bildliste fuer alle Aufrufe; Symbol 1 ist leer (Chats ohne Emoji)
; Die Listen tragen LVS_SHAREIMAGELISTS (+0x40): sonst zerstoert Windows diese gemeinsame Bildliste
; mit dem ersten geschlossenen Suchfenster, ab dem zweiten Oeffnen fehlten alle Symbole (02.12.)
ChatIconList() {
    static il := 0
    if (!il) {
        il := DllCall("comctl32\ImageList_Create", "Int", ListIconSize(), "Int", ListIconSize(), "UInt", 0x21, "Int", 64, "Int", 32, "Ptr")
        IL_Add(il, "HICON:" ChatEmojiIcon(""))
    }
    return il
}
; Emoji farbig als Symbol (DirectWrite ueber Direct2D, GDI zeichnet Emojis nur einfarbig).
; Rueckgabe: Nummer in ChatIconList() (beim Aufruf mit "" das leere HICON selbst).
ChatEmojiIcon(emo) {
    static cache := Map(), d2 := 0, dw := 0, fmt := 0, rt := 0, sz := 0
    if (emo != "" && cache.Has(emo))
        return cache[emo]
    if (!sz)
        sz := ListIconSize()
    first := false
    hdc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    bi := Buffer(40, 0)
    NumPut("UInt", 40, bi, 0), NumPut("Int", sz, bi, 4), NumPut("Int", -sz, bi, 8)
    NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
    bits := 0
    hbm := DllCall("CreateDIBSection", "Ptr", hdc, "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", hbm, "Ptr")
    if (emo != "") {
        try {
            first := !d2                                        ; das erste Zeichnen bleibt leer: dann zweimal
            if (!d2) {
                DllCall("LoadLibrary", "Str", "d2d1.dll", "Ptr")       ; fest laden: DllCall entlaedt sie sonst
                DllCall("LoadLibrary", "Str", "dwrite.dll", "Ptr")     ; gleich wieder, die Fabriken zeigten ins Leere
                iid := Buffer(16)
                DllCall("ole32\IIDFromString", "Str", "{06152247-6f50-465a-9245-118bfd3b6007}", "Ptr", iid)
                DllCall("d2d1\D2D1CreateFactory", "Int", 0, "Ptr", iid, "Ptr", 0, "Ptr*", &d2, "HRESULT")
                DllCall("ole32\IIDFromString", "Str", "{b859ee5a-d838-4b5b-a2e8-1adc7d93db48}", "Ptr", iid)
                DllCall("dwrite\DWriteCreateFactory", "Int", 0, "Ptr", iid, "Ptr*", &dw, "HRESULT")
                ComCall(15, dw, "Str", "Segoe UI Emoji", "Ptr", 0, "Int", 400, "Int", 0, "Int", 5
                    , "Float", sz * 0.72, "Str", "de-de", "Ptr*", &fmt)                          ; CreateTextFormat
                ComCall(3, fmt, "Int", 2), ComCall(4, fmt, "Int", 2)                             ; zentriert
                pr := Buffer(28, 0)
                NumPut("UInt", 87, pr, 4), NumPut("UInt", 1, pr, 8)     ; B8G8R8A8, vormultipliziertes Alpha
                ComCall(16, d2, "Ptr", pr, "Ptr*", &rt)                                         ; CreateDCRenderTarget
                ComCall(51, rt, "Float", 96.0, "Float", 96.0, "Int")                                   ; SetDpi: 1 DIP = 1 Pixel
            }
            Loop (first ? 2 : 1) {
            rc := Buffer(16, 0), NumPut("Int", sz, rc, 8), NumPut("Int", sz, rc, 12)
            ComCall(57, rt, "Ptr", hdc, "Ptr", rc)                                              ; BindDC
            col := Buffer(16, 0), NumPut("Float", 1.0, col, 12)                                 ; Schwarz
            br := 0
            ComCall(8, rt, "Ptr", col, "Ptr", 0, "Ptr*", &br)                                   ; CreateSolidColorBrush
            ComCall(48, rt, "Int")                                                                     ; BeginDraw
            ComCall(47, rt, "Ptr", Buffer(16, 0), "Int")                                               ; Clear: durchsichtig
            lr := Buffer(16, 0), NumPut("Float", sz, lr, 8), NumPut("Float", sz, lr, 12)
            ComCall(27, rt, "Str", emo, "UInt", StrLen(emo), "Ptr", fmt, "Ptr", lr, "Ptr", br
                , "Int", 4, "Int", 0, "Int")                                                           ; DrawText, Farbschrift
            ComCall(49, rt, "Ptr", 0, "Ptr", 0)                                                 ; EndDraw
            ObjRelease(br)
            }
        }
    }
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old)
    DllCall("DeleteDC", "Ptr", hdc)
    mask := DllCall("CreateBitmap", "Int", sz, "Int", sz, "UInt", 1, "UInt", 1, "Ptr", 0, "Ptr")
    ii := Buffer(32, 0)
    NumPut("Int", 1, ii, 0), NumPut("Ptr", mask, ii, 16), NumPut("Ptr", hbm, ii, 24)
    hic := DllCall("CreateIconIndirect", "Ptr", ii, "Ptr")
    DllCall("DeleteObject", "Ptr", mask), DllCall("DeleteObject", "Ptr", hbm)
    if (emo = "")
        return hic
    n := IL_Add(ChatIconList(), "HICON:" hic)                  ; AutoHotkey gibt das Symbol selbst frei
    if (first)                                                  ; erstes Bild bleibt leer (Einrichtung): neu zeichnen
        return ChatEmojiIcon(emo)
    return cache[emo] := (n ? n : 1)
}
ChatStarterStep(d) {
    global gCS
    n := gCS.shown.Length
    if (!n)
        return
    row := gCS.lv.GetNext(0)
    row := Min(Max((row ? row : 1) + d, 1), n)
    gCS.lv.Modify(0, "-Select")
    gCS.lv.Modify(row, "Select Focus Vis")
}
ChatStarterGo(win, row := 0) {
    global gCS
    if (!gCS.shown.Length)
        return
    if (!row)
        row := gCS.lv.GetNext(0)
    r := gCS.shown[row ? row : 1]
    ChatStarterClose()
    ChatOpen(r, win)
}
; Ein Claude-Fenster dieser Instanz mit genau diesem Titel (ausgedockter Chat oder Hauptfenster)
ChatFindWin(title, inst) {
    dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)                                   ; Fenster anderer Desktops gelten als versteckt
    hit := 0                                                    ; (cloaked): sonst nie gefunden (Henning 02.12.)
    try for h in WinGetList("ahk_exe claude.exe")
        if ((WinGetStyle("ahk_id " h) & 0x10000000) && WinGetTitle("ahk_id " h) == title && ClaudeInstance(h) = inst) {
            hit := h
            break
        }
    DetectHiddenWindows(dhw)
    return hit
}
ChatOpen(r, win) {
    if (h := ChatFindWin(r.title, r.inst)) {                    ; schon als eigenes Fenster offen: hinwechseln
        d := PinState(h) ? -2 : VD("GetWindowDesktopNumber", "Ptr", h, "Int")
        if (d >= 0 && d != GetCurrentDesktop())
            SwitchToDesktop(d)
        if (DllCall("IsIconic", "Ptr", h))
            DllCall("ShowWindow", "Ptr", h, "Int", 9)
        try WinActivate("ahk_id " h)
        SetTimer(WinFinderFlash.Bind(h), -450)                  ; zeigen, welches Fenster es ist
        return
    }
    if (!win && r.inst = "") {
        Run("claude://claude.ai/epitaxy/" r.sid)
        return
    }
    if (ChatOpenViaMenu(r))
        return
    if (r.inst = "") {
        Run("claude://claude.ai/epitaxy/" r.sid)
        ChatTip(T("cs.notinbar"))
    } else
        ChatTip(T("cs.fail"))
}
ChatTip(txt) {
    ToolTip(txt)
    SetTimer(() => ToolTip(), -4000)
}
; Seitenleiste des Hauptfensters: "Weitere Optionen fuer <Titel>" > "Oeffnen in" > "Neues Fenster"
ChatOpenViaMenu(r) {
    main := 0, dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)                                   ; Hauptfenster auf einem anderen Desktop gilt als
    try for h in WinGetList("ahk_exe claude.exe")               ; versteckt (cloaked): sonst nie gefunden (02.12.)
        if ((WinGetStyle("ahk_id " h) & 0x10000000) && ClaudeIsMain(h) && ClaudeInstance(h) = r.inst) {
            main := h
            break
        }
    DetectHiddenWindows(dhw)
    if (!main) {
        try FileAppend(Format("[{1}] Chat-Starter: kein Hauptfenster der Instanz ({2})`n", A_Now, r.title), A_ScriptDir "\_error.log")
        return false
    }
    static uia := 0
    btn := 0, el := 0, ok := false
    try {
        if (!uia)
            uia := ComObject("{e22ad333-b25f-460c-83d0-0581107395c9}", "{30cbe57d-d9d0-452a-ab13-7ac5ac4825ee}")
        ComCall(6, uia, "Ptr", main, "Ptr*", &el)                                       ; ElementFromHandle
        btn := UiaFind(uia, el, 50000, ["Weitere Optionen für " r.title, "More options for " r.title])
        if (!btn)
            throw Error("kein Knopf")
        try {                                                                           ; ScrollItem: in Sicht holen
            iid := Buffer(16), sp := 0
            DllCall("ole32\CLSIDFromString", "Str", "{b488300f-d015-4f19-9c29-bb595e3645ef}", "Ptr", iid)
            ComCall(14, btn, "Int", 10017, "Ptr", iid, "Ptr*", &sp)                     ; GetCurrentPatternAs(ScrollItem)
            ComCall(3, sp), ObjRelease(sp)                                              ; ScrollIntoView
            Sleep(150)
        }
        UiaExpand(btn, true)
        sub := 0, item := 0
        Loop 15 {                                                                       ; Menue baut sich auf
            Sleep(100)
            if (sub := UiaFind(uia, el, 50011, ["Öffnen in", "Open in"]))
                break
        }
        if (!sub)
            throw Error("kein Menue")
        UiaExpand(sub, true)
        Loop 15 {
            Sleep(100)
            if (item := UiaFind(uia, el, 50011, ["Neues Fenster", "New window"]))
                break
        }
        ObjRelease(sub)
        if (!item)
            throw Error("kein Eintrag")
        inv := Buffer(16)
        DllCall("ole32\CLSIDFromString", "Str", "{fb377fbe-8ea6-46d5-9c73-6499642d3059}", "Ptr", inv)
        pat := 0
        ComCall(14, item, "Int", 10000, "Ptr", inv, "Ptr*", &pat)                      ; GetCurrentPatternAs(Invoke)
        ComCall(3, pat)                                                                 ; Invoke
        ObjRelease(pat), ObjRelease(item)
        ok := true
    } catch as e
        try FileAppend(Format("[{1}] Chat-Starter: {2} ({3})`n", A_Now, e.Message, r.title), A_ScriptDir "\_error.log")
    if (!ok && btn)
        try UiaExpand(btn, false)                                                       ; Menue wieder zu
    if (btn)
        ObjRelease(btn)
    if (el)
        ObjRelease(el)
    if (!ok)
        return false
    cur := GetCurrentDesktop()
    Loop 40 {                                                                           ; neues Fenster abwarten
        Sleep(100)
        if (h := ChatFindWin(r.title, r.inst)) {
            if (cur >= 0 && VD("GetWindowDesktopNumber", "Ptr", h, "Int") != cur)
                VD("MoveWindowToDesktopNumber", "Ptr", h, "Int", cur)
            try WinActivate("ahk_id " h)
            break
        }
    }
    return true
}
; Erstes Element mit diesem Steuerelementtyp und einem der Namen; sichtbare vor verdeckten.
; Rueckgabe: Zeiger (mit ObjRelease freigeben) oder 0.
UiaFind(uia, root, ctype, names) {
    v := Buffer(24, 0), NumPut("UShort", 3, v, 0), NumPut("Int", ctype, v, 8)           ; VT_I4
    cType := 0, arr := 0, n := 0, best := 0, spare := 0
    ComCall(23, uia, "Int", 30003, "Ptr", v, "Ptr*", &cType)                            ; CreatePropertyCondition(ControlType)
    ComCall(6, root, "Int", 4, "Ptr", cType, "Ptr*", &arr)                              ; FindAll(Descendants)
    ObjRelease(cType)
    if (!arr)
        return 0
    ComCall(3, arr, "Int*", &n)
    Loop n {
        e := 0, bs := 0
        ComCall(4, arr, "Int", A_Index - 1, "Ptr*", &e)
        ComCall(23, e, "Ptr*", &bs)                                                     ; CurrentName
        nm := StrGet(bs, "UTF-16"), DllCall("OleAut32\SysFreeString", "Ptr", bs)
        match := false
        for want in names
            if (nm == want)
                match := true
        if (!match) {
            ObjRelease(e)
            continue
        }
        off := 0
        ComCall(38, e, "Int*", &off)                                                    ; CurrentIsOffscreen
        if (!off) {
            best := e
            break
        }
        if (!spare)
            spare := e
        else
            ObjRelease(e)
    }
    ObjRelease(arr)
    if (best) {
        if (spare)
            ObjRelease(spare)
        return best
    }
    return spare
}
UiaExpand(e, open) {
    iid := Buffer(16), pat := 0
    DllCall("ole32\CLSIDFromString", "Str", "{619be086-1f4e-4ee4-bafa-210128738730}", "Ptr", iid)
    ComCall(14, e, "Int", 10005, "Ptr", iid, "Ptr*", &pat)                              ; GetCurrentPatternAs(ExpandCollapse)
    ComCall(open ? 3 : 4, pat)                                                          ; Expand / Collapse
    ObjRelease(pat)
}

; Arbeitsbereich (ohne Taskleiste) des Bildschirms, auf dem das Fenster bzw. der Punkt liegt
SnapWork(hmon) {
    mi := Buffer(40, 0), NumPut("UInt", 40, mi)
    DllCall("GetMonitorInfo", "Ptr", hmon, "Ptr", mi)
    return [NumGet(mi, 20, "Int"), NumGet(mi, 24, "Int"), NumGet(mi, 28, "Int"), NumGet(mi, 32, "Int")]
}
SnapRect(wa, st) {
    w := wa[3] - wa[1], h := wa[4] - wa[2]
    return [wa[1] + Round(w * st[1] / 100), wa[2] + Round(h * st[3] / 100), wa[1] + Round(w * st[2] / 100), wa[2] + Round(h * st[4] / 100)]
}
SnapPut(h, r) {
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")   ; PER_MONITOR_AWARE_V2
    try {
        if (DllCall("IsZoomed", "Ptr", h) || DllCall("IsIconic", "Ptr", h))
            DllCall("ShowWindow", "Ptr", h, "Int", 9)                     ; SW_RESTORE
        PlaceFrame(h, r[1], r[2], r[3], r[4])
    }
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
}
SnapNow(h) {
    rc := Buffer(16, 0)
    DllCall("GetWindowRect", "Ptr", h, "Ptr", rc)
    return NumGet(rc, 0, "Int") "," NumGet(rc, 4, "Int") "," NumGet(rc, 8, "Int") "," NumGet(rc, 12, "Int")
}
SnapKey(k, *) {
    global gSnapLast
    h := WorkWindow()
    if (!h || DllCall("IsHungAppWindow", "Ptr", h))
        return
    steps := SnapParse(SnapText(k))
    if (!steps.Length)
        return
    i := 1                                                  ; dieselbe Taste am selben, unveraenderten Fenster: weiter
    if (IsSet(gSnapLast) && IsObject(gSnapLast) && gSnapLast.k = k && gSnapLast.h = h && gSnapLast.r = SnapNow(h))
        i := Mod(gSnapLast.i, steps.Length) + 1
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
    wa := SnapWork(DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr"))
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    SnapPut(h, SnapRect(wa, steps[i]))
    gSnapLast := {k: k, h: h, i: i, r: SnapNow(h)}
}
SnapMinimize(*) {
    global gSnapMin
    h := WorkWindow()
    if (!h)
        return
    if (!IsSet(gSnapMin) || !IsObject(gSnapMin))
        gSnapMin := []
    gSnapMin.Push(h)
    try WinMinimize("ahk_id " h)
}
SnapRestore(*) {
    global gSnapMin
    if (!IsSet(gSnapMin) || !IsObject(gSnapMin))
        return
    while gSnapMin.Length {
        h := gSnapMin.Pop()
        if (DllCall("IsWindow", "Ptr", h) && DllCall("IsIconic", "Ptr", h)) {
            try WinRestore("ahk_id " h)
            try WinActivate("ahk_id " h)
            return
        }
    }
}
; Drag'n'Go: waehrend ein Fenster gezogen wird und Strg+Alt gedrueckt sind, zeigt ein durchscheinendes
; Feld den Bereich unter dem Mauszeiger (der kleinste erste Bereich einer Taste, der ihn enthaelt);
; beim Loslassen kommt das Fenster dorthin. Ueber der Leiste gilt weiter das Ablegen auf einen Tab.
SnapDragEvent(event, hwnd) {
    global gSnapDrag, gSnapZone
    if (event = 0x000A) {
        gSnapDrag := hwnd, gSnapZone := 0
        SetTimer(SnapDragTick, 30)
        return
    }
    SetTimer(SnapDragTick, 0)
    SnapOverlay(0)
    z := IsSet(gSnapZone) ? gSnapZone : 0
    gSnapZone := 0
    if (!z || !IsSet(gSnapDrag) || hwnd != gSnapDrag || DragBarX() >= 0)
        return
    SetTimer(SnapDropDone.Bind(hwnd, z), -40)              ; erst wenn Windows das Ziehen abgeschlossen hat
}
SnapDropDone(hwnd, z) {
    global gSnapLast
    SnapPut(hwnd, z.r)
    gSnapLast := {k: z.k, h: hwnd, i: 1, r: SnapNow(hwnd)}
}
SnapDragTick() {
    global gSnapZone
    if (!GetKeyState("LButton", "P"))
        return SetTimer(SnapDragTick, 0)
    if (!GetKeyState("Ctrl") || !GetKeyState("Alt") || DragBarX() >= 0) {
        gSnapZone := 0
        return SnapOverlay(0)
    }
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
    pt := Buffer(8, 0)
    DllCall("GetCursorPos", "Ptr", pt)
    mx := NumGet(pt, 0, "Int"), my := NumGet(pt, 4, "Int")
    wa := SnapWork(DllCall("MonitorFromPoint", "Int64", NumGet(pt, 0, "Int64"), "UInt", 2, "Ptr"))
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    best := 0, area := 0
    Loop 9 {
        st := SnapParse(SnapText(A_Index))
        if (!st.Length)
            continue
        r := SnapRect(wa, st[1])
        if (mx < r[1] || mx >= r[3] || my < r[2] || my >= r[4])
            continue
        a := (r[3] - r[1]) * (r[4] - r[2])
        if (!best || a < area)
            best := {k: A_Index, r: r}, area := a
    }
    gSnapZone := best
    SnapOverlay(best ? best.r : 0)
}
SnapOverlay(r) {
    static g := 0
    if (!r) {
        if (g)
            g.Hide()
        return
    }
    if (!g) {
        g := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x08000020 -DPIScale")   ; nicht aktivierbar, klick-durchlaessig
        g.BackColor := Format("{:06X}", CONF["ColActiveBg"])
    }
    g.Show(Format("x{1} y{2} w{3} h{4} NoActivate", r[1], r[2], r[3] - r[1], r[4] - r[2]))
    WinSetTransparent(70, g)
}
; Verwaltung: je Taste die Stufen als einzelne Felder (anklicken = bearbeiten, Enter = uebernehmen,
; leer + Enter = loeschen, Feld "+" = neue Stufe), dazu ein Messwerkzeug: die Lage des zuletzt aktiven
; Fensters als fertige Stufe zum Kopieren. Das Fenster wird bei jeder Aenderung neu aufgebaut.
SnapSettings(*) {
    global gSnapUI
    if (IsSet(gSnapUI) && IsObject(gSnapUI) && gSnapUI.g) {
        try WinActivate("ahk_id " gSnapUI.g.Hwnd)
        return
    }
    st := {steps: Map(), keys: CONF["SnapKeys"], drag: CONF["SnapDrag"], g: 0, meas: 0, meas2: 0, msg: 0
        , measStep: "", measStep2: "", target: 0, ctl: Map(), rows: Map()}
    Loop 9
        st.steps[A_Index] := SnapList(SnapText(A_Index))
    gSnapUI := st
    SnapUIBuild()
    SetTimer(SnapUIMeasure, 300)
}
SnapList(txt) {
    out := []
    if (Trim(txt) = "-")
        return out
    for part in StrSplit(txt, ";")
        if (Trim(part) != "")
            out.Push(Trim(part))
    return out
}
; Das Fenster wird einmal aufgebaut und dann nur noch umgeschaltet (kein Schliessen und Neuoeffnen):
; je Taste feste Plaetze mit Knopf (Anzeige) und Eingabefeld (Bearbeiten) uebereinander.
SnapUIBuild() {
    global gSnapUI
    static MAXS := 8, CW := 112, GAP := 6
    st := gSnapUI
    g := Gui("+AlwaysOnTop +Resize -MinimizeBox -MaximizeBox +MinSize240x120", T("snap.title"))   ; Kanten ziehen = messen
    st.g := g, st.ctl := Map(), st.rows := Map()
    g.SetFont("s10", "Segoe UI")
    g.AddText("w" (80 + (MAXS + 1) * (CW + GAP)), T("snap.intro"))
    cbK := g.AddCheckbox("xm y+10 Checked" st.keys, T("snap.keys"))
    cbK.OnEvent("Click", (c, *) => st.keys := c.Value)
    cbD := g.AddCheckbox("xm Checked" st.drag, T("snap.drag"))
    cbD.OnEvent("Click", (c, *) => st.drag := c.Value)
    g.AddText("xm y+16", T("snap.measure"))
    g.AddText("xm w180 y+8", T("snap.meas.self"))
    st.meas := g.AddEdit("x+6 yp-3 w" (80 + MAXS * (CW + GAP) - 346) " ReadOnly", "")
    g.AddButton("x+10 yp-1 w150", T("snap.copy")).OnEvent("Click", (*) => SnapUICopy(st.measStep))
    g.AddText("xm w180 y+10", T("snap.meas.other"))
    st.meas2 := g.AddEdit("x+6 yp-3 w" (80 + MAXS * (CW + GAP) - 346) " ReadOnly", "")
    g.AddButton("x+10 yp-1 w150", T("snap.copy")).OnEvent("Click", (*) => SnapUICopy(st.measStep2))
    st.chip := Map()
    for k in [7, 8, 9, 4, 5, 6, 1, 2, 3] {
        if (k = 4 || k = 1)                                 ; Trennlinie zwischen den Reihen des Ziffernblocks
            g.AddText("xm y+12 h2 w" (80 + MAXS * (CW + GAP)) " 0x10")
        g.AddText("xm w70 Right y+" (k = 7 ? 18 : k = 4 || k = 1 ? 12 : 10) " Section", T("snap.key", k))
        row := {btn: [], ed: [], add: 0, xs: []}
        Loop MAXS {
            x := "xs+" (80 + (A_Index - 1) * (CW + GAP))
            b := g.AddButton(x " ys-4 w" CW " h26 Hidden", "")
            st.chip[b.Hwnd] := {k: k, i: A_Index}
            e := g.AddEdit(x " ys-4 w" CW " h26 Hidden", "")
            st.ctl[e.Hwnd] := {k: k, i: A_Index}
            row.btn.Push(b), row.ed.Push(e)
        }
        row.add := g.AddEdit("xs+80 ys-4 w" CW " h26", "")
        DllCall("SendMessage", "Ptr", row.add.Hwnd, "UInt", 0x1501, "Ptr", 1, "Str", T("snap.add"))   ; EM_SETCUEBANNER
        st.ctl[row.add.Hwnd] := {k: k, i: 0}
        st.rows[k] := row
    }
    g.SetFont("s9", "Segoe UI")
    g.AddText("xm y+14 w" (80 + MAXS * (CW + GAP)) " c707070", T("snap.hint"))
    g.SetFont("s10", "Segoe UI")
    st.msg := g.AddText("xm w" (80 + MAXS * (CW + GAP)) " c2E7D32", "")
    g.AddButton("xm w130", T("snap.save")).OnEvent("Click", (*) => SnapUISave(false))
    g.AddButton("x+10 w190", T("snap.saveclose")).OnEvent("Click", (*) => SnapUISave(true))
    g.AddButton("x+10 w130", T("snap.reset")).OnEvent("Click", SnapUIReset)
    g.AddButton("x+10 w130", T("snap.cancel")).OnEvent("Click", SnapUIClose)
    g.AddButton("x+10 w1 h1 Default", "").OnEvent("Click", SnapUIEnter)   ; Enter in einem Feld
    g.OnEvent("Close", SnapUIClose)
    g.OnEvent("Escape", SnapUIEscape)
    for k in [7, 8, 9, 4, 5, 6, 1, 2, 3]
        SnapUIRow(k)
    OnMessage(0x0201, SnapUIMouseDown)                      ; Stufe anklicken oder auf eine andere Taste ziehen
    OnMessage(0x0214, SnapUISizing)                         ; WM_SIZING: mit Strg auf ganze Prozent
    OnMessage(0x0216, SnapUISizing)                         ; WM_MOVING: ebenso beim Verschieben
    g.Show("AutoSize")
    SnapUIMeasure()
}
; Zeile einer Taste nach st.steps zeigen; das Feld "+ neue Stufe" rueckt hinter die letzte Stufe
SnapUIRow(k) {
    global gSnapUI
    static CW := 112, GAP := 6
    st := gSnapUI, row := st.rows[k], arr := st.steps[k]
    for i, b in row.btn {
        row.ed[i].Visible := false
        if (i <= arr.Length) {
            b.Text := arr[i]
            b.Visible := true
        } else
            b.Visible := false
    }
    n := arr.Length
    if (n < row.btn.Length) {
        row.btn[1].GetPos(&x0, &y0)
        row.add.Move(x0 + n * (CW + GAP), y0)
        row.add.Visible := true
    } else
        row.add.Visible := false
}
; Maustaste auf einer Stufe: ohne Bewegung = bearbeiten, mit Bewegung = an die Stelle unter dem
; Mauszeiger verschieben (andere Taste oder andere Position in derselben Zeile)
SnapUIMouseDown(wParam, lParam, msg, hwnd) {
    global gSnapUI
    if (!IsSet(gSnapUI) || !IsObject(gSnapUI) || !gSnapUI.g || !gSnapUI.chip.Has(hwnd))
        return
    st := gSnapUI, src := st.chip[hwnd]
    CoordMode("Mouse", "Screen")
    MouseGetPos(&sx, &sy)
    moved := false
    while GetKeyState("LButton", "P") {
        MouseGetPos(&mx, &my)
        if (!moved && (Abs(mx - sx) > 5 || Abs(my - sy) > 5))
            moved := true
        if (moved)
            ToolTip(st.steps[src.k][src.i], mx + 14, my + 10, 6)
        Sleep(15)
    }
    ToolTip(, , , 6)
    if (!moved) {
        SnapUIChip(src.k, src.i)
        return 0
    }
    ; Ziel: die Zeile, in deren Hoehe losgelassen wurde, und die Lage zwischen ihren Stufen
    WinGetClientPos(&gx, &gy, , , "ahk_id " st.g.Hwnd)
    cx := mx - gx, cy := my - gy, tk := 0
    for k, row in st.rows {
        row.btn[1].GetPos(&bx, &by, &bw, &bh)
        if (cy >= by - 8 && cy < by + bh + 8)
            tk := k
    }
    if (!tk)
        return 0
    row := st.rows[tk], dst := st.steps[tk], pos := dst.Length + 1
    for i, b in row.btn {
        if (i > dst.Length)
            break
        b.GetPos(&bx, , &bw)
        if (cx < bx + bw / 2) {
            pos := i
            break
        }
    }
    if (tk != src.k && dst.Length >= row.btn.Length)
        return (SnapUIMsg(T("snap.full", tk), true), 0)
    v := st.steps[src.k].RemoveAt(src.i)
    if (tk = src.k && pos > src.i)
        pos -= 1
    dst.InsertAt(Min(pos, dst.Length + 1), v)
    SnapUIRow(src.k)
    if (tk != src.k)
        SnapUIRow(tk)
    SnapUIMsg(T("snap.moved", v, tk))
    return 0
}
; Ziehen an den Kanten bzw. Verschieben mit gedrueckter Strg: die sichtbaren Kanten rasten auf ganze
; Prozent des Arbeitsbereichs ein (gerechnet wie die Messanzeige, ohne den unsichtbaren Rand)
SnapUISizing(wParam, lParam, msg, hwnd) {
    global gSnapUI
    if (!IsSet(gSnapUI) || !IsObject(gSnapUI) || !gSnapUI.g || hwnd != gSnapUI.g.Hwnd || !GetKeyState("Ctrl"))
        return
    l := NumGet(lParam, 0, "Int"), t := NumGet(lParam, 4, "Int"), r := NumGet(lParam, 8, "Int"), b := NumGet(lParam, 12, "Int")
    wr := Buffer(16, 0)
    DllCall("GetWindowRect", "Ptr", hwnd, "Ptr", wr)
    fr := SetFrame(hwnd)
    dl := fr[1] - NumGet(wr, 0, "Int"), dt := fr[2] - NumGet(wr, 4, "Int")
    dr := NumGet(wr, 8, "Int") - fr[3], db := NumGet(wr, 12, "Int") - fr[4]
    wa := SnapWork(DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr"))
    aw := wa[3] - wa[1], ah := wa[4] - wa[2]
    if (aw <= 0 || ah <= 0)
        return
    rx := (v) => wa[1] + Round(Round((v - wa[1]) * 100 / aw) * aw / 100)
    ry := (v) => wa[2] + Round(Round((v - wa[2]) * 100 / ah) * ah / 100)
    if (msg = 0x0214) {
        e := wParam
        if (e = 1 || e = 4 || e = 7)
            l := rx(l + dl) - dl
        if (e = 2 || e = 5 || e = 8)
            r := rx(r - dr) + dr
        if (e = 3 || e = 4 || e = 5)
            t := ry(t + dt) - dt
        if (e = 6 || e = 7 || e = 8)
            b := ry(b - db) + db
    } else {
        bw := r - l, bh := b - t
        l := rx(l + dl) - dl, t := ry(t + dt) - dt
        r := l + bw, b := t + bh
    }
    NumPut("Int", l, lParam, 0), NumPut("Int", t, lParam, 4), NumPut("Int", r, lParam, 8), NumPut("Int", b, lParam, 12)
    return true
}
SnapUIMsg(txt, bad := false) {
    global gSnapUI
    gSnapUI.msg.SetFont(bad ? "cC42B1C" : "c2E7D32")
    gSnapUI.msg.Value := txt
}
SnapUIChip(k, i, *) {
    global gSnapUI
    st := gSnapUI
    for kk, row in st.rows                                  ; ein anderes offenes Feld schliessen
        for j, e in row.ed
            if (e.Visible && !(kk = k && j = i))
                e.Visible := false, row.btn[j].Visible := true
    row := st.rows[k], e := row.ed[i]
    e.Value := st.steps[k][i]
    row.btn[i].Visible := false
    e.Visible := true
    e.Focus()
    SendMessage(0xB1, 0, -1, e)                               ; EM_SETSEL: alles markieren
    SnapUIMsg("")
}
; Wert eines Feldes uebernehmen; false bei ungueltiger Stufe (Fehler steht im Fenster)
SnapUIApply(c, info) {
    global gSnapUI
    st := gSnapUI, parts := SnapList(c.Value)
    for v in parts {
        SnapParse(v, &bad)
        if (bad != "") {
            SnapUIMsg(T("snap.bad", info.k, bad), true)
            return false
        }
    }
    arr := st.steps[info.k]
    if (info.i = 0) {
        for v in parts
            if (arr.Length < st.rows[info.k].btn.Length)
                arr.Push(v)
    } else {
        arr.RemoveAt(info.i)
        for j, v in parts
            arr.InsertAt(info.i + j - 1, v)
        while (arr.Length > st.rows[info.k].btn.Length)
            arr.Pop()
    }
    return true
}
SnapUIEnter(*) {
    global gSnapUI
    st := gSnapUI, c := st.g.FocusedCtrl
    if (!c || !st.ctl.Has(c.Hwnd))
        return
    info := st.ctl[c.Hwnd]
    if (!SnapUIApply(c, info))
        return
    SnapUIMsg("")
    SnapUIRow(info.k)
    if (info.i = 0) {                                       ; weiter neue Stufen eingeben
        row := st.rows[info.k]
        row.add.Value := ""
        if (row.add.Visible)
            row.add.Focus()
    }
}
SnapUIEscape(*) {
    global gSnapUI
    st := gSnapUI, c := st.g.FocusedCtrl
    if (c && st.ctl.Has(c.Hwnd)) {
        info := st.ctl[c.Hwnd]
        if (info.i = 0)
            c.Value := ""
        SnapUIRow(info.k)                                     ; Bearbeiten abbrechen, Anzeige wie vorher
        SnapUIMsg("")
        return
    }
    SnapUIClose()
}
SnapUIReset(*) {
    global gSnapUI
    Loop 9
        gSnapUI.steps[A_Index] := SnapList(SnapDefault(A_Index))
    for k in [7, 8, 9, 4, 5, 6, 1, 2, 3]
        SnapUIRow(k)
    SnapUIMsg("")
}
SnapUISave(close := false, *) {
    global gSnapUI
    st := gSnapUI
    for k, row in st.rows {                                 ; was noch in einem offenen Feld steht, zaehlt mit
        for i, e in row.ed
            if (e.Visible && !SnapUIApply(e, {k: k, i: i}))
                return
        if (Trim(row.add.Value) != "" && !SnapUIApply(row.add, {k: k, i: 0}))
            return
        row.add.Value := ""
        SnapUIRow(k)
    }
    Loop 9 {
        txt := ""
        for v in st.steps[A_Index]
            txt .= (txt = "" ? "" : "; ") v
        IniSet("Snap", A_Index, txt = "" ? "-" : txt)
    }
    keys := st.keys, drag := st.drag
    if (close)
        SnapUIClose()
    else
        SnapUIMsg(T("snap.saved"))
    if (drag != CONF["SnapDrag"])
        SetView("SnapDrag", drag)
    if (keys != CONF["SnapKeys"])
        SetView("SnapKeys", keys)
}
SnapUIClose(*) {
    global gSnapUI
    SetTimer(SnapUIMeasure, 0)
    OnMessage(0x0201, SnapUIMouseDown, 0)
    OnMessage(0x0214, SnapUISizing, 0)
    OnMessage(0x0216, SnapUISizing, 0)
    if (IsSet(gSnapUI) && IsObject(gSnapUI) && gSnapUI.g) {
        g := gSnapUI.g, gSnapUI.g := 0
        g.Destroy()
    }
    gSnapUI := 0
}
SnapUICopy(v, *) {
    if (v = "")
        return
    A_Clipboard := v
    ToolTip(T("snap.copied", v))
    SetTimer(() => ToolTip(), -1500)
}
; Messen: Lage des zuletzt aktiven fremden Fensters in Prozent des Arbeitsbereichs seines Bildschirms
SnapUIMeasure() {
    global gSnapUI
    if (!IsSet(gSnapUI) || !IsObject(gSnapUI) || !gSnapUI.g)
        return SetTimer(SnapUIMeasure, 0)
    st := gSnapUI
    fg := WorkWindow()
    if (fg && fg != st.g.Hwnd && !DllCall("GetWindow", "Ptr", fg, "UInt", 4, "Ptr"))
        st.target := fg
    st.measStep := SnapUIStep(st.g.Hwnd)
    if (st.meas.Value != st.measStep) {
        st.meas.Value := st.measStep
        st.g.Title := T("snap.title") "   " st.measStep        ; auch bei kleinem Fenster sichtbar
    }
    h := st.target
    if (h && DllCall("IsWindow", "Ptr", h)) {
        st.measStep2 := SnapUIStep(h), ti := WinTitleSafe(h)
        txt := st.measStep2 "      " (StrLen(ti) > 50 ? SubStr(ti, 1, 49) "…" : ti)
    } else
        st.measStep2 := "", txt := T("snap.nowin")
    if (st.meas2.Value != txt)
        st.meas2.Value := txt
}
; Lage eines Fensters als Stufe, in Prozent des Arbeitsbereichs seines Bildschirms
SnapUIStep(h) {
    old := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
    fr := SetFrame(h), wa := SnapWork(DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr"))
    DllCall("SetThreadDpiAwarenessContext", "Ptr", old, "Ptr")
    pc := (v, a, b) => RegExReplace(Format("{:.2f}", Max(0, Min(100, (v - a) * 100 / (b - a)))), "\.?0+$")
    x0 := pc(fr[1], wa[1], wa[3]), x1 := pc(fr[3], wa[1], wa[3])
    y0 := pc(fr[2], wa[2], wa[4]), y1 := pc(fr[4], wa[2], wa[4])
    return x0 "-" x1 ((Number(y0) > 0.5 || Number(y1) < 99.5) ? "@" y0 "-" y1 : "")
}

PlaceFrame(h, x0, y0, x1, y1) {
    fr := SetFrame(h), wrc := Buffer(16, 0)
    DllCall("GetWindowRect", "Ptr", h, "Ptr", wrc)
    dl := fr[1] - NumGet(wrc, 0, "Int"), dt := fr[2] - NumGet(wrc, 4, "Int")
    dr := NumGet(wrc, 8, "Int") - fr[3], db := NumGet(wrc, 12, "Int") - fr[4]
    DllCall("SetWindowPos", "Ptr", h, "Ptr", 0, "Int", x0 - dl, "Int", y0 - dt
        , "Int", (x1 - x0) + dl + dr, "Int", (y1 - y0) + dt + db, "UInt", 0x0214)   ; NOZORDER|NOACTIVATE
}

; Schnittstelle fuer Claude-Chats (und Skripte): ein zweiter Start mit /cmd reicht den Befehl
; per WM_COPYDATA an die laufende Leiste weiter, wartet auf das Ergebnis und endet.
;   DeskTabs.exe /cmd arrange ACME        Claude-Fenster [ACME] auf ihren Desktop holen, verteilen
;   DeskTabs.exe /cmd list [Kuerzel]      Claude-Fenster mit Kuerzel und Desktop auflisten
;   DeskTabs.exe /cmd front|even|align <Anordnung>   auf dem aktuellen Desktop
; Ergebnis: %TEMP%\DeskTabs-cmd.txt, erste Zeile "ok: ..." oder "error: ...".
CmdResultPath() => A_Temp "\DeskTabs-cmd.txt"
; die laufende Leiste (ihr verstecktes Hauptfenster), nicht diese Instanz
OtherInstance() {
    dhw := A_DetectHiddenWindows, me := DllCall("GetCurrentProcessId", "UInt"), hit := 0
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_class AutoHotkey")
        if (WinGetPID(h) != me && InStr(WinGetTitle(h), A_ScriptFullPath) = 1) {
            hit := h
            break
        }
    DetectHiddenWindows(dhw)
    return hit
}
CmdForward() {
    args := ""
    for i, a in A_Args
        if (i > 1)
            args .= (args = "" ? "" : " ") a
    res := CmdResultPath()
    try FileDelete(res)
    h := OtherInstance()
    if (!h) {
        try FileAppend("error: DeskTabs is not running`n", res, "UTF-8")
        ExitApp(2)
    }
    buf := Buffer(StrPut(args, "UTF-16"), 0)
    StrPut(args, buf, "UTF-16")
    cds := Buffer(A_PtrSize * 3, 0)
    NumPut("UPtr", 0x444B4344, cds, 0)                             ; Kennung "DCKD"
    NumPut("UInt", buf.Size, cds, A_PtrSize)
    NumPut("Ptr", buf.Ptr, cds, A_PtrSize * 2)
    DetectHiddenWindows(true)
    try SendMessage(0x4A, A_ScriptHwnd, cds.Ptr, , "ahk_id " h, , , , 5000)
    t0 := A_TickCount
    while (!FileExist(res) && A_TickCount - t0 < 20000)
        Sleep(50)
    ExitApp(FileExist(res) ? 0 : 3)
}
; Beim normalen Start eine schon laufende Leiste beenden (wie #SingleInstance Force, das
; wegen /cmd nicht mehr geht)
ReplaceOtherInstance() {
    dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)                                       ; das Hauptfenster ist versteckt
    Loop 3 {
        if (!h := OtherInstance())
            break
        pid := 0
        try pid := WinGetPID("ahk_id " h)
        try WinClose("ahk_id " h)
        if (pid && ProcessWaitClose(pid, 3))                        ; laeuft nach 3 s noch
            try ProcessClose(pid)
    }
    DetectHiddenWindows(dhw)
}
OnCopyData(wParam, lParam, msg, hwnd) {
    if (NumGet(lParam, 0, "UPtr") = 0x4448484B) {                  ; Hook des Plugins: Stand einer Sitzung
        SetTimer(ClaudeHookMsg.Bind(StrGet(NumGet(lParam, A_PtrSize * 2, "Ptr"), "UTF-16")), -1)
        return 1
    }
    if (NumGet(lParam, 0, "UPtr") = 0x44545354) {                  ; Hilfsprozess: Status der Claude-Sitzungen
        global gHookActive
        if (!gHookActive)                                          ; das Plugin hat Vorrang
            SetTimer(ClaudeStatApply.Bind(StrGet(NumGet(lParam, A_PtrSize * 2, "Ptr"), "UTF-16")), -1)
        return 1
    }
    if (NumGet(lParam, 0, "UPtr") != 0x444B4344)
        return 0
    s := StrGet(NumGet(lParam, A_PtrSize * 2, "Ptr"), "UTF-16")
    SetTimer(CmdRun.Bind(s), -1)
    return 1
}
CmdRun(s) {
    s := Trim(s), p := InStr(s, " ")
    verb := p ? SubStr(s, 1, p - 1) : s, arg := p ? Trim(SubStr(s, p + 1), " `"") : ""
    if (!CONF["ClaudeCode"])
        return CmdResult("error: Claude app features are off (DeskTabs menu > More settings)")
    try {
        switch verb, false {
            case "arrange":
                num := ClaudeDeskFor(arg)
                return CmdResult(num < 0 ? "error: no desktop for [" arg "]" : ClaudeGather(num))
            case "spread":
                num := (arg = "") ? GetCurrentDesktop() : ClaudeDeskFor(arg)
                return CmdResult(num < 0 ? "error: no desktop for [" arg "]" : ClaudeSpread(num))
            case "list":
                return CmdResult(ClaudeListText(arg))
            case "even":
                if (arg = "")                           ; ohne Anordnung: wie Alt + Klick auf die Claude-Kachel
                    return (DeskEven(), CmdResult("ok: even"))
                if (!SetGet(arg))
                    return CmdResult("error: no layout `"" arg "`" on the current desktop")
                SetEven(arg)
                return CmdResult("ok: even " arg)
            case "front", "align":
                if (!SetGet(arg))
                    return CmdResult("error: no layout `"" arg "`" on the current desktop")
                (verb = "front") ? SetRestore(arg) : (verb = "even") ? SetEven(arg) : SetTidy(arg)
                return CmdResult("ok: " verb " " arg)
        }
        CmdResult("error: unknown command `"" verb "`" (arrange, spread, list, front, even, align)")
    } catch as e
        CmdResult("error: " e.Message)
}
; alle Claude-Chat-Fenster (oder nur eines Kuerzels): Desktop-Nummer, Desktop, Titel
ClaudeListText(tag := "") {
    out := "ok`n", dhw := A_DetectHiddenWindows
    DetectHiddenWindows(true)
    try for h in WinGetList("ahk_exe claude.exe") {
        if (!(WinGetStyle(h) & 0x10000000) || DllCall("GetWindow", "Ptr", h, "UInt", 4, "Ptr"))
            continue
        ti := WinGetTitle(h)
        if (!RegExMatch(ti, "\[[^\]]+\]") || (tag != "" && !InStr(ti, "[" tag "]")))
            continue
        d := VD("GetWindowDesktopNumber", "Ptr", h, "Int")
        out .= (d + 1) "`t" (d >= 0 ? GetDesktopNameRaw(d) : "?") "`t" ti "`n"
    }
    DetectHiddenWindows(dhw)
    return out
}
CmdResult(txt) {
    res := CmdResultPath()
    try {
        FileOpen(res ".tmp", "w", "UTF-8").Write(RTrim(txt, "`n") "`n")
        FileMove(res ".tmp", res, 1)
    }
}
; Flaeche des Arbeitsbereichs des Bildschirms, auf dem das Fenster liegt
MonArea(h) {
    mi := Buffer(40, 0), NumPut("UInt", 40, mi)
    DllCall("GetMonitorInfo", "Ptr", DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr"), "Ptr", mi)
    return (NumGet(mi, 28, "Int") - NumGet(mi, 20, "Int")) * (NumGet(mi, 32, "Int") - NumGet(mi, 24, "Int"))
}
; Flaeche einer GDI-Region in Pixeln (Summe ihrer Rechtecke)
RgnArea(rgn) {
    n := DllCall("GetRegionData", "Ptr", rgn, "UInt", 0, "Ptr", 0, "UInt")
    if (!n)
        return 0
    buf := Buffer(n, 0)
    DllCall("GetRegionData", "Ptr", rgn, "UInt", n, "Ptr", buf, "UInt")
    cnt := NumGet(buf, 8, "UInt"), a := 0
    Loop cnt {
        o := 32 + (A_Index - 1) * 16
        a += (NumGet(buf, o + 8, "Int") - NumGet(buf, o, "Int")) * (NumGet(buf, o + 12, "Int") - NumGet(buf, o + 4, "Int"))
    }
    return a
}
; sichtbarer Rahmen eines Fensters [l, t, r, b] (ohne die unsichtbaren Raender)
SetFrame(h) {
    rc := Buffer(16, 0)
    if (DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 9, "Ptr", rc, "UInt", 16) != 0)
        DllCall("GetWindowRect", "Ptr", h, "Ptr", rc)
    return [NumGet(rc, 0, "Int"), NumGet(rc, 4, "Int"), NumGet(rc, 8, "Int"), NumGet(rc, 12, "Int")]
}

BtnClick(num, *) {
    ; Klick auf den bereits aktiven Desktop: hat er Unterprojekte, die schlanke Auswahl
    ; (Alt + Klick bleibt das volle Menue mit Anlegen/Entfernen); sonst auf Wunsch die Taskansicht
    if (num = GetCurrentDesktop()) {
        if (SubList(num).Length) {
            global gSP, gSPClosed
            if (gSP || A_TickCount - gSPClosed < 400)   ; derselbe Klick hat sie gerade geschlossen
                return
            SetTimer(SubPanelOpen.Bind(num), -1)
        }
        else if (CONF["ClickActiveTaskView"]) {
            MarkTaskView()
            Send("#{Tab}")
        }
        return
    }
    SwitchToDesktop(num)
}

OnDesktopChanged(wParam, lParam, msg, hwnd) {
    UpdateHighlight()
}

OnWheel(wParam, lParam, msg, hwnd) {
    global MyGui, gSwitching
    ; Nur reagieren, wenn der Mauszeiger ueber unserer Leiste ist
    MouseGetPos(&mx, &my, &winHwnd)
    if (winHwnd != MyGui.Hwnd) {
        ; Pruefen ob ueber einem unserer Controls
        if !IsOverBar(mx, my)
            return
    }
    delta := (wParam >> 16) & 0xFFFF
    if (delta > 0x7FFF)
        delta -= 0x10000
    ; Strg + Mausrad ueber der Leiste: Kompakt-Stufe durchschalten statt Desktop wechseln
    if (GetKeyState("Ctrl", "P")) {
        CycleCompact(delta > 0 ? "up" : "down")
        return 0
    }
    ; Folgeticks ignorieren, solange ein Wechsel laeuft -> kein Stau, knackiger
    if (gSwitching)
        return 0
    cur := GetCurrentDesktop()
    cnt := GetDesktopCount()
    if (delta > 0)
        target := (cur - 1 < 0) ? 0 : cur - 1
    else
        target := (cur + 1 >= cnt) ? cnt - 1 : cur + 1
    if (target != cur) {
        global gSwitchSrc := "wheel"
        SwitchToDesktop(target)
    }
    return 0
}

; Kompakt-Stufe manuell wechseln (Strg+Mausrad). "down" = kleiner, "up" = groesser;
; ueber "full" hinaus nach oben -> zurueck auf "auto". Die Wahl wird in
; settings.ini [View] gemerkt und beim Start wieder angewendet.
CycleCompact(dir) {
    global gCompact
    mode := CONF["CompactMode"]
    if (dir = "down") {
        new := SmallerLevel(gCompact)
    } else {
        new := (mode != "auto" && gCompact = "full") ? "auto" : LargerLevel(gCompact)
    }
    if (new = "" || new = mode)
        return
    CONF["CompactMode"] := new
    IniSet("View", "CompactMode", new)
    BuildBar()
    ApplyWindowHooks()
    UpdateHighlight()
    ; kurze Rueckmeldung, welche Stufe jetzt gilt
    txt := (new = "auto") ? T("view.tip", T("view.auto", T("level." gCompact))) : T("view.tip", T("level." new))
    ToolTip(txt)
    SetTimer(() => ToolTip(), -900)
}

IsOverBar(mx, my) {
    global MyGui, GUIW, GUIH
    x := 0, y := 0, w := 0, h := 0
    MyGui.GetPos(&x, &y, &w, &h)
    return (mx >= x && mx <= x + w && my >= y && my <= y + h)
}

; Eigene Drag-Routine: X folgt der Maus (frei), Y rastet auf die Taskleisten-Mitte
; ein, solange die Leiste die Taskleiste ueberlappt (oder nah dran ist). Ganz
; weggezogen wird Y frei. Deterministisch statt natives Drag + WM_MOVING.
OnLButtonDown(wParam, lParam, msg, hwnd) {
    global MyGui, GUIW, GUIH, gLayout
    if (!MyGui || (hwnd != MyGui.Hwnd && DllCall("GetParent", "Ptr", hwnd, "Ptr") != MyGui.Hwnd))
        return
    if (BarMouseX() >= gLayout["gripW"])     ; nur der Griff zieht die Leiste; ein Tab wird - wie
        return ReorderDrag()                 ; ein Browser-Tab - beim Ziehen umsortiert, ein Klick bleibt ein Klick
    if (GetKeyState("Shift") || GetKeyState("Ctrl") || GetKeyState("Alt"))   ; Klick mit Taste: Aktion beim Loslassen
        return 0
    CoordMode("Mouse", "Screen")
    MouseGetPos(&sx, &sy)
    wx := 0, wy := 0, ww := 0, wh := 0
    MyGui.GetPos(&wx, &wy, &ww, &wh)
    offX := sx - wx, offY := sy - wy
    dl := DockStartLeft()                       ; Start-Knopf: dort rastet die Leiste ein, darueber hinaus nicht
    dR := (dl >= px(240)) ? dl - px(10) : 0
    snapped := false
    while GetKeyState("LButton", "P") {
        MouseGetPos(&mx, &my)
        nx := mx - offX, ny := my - offY
        onBar := false
        hTray := DllCall("FindWindow", "Str", "Shell_TrayWnd", "Ptr", 0, "Ptr")
        if (hTray && CONF["SnapToTaskbar"]) {
            rc := Buffer(16, 0)
            DllCall("GetWindowRect", "Ptr", hTray, "Ptr", rc)
            tbY := NumGet(rc, 4, "Int"), tbBottom := NumGet(rc, 12, "Int")
            targetY := tbY + ((tbBottom - tbY) - GUIH) // 2
            overlaps := (ny < tbBottom) && (ny + GUIH > tbY)
            near := Abs(ny - targetY) <= px(CONF["SnapDistance"])
            if (overlaps || near)
                ny := targetY, onBar := true
        }
        ; auf der Taskleiste links vom Start-Knopf: nah heran = einrasten, nie ueber die Symbole
        snapped := false
        if (dR && onBar && nx < dl && nx + GUIW >= dR - px(30))
            nx := dR - GUIW, snapped := true
        if (nx < 0)
            nx := 0
        if (nx + GUIW > A_ScreenWidth)
            nx := A_ScreenWidth - GUIW
        MyGui.Move(nx, ny)
        Sleep(10)
    }
    SavePosDeferred()
    MyGui.GetPos(&ex, &ey)
    moved := Abs(ex - wx) > px(6) || Abs(ey - wy) > px(6)
    if (moved && snapped != !!CONF["DockStart"]) {   ; an den Start-Knopf gezogen = andocken, weggezogen = frei
        SetView("DockStart", snapped ? 1 : 0)
        return 0
    }
    RenderBar(true)                  ; auf die Taskleiste gezogen oder davon weg: Register an/aus
    UpdateStripe()
    return 0
}

SavePosDeferred() {
    global MyGui
    x := 0, y := 0, w := 0, h := 0
    MyGui.GetPos(&x, &y, &w, &h)
    IniSet("Position", "X", x)
    IniSet("Position", "Y", y)
}

; ---------------------------- Hervorhebung ----------------------------------
; Tab-Klick (beim Loslassen, wie ein Button)
; Desktops umsortieren wie Browser-Tabs: Tab greifen und seitlich ziehen. Erst ab ein paar
; Pixeln Weg gilt es als Ziehen - ein Klick (auch Umschalt+Klick) bleibt ein Klick.
; Braucht eine DLL mit dem Export MoveDesktop (Ciantic ab Commit ceb6488, PR #119; bis zu einem
; offiziellen Release selbst gebaut per .github/workflows/build-dll.yml).
ReorderDrag() {
    global gReorderFrom
    ; Mit Alt, Strg oder Umschalt ist ein Klick immer eine Geste (Unterprojekt, Fenster
    ; schicken/mitnehmen), nie ein Ziehen - sonst sortierte ein leicht verwackelter
    ; Alt-Klick die Desktops um.
    if (GetKeyState("Alt", "P") || GetKeyState("Ctrl") || GetKeyState("Shift"))
        return
    ; Sicherheitsnetz: wie auch immer das Ziehen endet (auch mit Fehler), der Zieh-Zustand
    ; wird zurueckgesetzt. Blieb er stehen, verschluckte die Leiste danach jeden Klick.
    try
        return ReorderDragRun()
    finally
        gReorderFrom := -1
}
ReorderDragRun() {
    global BTNS, gLayout, gReorderFrom, gSkipUpUntil, MyGui
    item := ItemAtX(BarMouseX())
    if (!item || !CanMoveDesktop())
        return
    tabs := BTNS                                   ; wird die Leiste waehrend des Ziehens neu aufgebaut -> abbrechen
    CoordMode("Mouse", "Screen")
    MouseGetPos(&sx)
    wx := 0
    MyGui.GetPos(&wx)
    grab := (sx - wx) - item["x"]                  ; wo im Tab gegriffen wurde
    gap := gLayout["gap"], x0 := BTNS[1]["x"]
    last := BTNS[BTNS.Length], xEnd := last["x"] + last["w"]
    for it in BTNS
        it["x0"] := it["x"]
    dragging := false, target := item["num"]
    while GetKeyState("LButton", "P") {
        MouseGetPos(&mx)
        if (BTNS != tabs) {                          ; Neuaufbau mitten im Ziehen (z. B. aus einem Menue): sauber abbrechen
            gReorderFrom := -1
            return
        }
        if (!dragging && Abs(mx - sx) > px(10)) {
            dragging := true
            gReorderFrom := item["num"], item["hover"] := true
            ToolTip(, , , 4)
        }
        if (dragging) {
            ; Das Loslassen kommt als WM_LBUTTONUP oft an, bevor diese Schleife es merkt - und
            ; wurde dann als Klick verarbeitet (Umschalt+Klick schickte das aktive Fenster weg,
            ; ein Klick wechselte den Desktop). Deshalb ab jetzt jeden Klick verschlucken.
            gSkipUpUntil := A_TickCount + 600
            ; der gegriffene Tab haengt an der Maus, die anderen gleiten zur Seite
            item["x"] := Max(x0, Min((mx - wx) - grab, xEnd - item["w"]))
            target := ReorderSlots(item, x0, gap)
            for it in BTNS
                if (it != item)
                    it["x"] := Glide(it["x"], it["tx"])
            RenderBar(true)
        }
        Sleep(15)
    }
    if (!dragging)
        return                                       ; nur geklickt: OnLButtonUp entscheidet wie immer
    gSkipUpUntil := A_TickCount + 600                ; das WM_LBUTTONUP gehoert zum Ziehen
    if (BTNS != tabs) {
        gReorderFrom := -1
        return 0
    }
    ReorderSlots(item, x0, gap)
    Loop 10 {                                        ; beim Loslassen in die Luecke gleiten
        for it in BTNS
            it["x"] := Glide(it["x"], it["tx"])
        RenderBar(true)
        Sleep(15)
    }
    from := gReorderFrom
    gReorderFrom := -1
    if (target != from) {
        ; am Stueck, nicht unterbrechbar: Windows hat den Desktop sofort verschoben, die
        ; Nummern hier ziehen erst danach nach. Zeichnete der Hover-Timer dazwischen (beim
        ; ersten Mal dauert MoveDesktop ~50 ms), sprangen Markierung und Farben kurz zurueck.
        Critical
        global gSelfTick := A_TickCount
        moved := (VD("MoveDesktop", "Int", from, "Int", target, "Int") = 1)
        if (moved)
            RemapAfterMove(from, target)
        SyncDesktopIds()
        if (!moved || !ReorderInPlace())             ; ohne Neuaufbau: kein Aufblitzen der Leiste
            RebuildAll()                             ; kein Bestaetigungsblinken - Browser-Tabs blinken auch nicht
    } else {
        for it in BTNS
            it["x"] := it["x0"]
        RenderBar(true)
    }
    return 0
}
; Nach dem Umsortieren haben Desktops neue Positionsnummern. Alles, was sich DeskTabs per
; Nummer merkt, wird mitgezogen - sonst hielte UpdateHighlight die neue Nummer des aktiven
; Desktops fuer einen fremden Wechsel (oranges Blinken), das Zeit-Log teilte den Aufenthalt
; und "zurueck" zeigte auf den falschen Desktop.
RemapAfterMove(from, to) {
    global gCurrent, gLastDesk, gSegDesk, gLogPend, gAttention, gAlertNum
    m(i) => (i = from) ? to
        : (from < to && i > from && i <= to) ? i - 1
        : (to < from && i >= to && i < from) ? i + 1 : i
    gCurrent := (gCurrent >= 0) ? m(gCurrent) : gCurrent
    gLastDesk := (gLastDesk >= 0) ? m(gLastDesk) : gLastDesk
    gSegDesk := (gSegDesk >= 0) ? m(gSegDesk) : gSegDesk
    if (IsObject(gLogPend) && gLogPend.Has("desk") && gLogPend["desk"] >= 0)
        gLogPend["desk"] := m(gLogPend["desk"])
    if (gAlertNum >= 0)
        gAlertNum := m(gAlertNum)
    att := Map()
    for k in gAttention
        att[m(k)] := true
    gAttention := att
    global gSetNames, gSetCount                     ; Kacheln der Fensteranordnungen je Desktop
    sn := Map(), sc := Map()
    for k, v in gSetNames
        sn[m(k)] := v
    for k, v in gSetCount
        sc[m(k)] := v
    gSetNames := sn, gSetCount := sc
}
; Die Tabs stehen nach dem Gleiten schon an ihren neuen Plaetzen: nur Nummern, Beschriftungen
; und Abzeichen nachziehen und neu zeichnen, statt die Leiste neu aufzubauen (das liess sie
; kurz aufblitzen). Aendert sich dabei eine Beschriftung in der Laenge (Nummer vorangestellt,
; 9 -> 10), stimmen die Breiten nicht mehr: dann false, der Aufrufer baut neu.
ReorderInPlace() {
    global BTNS, gOrdCache
    gOrdCache := Map()                               ; Position -> Laufnummer hat sich verschoben
    order := []
    for it in BTNS
        order.Push(it)
    ; nach der Zielposition sortieren (wenige Tabs: einfaches Einfuegesortieren)
    Loop order.Length - 1 {
        i := A_Index + 1, cur := order[i], j := i - 1
        while (j >= 1 && order[j]["tx"] > cur["tx"]) {
            order[j + 1] := order[j], j -= 1
        }
        order[j + 1] := cur
    }
    for i, it in order {
        num := i - 1
        label := LabelFor(num)
        if (it["label"] != "" && StrLen(label) != StrLen(it["label"]))
            return false
        if (it["label"] != "")
            it["label"] := label
        it["num"] := num, it["x"] := it["tx"]
        it["badge"] := BadgeText(num, it["icon"], it["label"])
        it["src"] := TabSource(num)
    }
    BTNS := order
    UpdateHighlight()
    RenderBar(true)
    return true
}
; weiches Annaehern: pro Schritt gut ein Drittel des Restwegs
Glide(cur, to) => (Abs(to - cur) < 1) ? to : cur + (to - cur) * 0.35
; Zielplatz des gezogenen Tabs (0-basiert) und die Gleit-Ziele (tx) aller Tabs
ReorderSlots(drag, x0, gap) {
    global BTNS
    others := []
    for it in BTNS
        if (it != drag)
            others.Push(it)
    ; Ziel wie bei Browser-Tabs: es zaehlt die Kante in Zugrichtung. Ein Nachbar rechts weicht
    ; nach links aus, sobald die rechte Kante des gezogenen Tabs seine Mitte (an seinem
    ; Ausgangsplatz) ueberquert; ein Nachbar links entsprechend mit der linken Kante.
    ; (Vorher: Mitte gegen Mitte - bei breiten Tabs sprangen schmale Nachbarn zu frueh
    ; unter den gezogenen, bei schmalen kam das Ausweichen zu spaet.)
    L := drag["x"], R := drag["x"] + drag["w"], t := 0
    for it in others {
        c := (it.Has("x0") ? it["x0"] : it["x"]) + it["w"] / 2
        if (it["num"] < drag["num"] ? (L > c) : (R > c))
            t += 1
    }
    ; Gleit-Ziele: dicht gepackt, mit einer Luecke fuer den gezogenen an Stelle t
    x := x0
    for i, it in others {
        if (i - 1 = t)
            drag["tx"] := x, x += drag["w"] + gap
        it["tx"] := x, x += it["w"] + gap
    }
    if (t = others.Length)
        drag["tx"] := x
    return t
}
; Zeichenreihenfolge: beim Umsortieren kommt der gezogene Tab zuletzt, also obenauf
RenderOrder() {
    global BTNS, gReorderFrom
    if (gReorderFrom < 0)
        return BTNS
    out := [], top := 0
    for it in BTNS {
        if (it["num"] = gReorderFrom)
            top := it
        else
            out.Push(it)
    }
    if (top)
        out.Push(top)
    return out
}
; Kann die geladene DLL Desktops verschieben? (die offizielle exportiert MoveDesktop nicht)
CanMoveDesktop() {
    static ok := ""
    if (ok = "") {
        h := DllCall("GetModuleHandle", "Str", "VirtualDesktopAccessor", "Ptr")
        ok := (h && DllCall("GetProcAddress", "Ptr", h, "AStr", "MoveDesktop", "Ptr")) ? 1 : 0
    }
    return ok
}

OnLButtonUp(wParam, lParam, msg, hwnd) {
    global MyGui, gSkipUpUntil, gReorderFrom, gLayout
    if (!MyGui || (hwnd != MyGui.Hwnd && DllCall("GetParent", "Ptr", hwnd, "Ptr") != MyGui.Hwnd))
        return
    if (gReorderFrom >= 0 || A_TickCount < gSkipUpUntil) {   ; Ende eines Umsortier-Ziehens, kein Klick
        gSkipUpUntil := 0
        return 0
    }
    lx := BarMouseX()
    item := ItemAtX(lx)
    if (!item && (si := SetAt(lx))) {
        if (GetKeyState("Alt", "P"))
            Send("{Blind}{vkE8}")              ; Loslassen von Alt oeffnet sonst die Menueleiste des Vordergrund-Programms
        SetTimer(SetClick.Bind(si, GetKeyState("Shift", "P"), GetKeyState("Ctrl", "P"), GetKeyState("Alt", "P")), -1)   ; physisch: logisch ist Alt oft schon "los"   ; nach vorne; Umschalt: neu aufnehmen; Strg: buendig; Alt: gleich breit
        return 0
    }
    if (!item && lx >= 0 && lx < gLayout["gripW"] && GetKeyState("Ctrl") && GetKeyState("Alt", "P") && CONF["ClaudeCode"]) {
        Send("{Blind}{vkE8}")
        SetTimer(ClaudeDistribute, -1)         ; Strg+Alt+Klick auf den Griff: Chats dieses Desktops auf ihre Projekt-Desktops
        return 0
    }
    if (item && GetKeyState("Ctrl") && GetKeyState("Alt", "P") && CONF["ClaudeCode"]) {
        Send("{Blind}{vkE8}")
        SetTimer(ClaudeSendTo.Bind(item["num"]), -1)   ; Strg+Alt+Klick auf einen Tab: Chats dieses Desktops mit dessen Kuerzel dorthin; auf den eigenen: von ueberall herholen
        return 0
    }
    if (!item && lx >= 0 && lx < gLayout["gripW"] && GetKeyState("Shift") && GetKeyState("Ctrl") && CONF["ClaudeCode"]) {
        SetTimer(ClaudeSpread.Bind(GetCurrentDesktop()), -1)   ; Strg+Umschalt+Klick auf den Griff: Chats auf Bildschirme verteilen
        return 0
    }
    if (!item && lx >= 0 && lx < gLayout["gripW"] && GetKeyState("Shift")) {
        TogglePinWindow(WorkWindow())          ; Umschalt+Klick auf den Griff: aktives Fenster auf allen Desktops (noch einmal: nur hier)
        return 0
    }
    if (!item && lx >= 0 && lx < gLayout["gripW"] && GetKeyState("Ctrl")) {
        SetTimer(DeskAlign, -1)                ; Strg+Klick auf den Griff: alle Fenster buendig
        return 0
    }
    if (!item && lx >= 0 && lx < gLayout["gripW"] && GetKeyState("Alt", "P") && CONF["ClaudeCode"]) {
        Send("{Blind}{vkE8}")                  ; Loslassen von Alt oeffnet sonst die Menueleiste des Vordergrund-Programms
        SetTimer(DeskEven, -1)                 ; Alt+Klick auf den Griff: Claude-Chats je Bildschirm verteilen
        return 0
    }
    if (item && GetKeyState("Alt", "P")) {        ; Alt+Klick: Unterprojekt waehlen (physisch: logisch ist Alt nach dem ersten Alt-Menue schon "los")
        Send("{Blind}{vkE8}")                     ; verhindert, dass das Loslassen von Alt die Menueleiste des Vordergrund-Programms oeffnet
        SetTimer(ShowSubMenu.Bind(item["num"]), -1)
        return 0
    }
    if (item && GetKeyState("Ctrl") && !GetKeyState("Shift")) {
        ToggleCompact(item["num"])             ; Strg+Klick: dieser Tab kompakt (nur Symbol) bzw. wieder normal
        return 0
    }
    if (item && GetKeyState("Shift") && (item["num"] != GetCurrentDesktop() || PinState(WorkWindow()) = 1)) {
        if (GetKeyState("Ctrl")) {
            TakeActiveTo(item["num"])          ; Strg+Umschalt+Klick: Fenster mitnehmen und selbst mitgehen
            return 0
        }
        MoveActiveTo(item["num"])              ; Umschalt+Klick: aktives Fenster dorthin schicken, selbst bleiben
        return 0
    }
    if (item) {
        SnowBurst(item)                        ; nur in der Weihnachtszeit
        BtnClick(item["num"])
    }
    return 0
}

; known >= 0: eigener Wechsel mit bekanntem Ziel. Dann keine Rueckfragen beim Explorer (der direkt
; nach einem Wechsel 200-400 ms fuer jede braucht), ArriveDesk lief schon, das Zeit-Log folgt kurz danach.
UpdateHighlight(known := -1) {
    global BTNS, gCurrent
    prev := gCurrent
    gCurrent := (known >= 0) ? known : GetCurrentDesktop()
    if (prev >= 0 && gCurrent >= 0 && gCurrent != prev) {
        if (known >= 0)
            ClearSwitchAlert()                 ; eigener Wechsel: alter Hinweis erledigt
        else
            CheckForeignSwitch(prev, gCurrent)
        global gLastDesk, gDeskSince, gAttention
        if (A_TickCount - gDeskSince >= Max(1, CONF["TimeLogMinSec"]) * 1000)
            gLastDesk := prev                  ; nur echte Aufenthalte, keine Durchfahrten
        gDeskSince := A_TickCount
        global gClaudeDone
        if (gClaudeDone.Has(gCurrent))
            gClaudeDone.Delete(gCurrent)       ; angekommen: "fertig" gesehen
        if (gAttention.Has(gCurrent))
            gAttention.Delete(gCurrent)        ; angekommen: Punkt erledigt
        if (known < 0) {
            global gZBlockUntil := A_TickCount + 5000   ; bis ArriveDesk fertig ist (setzt es dann kurz)
            SetTimer(ArriveDesk, -1)           ; sofort: Windows hat beim Wechsel schon ein Fenster nach vorne geholt
        }
    }
    if (known >= 0)
        SetTimer(LogDesktop.Bind(gCurrent), -300)   ; Zeit-Log, wenn der Explorer wieder frei ist
    else
        LogDesktop(gCurrent)         ; Zeit-Log: Segmentwechsel bei Desktop-Wechsel
    RenderBar()
    UpdateStripe()                   ; Register-Kante in der Farbe des neuen Desktops
}

; Hover: Tab unter dem Mauszeiger leicht hervorheben
HoverTick() {
    global BTNS, gHidden, gBuilding, gGripHover, gLayout, gAlertNum, gAlertPhase, gDragHwnd
    if (gHidden || gBuilding)       ; waehrend eines Neuaufbaus existiert die GUI kurz nicht
        return
    if (gDragHwnd)                  ; beim Ziehen eines Fensters uebernimmt DragTipTick
        return
    global gReorderFrom
    if (gReorderFrom >= 0)          ; beim Umsortieren steuert ReorderDrag die Darstellung
        return
    lx := BarMouseX()
    over := ItemAtX(lx)
    grip := (lx >= 0 && lx < gLayout["gripW"])
    changed := (grip != gGripHover)
    gGripHover := grip
    global gSetHover
    sh := SetAt(lx)
    if (sh != gSetHover) {
        gSetHover := sh, changed := true
        SetHoverTip(sh)
    }
    for item in BTNS {
        h := (over && item["num"] = over["num"])
        if (h != item["hover"]) {
            item["hover"] := h
            changed := true
        }
    }
    if (gAlertNum >= 0 && gAlertPhase = 0 && over && over["num"] = gAlertNum)
        ClearSwitchAlert()
    HoverNameTip(over ? over["num"] : -1)
    if (changed)
        RenderBar()
}
; Zeigt der Tab seinen Namen nicht ganz (kompakt, nur Symbol, Kuerzel, gekuerzt), erscheint
; er nach kurzem Verweilen als Kurzinfo ueber dem Tab - wie bei den Taskleisten-Buttons
HoverNameTip(num) {
    global gHoverTipNum
    static show := ShowHoverName
    if (num = gHoverTipNum)
        return
    gHoverTipNum := num
    ToolTip(, , , 4)
    SetTimer(show, 0)
    if (num >= 0)
        SetTimer(show, -450)
}
; Kurzinfo-Zeilen zum Claude-Status eines Desktops: zuerst, wer auf eine Entscheidung wartet
ClaudeWhoText(num) {
    global gClaudeWho
    if (!IsSet(gClaudeWho) || !IsObject(gClaudeWho) || !gClaudeWho.Has(num))
        return ""
    out := ""
    for st in ["w", "q", "r"]
        for e in gClaudeWho[num]
            if (e.st = st)
                out .= (out = "" ? "" : "`n") T("claude.tip." st, e.title)
    return out
}
ShowHoverName() {
    global gHoverTipNum, BTNS, MyGui, gDragHwnd, gHidden
    if (gHoverTipNum < 0 || gDragHwnd || gHidden || !MyGui)
        return
    for item in BTNS {
        if (item["num"] != gHoverTipNum)
            continue
        raw := GetDesktopNameRaw(item["num"])
        who := ClaudeWhoText(item["num"])          ; welche Claude-Chats hier warten oder laufen
        if ((raw = "" || InStr(item["label"], raw)) && who = "")  ; Name steht schon voll im Tab
            return
        if ((sb := SubActive(item["num"])) != "")
            raw .= " · " sb
        if (who != "")
            raw .= "`n" who
        lines := StrSplit(raw, "`n").Length
        bx := 0, by := 0
        MyGui.GetPos(&bx, &by)
        CoordMode("ToolTip", "Screen")
        ToolTip(raw, bx + item["x"], by - px(14) - lines * px(20), 4)
        return
    }
}
; Vollbild-App im Vordergrund -> Leiste ausblenden, sonst wieder zeigen
FullscreenTick() {
    global MyGui, gHidden, gBuilding
    if (gBuilding)                  ; waehrend eines Neuaufbaus existiert die GUI kurz nicht
        return
    fs := IsForegroundFullscreen()
    if (fs && !gHidden) {
        gHidden := true
        MyGui.Hide()
        UpdateStripe()
        global gFsHit
        try FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss") "  ausgeblendet wegen Vollbild: " gFsHit "`n", A_ScriptDir "\_debug.txt", "UTF-8")
    } else if (!fs && gHidden) {
        gHidden := false
        MyGui.Show("NoActivate")
        ApplyWindowHooks()
        UpdateHighlight()
    }
}

; Liegt auf dem Monitor der Leiste ein Vollbildfenster ganz oben?
; Bewusst NICHT nur das Vordergrundfenster: Ist Lightroom auf dem Hauptmonitor
; im Vollbild und der Fokus wandert auf einen Nebenmonitor, bleibt Lightroom
; dort trotzdem das oberste Fenster -> die Leiste muss verborgen bleiben.
; Vorgehen: z-Reihenfolge von oben durchgehen, das erste "echte" sichtbare
; Fenster auf dem Leisten-Monitor nehmen und pruefen, ob es den Monitor fuellt.
IsForegroundFullscreen() {
    global MyGui
    hMonBar := DllCall("MonitorFromWindow", "Ptr", MyGui.Hwnd, "UInt", 2, "Ptr")   ; DEFAULTTONEAREST
    mi := Buffer(40, 0)
    NumPut("UInt", 40, mi, 0)
    DllCall("GetMonitorInfo", "Ptr", hMonBar, "Ptr", mi)
    ml := NumGet(mi, 4, "Int"), mt := NumGet(mi, 8, "Int")
    mr := NumGet(mi, 12, "Int"), mb := NumGet(mi, 16, "Int")
    monArea := (mr - ml) * (mb - mt)
    h := DllCall("GetTopWindow", "Ptr", 0, "Ptr")
    while (h) {
        hNext := DllCall("GetWindow", "Ptr", h, "UInt", 2, "Ptr")   ; GW_HWNDNEXT
        if (h != MyGui.Hwnd && DllCall("IsWindowVisible", "Ptr", h)) {
            cls := ""
            try cls := WinGetClass("ahk_id " h)
            ; Desktop/Taskleiste und die unsichtbaren, bildschirmgrossen Traegerfenster der
            ; Shell (Startmenue, Suche, Info-Center, Taskansicht) ueberspringen - sonst
            ; verschwand die Leiste mit dem Startmenue und kam erst beim naechsten Klick wieder
            static shellCls := ",WorkerW,Progman,Shell_TrayWnd,Shell_SecondaryTrayWnd,Windows.UI.Core.CoreWindow,"
                . "XamlExplorerHostIslandWindow,ForegroundStaging,MultitaskingViewFrame,Shell_InputSwitchTopLevelWindow,"
                . "TopLevelWindowForOverflowXamlIsland,Xaml_WindowedPopupClass,NotifyIconOverflowWindow,TaskListThumbnailWnd,"
                . "ApplicationManager_ImmersiveShellWindow,Windows.Internal.Shell.TabProxyWindow,"
            if (cls != "" && !InStr(shellCls, "," cls ",")) {
                ex := DllCall("GetWindowLongPtr", "Ptr", h, "Int", -20, "Ptr")   ; GWL_EXSTYLE
                cloaked := 0
                DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 14, "UInt*", &cloaked, "UInt", 4)  ; DWMWA_CLOAKED
                ; Tool-Windows (Overlays, Tooltips) und gecloakte Fenster (andere
                ; virtuelle Desktops, UWP-Hintergrund) zaehlen nicht
                if (!(ex & 0x80) && !cloaked) {
                    wr := Buffer(16, 0)
                    DllCall("GetWindowRect", "Ptr", h, "Ptr", wr)
                    wl := NumGet(wr, 0, "Int"), wt := NumGet(wr, 4, "Int")
                    wri := NumGet(wr, 8, "Int"), wb := NumGet(wr, 12, "Int")
                    hMon := DllCall("MonitorFromWindow", "Ptr", h, "UInt", 2, "Ptr")
                    ; Erst ein Fenster mit >= 50 % der Monitorflaeche entscheidet. Alles
                    ; Kleinere sind Toolbars/Overlays/Helfer und werden uebersprungen,
                    ; sonst verdecken sie das darunterliegende Vollbildfenster (Lightroom
                    ; legt im Vollbild sein "BezelWindow", ~11 %, ueber den AgWinMainFrame).
                    if (hMon = hMonBar && (wri - wl) * (wb - wt) >= monArea * 0.50) {
                        ; "Umschliesst den ganzen Monitor" statt exakter Gleichheit:
                        ; rahmenlose Vollbildfenster (Lightroom Umschalt+F) ragen mit
                        ; unsichtbaren Raendern ueber den Monitorrand hinaus. Ein
                        ; maximiertes Normalfenster endet an der Arbeitsflaeche ueber
                        ; der Taskleiste (wb << mb) und zaehlt nicht als Vollbild.
                        tol := 8
                        full := (wl <= ml + tol && wt <= mt + tol && wri >= mr - tol && wb >= mb - tol)
                        if (full) {                  ; fuer die Fehlersuche: wer hat die Leiste ausgeblendet?
                            global gFsHit
                            ttl := ""
                            try ttl := WinGetTitle("ahk_id " h)
                            gFsHit := cls " | " SubStr(ttl, 1, 60)
                        }
                        return full
                    }
                }
            }
        }
        h := hNext
    }
    return false
}

; ---------------- Register-Form: farbige Kante ueber der Taskleiste -----------------
; Die aktive Taskleiste gehoert sichtbar zum aktiven Tab: an ihrer Oberkante laeuft eine
; schmale Linie in dessen Farbe, der Tab haengt daran (RenderBar). Die Linie ist ein eigenes
; Fenster, durch das alle Klicks hindurchgehen (WS_EX_TRANSPARENT|LAYERED|NOACTIVATE).
StripeH() => Max(2, px(3))
ActiveEdgeColor() {
    global gCurrent
    s := CONF["ActiveStyle"]
    return (s = "accent" || s = "solid") ? CONF["ColActiveBg"] : DesktopColor(Max(gCurrent, 0))
}
; Taskleisten-Rechteck [x, y, w, h], 0 wenn keine da ist
TaskbarRect() {
    hTray := DllCall("FindWindow", "Str", "Shell_TrayWnd", "Ptr", 0, "Ptr")
    if (!hTray)
        return 0
    rc := Buffer(16, 0)
    DllCall("GetWindowRect", "Ptr", hTray, "Ptr", rc)
    x := NumGet(rc, 0, "Int"), y := NumGet(rc, 4, "Int")
    return [x, y, NumGet(rc, 8, "Int") - x, NumGet(rc, 12, "Int") - y]
}
; Register nur, wenn die Leiste wirklich auf der (sichtbaren) Taskleiste sitzt; frei
; verschoben oder bei ausgeblendeter Taskleiste bleibt es bei normalen Tabs
RegisterOn() {
    global MyGui
    if (CONF["TabShape"] != "register" || !MyGui)
        return false
    tb := TaskbarRect()
    if (!tb || tb[2] >= A_ScreenHeight - px(4))
        return false
    bx := 0, by := 0
    try MyGui.GetPos(&bx, &by)
    return Abs(by - tb[2]) <= px(3)
}
UpdateStripe() {
    global gStripe, gHidden
    on := !gHidden && RegisterOn()
    if (!on) {
        if (gStripe && DllCall("IsWindowVisible", "Ptr", gStripe.Hwnd))
            DllCall("ShowWindow", "Ptr", gStripe.Hwnd, "Int", 0)    ; SW_HIDE
        return
    }
    ; Bei einem Desktop-Wechsel nur die Farbe setzen und das Fenster sonst nicht anfassen:
    ; ein Show() mitten im Umschalten wertete Windows als Griff nach dem Vordergrund, das
    ; Programm auf dem Ziel-Desktop wurde abgewiesen und blinkte (Punkt am Tab, Taskleisten-
    ; Knopf auf fremden Desktops). Lage/Groesse nur per SetWindowPos ohne Aktivierung.
    static geo := "", colSet := -1
    tb := TaskbarRect(), col := ActiveEdgeColor()
    g := tb[1] "|" tb[2] "|" tb[3]
    if (!gStripe) {
        gStripe := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08080020 -DPIScale")   ; NOACTIVATE|LAYERED|TRANSPARENT
        gStripe.BackColor := Format("{:06X}", col), colSet := col
        gStripe.Show("NoActivate x" tb[1] " y" tb[2] " w" tb[3] " h" StripeH())
        WinSetTransparent(255, gStripe)
        try DllCall("VirtualDesktopAccessor\PinWindow", "Ptr", gStripe.Hwnd)
        geo := g
    }
    if (col != colSet)
        gStripe.BackColor := Format("{:06X}", col), colSet := col
    if (g != geo) {
        DllCall("SetWindowPos", "Ptr", gStripe.Hwnd, "Ptr", 0, "Int", tb[1], "Int", tb[2], "Int", tb[3], "Int", StripeH(), "UInt", 0x0014)   ; NOZORDER|NOACTIVATE
        geo := g
    }
    if (!DllCall("IsWindowVisible", "Ptr", gStripe.Hwnd))
        DllCall("ShowWindow", "Ptr", gStripe.Hwnd, "Int", 4)        ; SW_SHOWNOACTIVATE
    StripeBelowBar()
}

AssertTop() {
    global MyGui, gHidden, gBuilding, gStripe
    if (gHidden || gBuilding)       ; waehrend eines Neuaufbaus existiert die GUI kurz nicht
        return
    ; HWND_TOPMOST(-1), SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE = 0x0013. Ist ein Kontextmenue offen
    ; (auch eines aus dem Infobereich), kommen Leiste und Kante direkt darunter statt darueber.
    DllCall("SetWindowPos", "Ptr", MyGui.Hwnd, "Ptr", (pop := OpenPopupMenu()) ? pop : -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x0013)
    StripeBelowBar()
}
; ein gerade offenes Kontextmenue, das Leiste oder Kante ueberdeckt, sonst 0: klassische Menues
; (#32768) und alle fremden "immer im Vordergrund"-Popups (WinForms/WPF/Qt-Menues, etwa aus dem
; Infobereich). Bei mehreren das unterste, damit die Leiste unter allen liegt.
OpenPopupMenu() {
    global MyGui, gStripe
    static me := DllCall("GetCurrentProcessId", "UInt")
    zones := []
    for g in [MyGui, gStripe]
        if (g) {
            rc := Buffer(16, 0)
            DllCall("GetWindowRect", "Ptr", g.Hwnd, "Ptr", rc)
            zones.Push([NumGet(rc, 0, "Int"), NumGet(rc, 4, "Int"), NumGet(rc, 8, "Int"), NumGet(rc, 12, "Int")])
        }
    hit := 0
    try for h in WinGetList() {                     ; oberstes zuerst
        if (!(WinGetExStyle(h) & 0x8))              ; nur "immer im Vordergrund"
            break                                   ; darunter kommt nichts mehr, das ueber uns liegen koennte
        if (WinGetPID(h) = me || !(WinGetStyle(h) & 0x80000000) && WinGetClass(h) != "#32768")
            continue                                ; eigene Fenster; nur Popups (WS_POPUP) bzw. Menues
        if (InStr(WinGetClass(h), "TrayWnd") || ZCloaked(h))
            continue                                ; die Taskleiste selbst; Fenster anderer Desktops
        rc := Buffer(16, 0)
        DllCall("GetWindowRect", "Ptr", h, "Ptr", rc)
        l := NumGet(rc, 0, "Int"), t := NumGet(rc, 4, "Int"), r := NumGet(rc, 8, "Int"), b := NumGet(rc, 12, "Int")
        for z in zones
            if (l < z[3] && r > z[1] && t < z[4] && b > z[2]) {
                hit := h
                break
            }
    }
    return hit
}
; Register-Kante direkt UNTER die Leiste einsortieren (beide bleiben ueber der Taskleiste).
; Vorher kam sie als eigenes "ganz nach oben" kurz ueber die Leiste - sichtbar als Aufblitzen.
StripeBelowBar() {
    global gStripe, MyGui
    if (gStripe && MyGui && DllCall("IsWindowVisible", "Ptr", gStripe.Hwnd))
        DllCall("SetWindowPos", "Ptr", gStripe.Hwnd, "Ptr", MyGui.Hwnd, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x0013)
}

; ------------------------------ Weihnachtsschnee ------------------------------
; Kleines Geschenk ohne Changelog: vom 1. Advent bis zum 26.12. rieseln beim Klick auf einen Tab
; ein paar Flocken auf ihn herab, und auf dem aktiven Tab liegt eine Schneekante. Weitere
; Einstellungen > Schnee: automatisch (Vorgabe), an (das ganze Jahr) oder aus; aus bleibt aus.
; Zum Ausprobieren ausserhalb der Saison: [View] SnowForce=1 in der settings.ini.
SnowSeason() {
    static day := "", res := false
    if (day = A_YYYY A_MM A_DD)
        return res
    day := A_YYYY A_MM A_DD
    try if (IniRead(CONF["IniPath"], "View", "SnowForce", "0") = "1")
        return res := true
    wd := FormatTime(A_YYYY "1225", "WDay")                      ; 1 = Sonntag
    adv := DateAdd(A_YYYY "1225", -((wd = 1 ? 7 : wd - 1) + 21), "Days")   ; 4. Advent minus drei Wochen
    return res := (day >= SubStr(adv, 1, 8) && day <= A_YYYY "1226")
}
SnowOn() => CONF["Snow"] = 2 || (CONF["Snow"] = 1 && SnowSeason())
; Flocken ueber dem angeklickten Tab: eigenes, durchklickbares Schichtfenster, rund eine Sekunde.
; Sind die Windows-Animationen aus, fallen sie nicht, sondern erscheinen kurz und blenden aus.
SnowBurst(item) {
    global gSnow, MyGui
    if (!SnowOn() || !MyGui)
        return
    SnowStop()
    bx := 0, by := 0
    try WinGetPos(&bx, &by, , , MyGui.Hwnd)
    pad := px(45), w := item["w"] + 2 * pad, h := px(170)
    left := bx + item["x"] - pad, top := by - h + px(6)
    anim := 1
    DllCall("SystemParametersInfo", "UInt", 0x1042, "UInt", 0, "Int*", &anim, "UInt", 0)   ; SPI_GETCLIENTAREAANIMATION
    ; Wind: eine leichte Brise fuer alle Flocken, mal von links, mal von rechts; jede Flocke
    ; segelt zusaetzlich in eigenem Takt hin und her und dreht sich langsam. Etwa jede dritte
    ; ist ein Kristall mit sechs Armen, die kleinen bleiben weiche Punkte.
    wind := px(Random(18, 38)) * (Random(0, 1) ? 1 : -1)
    flakes := []
    Loop 18 {
        cr := (Random(1, 3) = 1)
        r := cr ? px(Random(35, 60) / 10) : Max(1.2, px(Random(12, 24) / 10))
        flakes.Push({x0: pad - wind * 1.5 + Random(0, item["w"]), x: 0, y: anim ? -Random(px(6), px(90)) : Random(h // 2, h - px(14))
            , r: r, cr: cr, v: px(Random(110, 170)) * (cr ? 0.85 : 1), amp: px(Random(8, 22)), fr: Random(12, 24) / 10
            , ph: Random(0, 628) / 100, rot: Random(0, 59), spin: Random(-70, 70)
            , land: h - px(7) - Random(0, px(4)), a: 255, t: 0})
    }
    GdipStart()
    bi := Buffer(40, 0)
    NumPut("UInt", 40, bi, 0), NumPut("Int", w, bi, 4), NumPut("Int", -h, bi, 8), NumPut("UShort", 1, bi, 12), NumPut("UShort", 32, bi, 14)
    dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr"), bits := 0
    hbm := DllCall("CreateDIBSection", "Ptr", dc, "Ptr", bi, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr")
    obm := DllCall("SelectObject", "Ptr", dc, "Ptr", hbm, "Ptr")
    sg := Gui("-Caption +AlwaysOnTop +ToolWindow +E0x08080020 -DPIScale")   ; NOACTIVATE | LAYERED | TRANSPARENT
    sg.Show(Format("NA x{1} y{2} w1 h1", left, top))
    try DllCall("VirtualDesktopAccessor\PinWindow", "Ptr", sg.Hwnd)    ; der Klick wechselt gleich den Desktop
    gSnow := {gui: sg, dc: dc, hbm: hbm, obm: obm, w: w, h: h, x: left, y: top, flakes: flakes
        , t0: A_TickCount, last: A_TickCount, anim: anim, wind: wind}
    SnowTick()
    SetTimer(SnowTick, 30)
}
SnowTick() {
    global gSnow
    if (!gSnow)
        return SetTimer(SnowTick, 0)
    s := gSnow, now := A_TickCount, dt := (now - s.last) / 1000, el := now - s.t0
    s.last := now
    g := 0, alive := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", s.dc, "Ptr*", &g)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", 4)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", 0)
    for f in s.flakes {
        if (s.anim) {
            if (f.y < f.land) {
                f.t += dt
                f.y := Min(f.land, f.y + f.v * (0.75 + 0.25 * Sin(f.t * f.fr * 2 + f.ph)) * dt)   ; sinkt im Takt des Segelns
                f.rot += f.spin * dt
            } else
                f.a := Max(0, f.a - 255 * dt / 0.6)                  ; gelandet: schmilzt weg
        } else
            f.a := (el < 400) ? 255 : Max(0, 255 - (el - 400) * 255 / 800)
        f.x := f.x0 + s.wind * f.t + f.amp * Sin(f.t * f.fr + f.ph)
        if (f.a <= 0)
            continue
        alive++
        if (f.y < -f.r)
            continue
        if (f.cr)
            SnowCrystal(g, f.x, f.y, f.r, f.rot, f.a)
        else
            for lay in [[f.r + Max(1, px(1)), Round(f.a * 0.22), 0x3A4A5E], [f.r, Round(f.a * 0.9), 0xFFFFFF]] {
                br := 0
                DllCall("gdiplus\GdipCreateSolidFill", "UInt", ARGB(lay[3], lay[2]), "Ptr*", &br)
                DllCall("gdiplus\GdipFillEllipse", "Ptr", g, "Ptr", br, "Float", f.x - lay[1], "Float", f.y - lay[1], "Float", 2 * lay[1], "Float", 2 * lay[1])
                DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
            }
    }
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    pt := Buffer(8, 0), sz := Buffer(8, 0), src := Buffer(8, 0)
    NumPut("Int", s.x, "Int", s.y, pt), NumPut("Int", s.w, "Int", s.h, sz)
    try DllCall("UpdateLayeredWindow", "Ptr", s.gui.Hwnd, "Ptr", 0, "Ptr", pt, "Ptr", sz, "Ptr", s.dc
        , "Ptr", src, "UInt", 0, "UInt*", 0x01FF0000, "UInt", 2)
    if (!alive || el > 5000)
        SnowStop()
}
; Schneekristall: sechs Arme mit je zwei Seitenaestchen, darunter ein zarter dunkler Rand,
; damit er auch vor hellen Fenstern zu sehen ist
SnowCrystal(g, cx, cy, r, rot, a) {
    static rad := 3.14159265 / 180
    lw := Max(1, r / 4.5)
    for pass in [[lw + Max(1, px(1)), ARGB(0x3A4A5E, Round(a * 0.25))], [lw, ARGB(0xFFFFFF, Round(a * 0.95))]] {
        pen := 0
        DllCall("gdiplus\GdipCreatePen1", "UInt", pass[2], "Float", pass[1], "Int", 2, "Ptr*", &pen)
        DllCall("gdiplus\GdipSetPenStartCap", "Ptr", pen, "Int", 2), DllCall("gdiplus\GdipSetPenEndCap", "Ptr", pen, "Int", 2)
        Loop 6 {
            ang := (rot + (A_Index - 1) * 60) * rad
            ex := cx + r * Cos(ang), ey := cy + r * Sin(ang)
            DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", pen, "Float", cx, "Float", cy, "Float", ex, "Float", ey)
            bx := cx + r * 0.55 * Cos(ang), by := cy + r * 0.55 * Sin(ang)
            for s in [-1, 1] {                                     ; Aestchen schraeg nach aussen
                b2 := ang + s * 45 * rad
                DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", pen, "Float", bx, "Float", by
                    , "Float", bx + r * 0.32 * Cos(b2), "Float", by + r * 0.32 * Sin(b2))
            }
        }
        DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
    }
}
SnowStop() {
    global gSnow
    SetTimer(SnowTick, 0)
    if (!gSnow)
        return
    s := gSnow, gSnow := 0
    DllCall("SelectObject", "Ptr", s.dc, "Ptr", s.obm), DllCall("DeleteObject", "Ptr", s.hbm), DllCall("DeleteDC", "Ptr", s.dc)
    try s.gui.Destroy()
}
; Schneekante auf der Oberkante des aktiven Tabs (in RenderBar)
SnowCap(g, x, y, w, r) {
    cy := Max(y, 0), x0 := x + r * 0.7, cw := w - r * 1.4
    if (cw < px(8))
        return
    FillRoundRect(g, x0, cy + Max(1, px(1)), cw, px(5), px(2.5), 0x30000000)      ; zarter Schatten darunter
    FillRoundRect(g, x0, cy, cw, px(5), px(2.5), 0xF2FFFFFF)
    br := 0, sh := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", 0xF2FFFFFF, "Ptr*", &br)
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", 0x26000000, "Ptr*", &sh)
    step := px(11), n := Floor((cw - px(14)) / step)
    for pass in [[sh, Max(1, px(1))], [br, 0]]                     ; erst alle Schatten, dann der Schnee
        Loop n {                                                   ; Boegen nach unten, unregelmaessig
            bw := px(10 + Mod(A_Index * 7, 5)), bh := px(7 + Mod(A_Index * 5, 3))
            bx := x0 + (A_Index - 1) * step + Mod(A_Index * 3, 4), by := cy + px(5) - bh / 2
            DllCall("gdiplus\GdipFillEllipse", "Ptr", g, "Ptr", pass[1], "Float", bx, "Float", by + pass[2], "Float", bw, "Float", bh)
        }
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", br), DllCall("gdiplus\GdipDeleteBrush", "Ptr", sh)
}

; Wird bei jedem Vordergrund-Wechsel aufgerufen -> Leiste sofort wieder nach oben
WinEventProc(hHook, event, hwnd, idObject, idChild, thread, time) {
    global gHidden
    if (!IsSet(CONF) || !IsSet(gOd))                            ; beim Beenden sind die globalen Variablen schon frei
        return
    if (CONF["RestoreZOrder"])
        SetTimer(ZSnapCurrent, -300)    ; Fensterreihenfolge dieses Desktops merken (entprellt)
    FullscreenTick()            ; ggf. aus-/einblenden bei Vollbild
    if (!gHidden) {
        AssertTop()             ; sofort ueber das neue Fenster / die Taskleiste
        StartBurst()            ; + kurzer Burst, um die Maximier-Animation abzudecken
    }
}

; Holt die Leiste fuer ~250 ms im 25-ms-Takt wiederholt nach oben (Animationsphase).
StartBurst() {
    global gBurst
    gBurst := 10
    SetTimer(BurstTick, 25)
}
BurstTick() {
    global gBurst, gHidden
    if (!gHidden)
        AssertTop()
    gBurst--
    if (gBurst <= 0)
        SetTimer(BurstTick, 0)   ; Burst beenden
}

Refresh() {
    ; Desktop-Anzahl oder Namen koennten sich geaendert haben -> ggf. neu bauen
    global BTNS, gTheme, gBuilding, gSwitching, gCurrent, gSegDesk, gSegStart, gLogPaused
    LogIdleTick()                  ; Zeit-Log: Inaktivitaet erkennen (braucht keine GUI)
    if (gBuilding || gSwitching)   ; nicht mitten in Aufbau/Wechsel neu bauen (Geometrie-Race)
        return
    ; Abgleich mit dem tatsaechlich aktiven Desktop: Eine verpasste oder zu frueh beantwortete
    ; Wechsel-Meldung (etwa direkt nach dem Aufwachen) liess Leiste und Zeit-Log sonst auf dem
    ; alten Desktop stehen, bis zum naechsten Wechsel (Fall 30.10.2026, 7 min falsch gebucht).
    cur := GetCurrentDesktop()
    if (cur >= 0 && cur != gCurrent)
        UpdateHighlight()
    else if (cur >= 0 && CONF["TimeLog"] && !gLogPaused && gSegStart != "" && cur != gSegDesk)
        LogDesktop(cur)
    ; Windows-Theme gewechselt? -> Farbsatz neu anwenden und Leiste neu bauen
    if (ResolveTheme() != gTheme) {
        ApplyTheme()
        BuildBar()
        ApplyWindowHooks()
        UpdateHighlight()
        return
    }
    ; settings.ini von aussen geaendert (z.B. von einem KI-Agenten: Kuerzel,
    ; Farben, Ansicht)? -> live uebernehmen, kein Neustart noetig
    if (SettingsChanged()) {
        ApplyIniOverrides()
        InitLanguage()
        ApplyHotkeys()
        BuildTray()
        ApplyTheme()
        BuildBar()
        ApplyWindowHooks()
        UpdateHighlight()
        return
    }
    if (GetDesktopCount() != BTNS.Length) {
        SyncDesktopIds()
        BuildBar()
        ApplyWindowHooks()
    } else {
        ; Hat sich ein Name geaendert? -> KOMPLETT neu bauen, damit die Button-BREITEN
        ; zur neuen Textlaenge passen. Reines c.Text := ... laesst die Breite stehen
        ; -> lange Namen werden abgeschnitten und die Abstaende kollabieren.
        ; Verglichen wird die Quelle (Name/Kuerzel + Kompakt-Schalter), nicht der angezeigte
        ; Text: der ist bei Symbol-Tabs absichtlich leer und loeste sonst jede 1,2 s einen
        ; Neuaufbau aus (Leiste zuckte).
        nameChanged := false
        Critical                   ; Vergleich am Stueck: sonst baute ein dazwischen gewaehltes
        for item in BTNS {         ; Unterprojekt neu und der Rest verglich die alte Liste (zweiter Neuaufbau)
            if (item["src"] != TabSource(item["num"])) {
                nameChanged := true
                break
            }
        }
        Critical "Off"
        if (nameChanged) {
            SyncDesktopIds()       ; in Windows umbenannt? Farbe, Symbol, Kuerzel ziehen mit
            BuildBar()
            ApplyWindowHooks()
        }
    }
    UpdateHighlight()
}

; ------------------------------ Tastenkuerzel -------------------------------
; Direktsprung auf Desktop 1..10 per Zifferntaste. Registriert werden immer beide
; Reihen: die Zifferntasten oben und der Ziffernblock - dort zusaetzlich die
; Zweitbelegung, damit es auch ohne eingeschaltetes NumLock funktioniert.
; Zweitbelegung des Ziffernblocks (NumLock aus)
NumpadAlias(digit) {
    alias := Map("1", "NumpadEnd", "2", "NumpadDown", "3", "NumpadPgDn", "4", "NumpadLeft", "5", "NumpadClear"
               , "6", "NumpadRight", "7", "NumpadHome", "8", "NumpadUp", "9", "NumpadPgUp", "0", "NumpadIns")
    return alias.Has(digit) ? alias[digit] : ""
}

NumpadScan(digit) {
    ; Scancodes des Ziffernblocks. Ueber den Scancode gilt eine Taste unabhaengig
    ; davon, ob NumLock an ist - mit den Namen (Numpad2 vs. NumpadDown) muesste man
    ; beide Zustaende getrennt registrieren, was nicht zuverlaessig greift.
    sc := Map("1", "sc04F", "2", "sc050", "3", "sc051", "4", "sc04B", "5", "sc04C"
            , "6", "sc04D", "7", "sc047", "8", "sc048", "9", "sc049", "0", "sc052")
    return sc.Has(digit) ? sc[digit] : ""
}

ApplyHotkeys() {
    global gHotkeys
    for , key in gHotkeys
        try Hotkey(key, "Off")
    gHotkeys := []
    if (CONF["CallHotkey"] != "") {             ; Gespraech: unabhaengig von den Ziffern-Kuerzeln
        try {
            Hotkey(CONF["CallHotkey"], ToggleCallHere, "On")
            gHotkeys.Push(CONF["CallHotkey"])
        }
    }
    if (!CONF["Hotkeys"])
        return
    mk := CONF["HotkeyMod"]                 ; nicht "mod" nennen: das ist die eingebaute Funktion Mod()
    failed := 0
    Loop 10 {
        idx := A_Index - 1                      ; Desktop 1..10 -> Index 0..9
        digit := (A_Index = 10) ? "0" : String(A_Index)
        ; Zifferreihe, Ziffernblock per Scancode (gilt unabhaengig von NumLock) und
        ; zusaetzlich beide Namensvarianten - was zuerst greift, greift.
        for , key in [mk digit, mk NumpadScan(digit), mk "Numpad" digit, mk NumpadAlias(digit)] {
            if (key = mk)
                continue
            try {
                Hotkey(key, JumpToDesktop.Bind(idx), "On")
                gHotkeys.Push(key)
            } catch {
                failed++
            }
        }
    }
    ; Umschalt dazu: aktives Fenster auf diesen Desktop schicken (nur, wenn Umschalt
    ; nicht schon Teil des Grund-Kuerzels ist). Ruecktaste: zurueck zum letzten Desktop.
    if (!InStr(mk, "+")) {
        Loop 10 {
            digit := (A_Index = 10) ? "0" : String(A_Index)
            for , key in [mk "+" digit, mk "+" NumpadScan(digit)] {
                try {
                    Hotkey(key, MoveActiveTo.Bind(A_Index - 1), "On")
                    gHotkeys.Push(key)
                }
            }
        }
    }
    try {
        Hotkey(mk "Backspace", GoBack, "On")
        gHotkeys.Push(mk "Backspace")
    }
    if (failed && gHotkeys.Length = 0) {
        MsgBox(T("err.hotkeys"), "DeskTabs", 0x30)
        CONF["Hotkeys"] := 0
        IniSet("View", "Hotkeys", 0)
    }
}

; Einen Modifikator zu- oder abschalten. Mindestens einer muss bleiben, sonst
; wuerden die blossen Zifferntasten belegt.
ToggleHotkeyMod(sign, *) {
    cur := CONF["HotkeyMod"]
    einschalten := !CONF["Hotkeys"]         ; wer hier waehlt, will die Kuerzel auch nutzen
    neu := InStr(cur, sign) ? StrReplace(cur, sign) : cur sign
    ; in eine feste Reihenfolge bringen: Strg, Umschalt, Alt, Windows
    out := ""
    for , s in ["^", "+", "!", "#"]
        if (InStr(neu, s))
            out .= s
    if (out = "") {
        MsgBox(T("err.hotkey_mod"), "DeskTabs", 0x30)
        return
    }
    SetView("HotkeyMod", out)
    if (einschalten)
        SetView("Hotkeys", 1)
}

JumpToDesktop(idx, *) {
    global gSwitchSrc
    if (idx < GetDesktopCount()) {
        gSwitchSrc := "key"
        SwitchToDesktop(idx)
    }
}

; Lesbare Beschriftung eines Modifikators, z.B. "Strg + Windows + 1 … 0"
; "^#t" -> "Strg + Win + T"
CallHotkeyText() {
    k := CONF["CallHotkey"]
    RegExMatch(k, "^([\^+!#]*)(.+)$", &m)
    return StrReplace(HotkeyLabel(m[1]), " + 1 … 0", "") " + " StrUpper(m[2])
}
HotkeyLabel(mk) {
    parts := []
    if (InStr(mk, "^"))
        parts.Push(T("key.ctrl"))
    if (InStr(mk, "#"))
        parts.Push(T("key.win"))
    if (InStr(mk, "!"))
        parts.Push(T("key.alt"))
    if (InStr(mk, "+"))
        parts.Push(T("key.shift"))
    out := ""
    for , v in parts
        out .= (out = "" ? "" : " + ") v
    return out " + 1 … 0"
}

; ------------------------------- Tray ---------------------------------------
BuildTray() {
    A_TrayMenu.Delete()
    AddAppHeader(A_TrayMenu)
    FillSettingsMenu(A_TrayMenu)
    A_TrayMenu.Default := T("menu.about")     ; Doppelklick aufs Tray-Symbol = "Ueber DeskTabs"
    OwnerDrawAll(A_TrayMenu.Handle)
    ; kompiliert: die exe traegt das Icon bereits (Ahk2Exe-SetMainIcon)
    if (!A_IsCompiled && FileExist(AppIconPath()))
        TraySetIcon(AppIconPath(), 1)
    A_IconTip := "DeskTabs " APP_VERSION
}

ResetPos(*) {
    global MyGui, GUIW, GUIH
    hTray := DllCall("FindWindow", "Str", "Shell_TrayWnd", "Ptr", 0, "Ptr")
    tbX := 0, tbY := A_ScreenHeight - GUIH
    if (hTray) {
        rc := Buffer(16, 0)
        DllCall("GetWindowRect", "Ptr", hTray, "Ptr", rc)
        tbX := NumGet(rc, 0, "Int"), tbY := NumGet(rc, 4, "Int")
    }
    x := tbX + px(CONF["OffsetX"])
    y := tbY
    MyGui.Move(x, y)
    IniSet("Position", "X", x)
    IniSet("Position", "Y", y)
}

; ------------------------------- Utils --------------------------------------
Fmt(color) => Format("{:06X}", color)

; ---------------------- Einstellungen je Desktop-Name -----------------------
; Farbe, Kuerzel und Symbol haengen am NAMEN des Desktops, nicht an seiner Nummer.
; Wird ein Desktop geloescht, bleibt sein Eintrag in der settings.ini stehen und
; gilt wieder, sobald ein Desktop mit diesem Namen existiert - auch wenn der Name
; spaeter etwas anders geschrieben wird: Gross-/Kleinschreibung, Leer- und
; Sonderzeichen sowie Umlaut-Schreibweisen werden beim Vergleich ignoriert.
NormName(s) {
    s := StrLower(s)
    for from, to in Map("ä", "ae", "ö", "oe", "ü", "ue", "ß", "ss", "à", "a", "á", "a", "â", "a"
                      , "è", "e", "é", "e", "ê", "e", "í", "i", "ó", "o", "ô", "o", "ú", "u", "ç", "c")
        s := StrReplace(s, from, to)
    return RegExReplace(s, "[^a-z0-9]")        ; alles ausser Buchstaben und Ziffern faellt weg
}

; Abschnitt der settings.ini als Map (normalisierter Schluessel -> Wert),
; zwischengespeichert bis die Datei sich aendert
IniSectionMap(sec) {
    global gIniGen
    static cache := Map()
    stamp := ""
    ; Zeitstempel (fuer Aenderungen von aussen) plus Zaehler der eigenen Schreibzugriffe:
    ; der Zeitstempel ist nur sekundengenau, im selben Takt Geschriebenes lieferte sonst
    ; den alten Wert (z. B. Unterprojekt "(keins)" erschien erst ~1-2 s spaeter)
    try stamp := FileGetTime(CONF["IniPath"], "M")
    stamp .= "|" gIniGen
    if (cache.Has(sec) && cache[sec]["stamp"] = stamp)
        return cache[sec]["map"]
    m := Map()
    for key, val in ReadIniSection(sec) {
        m[NormName(key)] := val
        m["=" key] := val
    }
    cache[sec] := Map("stamp", stamp, "map", m)
    return m
}

; Abschnitt selbst aus der Datei lesen. IniRead geht ueber die Windows-INI-
; Schnittstelle und versteht kein UTF-8; Namen mit Umlauten kaemen dort verstuemmelt
; an. Deshalb: erst als UTF-8 lesen, sonst in der Systemcodierung.
; settings.ini muss UTF-16 (mit BOM) sein: nur dann schreibt Windows' IniWrite Umlaute als
; Unicode. In einer UTF-8- oder ANSI-Datei (etwa von Hand oder von einem KI-Agenten angelegt)
; schreibt es ANSI dazwischen, die Datei ist dann gemischt und "Baeckerei" wird zu "BÃ¤ckerei".
; Einmalig beim Start umwandeln; jede Zeile wird einzeln als UTF-8 oder ANSI erkannt, so
; wird auch eine schon gemischte Datei sauber. Vorher eine Sicherungskopie daneben legen.
NormalizeIniEncoding() {
    path := CONF["IniPath"]
    if !FileExist(path)
        return
    try {
        raw := FileRead(path, "RAW")
        if (raw.Size >= 2 && NumGet(raw, 0, "UChar") = 0xFF && NumGet(raw, 1, "UChar") = 0xFE)
            return                                     ; schon UTF-16 LE
        start := (raw.Size >= 3 && NumGet(raw, 0, "UChar") = 0xEF && NumGet(raw, 1, "UChar") = 0xBB
            && NumGet(raw, 2, "UChar") = 0xBF) ? 3 : 0   ; UTF-8-BOM ueberspringen
        txt := "", ls := start
        Loop raw.Size - start + 1 {
            i := start + A_Index - 1
            if (i < raw.Size && NumGet(raw, i, "UChar") != 0x0A)
                continue
            len := i - ls
            if (len > 0) {
                line := StrGet(raw.Ptr + ls, len, "UTF-8")
                if InStr(line, Chr(0xFFFD))
                    line := StrGet(raw.Ptr + ls, len, "CP1252")
                txt .= RTrim(line, "`r")
            }
            if (i < raw.Size)
                txt .= "`r`n"
            ls := i + 1
        }
        FileCopy(path, path ".vor-utf16.bak", true)
        f := FileOpen(path, "w", "UTF-16")
        f.Write(txt), f.Close()
        global gIniStamp := FileGetTime(path, "M")    ; eigene Aenderung, kein Live-Reload
    }
}

ReadIniText() {
    txt := ""
    try txt := FileRead(CONF["IniPath"], "UTF-8")
    if (txt = "" || InStr(txt, Chr(0xFFFD)))
        try txt := FileRead(CONF["IniPath"])
    return txt
}

; Map "Schluessel -> Wert" eines Abschnitts, Reihenfolge der Datei
ReadIniSection(sec) {
    out := Map()
    inSec := false
    Loop Parse, ReadIniText(), "`n", "`r" {
        line := Trim(A_LoopField)
        if (line = "" || SubStr(line, 1, 1) = ";")
            continue
        if (SubStr(line, 1, 1) = "[") {
            inSec := (Trim(line, "[]") = sec)
            continue
        }
        if (!inSec)
            continue
        eq := InStr(line, "=")
        if (eq > 1)
            out[Trim(SubStr(line, 1, eq - 1))] := Trim(SubStr(line, eq + 1))
    }
    return out
}

; Wert zu einem Desktop-Namen: erst genau, dann tolerant. "" = nichts hinterlegt.
; Ohne IniRead: das liest bei jedem Aufruf die ganze Datei ueber die Windows-Schnittstelle
; (beim Aufbau der Leiste rund hundertmal, das kostete ~0,1 s). Der Zwischenspeicher in
; IniSectionMap ist nach eigenen Schreibzugriffen sofort aktuell (gIniGen).
IniLookup(sec, name) {
    m := IniSectionMap(sec)
    if (m.Has("=" name))                         ; genaue Schreibweise zuerst
        return m["=" name]
    key := NormName(name)
    return m.Has(key) ? m[key] : ""
}

IniGet(sec, key, default) {
    val := IniRead(CONF["IniPath"], sec, key, "")
    return (val = "") ? default : val + 0
}
IniSet(sec, key, val) {
    global gIniStamp, gIniGen
    IniWrite(val, CONF["IniPath"], sec, key)
    gIniGen += 1
    try gIniStamp := FileGetTime(CONF["IniPath"], "M")   ; eigener Schreibzugriff, kein Live-Reload
}
; Eintrag entfernen, auch wenn er unter einer anderen Schreibweise steht
IniDelLoose(sec, name) {
    IniDel(sec, name)
    key := NormName(name)
    for k, v in ReadIniSection(sec)
        if (NormName(k) = key)
            IniDel(sec, k)
}

IniDel(sec, key) {
    global gIniStamp, gIniGen
    try IniDelete(CONF["IniPath"], sec, key)
    gIniGen += 1
    try gIniStamp := FileGetTime(CONF["IniPath"], "M")
}

OnExitCleanup(*) {
    global VDA, gWinEventHook, gWinEventCb, gDragHook, gDragCb, gGap
    try PaneIconsReset()
    if (IsObject(gGap))
        GapEnd(, false)                         ; laufende Luecke (Sperre, Pause ...) schreiben
    else
        LogClose()                              ; Zeit-Log: letztes Segment abschliessen
    if (CONF["TimeLog"])
        try DllCall("Wtsapi32\WTSUnRegisterSessionNotification", "Ptr", A_ScriptHwnd)
    if (gWinEventHook)
        DllCall("UnhookWinEvent", "Ptr", gWinEventHook)
    if (gWinEventCb)
        CallbackFree(gWinEventCb)
    if (gDragHook)
        DllCall("UnhookWinEvent", "Ptr", gDragHook)
    if (gDragCb)
        CallbackFree(gDragCb)
    if (VDA)
        DllCall("FreeLibrary", "Ptr", VDA)
}
OnExit(OnExitCleanup)
