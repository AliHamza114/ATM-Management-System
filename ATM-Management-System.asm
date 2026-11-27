
INCLUDE Irvine32.inc

.data

; ==========================================
; ACCOUNT DATA
; ==========================================

pin DWORD 1234
balance DWORD 5000
attempts DWORD 3

; ==========================================
; FILE HANDLING DATA
; ==========================================

fileName BYTE "account.dat",0
fileHandle DWORD 0
bytesRead DWORD 0

; 24 DWORDs = 96 bytes
; 0 = PIN
; 1 = Balance
; 2 = History Count
; 3 = History Index
; 4-13 = Transaction Types
; 14-23 = Transaction Amounts

fileData DWORD 24 DUP(0)

; ==========================================
; MENU STRINGS
; ==========================================

welcomeMsg BYTE "========== ATM MANAGEMENT SYSTEM ==========",0
loginMsg BYTE "Enter your 4-digit PIN: ",0
wrongPin BYTE "Incorrect PIN!",0
lockedMsg BYTE "Account locked! Too many incorrect attempts.",0
successMsg BYTE "Login successful!",0
attemptMsg BYTE "Attempts remaining: ",0

menuMsg BYTE 0Dh,0Ah,"========== MAIN MENU ==========",0
option1 BYTE "1. Check Balance",0
option2 BYTE "2. Deposit Money",0
option3 BYTE "3. Withdraw Money",0
option4 BYTE "4. Change PIN",0
option5 BYTE "5. Transaction History",0
option6 BYTE "6. Exit",0
choiceMsg BYTE "Enter your choice: ",0

balanceMsg BYTE "Current Balance: Rs. ",0
depositMsg BYTE "Enter amount to deposit: ",0
withdrawMsg BYTE "Enter amount to withdraw: ",0
successDeposit BYTE "Deposit successful!",0
successWithdraw BYTE "Withdrawal successful!",0
insufficientMsg BYTE "Insufficient balance!",0
invalidMsg BYTE "Invalid amount!",0

oldPinMsg BYTE "Enter your current PIN: ",0
newPinMsg BYTE "Enter your new 4-digit PIN: ",0
pinChanged BYTE "PIN changed successfully!",0
pinWrong BYTE "Incorrect current PIN!",0
pinInvalid BYTE "PIN must contain 4 digits!",0

historyMsg BYTE "========== TRANSACTION HISTORY ==========",0
depositLabel BYTE "Deposit: Rs. ",0
withdrawLabel BYTE "Withdrawal: Rs. ",0
pinLabel BYTE "PIN Changed",0
noHistory BYTE "No transactions found.",0

fileError BYTE "File operation failed!",0
exitMsg BYTE "Thank you for using our ATM!",0
invalidChoice BYTE "Invalid menu choice!",0

; ==========================================
; TRANSACTION ARRAYS
; ==========================================

historyType DWORD 10 DUP(0)
historyAmount DWORD 10 DUP(0)

histCount DWORD 0
histIndex DWORD 0

displayIndex DWORD 0
counter DWORD 0

pendingType DWORD 0
pendingAmount DWORD 0

.code

; ==========================================
; MAIN PROCEDURE
; ==========================================

main PROC

    call Clrscr

    mov edx, OFFSET welcomeMsg
    call WriteString
    call Crlf
    call Crlf

    call LoadData

    call Login

    cmp eax, 1
    jne ProgramEnd

MenuLoop:

    call Crlf

    mov edx, OFFSET menuMsg
    call WriteString
    call Crlf

    mov edx, OFFSET option1
    call WriteString
    call Crlf

    mov edx, OFFSET option2
    call WriteString
    call Crlf

    mov edx, OFFSET option3
    call WriteString
    call Crlf

    mov edx, OFFSET option4
    call WriteString
    call Crlf

    mov edx, OFFSET option5
    call WriteString
    call Crlf

    mov edx, OFFSET option6
    call WriteString
    call Crlf

    mov edx, OFFSET choiceMsg
    call WriteString

    call ReadInt

    cmp eax, 1
    je BalanceOption

    cmp eax, 2
    je DepositOption

    cmp eax, 3
    je WithdrawOption

    cmp eax, 4
    je ChangePinOption

    cmp eax, 5
    je HistoryOption

    cmp eax, 6
    je ExitOption

    mov edx, OFFSET invalidChoice
    call WriteString
    call Crlf

    jmp MenuLoop

BalanceOption:

    call CheckBalance
    jmp MenuLoop

DepositOption:

    call DepositMoney
    jmp MenuLoop

WithdrawOption:

    call WithdrawMoney
    jmp MenuLoop

ChangePinOption:

    call ChangePin
    jmp MenuLoop

