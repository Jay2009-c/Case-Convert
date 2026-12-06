; Micro Project: Convert a string to upper case and to lower case
; Processor : 8086   | Assembler: MASM / TASM (DOS, INT 21h)
;
; Logic:
;   ASCII 'a'-'z' = 61h-7Ah, ASCII 'A'-'Z' = 41h-5Ah
;   Difference between them is 20h
;   Lower -> Upper : subtract 20h (only if char is 'a'..'z')
;   Upper -> Lower : add 20h      (only if char is 'A'..'Z')
;   Other characters (digits, spaces, symbols) are left unchanged.

.model small
.stack 100h

.data
    orig   db 'Hello World 123$'       ; given string ('$' marks the end)
    upstr  db 20 dup('$')              ; result: upper case
    lowstr db 20 dup('$')              ; result: lower case

    m1     db 'Original   : $'
    m2     db 'Upper case : $'
    m3     db 'Lower case : $'
    nl     db 0Dh, 0Ah, '$'

.code
main proc
    mov ax, @data
    mov ds, ax

    ; ---------- Convert to UPPER case ----------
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

    ; ---------- Convert to LOWER case ----------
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

    ; ---------- Display results ----------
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

    ; ---------- Exit to DOS ----------
    mov ah, 4Ch
    int 21h
main endp
end main
