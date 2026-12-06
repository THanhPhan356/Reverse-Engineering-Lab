# Từ C đến assembly: khai báo, if/else và vòng lặp

**Nhớ đọc thêm repo [Assembly with emu8086](https://github.com/THanhPhan356/assembly-with-emu-8086)** để ôn thanh ghi, cờ trạng thái, stack, phép so sánh và lệnh nhảy. Có thể bắt đầu từ [jumps](https://github.com/THanhPhan356/assembly-with-emu-8086/blob/main/basic/jumps.md) và [stack](https://github.com/THanhPhan356/assembly-with-emu-8086/blob/main/basic/stack.md).

Mục tiêu: nhìn một đoạn C đơn giản, dự đoán cách compiler biểu diễn nó, rồi đọc assembly và byte mã máy để kiểm tra. Đây là các ví dụ tự viết, độc lập với bài tập trên pwn.college.

## Đọc theo thứ tự nào?

| File | Nội dung |
|---|---|
| [basics.c](basics.c) · [basics.h](basics.h) | Khai báo/khởi tạo biến, if/else signed và unsigned, for, mảng/con trỏ, gọi hàm |
| [basics-O0.s](basics-O0.s) | Assembly do GCC sinh khi tắt tối ưu; đọc file này trước |
| [basics-O0.disasm.txt](basics-O0.disasm.txt) | Byte mã máy và disassembly của object file |
| [basics-O2.s](basics-O2.s) | Cùng source nhưng bật tối ưu; so sánh sau khi hiểu bản O0 |
| [verify.c](verify.c) · [build.ps1](build.ps1) | Sinh lại các file và kiểm tra hành vi |

Các file mẫu được tạo bằng **GCC 15.2.0 (MSYS2 UCRT64), target `x86_64-w64-mingw32`**, cú pháp Intel, trên Windows. `int` ở target này rộng 32 bit; con trỏ rộng 64 bit. Đây là **x86-64**, không phải 8086 16 bit: không chép các file `.s` này vào emu8086.

Luồng công cụ:

```text
basics.c --gcc -S--> basics-O0.s --assembler--> basics.o --objdump--> disassembly
```

Assembly là cách viết lệnh bằng chữ; mã máy là các byte CPU thực thi. `objdump` giải mã byte thành assembly, nhưng không tự khôi phục tên biến và cấu trúc C ban đầu.

## 1. Các ký hiệu cần biết

| Ký hiệu/lệnh | Cách đọc trong các ví dụ này |
|---|---|
| `eax`, `ecx`, `edx` | Thanh ghi 32 bit; `rax`, `rcx`, `rdx` là thanh ghi 64 bit tương ứng |
| `rbp`, `rsp` | Mốc stack frame và đỉnh stack trong bản O0 này |
| `DWORD PTR -4[rbp]` | Đọc/ghi 4 byte tại địa chỉ `rbp - 4`; cũng viết là `[rbp-4]` |
| `QWORD PTR` | Toán hạng bộ nhớ rộng 8 byte |
| `mov dst, src` | Sao chép giá trị từ `src` sang `dst` |
| `lea dst, expression` | Tính biểu thức địa chỉ, không đọc dữ liệu tại địa chỉ đó |
| `cmp a, b` | Cập nhật flags như tính `a - b`, không lưu hiệu |
| `jle`, `jmp` | Nhảy có điều kiện signed `<=`, hoặc nhảy vô điều kiện |
| `call`, `ret` | Gọi hàm, lưu địa chỉ trở về lên stack; quay về bằng địa chỉ đó |

Windows x64 truyền các đối số integer/pointer đầu tiên qua `rcx`, `rdx`, `r8`, `r9`; với `int` ở đây dùng phần 32 bit như `ecx`, `edx`. Kết quả `int` trả qua `eax`. Linux x86-64 dùng quy ước truyền tham số khác.

Các dòng `.globl`, `.align`, `.seh_*` là chỉ thị cho assembler/metadata, không phải lệnh CPU. `.L4` là nhãn do compiler đặt; số nhãn và offset có thể thay đổi khi biên dịch lại.

## 2. Khai báo, khởi tạo và gán biến

Đọc thêm [thí nghiệm khai báo C và dấu hiệu trong assembly](declarations/README.md): biến local/global, `static`, `const`, `volatile`, `extern`, kiểu số, mảng, chuỗi, con trỏ và struct.

```c
int initialized_global = 7;
int zero_global;

int local_variables(int input)
{
    int offset = 3;
    int result = input + offset;
    return result;
}
```

Trong file O0, `initialized_global` nằm ở `.data` với `.long 7`; `zero_global` nằm ở `.bss` với `.space 4`. Biến global không có initializer vẫn được khởi tạo bằng 0 theo C. Ngược lại, không được đọc một biến local `int x;` trước khi gán giá trị cho nó.

Phần thân `local_variables`, trích từ file O0:

```asm
mov DWORD PTR 16[rbp], ecx   # lưu input vào ô stack dành cho đối số
mov DWORD PTR -4[rbp], 3    # offset = 3
mov edx, DWORD PTR 16[rbp]  # edx = input
mov eax, DWORD PTR -4[rbp]  # eax = offset
add eax, edx               # eax = offset + input
mov DWORD PTR -8[rbp], eax  # result = eax
mov eax, DWORD PTR -8[rbp]  # giá trị trả về
```

Compiler quyết định vị trí lưu biến; tên `offset` và `result` không còn trong các lệnh trên. Không có quy tắc “mỗi khai báo C sinh một lệnh assembly”. Ở O2, toàn bộ thân hàm chỉ còn:

```asm
lea eax, 3[rcx]            # input + 3; không truy cập bộ nhớ
ret
```

Stack frame O0 mở bằng `push rbp; mov rbp, rsp; sub rsp, 16`, kết thúc bằng `add rsp, 16; pop rbp; ret`. Không phải hàm nào cũng cần frame như vậy; bản O2 trên bỏ nó.

## 3. if/else: so sánh rồi chọn đường đi

```c
if (a > b) {
    return a;
} else {
    return b;
}
```

Đoạn quyết định trong `larger_signed` ở O0:

```asm
mov eax, DWORD PTR 16[rbp]  # a
cmp eax, DWORD PTR 24[rbp]  # a - b -> flags
jle .L4                    # a <= b: sang else
mov eax, DWORD PTR 16[rbp]  # a > b: return a
jmp .L5                    # bỏ qua else
.L4:
mov eax, DWORD PTR 24[rbp]  # return b
.L5:
```

Với `(a,b)=(8,3)`, `jle` không nhảy và kết quả là 8. Với `(3,8)`, nó nhảy đến `.L4` và kết quả vẫn là 8. Với `(5,5)`, đi nhánh else, trả 5.

Compiler đảo điều kiện `>` thành `<=` để nhảy qua nhánh then. Đọc cả hai đường đi, không đoán cấu trúc C chỉ từ tên một lệnh nhảy.

### Signed khác unsigned ở đâu?

`larger_unsigned` có cùng cấu trúc C nhưng kiểu `unsigned int`. Trong file O0 này, compiler so sánh theo thứ tự **b - a**, rồi dùng `jnb` (cùng nghĩa `jae`) để sang else khi `b >= a` theo unsigned.

| Quan hệ sau `cmp a,b` | Signed | Unsigned |
|---|---|---|
| `a > b` | `jg` | `ja` |
| `a >= b` | `jge` | `jae` / `jnb` |
| `a < b` | `jl` | `jb` |
| `a <= b` | `jle` | `jbe` |

Signed `jle` kiểm tra `ZF=1` hoặc `SF!=OF`; unsigned `jae` kiểm tra `CF=0`. Cùng chuỗi bit `0xffffffff` biểu diễn `-1` nếu là signed 32 bit, hoặc `4294967295` nếu là unsigned 32 bit. Vì vậy, phải kiểm tra cả **thứ tự toán hạng và kiểu so sánh**.

### if/else có thể không còn lệnh nhảy

`larger_signed` ở O2:

```asm
cmp ecx, edx
mov eax, edx               # mặc định lấy b; mov không đổi flags
cmovge eax, ecx            # nếu a >= b thì lấy a
ret
```

`cmovge` là conditional move, không phải jump. Điều kiện `>=` vẫn cho kết quả đúng khi `a == b`. Không thấy nhánh không có nghĩa source không có `if`.

## 4. for: khởi tạo, kiểm tra, thân vòng lặp, cập nhật

Đọc tiếp [thí nghiệm for và while](loops/README.md): đủ 8 tổ hợp giữ/bỏ ba phần của `for`, quan sát khi bỏ mà không bù, và đối chiếu với `while` bằng assembly.

```c
int total = 0;
for (int i = 1; i <= n; ++i) {
    total += i;
}
return total;
```

Trong `sum_to` O0, `total` ở `[rbp-4]`, `i` ở `[rbp-8]`, `n` ở `[rbp+16]`:

```asm
mov DWORD PTR -4[rbp], 0
mov DWORD PTR -8[rbp], 1
jmp .L10                   # kiểm tra trước lần chạy đầu
.L11:
mov eax, DWORD PTR -8[rbp]
add DWORD PTR -4[rbp], eax # total += i
add DWORD PTR -8[rbp], 1   # ++i
.L10:
mov eax, DWORD PTR -8[rbp]
cmp eax, DWORD PTR 16[rbp]
jle .L11                   # i <= n: quay lại thân vòng lặp
```

`n=0` bỏ qua thân và trả 0; `n=3` cộng `1+2+3=6`. Nhánh nhảy ngược là dấu hiệu hữu ích để tìm vòng lặp. Một vòng `while` tương đương có thể sinh cùng assembly, nên disassembly không xác định duy nhất từ khóa C ban đầu.

## 5. Mảng, con trỏ và gọi hàm

`array_and_pointer` khai báo `int local[3] = {4,7,9}` và trả `local[1] + values[index]`.

- O0 ghi ba phần tử vào stack; dùng `cdqe` để mở rộng index signed từ `eax` lên `rax`, rồi tính offset `index * 4` bằng `lea`.
- O2 bỏ mảng local vì `local[1]` luôn bằng 7:

```asm
movsx rdx, edx
mov eax, DWORD PTR [rcx+rdx*4] # values[index]; mỗi int rộng 4 byte
add eax, 7
ret
```

`call_example` gọi `larger_signed(a,b)`, nhận kết quả qua `eax`, rồi cộng 1. Trong bản O2, `sub rsp,40` trước `call` cung cấp 32 byte shadow space theo Windows x64 cùng phần điều chỉnh để giữ alignment; sau đó `add rsp,40` khôi phục stack. Không nên suy ra “40 byte biến local” chỉ từ lệnh này. Flag `-fno-inline` được dùng để giữ lời gọi hàm dễ quan sát.

## 6. Đọc byte mã máy của một nhánh

Trích [disassembly O0](basics-O0.disasm.txt), địa chỉ là offset trong `.text` của object file, chưa phải địa chỉ runtime:

```text
33: 3b 45 18    cmp eax,DWORD PTR [rbp+0x18]
36: 7e 05       jle 3d
38: 8b 45 10    mov eax,DWORD PTR [rbp+0x10]
3b: eb 03       jmp 40
3d: 8b 45 18    mov eax,DWORD PTR [rbp+0x18]
```

Các số trên là hexadecimal. `7e` là opcode short `jle`; byte `05` là displacement signed tính từ **cuối lệnh**: `0x38 + 0x05 = 0x3d`. Tương tự, `eb 03` nhảy từ cuối lệnh `0x3d` đến `0x40`. Lệnh nhảy xa hơn có thể dùng encoding khác; không phải mọi `jle` đều dài hai byte.

`objdump` in `jae`, còn file `.s` dùng alias `jnb`; hai tên ở đây mô tả cùng điều kiện unsigned.

## 7. Sinh lại và kiểm tra

Cần GCC và GNU objdump trong PATH. Mở PowerShell tại thư mục `example`:

```powershell
gcc --version
gcc -dumpmachine
.\build.ps1
```

Script sinh assembly O0/O2, lắp ráp và liên kết **chính các file `.s` vừa sinh** với `verify.c`, chạy cả hai executable, rồi sinh object và disassembly O0. Executable/object nằm trong `artifacts/` đã được Git ignore. Các file `.s` và `.txt` được giữ trong Git làm tài liệu đọc.

Các lệnh chính nếu muốn chạy từng bước:

```powershell
gcc -std=c17 -O0 -fno-inline -S -masm=intel basics.c -o basics-O0.s
gcc -std=c17 -O0 basics-O0.s verify.c -o artifacts/verify-O0.exe
.\artifacts\verify-O0.exe
gcc -std=c17 -O0 -fno-inline -c basics.c -o artifacts/basics.o
objdump -dr -Mintel artifacts/basics.o
```

Kết quả kiểm tra: mỗi bản in `All examples passed.`. Kiểm tra bao gồm hai nhánh if/else, trường hợp bằng nhau, số âm, `INT_MIN/INT_MAX`, unsigned `UINT_MAX`, vòng lặp `n=0..1000`, ba index mảng và lời gọi hàm. Đây là kiểm tra các trường hợp cụ thể, không phải chứng minh cho mọi đầu vào.

Giới hạn ví dụ: dùng số nhỏ cho phép cộng để không gây signed overflow; `sum_to` nhận `0..1000`; con trỏ phải hợp lệ và index phải trong mảng. Trong `call_example`, giá trị lớn hơn phải nhỏ hơn `INT_MAX`; trong `local_variables` và truy cập mảng, phép cộng cũng phải nằm trong miền `int`. Không diễn giải hành vi undefined của C thành quy tắc CPU.

Compiler, target hoặc mức tối ưu khác có thể sinh lệnh và layout khác. Muốn đối chiếu đúng các trích đoạn, dùng môi trường ghi ở đầu bài. Các ví dụ này được chạy trên Windows x64; chưa kiểm tra trực tiếp bằng GDB hoặc Ghidra.

## Tự luyện

1. Đổi `a > b` thành `a >= b`: kết quả và assembly có nhất thiết thay đổi không?
2. Đổi `int` thành `unsigned int`: ghi lại thứ tự `cmp` và lệnh nhảy mới.
3. Viết lại `for` bằng `while`, rồi so sánh hai file assembly.
4. Với mỗi function, dự đoán kết quả trước khi xem `verify.c`; theo dõi thanh ghi/stack để giải thích kết quả đó.
