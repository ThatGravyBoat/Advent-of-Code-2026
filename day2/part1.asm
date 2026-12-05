DEFAULT REL

SYS_OPEN equ 2
SYS_READ equ 0
SYS_EXIT equ 60
SYS_WRITE equ 1
STDOUT equ 1

section .bss
    buffer resb 1
    sysout resb 21

section .data
    file db "input.txt", 0

section .text
    global _start

_start:
    xor r12, r12 ; We will use r12 to store the distance
    xor r13, r13 ; We will use r13 to store the current position
    xor r14, r14 ; We will use r14 to store the target position

    mov rax, SYS_OPEN
    mov rdi, file
    mov rsi, 0
    mov rdx, 0
    syscall

    cmp rax, 0
    jl error

    mov r15, rax

    jmp read

read:
    mov rax, SYS_READ
    mov rdi, r15
    mov rsi, buffer
    mov rdx, 1
    syscall

    cmp rax, 0
    jle done

    mov dil, [buffer]
    call parse
    mov r14, rax

    call get_distance

    add r12, rax
    mov r13, r14

    jmp read

get_distance:
    mov rcx, 6
    sub rcx, r13
    add rcx, r14
    mov rax, rcx

    xor rdx, rdx
    mov rcx, 6
    div rcx

    test rdx, rdx
    cmovz rdx, rcx

    mov rax, rdx

    ret

parse:
    ; r=0,o=1,y=2,g=3,b=4,v=5
    cmp dil, 'r'
    je parse_r
    cmp dil, 'o'
    je parse_o
    cmp dil, 'y'
    je parse_y
    cmp dil, 'g'
    je parse_g
    cmp dil, 'b'
    je parse_b
    cmp dil, 'v'
    je parse_v
    ret

parse_r:
    mov rax, 0
    ret

parse_o:
    mov rax, 1
    ret

parse_y:
    mov rax, 2
    ret

parse_g:
    mov rax, 3
    ret

parse_b:
    mov rax, 4
    ret

parse_v:
    mov rax, 5
    ret

done:
    mov rax, r12
    mov rbx, 10
    lea rsi, [sysout + 20]
    mov byte [rsi], 10
    mov rcx, 1

    call done_print

done_print:
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    inc rcx
    test rax, rax
    jnz done_print

    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rdx, rcx
    syscall

    mov rax, SYS_EXIT
    mov rdi, 0
    syscall

error:
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall
