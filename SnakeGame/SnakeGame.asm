; Snake body stored in two coordinate arrays, head at index zero.
; Timer messages advance the snake without blocking keyboard input.
; Random food is checked against every occupied snake cell.
; GDI double buffering uses a 1280 x 720 logical drawing surface.
; Collision handling preserves score while resetting the snake.

; ======================================================================
; Libraries and includes
; ======================================================================

INCLUDE Irvine32.inc
option casemap:none
INCLUDELIB winmm.lib
IFNDEF PlaySoundA
    PlaySoundA PROTO STDCALL :DWORD, :DWORD, :DWORD
ENDIF

INCLUDELIB msimg32.lib
INCLUDELIB gdi32.lib
INCLUDELIB user32.lib
INCLUDELIB kernel32.lib

; ======================================================================
; Windows API declarations
; ======================================================================

GetModuleHandleA PROTO STDCALL :DWORD
RegisterClassExA PROTO STDCALL :DWORD
CreateWindowExA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
DefWindowProcA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD
ShowWindow PROTO STDCALL :DWORD, :DWORD
UpdateWindow PROTO STDCALL :DWORD
GetMessageA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD
TranslateMessage PROTO STDCALL :DWORD
DispatchMessageA PROTO STDCALL :DWORD
PostQuitMessage PROTO STDCALL :DWORD
LoadImageA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
LoadCursorA PROTO STDCALL :DWORD, :DWORD
BeginPaint PROTO STDCALL :DWORD, :DWORD
EndPaint PROTO STDCALL :DWORD, :DWORD
CreateCompatibleDC PROTO STDCALL :DWORD
CreateCompatibleBitmap PROTO STDCALL :DWORD, :DWORD, :DWORD
SelectObject PROTO STDCALL :DWORD, :DWORD
DeleteObject PROTO STDCALL :DWORD
DeleteDC PROTO STDCALL :DWORD
GetClientRect PROTO STDCALL :DWORD, :DWORD
InvalidateRect PROTO STDCALL :DWORD, :DWORD, :DWORD
BitBlt PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
StretchBlt PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
SetStretchBltMode PROTO STDCALL :DWORD, :DWORD
SetBrushOrgEx PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD
IFNDEF SetTimer
    SetTimer PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF KillTimer
    KillTimer PROTO STDCALL :DWORD, :DWORD
ENDIF

IFNDEF DestroyWindow
    DestroyWindow PROTO STDCALL :DWORD
ENDIF

IFNDEF TransparentBlt
    TransparentBlt PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF TextOutA
    TextOutA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF SetBkMode
    SetBkMode PROTO STDCALL :DWORD, :DWORD
ENDIF

IFNDEF GetProcAddress
    GetProcAddress PROTO STDCALL :DWORD, :DWORD
ENDIF

IFNDEF GetObjectA
    GetObjectA PROTO STDCALL :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF CreateSolidBrush
    CreateSolidBrush PROTO STDCALL :DWORD
ENDIF

IFNDEF CreatePen
    CreatePen PROTO STDCALL :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF RoundRect
    RoundRect PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF CreateFontA
    CreateFontA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ENDIF

IFNDEF DrawTextA
    DrawTextA PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ENDIF

; ======================================================================
; Game procedure declarations
; ======================================================================

DrawOverlay PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
DrawCentered PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
DrawSprite PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
DrawGame PROTO STDCALL :DWORD, :DWORD
DrawGameOver PROTO STDCALL :DWORD
DrawNumber PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD
WndProc PROTO STDCALL :DWORD, :DWORD, :DWORD, :DWORD
RenderFrame PROTO STDCALL :DWORD, :DWORD

; ======================================================================
; Game constants and window messages
; ======================================================================

USE_NATIVE_CONFIRM     EQU 0
WIN_WIDTH              EQU 1280
WIN_HEIGHT             EQU 720
CELL_SIZE              EQU 24
FIELD_X                EQU 48
FIELD_Y                EQU 108
FIELD_COLS             EQU 40
FIELD_ROWS             EQU 20
MSG_TIMER              EQU 0113h
MSG_KEYDOWN            EQU 0100h
MSG_CLOSE              EQU 0010h
MSG_DESTROY            EQU 0002h
MSG_SIZE               EQU 0005h
MSG_PAINT              EQU 000Fh
MSG_ERASEBKGND         EQU 0014h
WINDOW_STYLE           EQU 00CF0000h
SRCCOPY_CODE           EQU 00CC0020h

; ======================================================================
; Windows structures
; ======================================================================

MYWNDCLASS STRUCT
    cbSize DWORD ?
    style DWORD ?
    lpfnWndProc DWORD ?
    cbClsExtra DWORD ?
    cbWndExtra DWORD ?
    hInstance DWORD ?
    hIcon DWORD ?
    hCursor DWORD ?
    hbrBackground DWORD ?
    lpszMenuName DWORD ?
    lpszClassName DWORD ?
    hIconSm DWORD ?
MYWNDCLASS ENDS
MYRECT STRUCT
    leftPos SDWORD ?
    topPos SDWORD ?
    rightPos SDWORD ?
    bottomPos SDWORD ?
MYRECT ENDS

; ======================================================================
; Game data and assets
; ======================================================================

