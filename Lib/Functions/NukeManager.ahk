#Requires AutoHotkey v2.0

global alreadyNuked := false
global nukeTimerActive := false
global nukePaused := false
global nukeScheduledTime := 0

CheckForWave50() {
    if (ok := FindText(&X, &Y, 259, 35, 294, 52, 0.10, 0.10, Wave50)) {
        return true
    }
    return false
}

CheckForWave20() {
    if (ok := FindText(&X, &Y, 259, 35, 294, 52, 0.10, 0.10, Wave20)) {
        return true
    }
    return false
}

CheckIfShouldNuke() {
    global nukeCoords, stageStartTime, nukeTimerActive

    if (!NukeUnitSlotEnabled.Value)
        return false

    nukeDelay := GetNukeDelay()

    ; --- Handle "Nuke at Specific Wave" Option ---
    if (NukeAtSpecificWave.Value)
        return HandleSpecificWaveNuke(nukeDelay)

    ; --- Fallback: Time-Based Nuke ---
    return true
}

HandleSpecificWaveNuke(nukeDelay) {
    wave := NukeWave.Text

    switch wave {
        case "50":
            if (!CheckForWave50())
                return false
            AddToLog("Found Wave 50, preparing to nuke after " nukeDelay / 1000 " seconds...")
            return true

        case "20":
            if (!CheckForWave20())
                return false
            AddToLog("Found Wave 20, preparing to nuke after " nukeDelay / 1000 " seconds...")
            return true

        default:
            AddToLog("Nuke at specific wave is set to unsupported wave: " wave)
            return false
    }
}

GetNukeDelay() {
    ms := NukeDelay.Value
    return Round(ms * 1000)
}

Nuke() {
    FixClick(UnitAbilityPoints()[NukeUnitSlot.Value].x, UnitAbilityPoints()[NukeUnitSlot.Value].y)
    AddToLog("Nuking...")
}

HandleNuke() {
    global nukeTimerActive, nukeScheduledTime

    if (nukeTimerActive) {
        nukeScheduledTime := A_TickCount + GetNukeDelay()
        return
    }

    if CheckIfShouldNuke() {
        nukeScheduledTime := A_TickCount + GetNukeDelay()
        nukeTimerActive := true
        SetTimer(Nuke, (NukeAtSpecificWave.Value ? -GetNukeDelay() : GetNukeDelay()))
        AddToLog("Nuke scheduled (in " GetNukeDelay() / 1000 " seconds)")
    }
}

ClearNuke() {
    global alreadyNuked, nukeTimerActive
    alreadyNuked := false
    nukeTimerActive := false
    SetTimer(Nuke, 0)
}

GetRemainingNukeTime() {
    global nukeScheduledTime
    remaining := nukeScheduledTime - A_TickCount
    return (remaining > 0) ? remaining : 0
}

PauseNuke() {
    global nukeTimerActive, nukePaused, nukeResumeDelay

    if nukeTimerActive {
        SetTimer(Nuke, 0)
        nukeTimerActive := false
        nukePaused := true
        nukeResumeDelay := GetRemainingNukeTime()
        AddToLog("Nuke check paused with " Round(nukeResumeDelay / 1000, 1) " seconds remaining.")
    }
}

ResumeNuke() {
    global nukePaused, nukeTimerActive, nukeResumeDelay

    if nukePaused {
        SetTimer(Nuke, (NukeAtSpecificWave.Value ? -nukeResumeDelay : nukeResumeDelay))
        nukePaused := false
        nukeTimerActive := true
        AddToLog("Nuke check resumed, will check in " Round(nukeResumeDelay / 1000, 1) " seconds.")
    }
}