org 0x100

section .data

SCREEN_WIDTH    equ 80
SCREEN_HEIGHT   equ 25
BRICK_ROWS      equ 4
BRICKS_PER_ROW  equ 10
BRICK_WIDTH     equ 8               ; 10 bricks x 8 columns = full 80 columns
PADDLE_WIDTH    equ 8
INITIAL_LIVES   equ 3
VIDEO_MEM       equ 0xB800

STATE_PLAYING   equ 0               ; values of game_state
STATE_EXIT      equ 1
STATE_REPLAY    equ 2

POWERUP_NONE        equ 0
POWERUP_BIG_PADDLE  equ 1
POWERUP_DOUBLE_PTS  equ 2
POWERUP_EXTRA_LIFE  equ 3

COLOR_BRICK_ROW1 equ 0x1C
COLOR_BRICK_ROW2 equ 0x1E
COLOR_BRICK_ROW3 equ 0x1A
COLOR_BRICK_ROW4 equ 0x1B
COLOR_PADDLE    equ 0x1F
COLOR_BALL      equ 0x1F
COLOR_TEXT      equ 0x07
COLOR_SCORE     equ 0x0E
COLOR_POWERUP   equ 0x1D
COLOR_START     equ 0xAF            ; white on green, blinking
COLOR_BOX       equ 0x09

CHAR_BRICK      equ 0xDB
CHAR_HALF       equ 0xDD
CHAR_PADDLE     equ 0xDB
CHAR_BALL       equ 0x4F
CHAR_SPACE      equ 0x20
CHAR_POWERUP    equ 0x50

ball_x:         dw 40
ball_y:         dw 20
ball_dx:        dw 1
ball_dy:        dw -1
ball_delay:     dw 0
ball_angles:    dw -2, -1, 1, 2     ; ball_dx for each quarter of the paddle
ball_speed:     dw 8
paddle_x:       dw 36
paddle_width:   dw PADDLE_WIDTH
score:          dw 0
lives:          dw INITIAL_LIVES
bricks_left:    dw BRICK_ROWS * BRICKS_PER_ROW
current_level:  dw 1
score_multiplier: dw 1
high_score:     dw 0
game_state:     db STATE_PLAYING
new_record:     db 0                ; 1 = this game beat the high score

powerup_active: db 0
powerup_type:   db 0
powerup_x:      dw 0
powerup_y:      dw 0
powerup_delay:  dw 0
rng_state:      dw 1              ; FIX 1: random number state

bricks:         times BRICK_ROWS * BRICKS_PER_ROW db 1

filename:       db 'HISCORE.DAT', 0
file_handle:    dw 0

msg_atari:      db 'A  T  A  R  I', 0
msg_arcade:     db 'ARCADE  GAME', 0
msg_how:        db ' HOW TO PLAY ', 0
msg_points:     db ' POINTS ', 0
msg_rules2:     db 0x1B, ' ', 0x1A, '  Move the paddle', 0
msg_rules3:     db 0xFE, '    Break all bricks to win', 0
msg_rules4:     db 0x12, '    Paddle edges give wide angles', 0
msg_rules5:     db 'P    Catch power-ups for bonuses', 0
msg_pts40:      db '40 points', 0
msg_pts30:      db '30 points', 0
msg_pts20:      db '20 points', 0
msg_pts10:      db '10 points', 0
msg_best:       db 'HIGH SCORE:', 0
msg_start:      db '  ', 0x10, ' PRESS ENTER TO START ', 0x11, '  ', 0
msg_exit:       db 'ESC to exit', 0

; Front screen text: row, column, colour, string. 0xFF ends the list.
front_text:
    db 2, 33, 0x0F
    dw msg_atari
    db 10, 34, 0x0F
    dw msg_arcade
    db 12, 8, 0x0E
    dw msg_how
    db 12, 52, 0x0E
    dw msg_points
    db 13, 8, 0x0F
    dw msg_rules2
    db 14, 8, 0x0F
    dw msg_rules3
    db 15, 8, 0x0F
    dw msg_rules4
    db 16, 8, 0x0D
    dw msg_rules5
    db 13, 62, 0x0C
    dw msg_pts40
    db 14, 62, 0x0E
    dw msg_pts30
    db 15, 62, 0x0A
    dw msg_pts20
    db 16, 62, 0x0B
    dw msg_pts10
    db 19, 32, 0x0E
    dw msg_best
    db 21, 26, COLOR_START
    dw msg_start
    db 22, 34, 0x08
    dw msg_exit
    db 0xFF