.data

    ; Sound effect paths
    soundFood            BYTE       "assets\food.wav", 0
    soundBonus           BYTE       "assets\bonus.wav", 0
    soundWall            BYTE       "assets\wall.wav", 0
    soundObstacle        BYTE       "assets\obstacle.wav", 0
    soundSelf            BYTE       "assets\self.wav", 0

    ; Window and background resources
    className            BYTE       "SnakeGameWindow", 0
    windowTitle          BYTE       "SNAKE - Assembly Edition", 0
    backgroundPath       BYTE       "assets\background.bmp", 0
    errorTitle           BYTE       "Snake Game Error", 0
    errorText            BYTE       "Could not initialize the game. Check the assets folder.", 0
    hInstance            DWORD      0
    hWindow              DWORD      0
    hBackground          DWORD      0

    ; GDI text colour function
    gdiName              BYTE       "gdi32.dll", 0
    colorProcName        BYTE       "SetTextColor", 0
    gdiColorProc         DWORD      0

    ; Sprite paths and handles
    headPath             BYTE       "assets\snake_head.bmp", 0
    bodyPath             BYTE       "assets\snake_body.bmp", 0
    foodPath             BYTE       "assets\food.bmp", 0
    hHead                DWORD      0
    hBody                DWORD      0
    hFood                DWORD      0
    bonusPath            BYTE       "assets\bonus.bmp", 0
    obstaclePath         BYTE       "assets\obstacle.bmp", 0
    hBonus               DWORD      0
    hObstacle            DWORD      0

    ; Level, speed and obstacles
    gameLevel            DWORD      1
    moveDelay            DWORD      150
    normalCount          DWORD      0
    obstacleCount        DWORD      0
    obstacleX            DWORD      800 DUP(0)
    obstacleY            DWORD      800 DUP(0)

    ; Bonus food and growth
    bonusX               DWORD      40
    bonusY               DWORD      0
    bonusStart           DWORD      0
    bonusActive          DWORD      0
    bonusSeconds         DWORD      0
    growthPending        DWORD      0
    freeX                DWORD      0
    freeY                DWORD      0
    foodKind             DWORD      0

    ; Game timing and collision message
    longestLen           DWORD      3
    elapsedMs            DWORD      0
    lastClock            DWORD      0
    moveClock            DWORD      0
    hitText              BYTE       "Life lost!", 0
    hitUntil             DWORD      0

    ; Background bitmap dimensions
    bmpInfo              DWORD      6 DUP(0)
    bgWidth              DWORD      0
    bgHeight             DWORD      0

    ; Snake coordinates and direction
    snakeX               DWORD      800 DUP(0)
    snakeY               DWORD      800 DUP(0)
    snakeLen             DWORD      3
    direction            DWORD      0
    pendingDir           DWORD      0

    ; Normal food position
    foodX                DWORD      0
    foodY                DWORD      0

    ; Score and record tracking
    score                DWORD      0
    bestScore            DWORD      0
    savedScore           DWORD      0
    newRecord            DWORD      0
    endPrompt            DWORD      0
    dialogActive         DWORD      0

    ; High-score file and messages
    scoreFile            BYTE       "highscore.txt", 0
    fileData             BYTE       32 DUP(0)
    fileHandle           DWORD      0
    fileCount            DWORD      0
    playAgainText        BYTE       "Play again?", 0
    recordText           BYTE       "New High Score!", 0
    saveErrorText        BYTE       "Could not save highscore.txt", 0
    saveFailed           DWORD      0

    ; Game-over bitmap resources
    overPath             BYTE       "assets\gameover.bmp", 0
    hOver                DWORD      0
    overWidth            DWORD      0
    overHeight           DWORD      0

    ; Game state and movement
    lives                DWORD      3
    ticks                DWORD      0
    waitingStart         DWORD      1
    paused               DWORD      0
    gameEnded            DWORD      0
    nextX                DWORD      0
    nextY                DWORD      0
    growFlag             DWORD      0
    numberBuffer         BYTE       12 DUP(0)
    exitPending          DWORD      0

    ; Overlay font and message text
    fontFace             BYTE       "Segoe UI", 0
    readyTitle           BYTE       "READY TO PLAY?", 0
    pauseTitle           BYTE       "GAME PAUSED", 0
    quitTitle            BYTE       "EXIT GAME?", 0
    quitHint             BYTE       "PRESS Y TO EXIT OR N TO CONTINUE", 0
    finalTitle           BYTE       "GAME OVER", 0
    finalHint            BYTE       "PRESS Y TO PLAY AGAIN OR N TO EXIT", 0
    lostTitle            BYTE       "LIFE LOST!", 0
    lostHint             BYTE       "GET READY TO CONTINUE", 0
    finalScoreLabel      BYTE       "Final score", 0
    finalLevelLabel      BYTE       "Level reached", 0
    finalLengthLabel     BYTE       "Longest length", 0
    finalTimeLabel       BYTE       "Time played (seconds)", 0
    startText            BYTE       "PRESS SPACE OR ENTER TO START", 0
    pausedText           BYTE       "PRESS P TO RESUME", 0
    overText             BYTE       "GAME OVER - Press R to restart", 0
    exitText             BYTE       "Quit the game?", 0

    ; Windows message and paint buffers
    wc                   MYWNDCLASS <>
    msgBuffer            BYTE       32 DUP(0)
    paintBuffer          BYTE       64 DUP(0)

; ======================================================================
; Game implementation
; ======================================================================

.code

; ----------------------------------------------------------------------
; Set up the window, load assets and run the message loop.
; ----------------------------------------------------------------------
main PROC
    INVOKE GetModuleHandleA, 0
    mov hInstance, eax
    mov wc.cbSize, SIZEOF MYWNDCLASS
    mov wc.style, 3
    mov eax, OFFSET WndProc
    mov wc.lpfnWndProc, eax
    mov wc.cbClsExtra, 0
    mov wc.cbWndExtra, 0
    mov eax, hInstance
    mov wc.hInstance, eax
    mov wc.hIcon, 0
    mov wc.hIconSm, 0
    INVOKE LoadCursorA, 0, 32512
    mov wc.hCursor, eax
    mov wc.hbrBackground, 0
    mov wc.lpszMenuName, 0
    mov eax, OFFSET className
    mov wc.lpszClassName, eax
    INVOKE RegisterClassExA, ADDR wc
    test eax, eax
    jz ExitProgram
    INVOKE LoadImageA, 0, ADDR backgroundPath, 0, 0, 0, 10h
    mov hBackground, eax
    test eax, eax
    jnz BackgroundLoaded
    INVOKE MessageBoxA, 0, ADDR errorText, ADDR errorTitle, 10h
    jmp ExitProgram

    ; Read bitmap dimensions and load game sprites.

