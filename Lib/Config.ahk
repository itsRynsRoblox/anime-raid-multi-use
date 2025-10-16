#Include %A_ScriptDir%\Lib\GUI.ahk

SaveKeybindSettings(*) {
    AddToLog("Saving Keybind Configuration")
    
    if FileExist("Settings\Keybinds.txt")
        FileDelete("Settings\Keybinds.txt")
        
    FileAppend(Format("F1={}`nF2={}`nF3={}`nF4={}", F1Box.Value, F2Box.Value, F3Box.Value, F4Box.Value), "Settings\Keybinds.txt", "UTF-8")
    
    ; Update globals
    global F1Key := F1Box.Value
    global F2Key := F2Box.Value
    global F3Key := F3Box.Value
    global F4Key := F4Box.Value
    
    ; Update hotkeys
    Hotkey(F1Key, (*) => moveRobloxWindow())
    Hotkey(F2Key, (*) => StartMacro())
    Hotkey(F3Key, (*) => Reload())
    Hotkey(F4Key, (*) => TogglePause())
}

LoadKeybindSettings() {
    if FileExist("Settings\Keybinds.txt") {
        fileContent := FileRead("Settings\Keybinds.txt", "UTF-8")
        Loop Parse, fileContent, "`n" {
            parts := StrSplit(A_LoopField, "=")
            if (parts[1] = "F1")
                global F1Key := parts[2]
            else if (parts[1] = "F2")
                global F2Key := parts[2]
            else if (parts[1] = "F3")
                global F3Key := parts[2]
            else if (parts[1] = "F4")
                global F4Key := parts[2]
        }
    }
}

SaveSettingsForMode(*) {
    try {
        ; Create the Settings directory if it doesn't exist
        settingsDir := A_ScriptDir "\Settings\Modes"
        if !DirExist(settingsDir)
            DirCreate(settingsDir)

        ; Use ModeDropdown.Text to determine the filename

        if (!ModeConfigurations.Value) {
            gameMode := "Default"
        } else {
            gameMode := ModeDropdown.Text
        }

        if !gameMode {
            gameMode := "Default"
        }

        ; Sanitize the game mode name to avoid illegal filename characters
        settingsFile := settingsDir "\" gameMode "_Configuration.txt"

        ; Delete the existing file for this mode (optional)
        if FileExist(settingsFile)
            FileDelete(settingsFile)

        ; Start building the content
        content := "[Unit Settings]"

        for settingType in ["Enabled", "Priority"] {
            loop 6 {
                index := A_Index
                setting := %settingType%%index%
                value := setting.Value
                content .= "`n" settingType index "=" value
            }
        }

        content .= "`n`n[Auto Ability Settings]"
        content .= "`nAutoAbility=" AutoAbilityBox.Value
        content .= "`nAutoAbilityTimer=" AutoAbilityTimer.Text

        content .= "`n`n[Upgrade Settings]"

        content .= "`n`n[Unit Settings]"
        content .= "`nNuke Enabled=" NukeUnitSlotEnabled.Value
        content .= "`nNuke Slot=" NukeUnitSlot.Value
        content .= "`nNuke At Specific Wave=" NukeAtSpecificWave.Value
        content .= "`nNuke Wave=" NukeWave.Value
        content .= "`nNuke Delay=" NukeDelay.Value

        FileAppend(content, settingsFile)
        SaveUniversalSettings()
        AddToLog("✅ Saved settings for mode: " gameMode)
    }
}

LoadUnitSettingsByMode() {
    global UnitConfigMap

    InitSettings()

    local mode := ModeDropdown.Text
    if !mode
        mode := "Default"

    ; Sanitize mode for filename safety
    safeMode := RegExReplace(mode, '[\\/:*?"<>|]', "_")
    settingsFile := A_ScriptDir "\Settings\Modes\" safeMode "_Configuration.txt"

    if !FileExist(settingsFile) {
        AddToLog("⚠️ No configuration found for mode: " mode)
        SaveSettingsForMode()  ; Save default settings if missing
        return
    }

    content := FileRead(settingsFile)
    lines := StrSplit(content, "`n")

    for line in lines {
        line := Trim(line)
        if line = "" || InStr(line, "[")
            continue

        parts := StrSplit(line, "=")
        if (parts.Length < 2)
            continue

        key := Trim(parts[1])
        value := Trim(parts[2])

        if UnitConfigMap.Has(key) {
            ctrl := UnitConfigMap[key].control
            prop := UnitConfigMap[key].prop
            try ctrl.%prop% := value
        }
    }
    InitControlGroups()
    LoadUniversalSettings()
    AddToLog("✅ Settings successfully loaded for mode: " mode)
}