; Game over screen text, same layout
gameover_text:
    db 12, 25, 0x0E
    dw msg_results
    db 13, 27, 0x0E
    dw msg_final
    db 15, 27, 0x0A
    dw msg_best2
    db 17, 27, 0x0B
    dw msg_reached
    db 21, 23, COLOR_START
    dw msg_again
    db 22, 34, COLOR_TEXT
    dw msg_exit
    db 0xFF

; BREAKOUT in big letters: 5 rows of 8 letters, one bit per column
big_title:
    db 1111110b, 1111110b, 1111111b, 0111110b, 1100011b, 0111110b, 1100011b, 1111111b
    db 1100011b, 1100011b, 1100000b, 1100011b, 1100110b, 1100011b, 1100011b, 0011100b
    db 1111110b, 1111110b, 1111100b, 1111111b, 1111100b, 1100011b, 1100011b, 0011100b
    db 1100011b, 1100110b, 1100000b, 1100011b, 1100110b, 1100011b, 1100011b, 0011100b
    db 1111110b, 1100011b, 1111111b, 1100011b, 1100011b, 0111110b, 0111110b, 0011100b
row_colors:     db 0x0C, 0x0E, 0x0A, 0x0B, 0x09

; GAME OVER, same format
big_gameover:
    db 0111110b, 0111110b, 1100011b, 1111111b, 0111110b, 1100011b, 1111111b, 1111110b
    db 1100000b, 1100011b, 1110111b, 1100000b, 1100011b, 1100011b, 1100000b, 1100011b
    db 1101111b, 1111111b, 1111111b, 1111100b, 1100011b, 1100011b, 1111100b, 1111110b
    db 1100011b, 1100011b, 1101011b, 1100000b, 1100011b, 0110110b, 1100000b, 1100110b
    db 0111110b, 1100011b, 1100011b, 1111111b, 0111110b, 0011100b, 1111111b, 1100011b
fire_colors:    db 0x0E, 0x0E, 0x0C, 0x0C, 0x04
msg_score_txt:  db 'SCORE:', 0
msg_lives_txt:  db 'LIVES:', 0
msg_level_txt:  db 'LEVEL:', 0
msg_high_txt:   db 'HIGH:', 0
msg_level_complete: db 'LEVEL COMPLETE!', 0
msg_results:    db ' RESULTS ', 0
msg_final:      db 'FINAL SCORE', 0
msg_best2:      db 'HIGH SCORE', 0
msg_reached:    db 'LEVEL REACHED', 0
msg_again:      db '  ', 0x10, ' PRESS ENTER TO PLAY AGAIN ', 0x11, '  ', 0
msg_powerup_big: db 'BIG PADDLE!', 0
msg_powerup_x2: db 'X2 POINTS!', 0
msg_powerup_life: db 'EXTRA LIFE!', 0
msg_new_high:   db 0x04, ' NEW HIGH SCORE! ', 0x04, 0

section .text
global _start

_start:
    mov ax, 0x0003                  ; 80x25 colour text mode
    int 0x10
    mov ah, 0x01                    ; hide the blinking cursor
    mov cx, 0x2000
    int 0x10
    call load_high_score
    call show_welcome_screen
.wait_start:
    mov ah, 0x00
    int 0x16
    cmp ah, 0x01
    je .exit_program
    cmp ah, 0x1C
    je .start_game
    jmp .wait_start
.start_game:
    mov ah, 0x00                    ; FIX 1: seed the generator once, from the
    int 0x1A                        ; moment the player pressed ENTER
    mov [rng_state], dx
.play:
    call init_game
    call game_loop
    cmp byte [game_state], STATE_REPLAY
    je .play
.exit_program:
    mov ax, 0x0003                  ; clears the screen, brings the cursor back
    int 0x10
    mov ax, 0x4C00
    int 0x21

load_high_score:
    pusha
    mov ax, 0x3D00
    mov dx, filename
    int 0x21
    jc .create_file
    mov [file_handle], ax
    mov bx, ax
    mov ah, 0x3F
    mov cx, 2
    mov dx, high_score
    int 0x21
    mov ah, 0x3E
    mov bx, [file_handle]
    int 0x21
    popa
    ret
.create_file:
    mov word [high_score], 0
    popa
    ret

save_high_score:
    pusha
    mov ah, 0x3C
    mov cx, 0
    mov dx, filename
    int 0x21
    jc .error
    mov [file_handle], ax
    mov bx, ax
    mov ah, 0x40
    mov cx, 2
    mov dx, high_score
    int 0x21
    mov ah, 0x3E
    mov bx, [file_handle]
    int 0x21
