	.file	"declarations.c"
	.intel_syntax noprefix
	.text
	.globl	global_initialized
	.data
	.align 4
global_initialized:
	.long	7
	.globl	global_zero
	.bss
	.align 4
global_zero:
	.space 4
	.globl	global_constant
	.section .rdata,"dr"
	.align 4
global_constant:
	.long	9
	.data
	.align 4
internal_value:
	.long	2
	.text
	.globl	initialized_local
	.def	initialized_local;	.scl	2;	.type	32;	.endef
	.seh_proc	initialized_local
initialized_local:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	eax, DWORD PTR 16[rbp]
	mov	DWORD PTR -4[rbp], eax
	mov	eax, DWORD PTR -4[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	assigned_later
	.def	assigned_later;	.scl	2;	.type	32;	.endef
	.seh_proc	assigned_later
assigned_later:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	eax, DWORD PTR 16[rbp]
	mov	DWORD PTR -4[rbp], eax
	mov	eax, DWORD PTR -4[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	unused_declaration
	.def	unused_declaration;	.scl	2;	.type	32;	.endef
	.seh_proc	unused_declaration
unused_declaration:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	.seh_endprologue
	mov	eax, 0
	pop	rbp
	ret
	.seh_endproc
	.globl	signed_byte
	.def	signed_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	signed_byte
signed_byte:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	QWORD PTR 16[rbp], rcx
	mov	rax, QWORD PTR 16[rbp]
	movzx	eax, BYTE PTR [rax]
	mov	BYTE PTR -1[rbp], al
	movsx	eax, BYTE PTR -1[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	unsigned_byte
	.def	unsigned_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	unsigned_byte
unsigned_byte:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	QWORD PTR 16[rbp], rcx
	mov	rax, QWORD PTR 16[rbp]
	movzx	eax, BYTE PTR [rax]
	mov	BYTE PTR -1[rbp], al
	movzx	eax, BYTE PTR -1[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	wide_local
	.def	wide_local;	.scl	2;	.type	32;	.endef
	.seh_proc	wide_local
wide_local:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	QWORD PTR 16[rbp], rcx
	mov	rax, QWORD PTR 16[rbp]
	mov	QWORD PTR -8[rbp], rax
	mov	rax, QWORD PTR -8[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	floating_local
	.def	floating_local;	.scl	2;	.type	32;	.endef
	.seh_proc	floating_local
floating_local:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	movsd	QWORD PTR 16[rbp], xmm0
	movsd	xmm0, QWORD PTR .LC0[rip]
	movsd	QWORD PTR -8[rbp], xmm0
	movsd	xmm0, QWORD PTR 16[rbp]
	mulsd	xmm0, QWORD PTR -8[rbp]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	read_storage
	.def	read_storage;	.scl	2;	.type	32;	.endef
	.seh_proc	read_storage
read_storage:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	.seh_endprologue
	mov	edx, DWORD PTR global_initialized[rip]
	mov	eax, DWORD PTR global_zero[rip]
	add	eax, edx
	mov	edx, 9
	add	edx, eax
	mov	eax, DWORD PTR internal_value[rip]
	add	edx, eax
	mov	rax, QWORD PTR .refptr.external_value[rip]
	mov	eax, DWORD PTR [rax]
	add	eax, edx
	pop	rbp
	ret
	.seh_endproc
	.globl	static_local
	.def	static_local;	.scl	2;	.type	32;	.endef
	.seh_proc	static_local
static_local:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	.seh_endprologue
	mov	eax, DWORD PTR visits.0[rip]
	add	eax, 1
	mov	DWORD PTR visits.0[rip], eax
	mov	eax, DWORD PTR visits.0[rip]
	pop	rbp
	ret
	.seh_endproc
	.globl	const_local
	.def	const_local;	.scl	2;	.type	32;	.endef
	.seh_proc	const_local
const_local:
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
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	volatile_local
	.def	volatile_local;	.scl	2;	.type	32;	.endef
	.seh_proc	volatile_local
volatile_local:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	eax, DWORD PTR 16[rbp]
	mov	DWORD PTR -4[rbp], eax
	mov	edx, DWORD PTR -4[rbp]
	mov	eax, DWORD PTR -4[rbp]
	add	eax, edx
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	array_element
	.def	array_element;	.scl	2;	.type	32;	.endef
	.seh_proc	array_element
array_element:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR -12[rbp], 4
	mov	DWORD PTR -8[rbp], 7
	mov	DWORD PTR -4[rbp], 9
	mov	eax, DWORD PTR 16[rbp]
	cdqe
	mov	eax, DWORD PTR -12[rbp+rax*4]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	string_byte
	.def	string_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	string_byte
string_byte:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	mov	DWORD PTR -4[rbp], 7627107
	mov	eax, DWORD PTR 16[rbp]
	cdqe
	movzx	eax, BYTE PTR -4[rbp+rax]
	movzx	eax, al
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.section .rdata,"dr"
.LC1:
	.ascii "cat\0"
	.text
	.globl	literal_byte
	.def	literal_byte;	.scl	2;	.type	32;	.endef
	.seh_proc	literal_byte
literal_byte:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	DWORD PTR 16[rbp], ecx
	lea	rax, .LC1[rip]
	mov	QWORD PTR -8[rbp], rax
	mov	eax, DWORD PTR 16[rbp]
	movsx	rdx, eax
	mov	rax, QWORD PTR -8[rbp]
	add	rax, rdx
	movzx	eax, BYTE PTR [rax]
	movzx	eax, al
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	pointer_element
	.def	pointer_element;	.scl	2;	.type	32;	.endef
	.seh_proc	pointer_element
pointer_element:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	sub	rsp, 16
	.seh_stackalloc	16
	.seh_endprologue
	mov	QWORD PTR 16[rbp], rcx
	mov	DWORD PTR 24[rbp], edx
	mov	rax, QWORD PTR 16[rbp]
	mov	QWORD PTR -8[rbp], rax
	mov	eax, DWORD PTR 24[rbp]
	cdqe
	lea	rdx, 0[0+rax*4]
	mov	rax, QWORD PTR -8[rbp]
	add	rax, rdx
	mov	eax, DWORD PTR [rax]
	add	rsp, 16
	pop	rbp
	ret
	.seh_endproc
	.globl	record_fields
	.def	record_fields;	.scl	2;	.type	32;	.endef
	.seh_proc	record_fields
record_fields:
	push	rbp
	.seh_pushreg	rbp
	mov	rbp, rsp
	.seh_setframe	rbp, 0
	.seh_endprologue
	mov	QWORD PTR 16[rbp], rcx
	mov	rax, QWORD PTR 16[rbp]
	movzx	eax, BYTE PTR [rax]
	movzx	edx, al
	mov	rax, QWORD PTR 16[rbp]
	mov	eax, DWORD PTR 4[rax]
	add	edx, eax
	mov	rax, QWORD PTR 16[rbp]
	movzx	eax, WORD PTR 8[rax]
	cwde
	add	eax, edx
	pop	rbp
	ret
	.seh_endproc
.lcomm visits.0,4,4
	.section .rdata,"dr"
	.align 8
.LC0:
	.long	0
	.long	1073217536
	.ident	"GCC: (Rev8, Built by MSYS2 project) 15.2.0"
	.section	.rdata$.refptr.external_value, "dr"
	.p2align	3, 0
	.globl	.refptr.external_value
	.linkonce	discard
.refptr.external_value:
	.quad	external_value
