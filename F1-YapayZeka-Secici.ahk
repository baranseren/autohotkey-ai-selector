#Requires AutoHotkey v2.0
#SingleInstance Force

; AutoHotkey Yapay Zekâ Seçici
; Copyright (c) 2026 Baran SEREN
; SPDX-License-Identifier: MIT

; Varsayılan F1 kısayoluna basıldığında seçili metni panoya kopyalar ve sabit HTTPS
; adreslerinden oluşan yapay zekâ seçicisini gösterir. Araç metni
; hiçbir servise otomatik yapıştırmaz veya göndermez.

g_selector := ""
g_selectorHotkey := ""
g_settingsIniPath := ""
InitializeApplication()

; InitializeApplication() — ayar dosyasını, dinamik kısayolu ve tepsi menüsünü hazırlar.
; Kullanım: InitializeApplication()
InitializeApplication() {
    global g_selectorHotkey, g_settingsIniPath
    settingsDirectoryOverride := Trim(EnvGet("AHK_AI_SELECTOR_DATA_DIR"))
    settingsDirectory := settingsDirectoryOverride != "" ? settingsDirectoryOverride : A_AppData "\AutoHotkeyAISelector"
    DirCreate settingsDirectory
    g_settingsIniPath := settingsDirectory "\F1_AIUsage.ini"
    configuredHotkey := Trim(IniRead(g_settingsIniPath, "Settings", "Hotkey", "F1"))
    if (configuredHotkey = "")
        configuredHotkey := "F1"
    try {
        Hotkey configuredHotkey, HandleSelectorHotkey, "On"
        g_selectorHotkey := configuredHotkey
    } catch {
        Hotkey "F1", HandleSelectorHotkey, "On"
        g_selectorHotkey := "F1"
        IniWrite "F1", g_settingsIniPath, "Settings", "Hotkey"
    }
    A_TrayMenu.Add()
    A_TrayMenu.Add("Kısayolu Değiştir...", ConfigureSelectorHotkey)
}

; HandleSelectorHotkey(*) — seçili metni kopyalar ve yapay zekâ seçicisini gösterir.
; Kullanım: Hotkey "F1", HandleSelectorHotkey
HandleSelectorHotkey(*) {
    global g_selectorHotkey
    Hotkey g_selectorHotkey, HandleSelectorHotkey, "Off"
    clipboardBackup := ClipboardAll()
    try {
        A_Clipboard := ""
        Send "^c"
        selection := ClipWait(0.6) ? A_Clipboard : ""
        if (selection = "")
            A_Clipboard := clipboardBackup
        ShowAiSelector(selection)
    } finally {
        Hotkey g_selectorHotkey, HandleSelectorHotkey, "On"
    }
}

; ConfigureSelectorHotkey(*) — tepsi menüsünden yeni AutoHotkey kısayolunu kaydeder.
; Kullanım: ConfigureSelectorHotkey()
ConfigureSelectorHotkey(*) {
    global g_selectorHotkey, g_settingsIniPath
    prompt := "Yeni kısayolu AutoHotkey v2 biçiminde yazın.`n`nÖrnekler: F2, ^!A (Ctrl+Alt+A), #Q (Win+Q)"
    result := InputBox(prompt, "Yapay Zekâ Seçici Kısayolu", "w480 h180", g_selectorHotkey)
    if (result.Result != "OK")
        return
    newHotkey := Trim(result.Value)
    if (newHotkey = "" || newHotkey = g_selectorHotkey)
        return
    try {
        Hotkey newHotkey, HandleSelectorHotkey, "On"
    } catch as caughtError {
        MsgBox "Kısayol geçersiz veya kullanılamıyor.`n`n" caughtError.Message, "Kısayol Değiştirilemedi", "Iconx"
        return
    }
    oldHotkey := g_selectorHotkey
    Hotkey oldHotkey, HandleSelectorHotkey, "Off"
    g_selectorHotkey := newHotkey
    IniWrite newHotkey, g_settingsIniPath, "Settings", "Hotkey"
    MsgBox "Yeni kısayol kaydedildi: " newHotkey, "Kısayol Değiştirildi", "Iconi"
}