.error:
    popa
    ret

show_welcome_screen:
    pusha
    call clear_screen_color
    mov dh, 0                       ; strip of bricks along the top
    call draw_brick_strip
    mov dh, 24                      ; and along the bottom
    call draw_brick_strip
    mov si, big_title
    mov bx, row_colors
    mov dl, 5
    xor bp, bp                      ; one word, no gap
    call draw_big_text
    mov bl, COLOR_BOX
    mov dh, 12                      ; HOW TO PLAY box
    mov dl, 5
    mov ch, 4
    mov cl, 40
    call draw_box
    mov dl, 49                      ; POINTS box
    mov cl, 24
    call draw_box
    mov si, row_colors              ; sample brick for each point value
    mov dh, 13
.sample:
    mov dl, 52
    call get_offset
    mov ah, [si]
    mov al, CHAR_BRICK
    mov cx, BRICK_WIDTH - 1
    rep stosw
    inc si
    inc dh
    cmp dh, 17
    jl .sample
    mov di, front_text
    call draw_text_list
    mov dh, 19
    mov dl, 44
    mov ax, [high_score]
    mov bl, 0x0F
    call write_number
    popa
    ret

; DI = list of (row, column, colour, string) entries, ended by 0xFF
draw_text_list:
    pusha
.text:
    mov dh, [di]
    cmp dh, 0xFF
    je .done
    mov dl, [di + 1]
    mov bl, [di + 2]
    mov si, [di + 3]
    call write_string
    add di, 5
    jmp .text
.done:
    popa
    ret

; DH = row, DL = column -> ES:DI = that cell in video memory
get_offset:
    push ax
    push bx
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, SCREEN_WIDTH
    mul dh
    mov bl, dl
    xor bh, bh
    add ax, bx
    shl ax, 1
    mov di, ax
    pop bx
    pop ax
    ret

; DH = row: one full-width line of bricks, colours taken in turn
draw_brick_strip:
    pusha
    xor dl, dl
    call get_offset
    xor bx, bx
    mov dx, BRICKS_PER_ROW
.brick:
    mov ah, [row_colors + bx]
    mov al, CHAR_BRICK
    mov cx, BRICK_WIDTH - 1
    rep stosw
    mov al, CHAR_HALF
    stosw
    inc bx
    cmp bx, 5
    jl .next
    xor bx, bx
.next:
    dec dx
    jnz .brick
    popa
    ret

; Big letters on rows 4-8. SI = letters, BX = colour of each row,
; DL = left column, BP = extra bytes between the 4th and 5th letter
draw_big_text:
    pusha
    mov dh, 4
.row:
    call get_offset
    mov ah, [bx]
    mov cx, 8                       ; 8 letters
.letter:
    push cx
    push dx
    mov dl, [si]
    inc si
    shl dl, 1                       ; letters use the low 7 bits
    mov cx, 7
.bit:
    mov al, CHAR_SPACE
    shl dl, 1
    jnc .put
    mov al, CHAR_BRICK
.put:
    stosw
    loop .bit
    add di, 4                       ; 2 columns between letters
    pop dx
    pop cx
    cmp cx, 5                       ; 4th letter just drawn?
    jne .same_word
    add di, bp
.same_word:
    loop .letter
    inc bx
    inc dh
    cmp dh, 9
    jl .row
    popa
    ret

; DH, DL = top left corner, CH = inner height, CL = inner width, BL = colour
draw_box:
    pusha
    mov ah, bl
    mov bx, 0xBBC9                  ; top corners
    mov bp, 0xCD                    ; horizontal line
    call .line
    mov bx, 0xBABA                  ; sides
    mov bp, CHAR_SPACE
.side:
    inc dh
    call .line
    dec ch
    jnz .side
    inc dh
    mov bx, 0xBCC8                  ; bottom corners
    mov bp, 0xCD
    call .line
    popa
    ret
.line:                              ; BL = left, BP = middle, BH = right
    push cx
    call get_offset
    mov al, bl
    stosw
    push ax
    mov ax, bp
    mov ch, al
    pop ax
    mov al, ch
    xor ch, ch
    rep stosw
    mov al, bh
    stosw
    pop cx
    ret

