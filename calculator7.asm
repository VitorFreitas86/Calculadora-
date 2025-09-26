; Trabalho Arquitetura de Computadores
; 
;   20141477 - Fernando Simões
;   20241067 - Vitor Freitas
;   20240628 - Cláudio Fonseca 



section .data
    dec_hex_prompt  db "Operar em hexadecimal (h) ou decimal (d)? ", 0
    op_prompt       db "Escolha a operacao (+ - * /): ", 0
    prompt1         db "Primeiro número: ", 0
    prompt2         db "Segundo número: ", 0
    result_msg_hex  db "Resultado (hex): ", 0
    result_msg_dec  db "Resultado (dec): ", 0
    resto_msg   db ", Resto: ", 0
    newline         db 10
    div_zero_msg    db "Erro: Divisao por zero!", 10, 0
    sub_neg_msg     db "Números negativos não são suportados de momento", 10, 0

section .bss
    dec_hex resb 4
    op      resb 4
    num1    resb 32
    num2    resb 32
    result  resb 64
    resto   resb 64

section .text
    global main

main:
    mov rsi, dec_hex_prompt
    ;push byte[dec_hex_prompt]
    ;push byte[ldec_hex_prompt]
    call print_string

    mov rsi, dec_hex
    call read_input
    call remove_newline

    mov rsi, op_prompt
    call print_string

    mov rsi, op
    call read_input
    call remove_newline

    mov rsi, prompt1
    call print_string

    
    mov rsi, num1
    call read_input
    call remove_newline

    mov rsi, prompt2
    call print_string

    
    mov rsi, num2
    call read_input
    call remove_newline

    mov al, [dec_hex]
    cmp al, 'h'
    je modo_hex
    cmp al, 'H'
    je modo_hex
    cmp al, 'd'
    je modo_dec
    cmp al, 'D'
    je modo_dec
    jmp exit

modo_hex:
    mov rsi, num1
    call hex_to_int
    mov r12, rax

    mov rsi, num2
    call hex_to_int
    mov r13, rax

    mov al, [op]
    jmp op_hex

modo_dec:
    mov rsi, num1
    call dec_to_int
    mov r12, rax

    mov rsi, num2
    call dec_to_int
    mov r13, rax

    mov al, [op]
    jmp op_dec

op_hex:
    cmp al, '+'
    je hex_add
    cmp al, '-'
    je hex_sub
    cmp al, '*'
    je hex_mul
    cmp al, '/'
    je hex_div
    jmp exit

;call_hex_div:
;    call hex_div
;    jmp exit

hex_add:
    mov rax, r12
    add rax, r13
    jmp print_result_hex

hex_sub:
    mov rax, r12
    cmp rax, r13
    jnge negativo_error
    sub rax, r13
    jmp print_result_hex

hex_mul:
    mov rax, r12
    imul rax, r13
    jmp print_result_hex

hex_div:
    cmp r13, 0
    je div_zero_error

    xor rdx, rdx   
    mov rax, r12        
    div r13             ; rax = quociente, rdx = resto

    mov r14, rdx        ; guarda o resto em r14

    ; passa o quociente para hexadecimal
    mov rdi, result
    call int_to_hex

    ; mostra o resultado
    mov rsi, result_msg_hex
    call print_string
    mov rsi, result
    call print_string

    ; apresenta o resto
    mov rsi, resto_msg
    call print_string
    mov rax, r14        
    mov rdi, resto
    call int_to_hex
    mov rsi, resto
    call print_string

    jmp exit


print_result_hex:
    mov rdi, result
    call int_to_hex
    mov rsi, result_msg_hex
    call print_string
    mov rsi, result
    call print_string
    jmp exit

op_dec:
    cmp al, '+'
    je dec_add
    cmp al, '-'
    je dec_sub
    cmp al, '*'
    je dec_mul
    cmp al, '/'
    je dec_div
    jmp exit

dec_add:
    mov rax, r12
    add rax, r13
    jmp print_result_dec

dec_sub:
    mov rax, r12
    cmp rax, r13
    jnge negativo_error
    sub rax, r13
    jmp print_result_dec

dec_mul:
    mov rax, r12
    imul rax, r13
    jmp print_result_dec

