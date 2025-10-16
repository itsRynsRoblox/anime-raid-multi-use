#Requires AutoHotkey v2.0

UseAbiliyIfReady(slotNum) {
    if (!AutoAbilityBox.Value) {
        return
    }

    if (ShouldUseAbility(slotNum)) {
        Reconnect()
        FixClick(UnitAbilityPoints()[slotNum].x, UnitAbilityPoints()[slotNum].y)
        Sleep(GetAutoAbilityTimer())
    }
}

ShouldUseAbility(slotNum) {
    if (NukeUnitSlotEnabled.Value && slotNum = NukeUnitSlot.Value) {
        return false
    }
    return true
}

UseAbilities() {
    enabledSlots := []

    for slotNum in GetAbilityPriority() {
        enabledVar := "enabled" slotNum
        enabled := %enabledVar%
        if (enabled.Value) {
            enabledSlots.Push(slotNum)
        }
    }

    if (enabledSlots.Length = 0) {
        AddToLog("No units enabled - monitoring stage")
        return
    }

    if (!AutoAbilityBox.Value) {
        AddToLog("Auto ability disabled - monitoring stage")
        return
    }

    while (enabledSlots.Length > 0) {
        if (CheckForXp()) {
            AddToLog("[Info] XP found - monitoring stage")
            return
        }
        ; Loop through each enabled slot and attempt to use abilities
        for _, slotNum in enabledSlots {
            if (CheckForXp()) {
                return
            }
            UseAbiliyIfReady(slotNum)
        }
        Reconnect()
    }
}

GetAbilityPriority() {
    placements := []

    loop 6 {
        slotNum := A_Index
        order := "priority" slotNum
        order := %order%
        order := Integer(order.Text)
        placements.Push({ slot: slotNum, order: order })
    }

    for i, _ in placements {
        j := i
        while (j > 1 && placements[j].order < placements[j - 1].order) {
            temp := placements[j]
            placements[j] := placements[j - 1]
            placements[j - 1] := temp
            j--
        }
    }

    orderedSlots := []
    for item in placements
        orderedSlots.Push(item.slot)

    return orderedSlots
}

UnitAbilityPoints() {
    spacing := 60
    baseX := 245
    baseY := 585

    return Map(
        1, { x: baseX, y: baseY },
        2, { x: baseX + spacing, y: baseY },
        3, { x: baseX + (2 * spacing), y: baseY },
        4, { x: baseX + (3 * spacing), y: baseY },
        5, { x: baseX + (4 * spacing), y: baseY },
        6, { x: baseX + (5 * spacing), y: baseY }
    )
}
