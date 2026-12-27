.intel_syntax noprefix
.text
.globl start
start:
 sub rsp,0x28
.ifdef ENGINE
 mov [rip+vW],ecx
 mov [rip+vH],edx
.endif
 lea rcx,[rip+vX]
 lea rdx,[rip+vY]
 lea r8,[rip+vW]
 lea r9,[rip+vH]
 call fit
 add rsp,0x28
.ifdef ENGINE
 mov ecx,[rip+vW]
 mov edx,[rip+vH]
 cmp byte ptr [rip+vFlag],bl
.else
 lea r9,[rip+vH]
.endif
 ret
