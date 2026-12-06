	.file	"loops.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	for_complete
	.def	for_complete;	.scl	2;	.type	32;	.endef
	.seh_proc	for_complete
for_complete:
	.seh_endprologue
	mov	r8d, ecx
	test	ecx, ecx
	jle	.L4
	xor	edx, edx
	and	r8d, 1
	lea	ecx, 1[rcx]
	mov	eax, 1
	je	.L3
	mov	eax, 2
	mov	edx, 1
	cmp	eax, ecx
	je	.L1
	.p2align 4
	.p2align 4
	.p2align 3
.L3:
	lea	edx, 1[rdx+rax*2]
	add	eax, 2
	cmp	eax, ecx
	jne	.L3
.L1:
	mov	eax, edx
	ret
	.p2align 4,,10
	.p2align 3
.L4:
	xor	edx, edx
	mov	eax, edx
	ret
	.seh_endproc
	.p2align 4
	.globl	for_no_init
	.def	for_no_init;	.scl	2;	.type	32;	.endef
	.seh_proc	for_no_init
for_no_init:
	.seh_endprologue
	jmp	for_complete
	.seh_endproc
	.p2align 4
	.globl	for_no_condition
	.def	for_no_condition;	.scl	2;	.type	32;	.endef
	.seh_proc	for_no_condition
for_no_condition:
	.seh_endprologue
	mov	r8d, ecx
	test	ecx, ecx
	jle	.L16
	xor	edx, edx
	and	r8d, 1
	lea	ecx, 1[rcx]
	mov	eax, 1
	je	.L15
	mov	eax, 2
	mov	edx, 1
	cmp	eax, ecx
	je	.L13
	.p2align 4
	.p2align 4
	.p2align 3
.L15:
	lea	edx, 1[rdx+rax*2]
	add	eax, 2
	cmp	eax, ecx
	jne	.L15
.L13:
	mov	eax, edx
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	xor	edx, edx
	mov	eax, edx
	ret
	.seh_endproc
	.p2align 4
	.globl	for_no_update
	.def	for_no_update;	.scl	2;	.type	32;	.endef
	.seh_proc	for_no_update
for_no_update:
	.seh_endprologue
	jmp	for_complete
	.seh_endproc
	.p2align 4
	.globl	for_no_init_condition
	.def	for_no_init_condition;	.scl	2;	.type	32;	.endef
	.seh_proc	for_no_init_condition
for_no_init_condition:
	.seh_endprologue
	jmp	for_no_condition
	.seh_endproc
	.p2align 4
	.globl	for_no_init_update
	.def	for_no_init_update;	.scl	2;	.type	32;	.endef
	.seh_proc	for_no_init_update
for_no_init_update:
	.seh_endprologue
	jmp	for_complete
	.seh_endproc
	.p2align 4
	.globl	for_no_condition_update
	.def	for_no_condition_update;	.scl	2;	.type	32;	.endef
	.seh_proc	for_no_condition_update
for_no_condition_update:
	.seh_endprologue
	jmp	for_no_condition
	.seh_endproc
	.p2align 4
	.globl	for_empty_header
	.def	for_empty_header;	.scl	2;	.type	32;	.endef
	.seh_proc	for_empty_header
for_empty_header:
	.seh_endprologue
	jmp	for_no_condition
	.seh_endproc
	.p2align 4
	.globl	while_sum
	.def	while_sum;	.scl	2;	.type	32;	.endef
	.seh_proc	while_sum
while_sum:
	.seh_endprologue
	jmp	for_complete
	.seh_endproc
	.p2align 4
	.globl	while_with_break
	.def	while_with_break;	.scl	2;	.type	32;	.endef
	.seh_proc	while_with_break
while_with_break:
	.seh_endprologue
	jmp	for_no_condition
	.seh_endproc
	.p2align 4
	.globl	observe_no_update
	.def	observe_no_update;	.scl	2;	.type	32;	.endef
	.seh_proc	observe_no_update
observe_no_update:
	.seh_endprologue
	xor	eax, eax
	test	ecx, ecx
	jg	.L42
	ret
	.p2align 4,,10
	.p2align 3
.L42:
	mov	DWORD PTR [rdx], 1
	cmp	r8d, 1
	je	.L34
	lea	ecx, -2[r8]
	lea	rax, 4[rdx]
	lea	rcx, 8[rdx+rcx*4]
	mov	r9, rcx
	sub	r9, rax
	and	r9d, 4
	je	.L32
	mov	DWORD PTR [rax], 1
	lea	rax, 8[rdx]
	cmp	rax, rcx
	je	.L41
	.p2align 5
	.p2align 4
	.p2align 3
.L32:
	mov	DWORD PTR [rax], 1
	add	rax, 8
	mov	DWORD PTR -4[rax], 1
	cmp	rax, rcx
	jne	.L32
.L41:
	mov	eax, r8d
	ret
.L34:
	mov	eax, 1
	ret
	.seh_endproc
	.p2align 4
	.globl	observe_no_condition
	.def	observe_no_condition;	.scl	2;	.type	32;	.endef
	.seh_proc	observe_no_condition
observe_no_condition:
	.seh_endprologue
	mov	DWORD PTR [rcx], 1
	mov	eax, edx
	cmp	edx, 1
	je	.L47
	lea	r9d, -2[rdx]
	mov	r8d, 2
	lea	rdx, 3[r9]
	and	r9d, 1
	jne	.L46
	mov	DWORD PTR -4[rcx+r8*4], 2
	mov	r8d, 3
	cmp	r8, rdx
	je	.L47
	.p2align 5
	.p2align 4
	.p2align 3
.L46:
	mov	DWORD PTR -4[rcx+r8*4], r8d
	lea	r9, 1[r8]
	add	r8, 2
	mov	DWORD PTR -4[rcx+r9*4], r9d
	cmp	r8, rdx
	jne	.L46
.L47:
	ret
	.seh_endproc
	.ident	"GCC: (Rev8, Built by MSYS2 project) 15.2.0"
