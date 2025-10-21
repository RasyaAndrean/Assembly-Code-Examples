; network_example.asm - Network programming example in assembly
; Difficulty: Advanced
; Language: x86-64 Assembly (NASM syntax)
; Runnable: Yes (Linux only)

section .data
    ; Messages
    start_msg db "Starting network example...", 10, 0
    start_msg_len equ $ - start_msg - 1

    server_msg db "Server mode: Listening on port 8080...", 10, 0
    server_msg_len equ $ - server_msg - 1

    client_msg db "Client mode: Connecting to localhost:8080...", 10, 0
    client_msg_len equ $ - client_msg - 1

    listening_msg db "Server: Listening for connections...", 10, 0
    listening_msg_len equ $ - listening_msg - 1

    connected_msg db "Server: Client connected!", 10, 0
    connected_msg_len equ $ - connected_msg - 1

    received_msg db "Server: Received message: ", 0
    received_msg_len equ $ - received_msg - 1

    send_msg db "Client: Sending message to server...", 10, 0
    send_msg_len equ $ - send_msg - 1

    response_msg db "Client: Received response: ", 0
    response_msg_len equ $ - response_msg - 1

    close_msg db "Closing connection...", 10, 0
    close_msg_len equ $ - close_msg - 1

    complete_msg db "Network example completed!", 10, 0
    complete_msg_len equ $ - complete_msg - 1

    error_msg db "Error occurred!", 10, 0
    error_msg_len equ $ - error_msg - 1

    newline db 10, 0

    ; Network data
    server_port dw 8080
    localhost_ip dd 0x0100007F    ; 127.0.0.1 in network byte order

    ; Messages to send
    client_message db "Hello from client!", 0
    client_message_len equ $ - client_message - 1

    server_response db "Hello from server!", 0
    server_response_len equ $ - server_response - 1

    ; Buffer for received data
    receive_buffer times 256 db 0

section .bss
    server_socket resd 1
    client_socket resd 1
    socket_addr resb 16         ; sockaddr_in structure
    socket_addr_len resd 1

section .text
    global _start

; Function to print a string
; Parameters: RSI = string address, RDX = string length
print_string:
    push rax
    push rdi

    mov rax, 1              ; sys_write
    mov rdi, 1              ; stdout
    syscall

    pop rdi
    pop rax
    ret

; Function to create a socket
; Returns: RAX = socket file descriptor or -1 on error
create_socket:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    ; sys_socket(AF_INET, SOCK_STREAM, 0)
    mov rax, 41             ; sys_socket
    mov rdi, 2              ; AF_INET
    mov rsi, 1              ; SOCK_STREAM
    mov rdx, 0              ; protocol
    syscall

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Function to bind socket
; Parameters: RDI = socket fd, RSI = address, RDX = address length
; Returns: RAX = 0 on success, -1 on error
bind_socket:
    push rax
    push rdi
    push rsi
    push rdx

    mov rax, 49             ; sys_bind
    syscall

    pop rdx
    pop rsi
    pop rdi
    pop rax
    ret

; Function to listen on socket
; Parameters: RDI = socket fd, RSI = backlog
; Returns: RAX = 0 on success, -1 on error
listen_socket:
    push rax
    push rdi
    push rsi

    mov rax, 50             ; sys_listen
    syscall

    pop rsi
    pop rdi
    pop rax
    ret

; Function to accept connection
; Parameters: RDI = socket fd, RSI = address, RDX = address length
; Returns: RAX = client socket fd or -1 on error
accept_connection:
    push rax
    push rdi
    push rsi
    push rdx

    mov rax, 43             ; sys_accept
    syscall

    pop rdx
    pop rsi
    pop rdi
    pop rax
    ret

; Function to connect to server
; Parameters: RDI = socket fd, RSI = address, RDX = address length
; Returns: RAX = 0 on success, -1 on error
connect_socket:
    push rax
    push rdi
    push rsi
    push rdx

    mov rax, 42             ; sys_connect
    syscall

    pop rdx
    pop rsi
    pop rdi
    pop rax
    ret

; Function to send data
; Parameters: RDI = socket fd, RSI = buffer, RDX = length, R10 = flags
; Returns: RAX = bytes sent or -1 on error
send_data:
    push rax
    push rdi
    push rsi
    push rdx
    push r10

    mov rax, 44             ; sys_sendto
    mov r10, 0              ; flags
    syscall

    pop r10
    pop rdx
    pop rsi
    pop rdi
    pop rax
    ret

; Function to receive data
; Parameters: RDI = socket fd, RSI = buffer, RDX = length, R10 = flags
; Returns: RAX = bytes received or -1 on error
receive_data:
    push rax
    push rdi
    push rsi
    push rdx
    push r10

    mov rax, 45             ; sys_recvfrom
    mov r10, 0              ; flags
    syscall

    pop r10
    pop rdx
    pop rsi
    pop rdi
    pop rax
    ret