HistoryOption:

    call ShowHistory
    jmp MenuLoop

ExitOption:

    call SaveData

    mov edx, OFFSET exitMsg
    call Crlf
    call WriteString
    call Crlf

ProgramEnd:

    exit

main ENDP


; ==========================================
; LOGIN PROCEDURE
; ==========================================

Login PROC

LoginAgain:

    mov edx, OFFSET loginMsg
    call WriteString

    call ReadInt

    cmp eax, pin
    je LoginSuccess

    dec attempts

    mov edx, OFFSET wrongPin
    call WriteString
    call Crlf

    cmp attempts, 0
    je AccountLocked

    mov edx, OFFSET attemptMsg
    call WriteString

    mov eax, attempts
    call WriteDec
    call Crlf

    jmp LoginAgain

LoginSuccess:

    mov eax, 1

    mov edx, OFFSET successMsg
    call WriteString
    call Crlf

    ret

AccountLocked:

    mov edx, OFFSET lockedMsg
    call WriteString
    call Crlf

    mov eax, 0

    ret

Login ENDP


; ==========================================
; CHECK BALANCE
; ==========================================

CheckBalance PROC

    mov edx, OFFSET balanceMsg
    call WriteString

    mov eax, balance
    call WriteDec

    call Crlf

    ret

CheckBalance ENDP


; ==========================================
; DEPOSIT MONEY
; ==========================================

DepositMoney PROC

    mov edx, OFFSET depositMsg
    call WriteString

    call ReadInt

    cmp eax, 0
    jle InvalidDeposit

    add balance, eax

    mov pendingType, 1
    mov pendingAmount, eax

    call AddHistory
    call SaveData

    mov edx, OFFSET successDeposit
    call WriteString
    call Crlf

    ret

InvalidDeposit:

    mov edx, OFFSET invalidMsg
    call WriteString
    call Crlf

    ret

DepositMoney ENDP


; ==========================================
; WITHDRAW MONEY
; ==========================================

WithdrawMoney PROC

    mov edx, OFFSET withdrawMsg
    call WriteString

    call ReadInt

    cmp eax, 0
    jle InvalidWithdraw

    cmp eax, balance
    jg InsufficientBalance

    sub balance, eax

    mov pendingType, 2
    mov pendingAmount, eax

    call AddHistory
    call SaveData

    mov edx, OFFSET successWithdraw
    call WriteString
    call Crlf

    ret

InsufficientBalance:

    mov edx, OFFSET insufficientMsg
    call WriteString
    call Crlf

    ret

InvalidWithdraw:

    mov edx, OFFSET invalidMsg
    call WriteString
    call Crlf

    ret

WithdrawMoney ENDP


; ==========================================
; CHANGE PIN
; ==========================================

ChangePin PROC

    mov edx, OFFSET oldPinMsg
    call WriteString

    call ReadInt

    cmp eax, pin
    jne WrongCurrentPin

    mov edx, OFFSET newPinMsg
    call WriteString

    call ReadInt

    cmp eax, 1000
    jl InvalidNewPin

    cmp eax, 9999
    jg InvalidNewPin

    mov pin, eax

    mov pendingType, 3
    mov pendingAmount, 0

    call AddHistory
    call SaveData

    mov edx, OFFSET pinChanged
    call WriteString
    call Crlf

    ret

WrongCurrentPin:

    mov edx, OFFSET pinWrong
    call WriteString
    call Crlf

    ret

InvalidNewPin:

    mov edx, OFFSET pinInvalid
    call WriteString
    call Crlf

    ret

ChangePin ENDP


; ==========================================
; ADD TRANSACTION TO HISTORY
; ==========================================

AddHistory PROC

    mov esi, histIndex

    mov eax, pendingType
    mov historyType[esi*4], eax

    mov eax, pendingAmount
    mov historyAmount[esi*4], eax

    inc histIndex

    cmp histIndex, 10
    jl IndexCorrect

    mov histIndex, 0

IndexCorrect:

    cmp histCount, 10
    jge HistoryFull

    inc histCount

HistoryFull:

    ret

AddHistory ENDP


; ==========================================
; DISPLAY TRANSACTION HISTORY
; ==========================================

ShowHistory PROC

    mov edx, OFFSET historyMsg
    call WriteString
    call Crlf

    cmp histCount, 0
    je EmptyHistory

    mov counter, 0

    cmp histCount, 10
    je StartFromOldest

    mov displayIndex, 0
    jmp DisplayLoop

StartFromOldest:

    mov eax, histIndex
    mov displayIndex, eax

