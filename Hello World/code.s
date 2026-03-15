default rel

extern GetStdHandle
extern WriteFile
extern ExitProcess

global _start

section .data
msg db "Hello, world!"
msglen equ $ - msg

section .text
_start:
    sub rsp, 40                ; shadow space

    mov rcx, -11               ; STD_OUTPUT_HANDLE
    call GetStdHandle


    mov rcx, rax               ; handle
    lea rdx, [msg]             ; buffer
    mov r8, msglen             ; length
    lea r9, [rsp+0]            ; bytes written (we dont care)
    mov qword [rsp+32], 0      ; overlapped = NULL
    call WriteFile

    mov rcx, 0
    call ExitProcess