; ShowAiSelector(selection) — servis kartlarını oluşturur ve pencereyi gösterir.
; Kullanım: ShowAiSelector("özetle: ...")
ShowAiSelector(selection) {
    global g_selector, g_settingsIniPath
    if (IsSet(g_selector) && g_selector != "")
        CloseSelector()

    iniPath := g_settingsIniPath
    services := [
        Map("name","Gemini",     "key","Gemini",     "url","https://gemini.google.com/app", "color","4285F4", "badge","G"),
        Map("name","ChatGPT",    "key","ChatGPT",    "url","https://chatgpt.com/",          "color","10A37F", "badge","C"),
        Map("name","Claude",     "key","Claude",     "url","https://claude.ai/new",         "color","D97757", "badge","C"),
        Map("name","Grok",       "key","Grok",       "url","https://grok.com/",             "color","1D1D1F", "badge","G"),
        Map("name","Kimi",       "key","Kimi",       "url","https://www.kimi.com/",         "color","2757F5", "badge","K"),
        Map("name","Meta AI",    "key","MetaAI",     "url","https://www.meta.ai/",          "color","0668E1", "badge","M"),
        Map("name","Qwen",       "key","Qwen",       "url","https://chat.qwen.ai/",         "color","4D53E8", "badge","Q"),
        Map("name","Z.ai",       "key","Zai",        "url","https://z.ai/chat/",            "color","1A1A1A", "badge","Z"),
        Map("name","DeepSeek",   "key","DeepSeek",   "url","https://chat.deepseek.com/",    "color","4D6BFE", "badge","D"),
        Map("name","Mistral",    "key","Mistral",    "url","https://chat.mistral.ai/",      "color","FF7000", "badge","M"),
        Map("name","Perplexity", "key","Perplexity", "url","https://www.perplexity.ai/",    "color","20808D", "badge","P"),
        Map("name","Sakana Chat","key","SakanaChat", "url","https://chat.sakana.ai/",       "color","E10600", "badge","S"),
        Map("name","Cursor",     "key","Cursor",     "url","https://cursor.com/agents",      "color","1B1A18", "badge","C"),
        Map("name","Microsoft Copilot", "key","MicrosoftCopilot", "url","https://copilot.microsoft.com/", "color","0078D4", "badge","M")
    ]
    for service in services
        service["count"] := ReadUsageCount(iniPath, service["key"])
    SortByUsage(services)

    lastSelected := IniRead(iniPath, "State", "LastSelected", "")
    selectedIndex := 1
    for index, service in services
        if (service["key"] = lastSelected)
            selectedIndex := index

    selectorGui := Gui("+AlwaysOnTop -MinimizeBox +ToolWindow", "Hangi yapay zekâya sorayım?")
    selectorGui.BackColor := "FFFFFF"
    selectorGui.MarginX := 14, selectorGui.MarginY := 14
    selectorGui.SetFont("s9", "Segoe UI")
    previewText := Trim(selection, " `t`r`n") = ""
        ? "Metin seçili değil — servis boş açılır"
        : Chr(0x201C) ShortenText(selection, 72) Chr(0x201D) "  →  panoya kopyalandı; sitede Ctrl+V ile yapıştır"
    selectorGui.Add("Text", "w636 cGray", previewText)

    selectorGui.SetFont("s13 Bold", "Segoe UI")
    cards := []
    for index, service in services {
        column := Mod(index - 1, 4), row := (index - 1) // 4
        x := 14 + column * 160
        badgeY := 44 + row * 112
        cardY := badgeY + 44
        badgeControl := selectorGui.Add("Text", "x" (x + 55) " y" badgeY " w40 h40 Center +0x200 Background" service["color"] " cWhite", service["badge"])
        badgeControl.SetFont("s13 Bold")
        badgeControl.OnEvent("Click", CreateCardClickHandler(index))
        countControl := selectorGui.Add("Text", "x" (x + 106) " y" badgeY " w44 h16 Right cGray", String(service["count"]))
        countControl.SetFont("s8 Norm")
        countControl.OnEvent("Click", CreateCardClickHandler(index))
        cardControl := selectorGui.Add("Text", "x" x " y" cardY " w150 h52 Center +0x200 Background" service["color"] " cWhite", GetCardText(index, service["name"], false))
        if (service["key"] = "MicrosoftCopilot")
            cardControl.SetFont("s11 Bold")
        cardControl.OnEvent("Click", CreateCardClickHandler(index))
        cards.Push(cardControl)
    }

    rowCount := Ceil(services.Length / 4)
    hintY := 44 + (rowCount - 1) * 112 + 106
    hintControl := selectorGui.Add("Text", "x14 y" hintY " w636 cGray", "1-9, 0: seç   ·   ← →: gezin   ·   Enter: aç   ·   Esc: kapat   ·   sıra = kullanım sıklığı")
    hintControl.SetFont("s8")

    g_selector := {gui: selectorGui, services: services, selectedIndex: selectedIndex, cards: cards, iniPath: iniPath}
    selectorGui.OnEvent("Escape", (*) => CloseSelector())
    selectorGui.OnEvent("Close", (*) => CloseSelector())
    CenterSelector(selectorGui)
    UpdateHighlight()
}

; ReadUsageCount(iniPath, key) — bozuk veya taşmış sayaç değerini güvenli biçimde sıfırlar.
; Kullanım: ReadUsageCount("ayar.ini", "ChatGPT")
ReadUsageCount(iniPath, key) {
    rawValue := Trim(IniRead(iniPath, "Usage", key, "0"))
    return RegExMatch(rawValue, "^\d{1,9}$") ? Integer(rawValue) : 0
}