dec_div:
    cmp r13, 0
    je div_zero_error

    xor rdx, rdx
    mov rax, r12
    div r13  
    mov r14, rdx    

    ; passa quociente para decimal
    mov rdi, result
    call int_to_dec

    ; mostra resultado
    mov rsi, result_msg_dec
    call print_string
    mov rsi, result
    call print_string

    mov rsi, resto_msg
    call print_string
    mov rax, r14    
    mov rdi, resto
    call int_to_dec
    mov rsi, resto
    call print_string

    jmp exit


print_result_dec:
    mov rdi, result
    call int_to_dec
    mov rsi, result_msg_dec
    call print_string
    mov rsi, result
    call print_string
    jmp exit

div_zero_error:
    mov rsi, div_zero_msg
    call print_string
    jmp exit

negativo_error:
    mov rsi, sub_neg_msg
    call print_string
    jmp exit

exit:
    mov rsi, newline
    mov rdx, 1
    mov rax, 1
    mov rdi, 1
    syscall
    mov rax, 60
    xor rdi, rdi
    syscall

hex_to_int:
    xor rax, rax
.next_hex:
    mov dl, [rsi]
    cmp dl, 0
    je .done
    cmp dl, 10
    je .done
    cmp dl, '-'
    je negativo_error
    cmp dl, '0'
    jb .done
    cmp dl, '9'
    jbe .digito
    cmp dl, 'a'
    jb .done
    cmp dl, 'f'
    jbe .lower_hex
    cmp dl, 'A'
    jb .done
    cmp dl, 'F'
    jbe .upper_hex
    jmp .done
.digito:
    sub dl, '0'
    jmp .add_digit
.lower_hex:
    sub dl, 'a' - 10
    jmp .add_digit
.upper_hex:
    sub dl, 'A' - 10
.add_digit:
    imul rax, rax, 16
    add rax, rdx
    inc rsi
    jmp .next_hex
.done:
    ret

dec_to_int:
    xor rax, rax
.next_dec:
    mov dl, [rsi]
    cmp dl, 0
    je .done_dec
    cmp dl, 10
    je .done_dec
    cmp dl, '-'
    je negativo_error
    cmp dl, '0'
    jb .done_dec
    cmp dl, '9'
    ja .done_dec
    sub dl, '0'
    imul rax, rax, 10
    add rax, rdx
    inc rsi
    jmp .next_dec
.done_dec:
    ret

int_to_dec:
    mov rbx, rdi
    test rax, rax
    jnz .convert_dec
    mov byte [rdi], '0'
    mov byte [rdi+1], 0
    ret
.convert_dec:
    mov rsi, rdi
    add rsi, 63
    mov byte [rsi], 0
.loop_dec:
    dec rsi
    xor rdx, rdx
    mov rcx, 10
    div rcx
    add dl, '0'
    mov [rsi], dl
    test rax, rax
    jnz .loop_dec
    mov rdi, rbx
.copy_loop_dec:
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    test al, al
    jnz .copy_loop_dec
    ret

int_to_hex:
    mov rbx, rdi
    test rax, rax
    jnz .convert_hex
    mov byte [rdi], '0'
    mov byte [rdi+1], 0
    ret
.convert_hex:
    mov rsi, rdi
    add rsi, 63
    mov byte [rsi], 0
.loop_hex:
    dec rsi
    xor rdx, rdx
    mov rcx, 16
    div rcx
    cmp dl, 9
    jbe .digito_hex
    add dl, 'A' - 10
    jmp .store_hex
.digito_hex:
    add dl, '0'
.store_hex:
    mov [rsi], dl
    test rax, rax
    jnz .loop_hex
    mov rdi, rbx
.copy_loop_hex:
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    test al, al
    jnz .copy_loop_hex
    ret

print_string:
    push rax
    push rdi
    push rdx
    call string_len
    mov rdx, rax
    mov rax, 1
    mov rdi, 1
    syscall
    pop rdx
    pop rdi
    pop rax
    ret

string_len:
    xor rax, rax
.loop_string_len:
    cmp byte [rsi + rax], 0
    je .done_string_len
    inc rax
    jmp .loop_string_len
.done_string_len:
    ret

remove_newline:
.loop_clean:
    mov al, [rsi]
    cmp al, 0
    je .done_clean
    cmp al, 10
    je .replace_clean
    inc rsi
    jmp .loop_clean
.replace_clean:
    mov byte [rsi], 0
.done_clean:
    ret

read_input:
    mov rax, 0
    mov rdi, 0
    mov rdx, 31
    syscall
    mov byte [rsi + rax], 0
    ret