init_game:
    pusha
    mov word [ball_x], 40
    mov word [ball_y], 20
    mov word [ball_dx], 1
    mov word [ball_dy], -1
    mov word [ball_delay], 0
    mov word [ball_speed], 8
    mov word [paddle_x], 36
    mov word [paddle_width], PADDLE_WIDTH
    mov word [score], 0
    mov word [lives], INITIAL_LIVES
    mov word [current_level], 1
    mov word [score_multiplier], 1
    mov byte [powerup_active], 0
    mov word [powerup_delay], 0
    mov byte [game_state], STATE_PLAYING
    call reset_level
    call clear_screen_game
    call draw_game_screen
    popa
    ret

reset_level:
    pusha
    mov word [bricks_left], BRICK_ROWS * BRICKS_PER_ROW
    mov cx, BRICK_ROWS * BRICKS_PER_ROW
    mov di, bricks
.reset_bricks:
    mov byte [di], 1
    inc di
    loop .reset_bricks
    mov word [ball_x], 40
    mov word [ball_y], 20
    mov word [ball_dx], 1
    mov word [ball_dy], -1
    mov byte [powerup_active], 0
    mov word [powerup_delay], 0
    mov word [score_multiplier], 1
    mov word [paddle_width], PADDLE_WIDTH
    popa
    ret

game_loop:
    pusha
.main_loop:
    call handle_input
    cmp byte [game_state], STATE_PLAYING
    jne .done
    call do_frame_delay
    call update_powerup
    call update_ball
    call check_game_state
    cmp byte [game_state], STATE_PLAYING
    je .main_loop
.done:
    popa
    ret

handle_input:
    pusha
    mov ah, 0x01
    int 0x16
    jz .no_key
    mov ah, 0x00
    int 0x16
    cmp ah, 0x01
    je .do_exit
    cmp ah, 0x4B
    je .do_left
    cmp ah, 0x4D
    je .do_right
    jmp .no_key
.do_exit:
    call check_high_score           ; FIX 5: ESC no longer throws away a record
    cmp byte [new_record], 1
    jne .leave
    call show_new_high_score
.leave:
    mov byte [game_state], STATE_EXIT
    popa
    ret
.do_left:
    mov ax, [paddle_x]
    cmp ax, 1
    jle .no_key
    sub word [paddle_x], 2
    call draw_paddle
    jmp .no_key
.do_right:
    mov ax, [paddle_x]
    add ax, [paddle_width]
    add ax, 2
    cmp ax, SCREEN_WIDTH
    jg .no_key                      ; FIX 2: was jge, columns 78-79 were unreachable
    add word [paddle_x], 2
    call draw_paddle
.no_key:
    popa
    ret

; One frame = one screen refresh (70 per second), so the game runs at the
; same speed whatever the CPU speed is.
do_frame_delay:
    push cx
    mov cx, 1
    call wait_frames
    pop cx
    ret

; Wait for CX screen refreshes
wait_frames:
    pusha
    mov dx, 0x3DA
.frame:
.wait_end:
    in al, dx
    test al, 8
    jnz .wait_end
.wait_start:
    in al, dx
    test al, 8
    jz .wait_start
    loop .frame
    popa
    ret

update_powerup:
    pusha
    cmp byte [powerup_active], 1
    jne .done
    call move_powerup
.done:
    popa
    ret

update_ball:
    pusha
    inc word [ball_delay]
    mov ax, [ball_delay]
    cmp ax, [ball_speed]
    jl .skip
    mov word [ball_delay], 0
    call erase_ball
    call move_ball
    call draw_ball
.skip:
    popa
    ret

check_game_state:
    pusha
    cmp word [bricks_left], 0
    je .level_done
    cmp word [lives], 0
    je .game_over
    popa
    ret
.level_done:
    call show_level_complete
    inc word [current_level]
    mov ax, [ball_speed]
    cmp ax, 4
    jle .no_speedup
    dec word [ball_speed]
.no_speedup:
    call reset_level
    call clear_screen_game
    call draw_game_screen
    popa
    ret
.game_over:
    call check_high_score
    call show_gameover_screen       ; sets game_state to replay or exit
    popa
    ret

check_high_score:
    pusha
    mov byte [new_record], 0
    mov ax, [score]
    cmp ax, [high_score]
    jbe .not_high                   ; FIX 6: was jle (signed), score is unsigned
    mov [high_score], ax
    mov byte [new_record], 1
    call save_high_score
.not_high:
    popa
    ret

show_new_high_score:
    pusha
    mov dh, 14
    mov dl, 30
    mov si, msg_new_high
    mov bl, 0x0E
    call write_string
    mov cx, 90
    call wait_frames
    popa
    ret