BackgroundLoaded:
    INVOKE GetObjectA, hBackground, 24, ADDR bmpInfo
    test eax, eax
    jz ExitProgram
    mov eax, bmpInfo[4]
    mov bgWidth, eax
    mov eax, bmpInfo[8]
    mov bgHeight, eax
    INVOKE LoadImageA, 0, ADDR headPath, 0, 24, 24, 10h
    mov hHead, eax
    INVOKE LoadImageA, 0, ADDR bodyPath, 0, 24, 24, 10h
    mov hBody, eax
    INVOKE LoadImageA, 0, ADDR foodPath, 0, 24, 24, 10h
    mov hFood, eax
    INVOKE LoadImageA, 0, ADDR bonusPath, 0, 24, 24, 10h
    mov hBonus, eax
    INVOKE LoadImageA, 0, ADDR obstaclePath, 0, 24, 24, 10h
    mov hObstacle, eax
    cmp hBonus, 0
    je AssetError
    cmp hObstacle, 0
    je AssetError
    cmp hHead, 0
    je AssetError
    cmp hBody, 0
    je AssetError
    cmp hFood, 0
    je AssetError
    INVOKE GetModuleHandleA, ADDR gdiName
    INVOKE GetProcAddress, eax, ADDR colorProcName
    mov gdiColorProc, eax
    test eax, eax
    jz AssetError
    INVOKE LoadImageA, 0, ADDR overPath, 0, 0, 0, 10h
    mov hOver, eax
    test eax, eax
    jz AssetError
    INVOKE GetObjectA, hOver, 24, ADDR bmpInfo
    test eax, eax
    jz AssetError
    mov eax, bmpInfo[4]
    mov overWidth, eax
    mov eax, bmpInfo[8]
    mov overHeight, eax
    call Randomize
    call LoadHighScore
    call ResetGame
    INVOKE CreateWindowExA, 0, ADDR className, ADDR windowTitle, WINDOW_STYLE, 0, 0, 1280, 720, 0, 0, hInstance, 0
    mov hWindow, eax
    test eax, eax
    jz ExitProgram
    INVOKE SetTimer, hWindow, 1, 15, 0
    test eax, eax
    jz AssetError
    INVOKE ShowWindow, hWindow, 3
    INVOKE UpdateWindow, hWindow

    ; Process Windows messages until the game closes.

MessageLoop:
    INVOKE GetMessageA, ADDR msgBuffer, 0, 0, 0
    cmp eax, 0
    jle ExitProgram
    INVOKE TranslateMessage, ADDR msgBuffer
    INVOKE DispatchMessageA, ADDR msgBuffer
    jmp MessageLoop

AssetError:
    INVOKE MessageBoxA, 0, ADDR errorText, ADDR errorTitle, 10h

    ; Stop audio and release loaded bitmap resources.

ExitProgram:
    INVOKE PlaySoundA, 0, 0, 0
    .IF hOver != 0
        INVOKE DeleteObject, hOver
    .ENDIF
    .IF hBonus != 0
        INVOKE DeleteObject, hBonus
    .ENDIF
    .IF hObstacle != 0
        INVOKE DeleteObject, hObstacle
    .ENDIF
    .IF hHead != 0
        INVOKE DeleteObject, hHead
    .ENDIF
    .IF hBody != 0
        INVOKE DeleteObject, hBody
    .ENDIF
    .IF hFood != 0
        INVOKE DeleteObject, hFood
    .ENDIF
    cmp hBackground, 0
    je FinishProgram
    INVOKE DeleteObject, hBackground

FinishProgram:
    exit
main ENDP

; ----------------------------------------------------------------------
; Handle timer, keyboard, drawing and window events.
; ----------------------------------------------------------------------
WndProc PROC STDCALL USES ebx hWnd:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD
    cmp uMsg, MSG_TIMER
    je HandleTimer
    cmp uMsg, MSG_KEYDOWN
    je HandleKey
    cmp uMsg, MSG_CLOSE
    je HandleClose
    cmp uMsg, MSG_PAINT
    je HandlePaint
    cmp uMsg, MSG_SIZE
    je HandleResize
    cmp uMsg, MSG_DESTROY
    je HandleDestroy
    cmp uMsg, MSG_ERASEBKGND
    je HandleErase
    INVOKE DefWindowProcA, hWnd, uMsg, wParam, lParam
    ret

    ; Measure elapsed time and update gameplay when active.

HandleTimer:
    call GetMseconds
    mov edx, eax
    sub eax, lastClock
    mov lastClock, edx
    test eax, eax
    jns ClockDeltaReady
    add eax, 86400000

ClockDeltaReady:
    cmp exitPending, 0
    jne TimerDone
    cmp waitingStart, 1
    je TimerDone
    cmp paused, 0
    jne TimerDone
    cmp gameEnded, 0
    jne EndGamePrompt
    add elapsedMs, eax
    call UpdateBonus
    mov eax, elapsedMs
    cmp eax, hitUntil
    jb TimerRefresh
    mov eax, elapsedMs
    sub eax, moveClock
    cmp eax, moveDelay
    jb TimerRefresh
    mov eax, elapsedMs
    mov moveClock, eax
    call MoveSnake

TimerRefresh:
    INVOKE InvalidateRect, hWnd, 0, 0
    jmp TimerDone

    ; Save the record and handle the replay confirmation.

EndGamePrompt:
    .IF endPrompt == 0
        mov endPrompt, 1
        call SaveHighScore
        INVOKE InvalidateRect, hWnd, 0, 0
        IF USE_NATIVE_CONFIRM EQ 1
            INVOKE UpdateWindow, hWnd
            mov dialogActive, 1
            mov edx, OFFSET playAgainText
            mov ebx, OFFSET windowTitle
            call MsgBoxAsk
            mov dialogActive, 0
            .IF eax == 6
                call ResetGame
                INVOKE InvalidateRect, hWnd, 0, 0
            .ELSE
                INVOKE DestroyWindow, hWnd
            .ENDIF
        ENDIF
    .ENDIF

TimerDone:
    xor eax, eax
    ret

    ; Handle controls according to the current game state.

