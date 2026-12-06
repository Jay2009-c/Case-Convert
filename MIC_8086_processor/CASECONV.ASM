; Micro Project: Convert a user-input string to upper case and lower case
; Processor : 8086   | Assembler: MASM / TASM (DOS, INT 21h)

.model small
.stack 100h

.data
    prompt db 'Enter a string (max 48 chars): $'
    
    ; Input buffer structure for INT 21h / AH=0Ah
    maxLen db 50                       ; Byte 0: Max buffer size
    actLen db ?                        ; Byte 1: Actual chars read (filled by DOS)
    orig   db 50 dup('$')              ; Byte 2+: Actual string characters

    upstr  db 50 dup('$')              ; Result: upper case
    lowstr db 50 dup('$')              ; Result: lower case

    m1     db 'Original   : $'
    m2     db 'Upper case : $'
    m3     db 'Lower case : $'
    nl     db 0Dh, 0Ah, '$'

.code
main proc
    mov ax, @data
    mov ds, ax

    ; ---------- 1. Ask for and Read User Input ----------
    lea dx, prompt
    mov ah, 09h
    int 21h

    lea dx, maxLen                     ; DX must point to the start of the buffer (maxLen)
    mov ah, 0Ah                        ; DOS Buffered Input function
    int 21h

    ; Replace the Enter key (0Dh) at the end of input with '$'
    mov bl, actLen                     ; Get count of characters typed
    mov bh, 0
    mov orig[bx], '$'                  ; Terminate string with '$' for AH=09h printing

    ; Print a newline after user presses Enter
    lea dx, nl
    mov ah, 09h
    int 21h

    ; ---------- 2. Convert to UPPER case ----------
    lea si, orig
    lea di, upstr
up_loop:
    mov al, [si]
    cmp al, '$'                        ; end of string?
    je  up_done
    cmp al, 'a'
    jb  up_store                       ; below 'a' -> not lower case
    cmp al, 'z'
    ja  up_store                       ; above 'z' -> not lower case
    sub al, 20h                        ; convert to upper case
up_store:
    mov [di], al
    inc si
    inc di
    jmp up_loop
up_done:
    mov byte ptr [di], '$'

    ; ---------- 3. Convert to LOWER case ----------
    lea si, orig
    lea di, lowstr
lo_loop:
    mov al, [si]
    cmp al, '$'
    je  lo_done
    cmp al, 'A'
    jb  lo_store
    cmp al, 'Z'
    ja  lo_store
    add al, 20h                        ; convert to lower case
lo_store:
    mov [di], al
    inc si
    inc di
    jmp lo_loop
lo_done:
    mov byte ptr [di], '$'

    ; ---------- 4. Display results ----------
    lea dx, m1
    mov ah, 09h
    int 21h
    lea dx, orig
    mov ah, 09h
    int 21h
    lea dx, nl
    mov ah, 09h
    int 21h

    lea dx, m2
    mov ah, 09h
    int 21h
    lea dx, upstr
    mov ah, 09h
    int 21h
    lea dx, nl
    mov ah, 09h
    int 21h

    lea dx, m3
    mov ah, 09h
    int 21h
    lea dx, lowstr
    mov ah, 09h
    int 21h
    lea dx, nl
    mov ah, 09h
    int 21h

    ; ---------- 5. Exit to DOS ----------
    mov ah, 4Ch
    int 21h
main endp
end main