move_ball:
    pusha
    mov ax, [ball_x]
    add ax, [ball_dx]
    mov [ball_x], ax
    mov ax, [ball_y]
    add ax, [ball_dy]
    mov [ball_y], ax
    call check_wall_x
    call check_wall_y
    call check_paddle_hit
    call check_brick_hit
    call check_ball_lost
    popa
    ret

check_wall_x:
    pusha
    mov ax, [ball_x]
    cmp ax, 0
    jle .bounce
    cmp ax, SCREEN_WIDTH - 1
    jge .bounce
    popa
    ret
.bounce:
    neg word [ball_dx]
    mov ax, [ball_x]
    cmp ax, 0
    jg .fix_right
    mov word [ball_x], 0
    popa
    ret
.fix_right:
    mov word [ball_x], SCREEN_WIDTH - 1
    popa
    ret

check_wall_y:
    pusha
    mov ax, [ball_y]
    cmp ax, 1
    jle .bounce
    popa
    ret
.bounce:
    neg word [ball_dy]
    mov word [ball_y], 1
    popa
    ret

check_paddle_hit:
    pusha
    mov ax, [ball_y]
    cmp ax, SCREEN_HEIGHT - 2
    jne .no_hit
    mov ax, [ball_x]
    mov bx, [paddle_x]
    cmp ax, bx
    jl .no_hit
    add bx, [paddle_width]
    cmp ax, bx
    jge .no_hit
    call sound_paddle
    neg word [ball_dy]
    mov word [ball_y], SCREEN_HEIGHT - 3
    mov ax, [ball_x]                ; which quarter of the paddle was hit?
    sub ax, [paddle_x]
    shl ax, 2
    xor dx, dx
    div word [paddle_width]         ; AX = 0, 1, 2 or 3
    mov bx, ax
    shl bx, 1
    mov ax, [ball_angles + bx]
    mov [ball_dx], ax
.no_hit:
    popa
    ret

check_brick_hit:
    pusha
    mov ax, [ball_y]
    cmp ax, 2
    jl .no_hit
    cmp ax, 2 + BRICK_ROWS
    jge .no_hit
    sub ax, 2
    push ax
    mov ax, [ball_x]
    xor dx, dx
    mov cx, BRICK_WIDTH
    div cx
    cmp ax, BRICKS_PER_ROW
    jge .no_hit_pop
    pop bx
    push ax
    push bx
    mov ax, bx
    mov cx, BRICKS_PER_ROW
    mul cx
    pop bx
    pop cx
    add ax, cx
    mov si, bricks
    add si, ax
    cmp byte [si], 1
    jne .no_hit
    mov byte [si], 0
    dec word [bricks_left]
    push bx
    call get_brick_score
    mov bx, [score_multiplier]
    mul bx
    add [score], ax
    pop bx
    call try_spawn_powerup
    call sound_brick
    call draw_bricks
    call draw_score
    call draw_high_score
    neg word [ball_dy]
    popa
    ret
.no_hit_pop:
    pop ax
.no_hit:
    popa
    ret

get_brick_score:
    cmp bx, 0
    je .r0
    cmp bx, 1
    je .r1
    cmp bx, 2
    je .r2
    mov ax, 10
    ret
.r0:
    mov ax, 40
    ret
.r1:
    mov ax, 30
    ret
.r2:
    mov ax, 20
    ret

try_spawn_powerup:
    pusha
    cmp byte [powerup_active], 1
    je .skip
    call random                     ; FIX 1: 1 in 16 chance
    and al, 0x0F
    jnz .skip
    mov byte [powerup_active], 1
    mov word [powerup_delay], 0
    mov ax, [ball_x]
    mov [powerup_x], ax
    mov ax, [ball_y]
    mov [powerup_y], ax
    call random                     ; FIX 1: type = 1, 2 or 3, equally likely
    xor ah, ah
    mov bl, 3
    div bl
    inc ah
    mov [powerup_type], ah
.skip:
    popa
    ret

; FIX 1: 16-bit linear congruential generator, returns AL = 0..255
random:
    push dx
    mov ax, [rng_state]
    mov dx, 25173
    mul dx
    add ax, 13849
    mov [rng_state], ax
    mov al, ah                      ; the high byte is the more random half
    pop dx
    ret