HandleKey:
    cmp dialogActive, 0
    jne KeyDone
    mov eax, wParam
    .IF exitPending != 0
        test lParam, 40000000h
        jnz KeyDone
        cmp eax, 'Y'
        je ConfirmQuit
        cmp eax, 'N'
        je CancelQuit
        cmp eax, 27
        je CancelQuit
        jmp KeyDone
    .ENDIF
    .IF gameEnded != 0
        cmp eax, 'Y'
        je RestartKey
        cmp eax, 'R'
        je RestartKey
        cmp eax, 'N'
        je ConfirmQuit
        cmp eax, 27
        je ConfirmQuit
        jmp KeyDone
    .ENDIF
    cmp eax, 27
    je HandleClose
    cmp waitingStart, 1
    jne CheckPauseKey
    cmp eax, 20h
    je StartPlaying
    cmp eax, 0Dh
    je StartPlaying
    jmp KeyDone

CheckPauseKey:
    cmp eax, 'P'
    je TogglePause
    cmp paused, 0
    jne KeyDone
    cmp gameEnded, 0
    jne KeyDone
    cmp eax, 27h
    je RightKey
    cmp eax, 'D'
    je RightKey
    cmp eax, 28h
    je DownKey
    cmp eax, 'S'
    je DownKey
    cmp eax, 25h
    je LeftKey
    cmp eax, 'A'
    je LeftKey
    cmp eax, 26h
    je UpKey
    cmp eax, 'W'
    je UpKey
    jmp KeyDone

RightKey:
    mov eax, 0
    jmp ChangeDir

DownKey:
    mov eax, 1
    jmp ChangeDir

LeftKey:
    mov eax, 2
    jmp ChangeDir

UpKey:
    mov eax, 3

    ; Reject a direction opposite to the current movement.

ChangeDir:
    mov edx, direction
    xor edx, 2
    cmp eax, edx
    je KeyDone
    mov pendingDir, eax
    jmp KeyDone

    ; Start the game and reset the timing reference.

StartPlaying:
    test lParam, 40000000h
    jnz KeyDone
    mov waitingStart, 0
    call GetMseconds
    mov lastClock, eax
    jmp RefreshKey

    ; Toggle pause without counting paused time.

TogglePause:
    test lParam, 40000000h
    jnz KeyDone
    cmp gameEnded, 0
    jne KeyDone
    xor paused, 1
    call GetMseconds
    mov lastClock, eax
    jmp RefreshKey

RestartKey:
    cmp gameEnded, 0
    je KeyDone
    call ResetGame

RefreshKey:
    INVOKE InvalidateRect, hWnd, 0, 0

KeyDone:
    xor eax, eax
    ret

    ; Show the exit confirmation before closing.

HandleClose:
    cmp dialogActive, 0
    jne CloseDone
    ; WM_CLOSE has no meaningful key-repeat flag.
    .IF uMsg == MSG_KEYDOWN
        test lParam, 40000000h
        jnz CloseDone
    .ENDIF
    mov exitPending, 1
    INVOKE InvalidateRect, hWnd, 0, 0
    IF USE_NATIVE_CONFIRM EQ 1
        INVOKE UpdateWindow, hWnd
        mov dialogActive, 1
        mov edx, OFFSET exitText
        mov ebx, OFFSET windowTitle
        call MsgBoxAsk
        mov dialogActive, 0
        cmp eax, 6
        je ConfirmQuit
        jmp CancelQuit
    ENDIF
    jmp CloseDone

ConfirmQuit:
    call SaveHighScore
    INVOKE DestroyWindow, hWnd
    jmp CloseDone

    ; Return to the previous game state.

CancelQuit:
    mov exitPending, 0
    call GetMseconds
    mov lastClock, eax
    INVOKE InvalidateRect, hWnd, 0, 0

CloseDone:
    xor eax, eax
    ret

    ; Render the current frame when Windows requests it.

HandlePaint:
    INVOKE BeginPaint, hWnd, ADDR paintBuffer
    INVOKE RenderFrame, eax, hWnd
    INVOKE EndPaint, hWnd, ADDR paintBuffer
    xor eax, eax
    ret

HandleResize:
    INVOKE InvalidateRect, hWnd, 0, 0
    xor eax, eax
    ret

HandleErase:
    mov eax, 1
    ret

HandleDestroy:
    INVOKE KillTimer, hWnd, 1
    INVOKE PostQuitMessage, 0
    xor eax, eax
    ret
WndProc ENDP

; ----------------------------------------------------------------------
; Draw into a memory buffer, then scale it to the window.
; ----------------------------------------------------------------------
RenderFrame PROC STDCALL screenDC:DWORD, currentWindow:DWORD
    LOCAL backgroundDC:DWORD
    LOCAL bufferDC:DWORD
    LOCAL bufferBitmap:DWORD
    LOCAL oldBackground:DWORD
    LOCAL oldBuffer:DWORD
    LOCAL clientArea:MYRECT
    LOCAL clientWidth:DWORD
    LOCAL clientHeight:DWORD
    INVOKE GetClientRect, currentWindow, ADDR clientArea
    test eax, eax
    jz RenderDone
    mov eax, clientArea.rightPos
    sub eax, clientArea.leftPos
    mov clientWidth, eax
    mov eax, clientArea.bottomPos
    sub eax, clientArea.topPos
    mov clientHeight, eax
    cmp clientWidth, 0
    jle RenderDone
    cmp clientHeight, 0
    jle RenderDone
    INVOKE CreateCompatibleDC, screenDC
    test eax, eax
    jz RenderDone
    mov backgroundDC, eax
    INVOKE SelectObject, backgroundDC, hBackground
    mov oldBackground, eax
    INVOKE CreateCompatibleDC, screenDC
    test eax, eax
    jz ReleaseBackground
    mov bufferDC, eax
    INVOKE CreateCompatibleBitmap, screenDC, WIN_WIDTH, WIN_HEIGHT
    test eax, eax
    jz ReleaseBufferDC
    mov bufferBitmap, eax
    INVOKE SelectObject, bufferDC, bufferBitmap
    mov oldBuffer, eax
    INVOKE SetStretchBltMode, bufferDC, 4
    INVOKE SetBrushOrgEx, bufferDC, 0, 0, 0
    INVOKE StretchBlt, bufferDC, 0, 0, WIN_WIDTH, WIN_HEIGHT, backgroundDC, 0, 0, bgWidth, bgHeight, SRCCOPY_CODE
    INVOKE DrawGame, bufferDC, backgroundDC
    INVOKE SetStretchBltMode, screenDC, 4
    INVOKE SetBrushOrgEx, screenDC, 0, 0, 0
    INVOKE StretchBlt, screenDC, 0, 0, clientWidth, clientHeight, bufferDC, 0, 0, WIN_WIDTH, WIN_HEIGHT, SRCCOPY_CODE
    INVOKE SelectObject, bufferDC, oldBuffer
    INVOKE DeleteObject, bufferBitmap

