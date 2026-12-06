	.file	"basics.c"
	.intel_syntax noprefix
	.text
	.globl	initialized_global
	.data
	.align 4
initialized_global:
	.long	7
	.globl	zero_global
	.bss
	.align 4
zero_global:
	.space 4
	.text
	.globl	local_variables
	.def	local_variables;	.scl	2;	.type	32;	.endef
	.seh_proc	local_variables
local_variables:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR -4[rbp], 3
	mov	edx, DWORD PTR 16[rbp]
	mov	eax, DWORD PTR -4[rbp]
	add	eax, edx
	mov	DWORD PTR -8[rbp], eax
	mov	eax, DWORD PTR -8[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	larger_signed
	.def	larger_signed;	.scl	2;	.type	32;	.endef
	.seh_proc	larger_signed
larger_signed:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR 24[rbp], edx
	mov	eax, DWORD PTR 16[rbp]
	cmp	eax, DWORD PTR 24[rbp]
	jle	.L4
	mov	eax, DWORD PTR 16[rbp]
	jmp	.L5
.L4:
	mov	eax, DWORD PTR 24[rbp]
.L5:
	pop	rbp
	ret
	.seh_endproc
	.globl	larger_unsigned
	.def	larger_unsigned;	.scl	2;	.type	32;	.endef
	.seh_proc	larger_unsigned
larger_unsigned:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR 24[rbp], edx
	mov	eax, DWORD PTR 16[rbp]
	cmp	DWORD PTR 24[rbp], eax
	jnb	.L7
	mov	eax, DWORD PTR 16[rbp]
	jmp	.L8
.L7:
	mov	eax, DWORD PTR 24[rbp]
.L8:
	pop	rbp
	ret
	.seh_endproc
	.globl	sum_to
	.def	sum_to;	.scl	2;	.type	32;	.endef
	.seh_proc	sum_to
sum_to:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR -4[rbp], 0
	mov	DWORD PTR -8[rbp], 1
	jmp	.L10
.L11:
	mov	eax, DWORD PTR -8[rbp]
	add	DWORD PTR -4[rbp], eax
	add	DWORD PTR -8[rbp], 1
.L10:
	mov	eax, DWORD PTR -8[rbp]
	cmp	eax, DWORD PTR 16[rbp]
	jle	.L11
	mov	eax, DWORD PTR -4[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	array_and_pointer
	.def	array_and_pointer;	.scl	2;	.type	32;	.endef
	.seh_proc	array_and_pointer
array_and_pointer:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	QWORD PTR 16[rbp], rcx
	mov	DWORD PTR 24[rbp], edx
	mov	DWORD PTR -12[rbp], 4
	mov	DWORD PTR -8[rbp], 7
	mov	DWORD PTR -4[rbp], 9
	mov	edx, DWORD PTR -8[rbp]
	mov	eax, DWORD PTR 24[rbp]
	cdqe
	lea	rcx, 0[0+rax*4]
	mov	rax, QWORD PTR 16[rbp]
	add	rax, rcx
	mov	eax, DWORD PTR [rax]
	add	eax, edx
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	call_example
	.def	call_example;	.scl	2;	.type	32;	.endef
	.seh_proc	call_example
call_example:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 32
	.seh_stackalloc	32
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR 24[rbp], edx
	mov	edx, DWORD PTR 24[rbp]
	mov	eax, DWORD PTR 16[rbp]
	mov	ecx, eax
	call	larger_signed
	add	eax, 1
	add	rsp, 32
	pop	rbp
	ret
	.seh_endproc
	.ident	"GCC: (Rev8, Built by MSYS2 project) 15.2.0"