check_ball_lost:
    pusha
    mov ax, [ball_y]
    cmp ax, SCREEN_HEIGHT - 1
    jl .ok
    dec word [lives]
    call sound_life_lost
    call draw_lives
    mov word [score_multiplier], 1
    mov word [paddle_width], PADDLE_WIDTH
    call draw_paddle                ; FIX 4: show the paddle at its real width
    mov byte [powerup_active], 0
    mov word [powerup_delay], 0
    mov word [ball_x], 40
    mov word [ball_y], 20
    mov word [ball_dx], 1
    mov word [ball_dy], -1
    call delay_short
.ok:
    popa
    ret

delay_short:
    push cx
    mov cx, 15
    call wait_frames
    pop cx
    ret

move_powerup:
    pusha
    inc word [powerup_delay]
    mov ax, [powerup_delay]
    cmp ax, 6
    jl .no_move
    mov word [powerup_delay], 0
    call erase_powerup_pos
    cmp word [powerup_y], 2 + BRICK_ROWS
    jge .below_bricks               ; FIX 7: repair bricks the power-up fell through
    call draw_bricks
    call draw_ball
.below_bricks:
    inc word [powerup_y]
    mov ax, [powerup_y]
    cmp ax, SCREEN_HEIGHT - 2
    jne .draw
    mov ax, [powerup_x]
    mov bx, [paddle_x]
    cmp ax, bx
    jl .missed
    add bx, [paddle_width]
    cmp ax, bx
    jge .missed
    call activate_powerup
    mov byte [powerup_active], 0
    popa
    ret
.missed:
    mov byte [powerup_active], 0
    popa
    ret
.draw:
    call draw_powerup_pos
.no_move:
    popa
    ret

erase_powerup_pos:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, byte [powerup_y]
    mov bl, SCREEN_WIDTH
    mul bl
    add ax, [powerup_x]
    shl ax, 1
    mov di, ax
    mov ax, 0x1020
    stosw
    popa
    ret

draw_powerup_pos:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, byte [powerup_y]
    mov bl, SCREEN_WIDTH
    mul bl
    add ax, [powerup_x]
    shl ax, 1
    mov di, ax
    mov al, CHAR_POWERUP
    mov ah, COLOR_POWERUP
    stosw
    popa
    ret

activate_powerup:
    pusha
    mov al, [powerup_type]
    cmp al, POWERUP_BIG_PADDLE
    je .big
    cmp al, POWERUP_DOUBLE_PTS
    je .double
    inc word [lives]
    call sound_powerup
    call draw_lives
    popa
    ret
.big:
    mov word [paddle_width], 12
    cmp word [paddle_x], SCREEN_WIDTH - 12
    jle .fits                       ; FIX 3: keep the wide paddle on screen
    mov word [paddle_x], SCREEN_WIDTH - 12
.fits:
    call sound_powerup
    call draw_paddle
    popa
    ret
.double:
    mov word [score_multiplier], 2
    call sound_powerup
    popa
    ret

clear_screen_color:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    xor di, di
    mov cx, SCREEN_WIDTH * SCREEN_HEIGHT
    mov ax, 0x0020
.loop:
    stosw
    loop .loop
    popa
    ret

clear_screen_game:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    xor di, di
    mov cx, SCREEN_WIDTH * SCREEN_HEIGHT
    mov ax, 0x1020
.loop:
    stosw
    loop .loop
    xor di, di                      ; black bar behind the score line
    mov cx, SCREEN_WIDTH
    mov ax, 0x0020
.bar:
    stosw
    loop .bar
    popa
    ret

draw_game_screen:
    pusha
    call draw_bricks
    call draw_paddle
    call draw_ball
    call draw_score
    call draw_lives
    call draw_level
    call draw_high_score
    popa
    ret

get_brick_color:
    pusha
    cmp bx, 0
    je .r0
    cmp bx, 1
    je .r1
    cmp bx, 2
    je .r2
    mov al, COLOR_BRICK_ROW4
    jmp .done
.r0:
    mov al, COLOR_BRICK_ROW1
    jmp .done
.r1:
    mov al, COLOR_BRICK_ROW2
    jmp .done
.r2:
    mov al, COLOR_BRICK_ROW3
.done:
    mov [.temp], al
    popa
    mov al, [.temp]
    ret
.temp: db 0

draw_bricks:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    xor bx, bx
    mov dh, 2
    xor si, si
.row:
    xor dl, dl                      ; bricks start at the left edge
    xor cx, cx
    push bx
    mov bx, si
    call get_brick_color
    mov byte [.color], al
    pop bx