ReleaseBufferDC:
    INVOKE DeleteDC, bufferDC

ReleaseBackground:
    INVOKE SelectObject, backgroundDC, oldBackground
    INVOKE DeleteDC, backgroundDC

RenderDone:
    ret
RenderFrame ENDP

; ----------------------------------------------------------------------
; Place three snake segments at the starting position.
; ----------------------------------------------------------------------
ResetSnake PROC
    mov snakeLen, 3
    mov growthPending, 0
    mov snakeX[0], 20
    mov snakeX[4], 19
    mov snakeX[8], 18
    mov snakeY[0], 10
    mov snakeY[4], 10
    mov snakeY[8], 10
    mov direction, 0
    mov pendingDir, 0
    ret
ResetSnake ENDP

; ----------------------------------------------------------------------
; Reset gameplay while keeping the saved high score.
; ----------------------------------------------------------------------
ResetGame PROC
    mov exitPending, 0
    mov newRecord, 0
    mov endPrompt, 0
    mov score, 0
    mov gameLevel, 1
    mov moveDelay, 150
    mov normalCount, 0
    mov obstacleCount, 0
    mov bonusActive, 0
    mov bonusSeconds, 0
    mov foodX, 40
    mov longestLen, 3
    mov elapsedMs, 0
    mov moveClock, 0
    mov hitUntil, 0
    call GetMseconds
    mov lastClock, eax
    mov lives, 3
    mov ticks, 0
    mov waitingStart, 1
    mov paused, 0
    mov gameEnded, 0
    call ResetSnake
    call GenerateFood
    ret
ResetGame ENDP

    ; Return EAX=1 if candidate is free. Reserve restart cells from obstacles.

; ----------------------------------------------------------------------
; Check whether a cell is available for a new object.
; ----------------------------------------------------------------------
CellFree PROC USES esi
    xor esi, esi

CFBody:
    cmp esi, snakeLen
    jae CFObStart
    mov eax, snakeX[esi*4]
    cmp eax, freeX
    jne CFBodyNext
    mov eax, snakeY[esi*4]
    cmp eax, freeY
    je CFOccupied

CFBodyNext:
    inc esi
    jmp CFBody

CFObStart:
    xor esi, esi

CFOb:
    cmp esi, obstacleCount
    jae CFFood
    mov eax, obstacleX[esi*4]
    cmp eax, freeX
    jne CFObNext
    mov eax, obstacleY[esi*4]
    cmp eax, freeY
    je CFOccupied

CFObNext:
    inc esi
    jmp CFOb

CFFood:
    mov eax, freeX
    mov edx, freeY
    .IF eax == foodX && edx == foodY
        jmp CFOccupied
    .ENDIF
    .IF bonusActive != 0 && eax == bonusX && edx == bonusY
        jmp CFOccupied
    .ENDIF
    ; Reserve spawn cells and first forward step for safe respawn.
    .IF edx == 10 && eax >= 18 && eax <= 21
        jmp CFOccupied
    .ENDIF
    mov eax, 1
    ret

CFOccupied:
    xor eax, eax
    ret
CellFree ENDP

; ----------------------------------------------------------------------
; Search the board from a random cell for a free position.
; ----------------------------------------------------------------------
FindFree PROC USES ebx esi
    mov eax, 800
    call RandomRange
    mov ebx, eax
    mov esi, 800

FFLoop:
    mov eax, ebx
    xor edx, edx
    mov ecx, 40
    div ecx
    mov freeX, edx
    mov freeY, eax
    call CellFree
    test eax, eax
    jnz FFDone
    inc ebx
    .IF ebx == 800
        xor ebx, ebx
    .ENDIF
    dec esi
    jnz FFLoop
    xor eax, eax

FFDone:
    ret
FindFree ENDP

; ----------------------------------------------------------------------
; Place normal food in an available cell.
; ----------------------------------------------------------------------
GenerateFood PROC
    mov foodX, 40
    call FindFree
    .IF eax != 0
        mov eax, freeX
        mov foodX, eax
        mov eax, freeY
        mov foodY, eax
    .ELSE
        mov gameEnded, 1
    .ENDIF
    ret
GenerateFood ENDP

; ----------------------------------------------------------------------
; Add up to two obstacles at free positions.
; ----------------------------------------------------------------------
AddObstacles PROC USES esi
    mov esi, 2

AOloop:
    call FindFree
    test eax, eax
    jz AODone
    mov ecx, obstacleCount
    mov eax, freeX
    mov obstacleX[ecx*4], eax
    mov eax, freeY
    mov obstacleY[ecx*4], eax
    inc obstacleCount
    dec esi
    jnz AOloop

AODone:
    ret
AddObstacles ENDP

; ----------------------------------------------------------------------
; Place bonus food and start its five-second timer.
; ----------------------------------------------------------------------
GenerateBonus PROC
    mov bonusActive, 0
    call FindFree
    .IF eax != 0
        mov eax, freeX
        mov bonusX, eax
        mov eax, freeY
        mov bonusY, eax
        mov eax, elapsedMs
        mov bonusStart, eax
        mov bonusActive, 1
        mov bonusSeconds, 5
    .ENDIF
    ret
GenerateBonus ENDP