DisplayLoop:

    mov esi, displayIndex

    mov eax, historyType[esi*4]

    cmp eax, 1
    je DisplayDeposit

    cmp eax, 2
    je DisplayWithdrawal

    cmp eax, 3
    je DisplayPinChange

    jmp NextTransaction

DisplayDeposit:

    mov edx, OFFSET depositLabel
    call WriteString

    mov eax, historyAmount[esi*4]
    call WriteDec
    call Crlf

    jmp NextTransaction

DisplayWithdrawal:

    mov edx, OFFSET withdrawLabel
    call WriteString

    mov eax, historyAmount[esi*4]
    call WriteDec
    call Crlf

    jmp NextTransaction

DisplayPinChange:

    mov edx, OFFSET pinLabel
    call WriteString
    call Crlf

NextTransaction:

    inc counter
    inc displayIndex

    cmp displayIndex, 10
    jl NoWrap

    mov displayIndex, 0

NoWrap:

    mov eax, counter
    cmp eax, histCount
    jl DisplayLoop

    ret

EmptyHistory:

    mov edx, OFFSET noHistory
    call WriteString
    call Crlf

    ret

ShowHistory ENDP


; ==========================================
; SAVE DATA TO FILE
; ==========================================

SaveData PROC

    ; Copy account information into fileData

    mov eax, pin
    mov fileData[0], eax

    mov eax, balance
    mov fileData[4], eax

    mov eax, histCount
    mov fileData[8], eax

    mov eax, histIndex
    mov fileData[12], eax

    ; Copy transaction types

    mov esi, 0

SaveTypeLoop:

    mov eax, historyType[esi*4]
    mov fileData[esi*4+16], eax

    inc esi

    cmp esi, 10
    jl SaveTypeLoop

    ; Copy transaction amounts

    mov esi, 0

SaveAmountLoop:

    mov eax, historyAmount[esi*4]
    mov fileData[esi*4+56], eax

    inc esi

    cmp esi, 10
    jl SaveAmountLoop

    ; Create or overwrite file

    mov edx, OFFSET fileName
    call CreateOutputFile

    cmp eax, -1
    je FileSaveError

    mov fileHandle, eax

    ; Write 96 bytes into file

    mov eax, fileHandle
    mov edx, OFFSET fileData
    mov ecx, SIZEOF fileData

    call WriteToFile

    ; Close file

    mov eax, fileHandle
    call CloseFile

    ret

FileSaveError:

    mov edx, OFFSET fileError
    call WriteString
    call Crlf

    ret

SaveData ENDP


; ==========================================
; LOAD DATA FROM FILE
; ==========================================

LoadData PROC

    ; Open existing file

    mov edx, OFFSET fileName
    call OpenInputFile

    cmp eax, -1
    je CreateDefaultFile

    mov fileHandle, eax

    ; Read file contents

    mov eax, fileHandle
    mov edx, OFFSET fileData
    mov ecx, SIZEOF fileData

    call ReadFromFile

    mov bytesRead, eax

    ; Close file

    mov eax, fileHandle
    call CloseFile

    ; Check if complete data was read

    cmp bytesRead, SIZEOF fileData
    jne CreateDefaultFile

    ; Validate stored history information

    mov eax, fileData[8]
    cmp eax, 10
    ja InvalidFileData

    mov eax, fileData[12]
    cmp eax, 10
    jae InvalidFileData

    ; Load PIN and balance

    mov eax, fileData[0]
    mov pin, eax

    mov eax, fileData[4]
    mov balance, eax

    mov eax, fileData[8]
    mov histCount, eax

    mov eax, fileData[12]
    mov histIndex, eax

    ; Load transaction types

    mov esi, 0

LoadTypeLoop:

    mov eax, fileData[esi*4+16]
    mov historyType[esi*4], eax

    inc esi

    cmp esi, 10
    jl LoadTypeLoop

    ; Load transaction amounts

    mov esi, 0

LoadAmountLoop:

    mov eax, fileData[esi*4+56]
    mov historyAmount[esi*4], eax

    inc esi

    cmp esi, 10
    jl LoadAmountLoop

    ret

CreateDefaultFile:

    ; Use initial account information

    call SaveData

    ret

InvalidFileData:

    call ResetAccount
    call SaveData

    ret

LoadData ENDP


; ==========================================
; RESET ACCOUNT DATA
; ==========================================

ResetAccount PROC

    mov pin, 1234
    mov balance, 5000

    mov histCount, 0
    mov histIndex, 0

    mov esi, 0

ResetLoop:

    mov historyType[esi*4], 0
    mov historyAmount[esi*4], 0

    inc esi

    cmp esi, 10
    jl ResetLoop

    ret

ResetAccount ENDP

END main