.col:
    push si
    mov si, bricks
    add si, bx
    cmp byte [si], 0
    pop si
    je .skip
    call draw_single_brick
    jmp .next
.skip:
    call erase_single_brick
.next:
    add dl, BRICK_WIDTH
    inc bx
    inc cx
    cmp cx, BRICKS_PER_ROW
    jl .col
    inc dh
    inc si
    cmp dh, 2 + BRICK_ROWS
    jl .row
    popa
    ret
.color: db 0

draw_single_brick:
    pusha
    mov al, dh
    mov bl, SCREEN_WIDTH
    mul bl
    add al, dl
    adc ah, 0
    shl ax, 1
    mov di, ax
    mov cx, BRICK_WIDTH - 1
    mov ah, [draw_bricks.color]
    mov al, CHAR_BRICK
.loop:
    stosw
    loop .loop
    mov al, CHAR_HALF               ; half block = thin gap between bricks
    stosw
    popa
    ret

erase_single_brick:
    pusha
    mov al, dh
    mov bl, SCREEN_WIDTH
    mul bl
    add al, dl
    adc ah, 0
    shl ax, 1
    mov di, ax
    mov cx, BRICK_WIDTH
    mov ax, 0x1020
.loop:
    stosw
    loop .loop
    popa
    ret

draw_paddle:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, SCREEN_HEIGHT - 2
    mov bl, SCREEN_WIDTH
    mul bl
    shl ax, 1
    mov di, ax
    mov cx, SCREEN_WIDTH
    mov ax, 0x1020
.erase:
    stosw
    loop .erase
    mov al, SCREEN_HEIGHT - 2
    mov bl, SCREEN_WIDTH
    mul bl
    add ax, [paddle_x]
    shl ax, 1
    mov di, ax
    mov cx, [paddle_width]
    mov al, CHAR_PADDLE
    mov ah, COLOR_PADDLE
.draw:
    stosw
    loop .draw
    popa
    ret

draw_ball:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, byte [ball_y]
    mov bl, SCREEN_WIDTH
    mul bl
    add ax, [ball_x]
    shl ax, 1
    mov di, ax
    mov al, CHAR_BALL
    mov ah, COLOR_BALL
    stosw
    popa
    ret

erase_ball:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, byte [ball_y]
    mov bl, SCREEN_WIDTH
    mul bl
    add ax, [ball_x]
    shl ax, 1
    mov di, ax
    mov ax, 0x1020
    stosw
    popa
    ret

draw_score:
    pusha
    mov dh, 0
    mov dl, 1
    mov si, msg_score_txt
    mov bl, COLOR_SCORE
    call write_string
    mov dh, 0
    mov dl, 7
    mov ax, [score]
    mov bl, COLOR_SCORE
    call write_number
    popa
    ret

draw_lives:
    pusha
    mov dh, 0
    mov dl, 35
    mov si, msg_lives_txt
    mov bl, COLOR_SCORE
    call write_string
    mov dh, 0
    mov dl, 41
    mov ax, [lives]
    mov bl, COLOR_SCORE
    call write_number
    popa
    ret

draw_level:
    pusha
    mov dh, 0
    mov dl, 50
    mov si, msg_level_txt
    mov bl, COLOR_SCORE
    call write_string
    mov dh, 0
    mov dl, 56
    mov ax, [current_level]
    mov bl, COLOR_SCORE
    call write_number
    popa
    ret

draw_high_score:
    pusha
    mov dh, 0
    mov dl, 65
    mov si, msg_high_txt
    mov bl, COLOR_SCORE
    call write_string
    mov dh, 0
    mov dl, 71
    mov ax, [high_score]
    mov bl, COLOR_SCORE
    call write_number
    popa
    ret

show_level_complete:
    pusha
    mov dh, 12
    mov dl, 30
    mov si, msg_level_complete
    mov bl, 0x2A
    call write_string
    mov cx, 70
    call wait_frames
    popa
    ret

show_gameover_screen:
    pusha
    call clear_screen_color
    mov dh, 0
    call draw_brick_strip
    mov dh, 24
    call draw_brick_strip
    mov si, big_gameover
    mov bx, fire_colors
    mov dl, 3
    mov bp, 8                       ; 4 more columns between GAME and OVER
    call draw_big_text
    cmp byte [new_record], 1
    jne .no_record
    mov dh, 10
    mov dl, 30
    mov si, msg_new_high
    mov bl, 0x8E                    ; blinking yellow
    call write_string