; ----------------------------------------------------------------------
; Update the remaining bonus time and remove expired food.
; ----------------------------------------------------------------------
UpdateBonus PROC
    .IF bonusActive != 0
        mov eax, elapsedMs
        sub eax, bonusStart
        .IF eax >= 5000
            mov bonusActive, 0
            mov bonusSeconds, 0
        .ELSE
            mov edx, 0
            mov ecx, 1000
            div ecx
            mov edx, 5
            sub edx, eax
            mov bonusSeconds, edx
        .ENDIF
    .ENDIF
    ret
UpdateBonus ENDP

; ----------------------------------------------------------------------
; Move the snake, check collisions and handle food rewards.
; ----------------------------------------------------------------------
MoveSnake PROC USES esi edi ebx
    mov eax, pendingDir
    mov direction, eax
    mov eax, snakeX[0]
    mov edx, snakeY[0]
    .IF direction == 0
        inc eax
    .ELSEIF direction == 1
        inc edx
    .ELSEIF direction == 2
        dec eax
    .ELSE
        dec edx
    .ENDIF
    cmp eax, 40
    jae WallCollision
    cmp edx, 20
    jae WallCollision
    mov nextX, eax
    mov nextY, edx
    mov foodKind, 0
    mov growFlag, 0
    .IF eax == foodX && edx == foodY
        mov foodKind, 1
        mov growFlag, 1
    .ELSEIF bonusActive != 0 && eax == bonusX && edx == bonusY
        mov foodKind, 2
        mov growFlag, 1
    .ENDIF
    .IF growthPending != 0
        mov growFlag, 1
    .ENDIF
    xor esi, esi

    ; Check the next head position against obstacles.

ObstacleCheck:
    cmp esi, obstacleCount
    jae ObstacleClear
    mov eax, obstacleX[esi*4]
    cmp eax, nextX
    jne ObstacleNext
    mov eax, obstacleY[esi*4]
    cmp eax, nextY
    je ObstacleCollision

ObstacleNext:
    inc esi
    jmp ObstacleCheck

ObstacleClear:
    mov ecx, snakeLen
    .IF growFlag == 0
        dec ecx
    .ENDIF
    xor esi, esi

    ; Check the body, excluding the departing tail when not growing.

SelfCheck:
    cmp esi, ecx
    jae ShiftBody
    mov eax, snakeX[esi*4]
    cmp eax, nextX
    jne NextSelf
    mov eax, snakeY[esi*4]
    cmp eax, nextY
    je SelfCollision

NextSelf:
    inc esi
    jmp SelfCheck

    ; Apply growth and shift the body from tail to head.

ShiftBody:
    .IF foodKind == 1
        inc growthPending
    .ELSEIF foodKind == 2
        add growthPending, 2
    .ENDIF
    .IF growthPending != 0 && snakeLen < 800
        inc snakeLen
        dec growthPending
    .ENDIF
    mov eax, snakeLen
    .IF eax > longestLen
        mov longestLen, eax
    .ENDIF
    mov esi, snakeLen
    dec esi

ShiftLoop:
    cmp esi, 0
    je PlaceHead
    mov eax, snakeX[esi*4-4]
    mov snakeX[esi*4], eax
    mov eax, snakeY[esi*4-4]
    mov snakeY[esi*4], eax
    dec esi
    jmp ShiftLoop

    ; Place the new head and apply food rewards.

PlaceHead:
    mov eax, nextX
    mov snakeX[0], eax
    mov eax, nextY
    mov snakeY[0], eax
    .IF foodKind == 1
        INVOKE PlaySoundA, ADDR soundFood, 0, 00020003h
        add score, 10
        inc normalCount
        call GenerateFood
        mov eax, normalCount
        xor edx, edx
        mov ecx, 5
        div ecx
        .IF edx == 0 && gameEnded == 0
            inc gameLevel
            .IF moveDelay > 65
                sub moveDelay, 15
            .ELSE
                mov moveDelay, 50
            .ENDIF
            call AddObstacles
            call GenerateBonus
        .ENDIF
    .ELSEIF foodKind == 2
        INVOKE PlaySoundA, ADDR soundBonus, 0, 00020003h
        add score, 65
        mov bonusActive, 0
        mov bonusSeconds, 0
    .ENDIF
    mov eax, score
    .IF eax > bestScore
        mov bestScore, eax
        mov newRecord, 1
        call SaveHighScore
    .ENDIF
    ret

    ; Play the matching collision sound.

WallCollision:
    INVOKE PlaySoundA, ADDR soundWall, 0, 00020003h
    jmp Collision

ObstacleCollision:
    INVOKE PlaySoundA, ADDR soundObstacle, 0, 00020003h
    jmp Collision

SelfCollision:
    INVOKE PlaySoundA, ADDR soundSelf, 0, 00020003h

    ; Lose a life and respawn unless all lives are gone.

Collision:
    mov eax, elapsedMs
    add eax, 750
    mov hitUntil, eax
    dec lives
    .IF lives == 0
        mov gameEnded, 1
    .ELSE
        call ResetSnake
        mov eax, elapsedMs
        add eax, 600
        mov hitUntil, eax
    ; Food and bonus cannot occupy reserved restart cells.
    .ENDIF
    ret
MoveSnake ENDP

; ----------------------------------------------------------------------
; Convert grid coordinates to pixels and draw a bitmap.
; ----------------------------------------------------------------------
DrawSprite PROC STDCALL destDC:DWORD, srcDC:DWORD, hSprite:DWORD, cellX:DWORD, cellY:DWORD
    LOCAL oldSprite:DWORD
    LOCAL px:DWORD
    LOCAL py:DWORD
    mov eax, cellX
    imul eax, 24
    add eax, FIELD_X
    mov px, eax
    mov eax, cellY
    imul eax, 24
    add eax, FIELD_Y
    mov py, eax
    INVOKE SelectObject, srcDC, hSprite
    mov oldSprite, eax
    INVOKE TransparentBlt, destDC, px, py, 24, 24, srcDC, 0, 0, 24, 24, 00FF00FFh
    INVOKE SelectObject, srcDC, oldSprite
    ret
DrawSprite ENDP

