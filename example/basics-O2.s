	.file	"basics.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	local_variables
	.def	local_variables;	.scl	2;	.type	32;	.endef
	.seh_proc	local_variables
local_variables:
	.seh_endprologue
	lea	eax, 3[rcx]
	ret
	.seh_endproc
	.p2align 4
	.globl	larger_signed
	.def	larger_signed;	.scl	2;	.type	32;	.endef
	.seh_proc	larger_signed
larger_signed:
	.seh_endprologue
	cmp	ecx, edx
	mov	eax, edx
	cmovge	eax, ecx
	ret
	.seh_endproc
	.p2align 4
	.globl	larger_unsigned
	.def	larger_unsigned;	.scl	2;	.type	32;	.endef
	.seh_proc	larger_unsigned
larger_unsigned:
	.seh_endprologue
	cmp	ecx, edx
	mov	eax, edx
	cmovnb	eax, ecx
	ret
	.seh_endproc
	.p2align 4
	.globl	sum_to
	.def	sum_to;	.scl	2;	.type	32;	.endef
	.seh_proc	sum_to
sum_to:
	.seh_endprologue
	mov	r8d, ecx
	test	ecx, ecx
	jle	.L8
	xor	edx, edx
	and	r8d, 1
	lea	ecx, 1[rcx]
	mov	eax, 1
	je	.L7
	mov	eax, 2
	mov	edx, 1
	cmp	eax, ecx
	je	.L5
	.p2align 4
	.p2align 4
	.p2align 3
.L7:
	lea	edx, 1[rdx+rax*2]
	add	eax, 2
	cmp	eax, ecx
	jne	.L7
.L5:
	mov	eax, edx
	ret
	.p2align 4,,10
	.p2align 3
.L8:
	xor	edx, edx
	mov	eax, edx
	ret
	.seh_endproc
	.p2align 4
	.globl	array_and_pointer
	.def	array_and_pointer;	.scl	2;	.type	32;	.endef
	.seh_proc	array_and_pointer
array_and_pointer:
	.seh_endprologue
	movsx	rdx, edx
	mov	eax, DWORD PTR [rcx+rdx*4]
	add	eax, 7
	ret
	.seh_endproc
	.p2align 4
	.globl	call_example
	.def	call_example;	.scl	2;	.type	32;	.endef
	.seh_proc	call_example
call_example:
	sub	rsp, 40
	.seh_stackalloc	40
	.seh_endprologue
	call	larger_signed
	add	eax, 1
	add	rsp, 40
	ret
	.seh_endproc
	.globl	zero_global
	.bss
	.align 4
zero_global:
	.space 4
	.globl	initialized_global
	.data
	.align 4
initialized_global:
	.long	7
	.ident	"GCC: (Rev8, Built by MSYS2 project) 15.2.0"
