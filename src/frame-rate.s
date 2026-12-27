; Startup code added to every game except Chess (x64, Intel syntax, comments only: not built).
; The program's entry point is moved here; it runs before anything else in the game.

        sub     rsp, 28h
        mov     ecx, 1
        call    [timeBeginPeriod]        ; so that a 1 ms sleep in the game loop is about 1 ms
        xor     ecx, ecx
        call    [GetDC]
        mov     edx, 116                 ; VREFRESH
        mov     rcx, rax
        call    [GetDeviceCaps]
        cmp     eax, 30                  ; 0 or 1 means "hardware default"
        jge     @f
        mov     eax, 60
@@:     cmp     eax, 500
        jle     @f
        mov     eax, 500
@@:     mov     [rate_int], rax          ; steps per second
        cvtsi2ss xmm0, eax
        movss   [rate_float], xmm0       ; replaces the constant 30.0
        mov     ecx, 3F800000h
        movd    xmm1, ecx
        divss   xmm1, xmm0
        movss   [step], xmm1             ; replaces the constant 1/30
        add     rsp, 28h
        jmp     original_entry_point

; Clock: the time between two steps was "counter frequency / 30" and is now
        mov     rax, r11                 ; QueryPerformanceFrequency
        cqo
        idiv    qword ptr [rate_int]
        mov     rdx, rax

; Purble Place only: its game logic counts frames, so it keeps 30 steps per second
; while timers and animations run at the display's rate.
logic_gate:
        movss   xmm0, [elapsed]
        addss   xmm0, [step]
        comiss  xmm0, [one_thirtieth]
        jae     @f
        movss   [elapsed], xmm0
        ret
@@:     subss   xmm0, [one_thirtieth]
        movss   [elapsed], xmm0
        mov     rcx, [game]
        mov     rax, [rcx]
        jmp     qword ptr [rax+98h]      ; the game's own update method