LoadUniversalSettings() {
    universalFile := A_ScriptDir "\Settings\Modes\Universal_Configuration.txt"
    if !FileExist(universalFile) {
        AddToLog("⚠️ No universal settings found.")
        return
    }

    content := FileRead(universalFile)
    lines := StrSplit(content, "`n")

    for line in lines {
        line := Trim(line)
        if line = "" || InStr(line, "[")
            continue

        parts := StrSplit(line, "=")

        key := parts[1], value := parts[2]

        switch key {
            case "Return To Lobby": ReturnLobbyBox.Value := value
            case "Next Level": NextLevelBox.Value := value
            case "Using Mode Configurations": ModeConfigurations.Value := value
            case "Webhook Enabled": WebhookEnabled.Value := value
            case "Webhook URL": WebhookURLBox.Text := value
            case "Webhook Logs Enabled": WebhookLogsEnabled.Value := value
            case "Private Server Enabled": PrivateServerEnabled.Value := value
            case "Private Server URL": PrivateServerURLBox.Text := value
            case "Profile": ConfigurationProfile.Value := value
            case "Ability Priority": AbilityPriority.Value := value
            case "Auto Next": AutoNext.Value := value
            case "Auto Replay": AutoRetry.Value := value
            case "Story Difficulty": StoryDifficulty.Value := value
        }
    }
}


SaveUniversalSettings() {
    try {
        universalFile := A_ScriptDir "\Settings\Modes\Universal_Configuration.txt"
        if FileExist(universalFile)
            FileDelete(universalFile)

        content .= "[Universal Settings]"
        content .= "`nNext Level=" NextLevelBox.Value
        content .= "`nReturn To Lobby=" ReturnLobbyBox.Value
        content .= "`nUsing Mode Configurations=" ModeConfigurations.Value

        content .= "`n`n[Webhook Settings]"
        content .= "`nWebhook Enabled=" WebhookEnabled.Value
        content .= "`nWebhook URL=" WebhookURLBox.Text
        content .= "`nWebhook Logs Enabled=" WebhookLogsEnabled.Value

        content .= "`n`n[Private Server Settings]"
        content .= "`nPrivate Server Enabled=" PrivateServerEnabled.Value
        content .= "`nPrivate Server URL=" PrivateServerURLBox.Text

        content .= "`n`n[Story Settings]"
        content .= "`nStory Difficulty=" StoryDifficulty.Value

        content .= "`n`n[Ability Configuration]"
        content .= "`nProfile=" ConfigurationProfile.Value
        content .= "`nAbility Priority=" AbilityPriority.Value

        content .= "`n`n[Auto Settings]"
        content .= "`nAuto Next=" AutoNext.Value
        content .= "`nAuto Replay=" AutoRetry.Value

        FileAppend(content, universalFile)
    }
}


ImportSettingsFromFile() {
    global MainUI, UnitConfigMap

    ; Temporarily disable AlwaysOnTop for file dialog
    MainUI.Opt("-AlwaysOnTop")
    Sleep(100)

    file := FileSelect(3, , "Select a configuration file to import", "Text Documents (*.txt)")
    MainUI.Opt("+AlwaysOnTop")

    if !file
        return

    content := FileRead(file)
    lines := StrSplit(content, "`n")

    for line in lines {
        line := Trim(line)
        if (line = "" || InStr(line, "["))
            continue

        parts := StrSplit(line, "=")
        if parts.Length < 2
            continue

        key := Trim(parts[1])
        value := Trim(parts[2])

        if UnitConfigMap.Has(key) {
            ctrl := UnitConfigMap[key].control
            prop := UnitConfigMap[key].prop
            try ctrl.%prop% := value
        }
    }

    ; Finalize
    AddToLog("📥 Imported settings from external file!")
}

ExportUnitConfig() {
    global UnitConfigMap

    ; Set export directory and default file name
    exportDir := A_ScriptDir "\Settings\Export"
    if !DirExist(exportDir)
        DirCreate(exportDir)

    file := exportDir "\Exported_Config.txt"
    configData := ""

    ; Export all mapped settings
    for key, obj in UnitConfigMap {
        ctrl := obj.control
        prop := obj.prop
        try configData .= key "=" ctrl.%prop% "`n"
    }

    ; Save to file
    try {
        if FileExist(file)
            FileDelete(file)
        FileAppend(configData, file)
        AddToLog("✅ Unit configuration exported to Export\Exported_Config.txt")
    } catch {
        AddToLog("❌ Failed to export unit config.")
    }
}


InitSettings() {
    loop 6 {
        i := A_Index
        UnitConfigMap["Enabled" i] := { control: enabled%i%, prop: "Value" }
        UnitConfigMap["Priority" i] := { control: priority%i%, prop: "Text" }
    }

    ; Other controls
    UnitConfigMap["AutoAbility"] := { control: AutoAbilityBox, prop: "Value" }
    UnitConfigMap["AutoAbilityTimer"] := { control: AutoAbilityTimer, prop: "Text" }

    UnitConfigMap["Nuke Enabled"] := { control: NukeUnitSlotEnabled, prop: "Value" }
    UnitConfigMap["Nuke Slot"] := { control: NukeUnitSlot, prop: "Value" }
    UnitConfigMap["Nuke At Specific Wave"] := { control: NukeAtSpecificWave, prop: "Value" }
    UnitConfigMap["Nuke Wave"] := { control: NukeWave, prop: "Value" }
    UnitConfigMap["Nuke Delay"] := { control: NukeDelay, prop: "Value" }
}