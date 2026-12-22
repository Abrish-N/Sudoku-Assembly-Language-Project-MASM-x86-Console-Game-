INCLUDE Irvine32.inc

.data
filename        BYTE "highscore.txt", 0
fileHandle      HANDLE ?
bytesRead       DWORD ?
bytesWritten    DWORD ?
highScore       DWORD 0
asciiBuf        BYTE 16 DUP(?)

player1Score    SDWORD 0
player2Score    SDWORD 0
currentPlayer   DWORD 1
gameMode        DWORD 2         ; 

msgWelcome      BYTE "==== SUDOKU GAME ====",0Dh,0Ah,0
msgHigh         BYTE "High Score: ",0
msgTurn1        BYTE "Player 1's Turn",0Dh,0Ah,0
msgTurn2        BYTE "Player 2's Turn",0Dh,0Ah,0
msgInputRow     BYTE "Enter row (1-9) or 0 to quit: ",0
msgInputCol     BYTE "Enter column (1-9): ",0
msgInputNum     BYTE "Enter number (1-9): ",0
msgWrong        BYTE "Wrong value!",0Dh,0Ah,0
msgCorrect      BYTE "Correct!",0Dh,0Ah,0
msgScore1       BYTE "Player 1 Score: ",0
msgScore2       BYTE "Player 2 Score: ",0
msgNewHigh      BYTE "New high score! Saved.",0Dh,0Ah,0
msgGoodbye      BYTE "Thanks for playing!",0Dh,0Ah,0
msgSaveError    BYTE "Error saving high score!",0Dh,0Ah,0
msgWinner       BYTE 0Dh,0Ah,"==== GAME OVER ====",0Dh,0Ah,0
msgP1Win        BYTE "Player 1 Wins!",0Dh,0Ah,0
msgP2Win        BYTE "Player 2 Wins!",0Dh,0Ah,0
msgDraw         BYTE "It's a Draw!",0Dh,0Ah,0
msgrules        BYTE "Sudoku Rules:",0Dh,0Ah
                BYTE "1) Fill each row with digits 1-9 without repeating.",0Dh,0Ah
                BYTE "2) Fill each column with digits 1-9 without repeating.",0Dh,0Ah
                BYTE "3) Each 3x3 box must contain digits 1-9 without repeating.",0Dh,0Ah
                BYTE "4) Enter row and column numbers (1-9) and the digit to place.",0Dh,0Ah
                BYTE "5) For every correct answer 4 points will be awarded",0Dh,0Ah
                BYTE "6) For every wrong answer 2 points will be deducted",0Dh,0Ah,0

msgContinue     BYTE "Press any key to continue...",0


; --- MENU texts ---
msgMenuTitle    BYTE 0Dh,0Ah,"=== Sudoku Menu ===",0Dh,0Ah,0
msgMenu1        BYTE "1) Play 2-Player Game",0Dh,0Ah,0
msgMenu4        BYTE "2) Play 1-Player Game",0Dh,0Ah,0   
msgMenu2        BYTE "3) Show High Score",0Dh,0Ah,0
msgMenu5        BYTE "4) Show Rules",0Dh,0Ah,0

msgMenu3        BYTE "5) Exit",0Dh,0Ah,0
msgMenuPrompt   BYTE "Enter choice: ",0

; ================= SUDOKU BOARD =================
board BYTE 5,3,0, 0,7,0, 0,0,0
      BYTE 6,0,0, 1,9,5, 0,0,0
      BYTE 0,9,8, 0,0,0, 0,6,0
      BYTE 8,0,0, 0,6,0, 0,0,3
      BYTE 4,0,0, 8,0,3, 0,0,1
      BYTE 7,0,0, 0,2,0, 0,0,6
      BYTE 0,6,0, 0,0,0, 2,8,0
      BYTE 0,0,0, 4,1,9, 0,0,5
      BYTE 0,0,0, 0,8,0, 0,7,9

solution BYTE 5,3,4, 6,7,8, 9,1,2
          BYTE 6,7,2, 1,9,5, 3,4,8
          BYTE 1,9,8, 3,4,2, 5,6,7
          BYTE 8,5,9, 7,6,1, 4,2,3
          BYTE 4,2,6, 8,5,3, 7,9,1
          BYTE 7,1,3, 9,2,4, 8,5,6
          BYTE 9,6,1, 5,3,7, 2,8,4
          BYTE 2,8,7, 4,1,9, 6,3,5
          BYTE 3,4,5, 2,8,6, 1,7,9