; ----------------------------------------------------------------------
; Convert an integer to decimal text and display it.
; ----------------------------------------------------------------------
DrawNumber PROC STDCALL USES ebx esi edi destDC:DWORD, px:DWORD, py:DWORD, number:DWORD
    mov eax, number
    mov ebx, 10
    lea edi, numberBuffer[11]
    mov BYTE PTR [edi], 0
    xor esi, esi

ConvertDigit:
    xor edx, edx
    div ebx
    add dl, '0'
    dec edi
    mov [edi], dl
    inc esi
    test eax, eax
    jnz ConvertDigit
    INVOKE TextOutA, destDC, px, py, edi, esi
    ret
DrawNumber ENDP

; ----------------------------------------------------------------------
; Draw the snake, food, obstacles, scoreboard and messages.
; ----------------------------------------------------------------------
DrawGame PROC STDCALL USES esi destDC:DWORD, srcDC:DWORD
    .IF foodX < 40
        INVOKE DrawSprite, destDC, srcDC, hFood, foodX, foodY
    .ENDIF
    xor esi, esi

DrawObstacleLoop:
    cmp esi, obstacleCount
    jae DrawBonusCell
    INVOKE DrawSprite, destDC, srcDC, hObstacle, obstacleX[esi*4], obstacleY[esi*4]
    inc esi
    jmp DrawObstacleLoop

DrawBonusCell:
    .IF bonusActive != 0
        INVOKE DrawSprite, destDC, srcDC, hBonus, bonusX, bonusY
    .ENDIF
    mov esi, snakeLen
    dec esi

DrawBodyLoop:
    cmp esi, 0
    je DrawHeadCell
    INVOKE DrawSprite, destDC, srcDC, hBody, snakeX[esi*4], snakeY[esi*4]
    dec esi
    jmp DrawBodyLoop

    ; Draw the head and live scoreboard values.

DrawHeadCell:
    INVOKE DrawSprite, destDC, srcDC, hHead, snakeX[0], snakeY[0]
    INVOKE SetBkMode, destDC, 1
    push 009CF5B0h
    push destDC
    call DWORD PTR [gdiColorProc]
    INVOKE DrawNumber, destDC, 1047, 140, score
    INVOKE DrawNumber, destDC, 1047, 206, bestScore
    INVOKE DrawNumber, destDC, 1047, 272, gameLevel
    INVOKE DrawNumber, destDC, 1047, 338, lives
    INVOKE DrawNumber, destDC, 1047, 404, snakeLen
    mov eax, elapsedMs
    xor edx, edx
    mov ecx, 1000
    div ecx
    INVOKE DrawNumber, destDC, 1047, 470, eax
    INVOKE DrawNumber, destDC, 1047, 536, bonusSeconds
    .IF newRecord != 0
        push 0045DFFFh
        push destDC
        call DWORD PTR [gdiColorProc]
        INVOKE TextOutA, destDC, 1047, 604, ADDR recordText, SIZEOF recordText-1
    .ENDIF
    .IF exitPending != 0
        INVOKE DrawOverlay, destDC, ADDR quitTitle, ADDR quitHint, 0, 009CF5B0h
    .ELSEIF gameEnded != 0
        INVOKE DrawOverlay, destDC, ADDR finalTitle, ADDR finalHint, 1, 007777FFh
    .ELSEIF waitingStart != 0
        INVOKE DrawOverlay, destDC, ADDR readyTitle, ADDR startText, 0, 009CF5B0h
    .ELSEIF paused != 0
        INVOKE DrawOverlay, destDC, ADDR pauseTitle, ADDR pausedText, 0, 009CF5B0h
    .ELSE
        mov eax, elapsedMs
        .IF eax < hitUntil
            INVOKE DrawOverlay, destDC, ADDR lostTitle, ADDR lostHint, 0, 007777FFh
        .ENDIF
    .ENDIF
    ret
DrawGame ENDP

; ----------------------------------------------------------------------
; Read the saved score from the text file, if it exists.
; ----------------------------------------------------------------------
LoadHighScore PROC USES ebx esi edi
    mov bestScore, 0
    mov savedScore, 0
    mov edx, OFFSET scoreFile
    call OpenInputFile
    cmp eax, -1
    je LoadDone
    mov fileHandle, eax
    mov edx, OFFSET fileData
    mov ecx, SIZEOF fileData
    call ReadFromFile
    jc LoadClose
    mov ecx, eax
    xor esi, esi
    xor ebx, ebx
    test ecx, ecx
    jz LoadClose

    ; Convert the saved decimal digits to an integer.

LoadDigit:
    movzx eax, fileData[esi]
    cmp eax, 13
    je LoadValid
    cmp eax, 10
    je LoadValid
    sub eax, '0'
    cmp eax, 9
    ja LoadClose
    mov edi, eax
    mov eax, ebx
    mov ebx, 10
    mul ebx
    test edx, edx
    jnz LoadClose
    add eax, edi
    jc LoadClose
    mov ebx, eax
    inc esi
    dec ecx
    jnz LoadDigit

LoadValid:
    mov bestScore, ebx
    mov savedScore, ebx

LoadClose:
    mov eax, fileHandle
    call CloseFile

LoadDone:
    ret
LoadHighScore ENDP

; ----------------------------------------------------------------------
; Write the new record to the high-score file.
; ----------------------------------------------------------------------
SaveHighScore PROC USES ebx esi edi
    mov saveFailed, 0
    mov eax, bestScore
    cmp eax, savedScore
    jbe SaveDone
    lea edi, fileData[30]
    xor esi, esi
    mov ebx, 10

    ; Convert the high score to decimal digits for storage.

SaveDigit:
    xor edx, edx
    div ebx
    add dl, '0'
    dec edi
    mov [edi], dl
    inc esi
    test eax, eax
    jnz SaveDigit
    mov edx, OFFSET scoreFile
    call CreateOutputFile
    cmp eax, -1
    je SaveError
    mov fileHandle, eax
    mov edx, edi
    mov ecx, esi
    call WriteToFile
    jc SaveCloseError
    cmp eax, esi
    jne SaveCloseError
    mov eax, fileHandle
    call CloseFile
    test eax, eax
    jz SaveError
    mov eax, bestScore
    mov savedScore, eax
    jmp SaveDone

