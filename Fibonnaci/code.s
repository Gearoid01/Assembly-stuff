default rel

extern GetStdHandle
extern WriteFile
extern ExitProcess

global _start

section .data
fib dq 92                        ; fib(5) == 8.
oflow db "Error, answer too large... (greater than 2^64 - 1)"
oflow_len equ $ - oflow

section .bss
str_buffer resb 20

section .text
_start:
    sub rsp, 40                ; shadow space

    mov rcx, [fib]
    cmp rcx, 0
    je ret_itself
    cmp rcx, 1
    je ret_itself

    mov rbx, 0                  ; fib is > 1.
    mov rdx, 1
    mov r8, 1                   ; index

fib_loop:
    inc r8
    mov rax, rbx
    add rax, rdx

    jo overflow

    cmp r8, rcx                 ; if done, print
    je print

    mov rbx, rdx
    mov rdx, rax
    jmp fib_loop

ret_itself:
    mov rax, rcx

print:
    lea rdi, [str_buffer]        ; convert int to string

    mov rcx, 10
    xor rbx, rbx
    lea rsi, [rdi + 20]

convert_loop:
    xor rdx, rdx
    div rcx

    add dl, '0'
    dec rsi
    mov [rsi], dl

    inc rbx

    test rax, rax
    jnz convert_loop

    mov r8, rbx
    mov r12, rdi                
copy_loop:
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    dec r8
    jnz copy_loop

    jmp syscalls

overflow:
    lea r12, [oflow]
    mov rbx, oflow_len



syscalls:                   ; At this point, r12 = buf, rbx = buf size





    mov rcx, -11               ; STD_OUTPUT_HANDLE
    call GetStdHandle


    mov rcx, rax               ; handle
    mov rdx, r12               ; buffer
    mov r8, rbx                ; length
    lea r9, [rsp+0]            ; bytes written (we dont care)
    mov qword [rsp+32], 0      ; overlapped = NULL
    call WriteFile

    mov rcx, 0
    call ExitProcess