; CenterSelector(selectorGui) — pencereyi imlecin bulunduğu monitörün çalışma alanında ortalar.
; Kullanım: CenterSelector(selectorGui)
CenterSelector(selectorGui) {
    selectorGui.Show("AutoSize Hide")
    selectorGui.GetPos(,, &width, &height)
    CoordMode "Mouse", "Screen"
    MouseGetPos &mouseX, &mouseY
    monitorNumber := 0
    Loop MonitorGetCount() {
        MonitorGet A_Index, &left, &top, &right, &bottom
        if (mouseX >= left && mouseX < right && mouseY >= top && mouseY < bottom)
            monitorNumber := A_Index
    }
    if (monitorNumber = 0)
        monitorNumber := MonitorGetPrimary()
    MonitorGetWorkArea monitorNumber, &left, &top, &right, &bottom
    selectorGui.Show("x" (left + (right - left - width) // 2) " y" (top + (bottom - top - height) // 2))
}

; SortByUsage(items) — sayaç azalan, eşitlikte tanım sırası korunacak biçimde sıralar.
; Kullanım: SortByUsage(services)
SortByUsage(items) {
    index := 2
    while (index <= items.Length) {
        compareIndex := index
        while (compareIndex > 1 && items[compareIndex - 1]["count"] < items[compareIndex]["count"]) {
            temporaryItem := items[compareIndex - 1], items[compareIndex - 1] := items[compareIndex], items[compareIndex] := temporaryItem
            compareIndex--
        }
        index++
    }
    return items
}

; GetKeyLabel(index) — ilk on kartın klavye etiketini döndürür.
; Kullanım: GetKeyLabel(10) → "0"
GetKeyLabel(index) {
    return index < 10 ? String(index) : (index = 10 ? "0" : "")
}

; GetCardText(index, name, highlighted) — kartta gösterilecek etiketi üretir.
; Kullanım: GetCardText(1, "Gemini", true)
GetCardText(index, name, highlighted) {
    keyLabel := GetKeyLabel(index)
    return (highlighted ? Chr(0x25B6) " " : "") (keyLabel != "" ? keyLabel " · " : "") name
}

; CreateCardClickHandler(index) — kartın tıklama işleyicisini oluşturur.
; Kullanım: cardControl.OnEvent("Click", CreateCardClickHandler(1))
CreateCardClickHandler(index) {
    return (*) => LaunchSelectedService(index)
}

; LaunchSelectedService(index) — seçilen servisi varsayılan tarayıcıda açar.
; Kullanım: LaunchSelectedService(1)
LaunchSelectedService(index) {
    global g_selector
    if (!IsSet(g_selector) || g_selector = "" || index < 1 || index > g_selector.services.Length)
        return
    service := g_selector.services[index], iniPath := g_selector.iniPath
    CloseSelector()
    newCount := Min(service["count"] + 1, 999999999)
    try IniWrite newCount, iniPath, "Usage", service["key"]
    try IniWrite service["key"], iniPath, "State", "LastSelected"
    Run(service["url"])
}

; CloseSelector() — açık seçici penceresini kapatır.
; Kullanım: CloseSelector()
CloseSelector() {
    global g_selector
    if (!IsSet(g_selector) || g_selector = "")
        return
    try g_selector.gui.Destroy()
    g_selector := ""
}

; UpdateHighlight() — klavyeyle seçilen kartı ok işaretiyle vurgular.
; Kullanım: UpdateHighlight()
UpdateHighlight() {
    global g_selector
    if (!IsSet(g_selector) || g_selector = "")
        return
    for index, cardControl in g_selector.cards
        cardControl.Text := GetCardText(index, g_selector.services[index]["name"], index = g_selector.selectedIndex)
}

; ShortenText(text, maxLength) — çok satırlı metni tek satıra indirger ve kırpar.
; Kullanım: ShortenText("uzun`nmetin", 90)
ShortenText(text, maxLength) {
    text := Trim(RegExReplace(text, "\s+", " "))
    return StrLen(text) > maxLength ? SubStr(text, 1, maxLength) Chr(0x2026) : text
}

#HotIf IsSet(g_selector) && (g_selector != "") && WinActive("ahk_id " g_selector.gui.Hwnd)
1::LaunchSelectedService(1)
2::LaunchSelectedService(2)
3::LaunchSelectedService(3)
4::LaunchSelectedService(4)
5::LaunchSelectedService(5)
6::LaunchSelectedService(6)
7::LaunchSelectedService(7)
8::LaunchSelectedService(8)
9::LaunchSelectedService(9)
0::LaunchSelectedService(10)
Left:: {
    global g_selector
    totalCount := g_selector.services.Length
    g_selector.selectedIndex := Mod(g_selector.selectedIndex - 2 + totalCount, totalCount) + 1
    UpdateHighlight()
}
Right:: {
    global g_selector
    totalCount := g_selector.services.Length
    g_selector.selectedIndex := Mod(g_selector.selectedIndex, totalCount) + 1
    UpdateHighlight()
}
Enter:: {
    global g_selector
    LaunchSelectedService(g_selector.selectedIndex)
}
#HotIf
