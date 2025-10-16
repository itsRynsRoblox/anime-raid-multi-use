#Requires AutoHotkey v2.0

StartStoryMode() {
    
    ; Get current map and act
    currentStoryMap := StoryDropdown.Text
    currentStoryAct := StoryActDropdown.Text
        
    ; Execute the movement pattern
    AddToLog("Moving to position for " currentStoryMap)
    StoryMovement()
    
    ; Start stage
    while !(ok := isMenuOpen("Story")) {
        StoryMovement()
    }

    AddToLog("Starting " currentStoryMap " - " currentStoryAct)
    StartStory(currentStoryMap, currentStoryAct)

    SelectDifficulty(StoryDifficulty.Text)

    ; Handle play mode selection
    PlayHere()
    RestartStage()
}

StartStory(map, act) {
    return StartContent(map, act, GetStoryMap, GetStoryAct, { x: 245, y: 270 }, { x: 455, y: 270 })
}

StoryMovement() {
    OpenTeleportMenu()
    TeleportTo("Story")
    Sleep(500)
    WalkToStoryRoom()
    Sleep (1000)
}

/*
GetStoryMap(map) {
    switch map {
        case "Leveling Path": return {x: 190, y: 225, scrolls: 0}
        case "Snow Village": return {x: 190, y: 265, scrolls: 0}
        case "Infinite Castle": return {x: 190, y: 305, scrolls: 0}
        case "Jujutsu School": return {x: 190, y: 345, scrolls: 0}
    }
}

GetStoryAct(map) {
    switch map {
        case "Act 1": return { x: 445, y: 220, scrolls: 0 }
        case "Act 2": return { x: 445 + 30, y: 220, scrolls: 0 }
        case "Act 3": return { x: 445 + 60, y: 220, scrolls: 0 }
        case "Act 4": return { x: 445 + 90, y: 220, scrolls: 0 }
        case "Act 5": return { x: 445 + 120, y: 220, scrolls: 0 }
        case "Act 6": return { x: 445 + 150, y: 220, scrolls: 0 }
        case "Act 7": return { x: 445 + 180, y: 220, scrolls: 0 }

        case "Act 8": return { x: 515, y: 220, scrolls: 1 }
        case "Act 9": return { x: 515 + 30, y: 220, scrolls: 1 }
        case "Act 10": return { x: 515 + 60, y: 220, scrolls: 1 }
        case "Act 11": return { x: 515 + 90, y: 220, scrolls: 1 }

        case "Act 12": return { x: 530, y: 220, scrolls: 2 }
        case "Act 13": return { x: 530 + 30, y: 220, scrolls: 2 }
        case "Act 14": return { x: 530 + 60, y: 220, scrolls: 2 }
        case "Act 15": return { x: 530 + 90, y: 220, scrolls: 2 }

    }
}
*/

GetStoryMap(map) {
    switch map {
        case "Leveling Path": return { x: 190, y: 270, scrolls: 0 }
        case "Snow Village": return { x: 190, y: 310, scrolls: 0 }
        case "Infinite Castle": return { x: 190, y: 350, scrolls: 0 }
        case "Jujutsu School": return { x: 190, y: 390, scrolls: 0 }
    }
}

GetStoryAct(map) {
    switch map {
        case "Act 1": return { x: 445, y: 270, scrolls: 0 }
        case "Act 2": return { x: 445 + 30, y: 270, scrolls: 0 }
        case "Act 3": return { x: 445 + 60, y: 270, scrolls: 0 }
        case "Act 4": return { x: 445 + 90, y: 270, scrolls: 0 }
        case "Act 5": return { x: 445 + 120, y: 270, scrolls: 0 }
        case "Act 6": return { x: 445 + 150, y: 270, scrolls: 0 }
        case "Act 7": return { x: 445 + 180, y: 270, scrolls: 0 }

        case "Act 8": return { x: 515, y: 270, scrolls: 1 }
        case "Act 9": return { x: 515 + 30, y: 270, scrolls: 1 }
        case "Act 10": return { x: 515 + 60, y: 270, scrolls: 1 }
        case "Act 11": return { x: 515 + 90, y: 270, scrolls: 1 }

        case "Act 12": return { x: 530, y: 270, scrolls: 2 }
        case "Act 13": return { x: 530 + 30, y: 270, scrolls: 2 }
        case "Act 14": return { x: 530 + 60, y: 270, scrolls: 2 }
        case "Act 15": return { x: 530 + 90, y: 270, scrolls: 2 }
    }
}

SelectDifficulty(name := "") {
    switch name {
        case "Normal":
            FixClick(335, 270)
        case "Hard":
            FixClick(335 + 30, 270)
        case "Infinite":
            FixClick(335 + 60, 270)
    }
    Sleep(1000)
}

WalkToStoryRoom() {
    SendInput("{w down}")
    Sleep(1800)
    SendInput("{w up}")
    KeyWait "w"
    SendInput("{d down}")
    Sleep(800)
    SendInput("{d up}")
    KeyWait "d"
}