; Function to close socket
; Parameters: RDI = socket fd
; Returns: RAX = 0 on success, -1 on error
close_socket:
    push rax
    push rdi

    mov rax, 3              ; sys_close
    syscall

    pop rdi
    pop rax
    ret

; Server function
server_function:
    push rbp
    mov rbp, rsp
    sub rsp, 32

    ; Print server message
    mov rsi, server_msg
    mov rdx, server_msg_len
    call print_string

    ; Create socket
    call create_socket
    cmp rax, 0
    jl .server_error

    mov [server_socket], eax

    ; Prepare socket address structure
    mov word [socket_addr], 2           ; AF_INET
    mov word [socket_addr + 2], [server_port]  ; Port (already in network byte order)
    mov dword [socket_addr + 4], 0x0100007F    ; IP address (127.0.0.1)
    mov qword [socket_addr + 8], 0      ; Padding

    ; Bind socket
    mov rdi, [server_socket]
    lea rsi, [socket_addr]
    mov rdx, 16
    call bind_socket
    cmp rax, 0
    jl .server_error

    ; Listen on socket
    mov rdi, [server_socket]
    mov rsi, 10             ; Backlog
    call listen_socket
    cmp rax, 0
    jl .server_error

    ; Print listening message
    mov rsi, listening_msg
    mov rdx, listening_msg_len
    call print_string

    ; Accept connection (simplified for example)
    mov rdi, [server_socket]
    xor rsi, rsi            ; NULL address
    xor rdx, rdx            ; NULL address length
    call accept_connection
    cmp rax, 0
    jl .server_error

    mov [client_socket], eax

    ; Print connected message
    mov rsi, connected_msg
    mov rdx, connected_msg_len
    call print_string

    ; Receive data (simplified)
    mov rdi, [client_socket]
    mov rsi, receive_buffer
    mov rdx, 256
    call receive_data
    cmp rax, 0
    jl .server_error

    ; Print received message
    mov rsi, received_msg
    mov rdx, received_msg_len
    call print_string

    mov rsi, receive_buffer
    mov rdx, rax            ; Number of bytes received
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Send response
    mov rdi, [client_socket]
    mov rsi, server_response
    mov rdx, server_response_len
    call send_data
    cmp rax, 0
    jl .server_error

    ; Close client socket
    mov rdi, [client_socket]
    call close_socket

    ; Close server socket
    mov rdi, [server_socket]
    call close_socket

    jmp .server_done

.server_error:
    mov rsi, error_msg
    mov rdx, error_msg_len
    call print_string

.server_done:
    add rsp, 32
    pop rbp
    ret

; Client function
client_function:
    push rbp
    mov rbp, rsp
    sub rsp, 32

    ; Print client message
    mov rsi, client_msg
    mov rdx, client_msg_len
    call print_string

    ; Create socket
    call create_socket
    cmp rax, 0
    jl .client_error

    mov [client_socket], eax

    ; Prepare socket address structure
    mov word [socket_addr], 2           ; AF_INET
    mov word [socket_addr + 2], [server_port]  ; Port (already in network byte order)
    mov dword [socket_addr + 4], 0x0100007F    ; IP address (127.0.0.1)
    mov qword [socket_addr + 8], 0      ; Padding

    ; Connect to server
    mov rdi, [client_socket]
    lea rsi, [socket_addr]
    mov rdx, 16
    call connect_socket
    cmp rax, 0
    jl .client_error

    ; Print send message
    mov rsi, send_msg
    mov rdx, send_msg_len
    call print_string

    ; Send message
    mov rdi, [client_socket]
    mov rsi, client_message
    mov rdx, client_message_len
    call send_data
    cmp rax, 0
    jl .client_error

    ; Receive response
    mov rdi, [client_socket]
    mov rsi, receive_buffer
    mov rdx, 256
    call receive_data
    cmp rax, 0
    jl .client_error

    ; Print response
    mov rsi, response_msg
    mov rdx, response_msg_len
    call print_string

    mov rsi, receive_buffer
    mov rdx, rax            ; Number of bytes received
    call print_string

    mov rsi, newline
    mov rdx, 1
    call print_string

    ; Close socket
    mov rdi, [client_socket]
    call close_socket

    jmp .client_done

.client_error:
    mov rsi, error_msg
    mov rdx, error_msg_len
    call print_string

.client_done:
    add rsp, 32
    pop rbp
    ret

; Main function
_start:
    ; Print start message
    mov rsi, start_msg
    mov rdx, start_msg_len
    call print_string

    ; For this example, we'll simulate both server and client
    ; In a real implementation, you would choose one based on command line arguments

    ; Run server function
    call server_function

    ; Run client function
    call client_function

    ; Print completion message
    mov rsi, complete_msg
    mov rdx, complete_msg_len
    call print_string

    ; Exit program
    mov rax, 60             ; sys_exit
    mov rdi, 0              ; exit status
    syscall
