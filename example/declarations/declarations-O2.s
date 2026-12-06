	.file	"declarations.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	initialized_local
	.def	initialized_local;	.scl	2;	.type	32;	.endef
	.seh_proc	initialized_local
initialized_local:
	.seh_endprologue
	mov	eax, ecx
	ret
	.seh_endproc
	.p2align 4
	.globl	assigned_later
	.def	assigned_later;	.scl	2;	.type	32;	.endef
	.seh_proc	assigned_later
assigned_later:
	.seh_endprologue
	jmp	initialized_local
	.seh_endproc
	.p2align 4
	.globl	unused_declaration
	.def	unused_declaration;	.scl	2;	.type	32;	.endef
	.seh_proc	unused_declaration
unused_declaration:
	.seh_endprologue
	xor	eax, eax
	ret
	.seh_endproc
	.p2align 4
	.globl	signed_byte
	.def	signed_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	signed_byte
signed_byte:
	.seh_endprologue
	movsx	eax, BYTE PTR [rcx]
	ret
	.seh_endproc
	.p2align 4
	.globl	unsigned_byte
	.def	unsigned_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	unsigned_byte
unsigned_byte:
	.seh_endprologue
	movzx	eax, BYTE PTR [rcx]
	ret
	.seh_endproc
	.p2align 4
	.globl	wide_local
	.def	wide_local;	.scl	2;	.type	32;	.endef
	.seh_proc	wide_local
wide_local:
	.seh_endprologue
	mov	rax, rcx
	ret
	.seh_endproc
	.p2align 4
	.globl	floating_local
	.def	floating_local;	.scl	2;	.type	32;	.endef
	.seh_proc	floating_local
floating_local:
	.seh_endprologue
	mulsd	xmm0, QWORD PTR .LC0[rip]
	ret
	.seh_endproc
	.p2align 4
	.globl	read_storage
	.def	read_storage;	.scl	2;	.type	32;	.endef
	.seh_proc	read_storage
read_storage:
	.seh_endprologue
	mov	rdx, QWORD PTR .refptr.external_value[rip]
	mov	eax, DWORD PTR global_zero[rip]
	add	eax, DWORD PTR global_initialized[rip]
	mov	edx, DWORD PTR [rdx]
	lea	eax, 11[rax+rdx]
	ret
	.seh_endproc
	.p2align 4
	.globl	static_local
	.def	static_local;	.scl	2;	.type	32;	.endef
	.seh_proc	static_local
static_local:
	.seh_endprologue
	mov	eax, DWORD PTR visits.0[rip]
	add	eax, 1
	mov	DWORD PTR visits.0[rip], eax
	ret
	.seh_endproc
	.p2align 4
	.globl	const_local
	.def	const_local;	.scl	2;	.type	32;	.endef
	.seh_proc	const_local
const_local:
	.seh_endprologue
	lea	eax, 3[rcx]
	ret
	.seh_endproc
	.p2align 4
	.globl	volatile_local
	.def	volatile_local;	.scl	2;	.type	32;	.endef
	.seh_proc	volatile_local
volatile_local:
	sub	rsp, 24
	.seh_stackalloc	24
	.seh_endprologue
	mov	DWORD PTR 12[rsp], ecx
	mov	eax, DWORD PTR 12[rsp]
	mov	edx, DWORD PTR 12[rsp]
	add	eax, edx
	add	rsp, 24
	ret
	.seh_endproc
	.p2align 4
	.globl	array_element
	.def	array_element;	.scl	2;	.type	32;	.endef
	.seh_proc	array_element
array_element:
	sub	rsp, 24
	.seh_stackalloc	24
	.seh_endprologue
	mov	rax, QWORD PTR .LC1[rip]
	movsx	rcx, ecx
	mov	QWORD PTR [rsp], rax
	mov	DWORD PTR 8[rsp], 9
	mov	eax, DWORD PTR [rsp+rcx*4]
	add	rsp, 24
	ret
	.seh_endproc
	.p2align 4
	.globl	string_byte
	.def	string_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	string_byte
string_byte:
	sub	rsp, 24
	.seh_stackalloc	24
	.seh_endprologue
	movsx	rcx, ecx
	mov	DWORD PTR 12[rsp], 7627107
	movzx	eax, BYTE PTR 12[rsp+rcx]
	add	rsp, 24
	ret
	.seh_endproc
	.section .rdata,"dr"
.LC2:
	.ascii "cat\0"
	.text
	.p2align 4
	.globl	literal_byte
	.def	literal_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	literal_byte
literal_byte:
	.seh_endprologue
	lea	rax, .LC2[rip]
	movsx	rcx, ecx
	movzx	eax, BYTE PTR [rax+rcx]
	ret
	.seh_endproc
	.p2align 4
	.globl	pointer_element
	.def	pointer_element;	.scl	2;	.type	32;	.endef
	.seh_proc	pointer_element
pointer_element:
	.seh_endprologue
	movsx	rdx, edx
	mov	eax, DWORD PTR [rcx+rdx*4]
	ret
	.seh_endproc
	.p2align 4
	.globl	record_fields
	.def	record_fields;	.scl	2;	.type	32;	.endef
	.seh_proc	record_fields
record_fields:
	.seh_endprologue
	movsx	edx, WORD PTR 8[rcx]
	movzx	eax, BYTE PTR [rcx]
	add	eax, DWORD PTR 4[rcx]
	add	eax, edx
	ret
	.seh_endproc
.lcomm visits.0,4,4
	.globl	global_constant
	.section .rdata,"dr"
	.align 4
global_constant:
	.long	9
	.globl	global_zero
	.bss
	.align 4
global_zero:
	.space 4
	.globl	global_initialized
	.data
	.align 4
global_initialized:
	.long	7
	.section .rdata,"dr"
	.align 8
.LC0:
	.long	0
	.long	1073217536
	.align 8
.LC1:
	.long	4
	.long	7
	.ident	"GCC: (Rev8, Built by MSYS2 project) 15.2.0"
	.section	.rdata$.refptr.external_value, "dr"
	.p2align	3, 0
	.globl	.refptr.external_value
	.linkonce	discard
.refptr.external_value:
	.quad	external_value