.no_record:
    mov dh, 12
    mov dl, 22
    mov ch, 5
    mov cl, 34
    mov bl, 0x0C
    call draw_box
    mov di, gameover_text
    call draw_text_list
    mov dl, 52                      ; numbers line up on the right
    mov bl, 0x0F
    mov dh, 13
    mov ax, [score]
    call write_number_right
    mov dh, 15
    mov ax, [high_score]
    call write_number_right
    mov dh, 17
    mov ax, [current_level]
    call write_number_right
.flush:                             ; drop keys pressed before this screen
    mov ah, 0x01
    int 0x16
    jz .wait_key
    mov ah, 0x00
    int 0x16
    jmp .flush
.wait_key:
    mov ah, 0x00
    int 0x16
    cmp ah, 0x1C                    ; ENTER
    je .again
    cmp ah, 0x01                    ; ESC
    jne .wait_key
    mov byte [game_state], STATE_EXIT
    popa
    ret
.again:
    mov byte [game_state], STATE_REPLAY
    popa
    ret

sound_paddle:
    pusha
    mov ah, 0x02
    int 0x16
    mov al, 182
    out 43h, al
    mov ax, 2000
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 3
    out 61h, al
    mov ah, 0x86
    mov cx, 0
    mov dx, 0x3000
    int 0x15
    in al, 61h
    and al, 0xFC
    out 61h, al
    popa
    ret

sound_brick:
    pusha
    mov ah, 0x02
    int 0x16
    mov al, 182
    out 43h, al
    mov ax, 1500
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 3
    out 61h, al
    mov ah, 0x86
    mov cx, 0
    mov dx, 0x4000
    int 0x15
    in al, 61h
    and al, 0xFC
    out 61h, al
    popa
    ret

sound_life_lost:
    pusha
    mov ah, 0x02
    int 0x16
    mov al, 182
    out 43h, al
    mov ax, 800
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 3
    out 61h, al
    mov ah, 0x86
    mov cx, 0
    mov dx, 0x6000
    int 0x15
    in al, 61h
    and al, 0xFC
    out 61h, al
    popa
    ret

sound_powerup:
    pusha
    mov ah, 0x02
    int 0x16
    mov al, 182
    out 43h, al
    mov ax, 3000
    out 42h, al
    mov al, ah
    out 42h, al
    in al, 61h
    or al, 3
    out 61h, al
    mov ah, 0x86
    mov cx, 0
    mov dx, 0x2000
    int 0x15
    in al, 61h
    and al, 0xFC
    out 61h, al
    popa
    ret

write_string:
    pusha
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, dh
    xor ah, ah
    mov cl, SCREEN_WIDTH
    mul cl
    add al, dl
    adc ah, 0
    shl ax, 1
    mov di, ax
    mov ah, bl
.loop:
    lodsb
    cmp al, 0
    je .done
    stosw
    jmp .loop
.done:
    popa
    ret

; Same as write_number, but DL = column of the LAST digit
write_number_right:
    pusha
    push ax
    push bx
    mov cx, dx                      ; CH = row, CL = column
    mov bx, 10
.count:
    xor dx, dx
    div bx
    cmp ax, 0
    je .counted
    dec cl                          ; one more digit, start further left
    jmp .count
.counted:
    mov dx, cx
    pop bx
    pop ax
    call write_number
    popa
    ret

write_number:
    pusha
    mov [.row], dh
    mov [.col], dl
    mov [.color], bl
    mov [.num], ax
    mov si, .buf + 5                ; FIX 8: room for 5 digits (was 4)
    mov byte [si], 0
    dec si
    mov ax, [.num]
    mov bx, 10
    cmp ax, 0
    jne .convert
    mov byte [si], '0'
    dec si
    jmp .prep
.convert:
    cmp ax, 0
    je .prep
    xor dx, dx
    div bx
    add dl, '0'
    mov [si], dl
    dec si
    jmp .convert
.prep:
    inc si
    mov ax, VIDEO_MEM
    mov es, ax
    mov al, [.row]
    xor ah, ah
    mov cl, SCREEN_WIDTH
    mul cl
    add al, [.col]
    adc ah, 0
    shl ax, 1
    mov di, ax
    mov ah, [.color]
.write:
    lodsb
    cmp al, 0
    je .done
    stosw
    jmp .write
.done:
    mov al, CHAR_SPACE              ; FIX 8: wipe the old last digit (10 -> 9)
    stosw
    popa
    ret
.row: db 0
.col: db 0
.color: db 0
.num: dw 0
.buf: times 6 db 0