SaveCloseError:
    mov eax, fileHandle
    call CloseFile

SaveError:
    mov saveFailed, 1

SaveDone:
    ret
SaveHighScore ENDP

; ----------------------------------------------------------------------
; Display the final results using the shared overlay.
; ----------------------------------------------------------------------
DrawGameOver PROC STDCALL destDC:DWORD
    ; Kept as a wrapper for a consistent panel style.
    INVOKE DrawOverlay, destDC, ADDR finalTitle, ADDR finalHint, 1, 007777FFh
    ret
DrawGameOver ENDP

; Draw a single centered text line. DrawTextA computes the length.

; ----------------------------------------------------------------------
; Draw a centered line of text in the playing field.
; ----------------------------------------------------------------------
DrawCentered PROC STDCALL destDC:DWORD, pText:DWORD, topY:DWORD, bottomY:DWORD, textColor:DWORD
    LOCAL textRect:MYRECT
    mov textRect.leftPos, 150
    mov textRect.rightPos, 906
    mov eax, topY
    mov textRect.topPos, eax
    mov eax, bottomY
    mov textRect.bottomPos, eax
    push textColor
    push destDC
    call DWORD PTR [gdiColorProc]
    INVOKE DrawTextA, destDC, pText, -1, ADDR textRect, 25h
    ret
DrawCentered ENDP

; Shared rounded modal, centered horizontally within the playing field.
; All coordinates are in the same 1280 x 720 logical space as the board.

; ----------------------------------------------------------------------
; Draw the rounded message panel and its text.
; ----------------------------------------------------------------------
DrawOverlay PROC STDCALL destDC:DWORD, pTitle:DWORD, pHint:DWORD, isFinal:DWORD, titleColor:DWORD
    LOCAL panelBrush:DWORD
    LOCAL panelPen:DWORD
    LOCAL oldBrush:DWORD
    LOCAL oldPen:DWORD
    LOCAL titleFont:DWORD
    LOCAL hintFont:DWORD
    LOCAL oldFont:DWORD
    LOCAL oldMode:DWORD
    LOCAL oldColor:DWORD
    LOCAL topY:DWORD
    LOCAL bottomY:DWORD
    LOCAL lineY:DWORD
    LOCAL lineBottom:DWORD
    mov topY, 205
    mov bottomY, 325
    .IF isFinal != 0
        mov topY, 160
        mov bottomY, 535
    .ENDIF
    INVOKE CreateSolidBrush, 001B2110h
    mov panelBrush, eax
    INVOKE CreatePen, 0, 2, 00627A52h
    mov panelPen, eax
    INVOKE SelectObject, destDC, panelBrush
    mov oldBrush, eax
    INVOKE SelectObject, destDC, panelPen
    mov oldPen, eax
    INVOKE RoundRect, destDC, 145, topY, 911, bottomY, 24, 24
    INVOKE SelectObject, destDC, oldPen
    INVOKE SelectObject, destDC, oldBrush
    INVOKE DeleteObject, panelPen
    INVOKE DeleteObject, panelBrush
    INVOKE SetBkMode, destDC, 1
    mov oldMode, eax
    push titleColor
    push destDC
    call DWORD PTR [gdiColorProc]
    mov oldColor, eax
    INVOKE CreateFontA, -30, 0, 0, 0, 700, 0, 0, 0, 1, 0, 0, 4, 0, ADDR fontFace
    mov titleFont, eax
    INVOKE CreateFontA, -19, 0, 0, 0, 400, 0, 0, 0, 1, 0, 0, 4, 0, ADDR fontFace
    mov hintFont, eax
    INVOKE SelectObject, destDC, titleFont
    mov oldFont, eax
    mov eax, topY
    add eax, 12
    mov lineY, eax
    add eax, 44
    mov lineBottom, eax
    INVOKE DrawCentered, destDC, pTitle, lineY, lineBottom, titleColor
    INVOKE SelectObject, destDC, hintFont
    .IF isFinal != 0
        push 00E8EDE5h
        push destDC
        call DWORD PTR [gdiColorProc]
        INVOKE TextOutA, destDC, 275, 235, ADDR finalScoreLabel, SIZEOF finalScoreLabel-1
        INVOKE DrawNumber, destDC, 700, 235, score
        INVOKE TextOutA, destDC, 275, 280, ADDR finalLevelLabel, SIZEOF finalLevelLabel-1
        INVOKE DrawNumber, destDC, 700, 280, gameLevel
        INVOKE TextOutA, destDC, 275, 325, ADDR finalLengthLabel, SIZEOF finalLengthLabel-1
        INVOKE DrawNumber, destDC, 700, 325, longestLen
        INVOKE TextOutA, destDC, 275, 370, ADDR finalTimeLabel, SIZEOF finalTimeLabel-1
        mov eax, elapsedMs
        xor edx, edx
        mov ecx, 1000
        div ecx
        INVOKE DrawNumber, destDC, 700, 370, eax
        .IF newRecord != 0
            INVOKE DrawCentered, destDC, ADDR recordText, 410, 445, 0045DFFFh
        .ENDIF
        .IF saveFailed != 0
            INVOKE DrawCentered, destDC, ADDR saveErrorText, 445, 470, 007777FFh
        .ENDIF
        INVOKE DrawCentered, destDC, pHint, 480, 520, 00E8EDE5h
    .ELSE
        mov eax, topY
        add eax, 60
        mov lineY, eax
        add eax, 36
        mov lineBottom, eax
        INVOKE DrawCentered, destDC, pHint, lineY, lineBottom, 00E8EDE5h
    .ENDIF
    INVOKE SelectObject, destDC, oldFont
    INVOKE DeleteObject, titleFont
    INVOKE DeleteObject, hintFont
    push oldColor
    push destDC
    call DWORD PTR [gdiColorProc]
    INVOKE SetBkMode, destDC, oldMode
    ret
DrawOverlay ENDP

END main