.code
main PROC
    call Clrscr
    mov edx, OFFSET msgWelcome
    call WriteString
    call LoadHighScore

MenuLoop:
    mov edx, OFFSET msgMenuTitle
    call WriteString
    mov edx, OFFSET msgMenu1
    call WriteString
    mov edx, OFFSET msgMenu4        
    call WriteString
    mov edx, OFFSET msgMenu2
    call WriteString
    mov edx, OFFSET msgMenu5
    call WriteString
    mov edx, OFFSET msgMenu3
    call WriteString
    mov edx, OFFSET msgMenuPrompt
    call WriteString
    call ReadDec

    cmp eax, 1
    je StartTwoPlayer
    cmp eax, 2
    je StartSingle
    cmp eax, 3
    je ShowHigh
    cmp eax, 4
    je rule
    cmp eax, 5
    je DoExit
    jmp MenuLoop

; -------------------- OPTIONS --------------------

rule:
    mov edx, offset msgrules
    call WriteString
    call Crlf
    mov edx, OFFSET msgContinue
    call WriteString
    call ReadChar
    call Clrscr
    jmp MenuLoop
ShowHigh:
    mov edx, OFFSET msgHigh
    call WriteString
    mov eax, highScore
    call WriteDec
    call Crlf
    jmp MenuLoop

StartSingle:                     
    mov gameMode, 1
    mov player1Score, 0
    mov player2Score, 0
    mov currentPlayer, 1
    jmp GameLoop

StartTwoPlayer:
    mov gameMode, 2
    mov player1Score, 0
    mov player2Score, 0
    mov currentPlayer, 1
    jmp GameLoop

DoExit:
    mov edx, OFFSET msgGoodbye
    call WriteString
    invoke ExitProcess, 0

; =================== GAME LOOP ===================
GameLoop:
    call DisplayBoard
    cmp currentPlayer, 1
    je Player1Turn
    mov edx, OFFSET msgTurn2
    call WriteString
    jmp InputRow

Player1Turn:
    mov edx, OFFSET msgTurn1
    call WriteString

InputRow:
    mov edx, OFFSET msgInputRow
    call WriteString
    call ReadDec
    cmp eax, 0
    je EndGame
    mov ebx, eax

    mov edx, OFFSET msgInputCol
    call WriteString
    call ReadDec
    mov esi, eax

    mov edx, OFFSET msgInputNum
    call WriteString
    call ReadDec
    mov edi, eax

    dec ebx
    dec esi
    mov eax, ebx
    imul eax, 9
    add eax, esi
    mov ebx, eax

    mov al, board[ebx]
    cmp al, 0
    jne WrongInput

    mov al, solution[ebx]
    mov edx, edi
    cmp dl, al
    jne WrongInput

    mov board[ebx], dl
    mov edx, OFFSET msgCorrect
    call WriteString

    cmp currentPlayer, 1
    je AddP1
    add player2Score, 4
    jmp SwitchTurn

AddP1:
    add player1Score, 4
    jmp SwitchTurn

WrongInput:
    mov edx, OFFSET msgWrong
    call WriteString
    cmp currentPlayer, 1
    je SubP1
    sub player2Score, 2
    jmp ClampCheck

SubP1:
    sub player1Score, 2

ClampCheck:
    jmp SwitchTurn

SwitchTurn:
    call Crlf
    mov edx, OFFSET msgScore1
    call WriteString
    mov eax, player1Score
    call WriteSignedDec
    call Crlf

    cmp gameMode, 1          
    je GameLoop
    
    mov edx, OFFSET msgScore2
    call WriteString
    mov eax, player2Score
    call WriteSignedDec
    call Crlf

    cmp currentPlayer, 1
    je SetP2
    mov currentPlayer, 1
    jmp GameLoop

SetP2:
    mov currentPlayer, 2
    jmp GameLoop

EndGame:
   
    call Crlf
    mov edx, OFFSET msgWinner
    call WriteString
    mov eax, player1Score
    cmp gameMode, 1
    je SingleEnd
    call Crlf
    mov edx, OFFSET msgScore1
    call WriteString
    mov eax, player1Score
    call WriteSignedDec
    call Crlf
    mov edx, OFFSET msgScore2
    call WriteString
    mov eax, player2Score
    call WriteSignedDec
    call Crlf
    cmp eax, player1Score
    jg P2Wins
    jl P1Wins
    mov edx, OFFSET msgDraw
    call WriteString
    jmp CheckHigh

P1Wins:
    mov edx, OFFSET msgP1Win
    call WriteString
    jmp CheckHigh

P2Wins:
    mov edx, OFFSET msgP2Win
    call WriteString
    jmp CheckHigh

SingleEnd:
    mov edx, OFFSET msgScore1
    call WriteString
    mov eax, player1Score
    call WriteSignedDec
    call Crlf

CheckHigh:
    mov eax, player1Score
    cmp eax, highScore
    jle SkipHigh
    mov highScore, eax
    mov edx, OFFSET msgNewHigh
    call WriteString
    call SaveHighScore

SkipHigh:
    jmp MenuLoop

; ================= DISPLAY BOARD =================
DisplayBoard PROC
    call Crlf
    mov ecx, 9
    mov esi, 0
NextRow:
    mov ebx, 9
NextCol:
    mov al, board[esi]
    cmp al, 0
    jne PrintVal
    mov al, '.'
    call WriteChar
    jmp SkipPrint
PrintVal:
    movzx eax, board[esi]
    call WriteDec
SkipPrint:
    mov al, ' '
    call WriteChar
    inc esi
    dec ebx
    jnz NextCol
    call Crlf
    loop NextRow
    call Crlf
    ret
DisplayBoard ENDP

; ================= LOAD / SAVE SCORE =================
LoadHighScore PROC
    mov edx, OFFSET filename
    call OpenInputFile
    mov fileHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je NoFile
    mov eax, fileHandle
    mov edx, OFFSET asciiBuf
    mov ecx, SIZEOF asciiBuf
    call ReadFromFile
    mov bytesRead, eax
    call CloseFile
    cmp bytesRead, 0
    je NoFile
    xor esi, esi
    xor eax, eax
    xor ebx, ebx
ParseLoop:
    cmp esi, bytesRead
    jae ParseDone
    mov dl, asciiBuf[esi]
    cmp dl, '0'
    jb NotDigit
    cmp dl, '9'
    ja NotDigit
    mov ebx, 1
    imul eax, 10
    sub dl, '0'
    add eax, edx
NotDigit:
    inc esi
    jmp ParseLoop
ParseDone:
    cmp ebx, 0
    je NoFile
    mov highScore, eax
    ret
NoFile:
    mov highScore, 0
    ret
LoadHighScore ENDP

SaveHighScore PROC
    mov eax, highScore
    mov edx, OFFSET asciiBuf
    call WriteDecString

    ; Close file if already open (only call CloseFile when handle != 0)
    cmp fileHandle, 0
    je SkipClose
    mov eax, fileHandle
    call CloseFile
    mov fileHandle, 0
SkipClose:

    mov edx, OFFSET filename
    call CreateOutputFile
    mov fileHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je SaveError
    ; compute length of null-terminated asciiBuf (written by WriteDecString)
    mov esi, OFFSET asciiBuf
    xor ecx, ecx
CalcLen:
    mov al, [esi+ecx]
    cmp al, 0
    je HaveLen
    inc ecx
    jmp CalcLen
HaveLen:

    mov eax, fileHandle
    mov edx, OFFSET asciiBuf
    ; ecx = length (number of bytes to write)
    call WriteToFile
    call CloseFile
    ret

SaveError:
    mov edx, OFFSET msgSaveError
    call WriteString
    ret
SaveHighScore ENDP


; ================= HELPER: SIGNED PRINT =================
WriteSignedDec PROC USES eax ebx ecx edx esi
    mov esi, eax
    cmp esi, 0
    jge Positive
    mov al, '-'
    call WriteChar
    neg esi
Positive:
    mov eax, esi
    call WriteDec
    ret
WriteSignedDec ENDP

WriteDecString PROC USES eax edx ecx esi edi
    mov esi, OFFSET asciiBuf
    mov ecx, 0
    mov ebx, 10
ConvertLoop:
    xor edx, edx
    div ebx
    add dl, '0'
    push dx
    inc ecx
    test eax, eax
    jnz ConvertLoop
WriteDigits:
    pop dx
    mov [esi], dl
    inc esi
    loop WriteDigits
    mov BYTE PTR [esi], 0
    ret 
WriteDecString ENDP
main endp
END main
