# Khai báo C: assembly làm gì và nhận biết bằng dấu hiệu nào?

Đọc [bài nền tảng](../README.md); **nhớ đọc thêm [Assembly with emu8086](https://github.com/THanhPhan356/assembly-with-emu-8086)** để ôn thanh ghi, toán hạng bộ nhớ, stack và địa chỉ.

Các ví dụ dưới đây là C17 tự viết, được biên dịch và chạy bằng GCC 15.2.0 MSYS2 UCRT64, Windows x86-64, cú pháp Intel. Đây không phải assembly 8086. Đọc [declarations.c](declarations.c) cạnh [assembly O0](declarations-O0.s), rồi so với [O2](declarations-O2.s).

## 1. Bảng nhận biết nhanh

| C trong bài | Assembly/dữ liệu thực tế ở target này | Dấu hiệu cần theo dõi |
|---|---|---|
| `int value = input;` | O0 sao chép `ecx` qua stack; O2 chỉ `mov eax,ecx` | Luồng giá trị 32 bit, không nhất thiết có ô nhớ local |
| `int value; value = input;` | Cùng lệnh với khởi tạo ngay | Không phân biệt chắc chắn hai cách viết từ machine code |
| `int unused;` chỉ dùng trong `sizeof` | Không có lệnh khởi tạo hay đọc `unused` | Khai báo có thể biến mất hoàn toàn |
| `signed char value = *p;` | O2 `movsx eax,BYTE PTR [rcx]` | Đọc 1 byte rồi sign-extend thành giá trị trả về 32 bit |
| `unsigned char value = *p;` | O2 `movzx eax,BYTE PTR [rcx]` | Đọc 1 byte rồi zero-extend |
| `long long value = input;` | O0 dùng `QWORD PTR`; O2 `mov rax,rcx` | Dữ liệu 64 bit; riêng độ rộng chưa đủ suy ra kiểu C |
| `double factor = 1.5;` | `movsd` / `mulsd`, thanh ghi `xmm0`, hằng trong `.rdata` | Phép toán floating-point 64 bit trong hàm này |
| Global `int x = 7;` | `.data`, `.long 7`; đọc bằng `x[rip]` | Dữ liệu có sẵn, không phải lệnh `mov 7` chạy khi gọi hàm |
| Global `int x;` | `.bss`, `.space 4` | Đối tượng static storage được khởi tạo 0 trước khi dùng |
| Local `static Count visits;` | Symbol `visits.0` trong `.bss`, đọc/ghi qua `[rip]` | Giá trị tồn tại qua nhiều lần gọi hàm |
| `const int offset = 3;` | O0 có ô stack; O2 gộp thành `lea eax,3[rcx]` | `const` không đảm bảo có dữ liệu trong vùng chỉ đọc |
| `volatile int value = input;` | O2 vẫn ghi/đọc ô stack | Các lần truy cập volatile được giữ trong ví dụ này |
| `extern int external_value;` | Symbol chưa định nghĩa trong object này, dùng relocation | Khai báo tham chiếu tới định nghĩa ở nơi khác |
| `int values[3] = {4,7,9};` | O0 ba lần ghi DWORD liên tiếp, truy cập với `index*4` | Cụm dữ liệu liên tiếp và stride 4 byte |
| `const char text[] = "cat";` | O0 ghi 4 byte `63 61 74 00` lên stack | Mảng chứa bản sao các ký tự, gồm `\0` |
| `const char *text = "cat";` | Lấy địa chỉ `.rdata` bằng `lea`, giữ con trỏ 8 byte | Con trỏ và dữ liệu mà nó trỏ tới là hai thứ khác nhau |
| `const int *pointer = base;` | Giữ địa chỉ; đọc bằng `[base+index*4]` | Theo dõi giá trị như một địa chỉ rồi dereference |
| `struct Record` | Đọc các trường tại offset 0, 4, 8, với độ rộng khác nhau | Layout nhiều trường và padding |
| `typedef unsigned int Count;` | Không có lệnh riêng cho typedef | Alias kiểu chỉ phục vụ compiler |

Đây là dấu hiệu **trong các mẫu đã kiểm tra**, không phải ánh xạ một-một từ C sang assembly. Tối ưu hóa có thể xóa, gộp hoặc đổi hình thức biểu diễn.

## 2. Khai báo khác khởi tạo và gán như thế nào?

```c
int initialized_local(int input)
{
    int value = input; // khai báo kèm khởi tạo
    return value;
}

int assigned_later(int input)
{
    int value;         // khai báo, chưa có giá trị để đọc
    value = input;     // phép gán
    return value;
}
```

Cả hai sinh cùng chuỗi lệnh O0. Trích phần sao chép:

```asm
mov DWORD PTR 16[rbp], ecx # lưu đối số input
mov eax, DWORD PTR 16[rbp]
mov DWORD PTR -4[rbp], eax # value nhận input
mov eax, DWORD PTR -4[rbp] # trả value
```

Trong Windows x64, đối số `int` đầu tiên ở `ecx`, giá trị trả về ở `eax`. `[rbp-4]` là ô stack của `value` trong bản này; `[rbp+16]` là ô lưu đối số, không phải một biến local khác chỉ vì cùng dùng `rbp`.

Ở O2, `initialized_local` chỉ còn `mov eax,ecx; ret`. GCC gộp `assigned_later` bằng cách cho nó `jmp initialized_local`. CPU không thấy từ khóa `int` hay tên biến; nó chỉ xử lý các lệnh và giá trị.

`unused_declaration` có `int unused; (void)sizeof unused; return 0;`. Với kiểu `int` cố định này, `sizeof` không đánh giá giá trị của biến; không có lần đọc hay ghi ô nhớ cho `unused`, ngay cả ở O0. Không thể từ đó kết luận rằng đọc một local chưa khởi tạo là hợp lệ. `sizeof` của kiểu có kích thước biến đổi có quy tắc khác, ngoài phạm vi bài này.

## 3. Độ rộng và signed/unsigned: đừng chỉ nhìn tên thanh ghi

Trên target này:

| Toán hạng | Độ rộng | Ví dụ trong bài |
|---|---:|---|
| `BYTE PTR` | 1 byte | `char`, trường `tag` |
| `WORD PTR` | 2 byte | Trường `short code` |
| `DWORD PTR` | 4 byte | `int`, `Count` |
| `QWORD PTR` | 8 byte | `long long`, con trỏ, dữ liệu `double` |

Ở O2:

```asm
signed_byte:
    movsx eax, BYTE PTR [rcx] # 0xff -> int -1
    ret

unsigned_byte:
    movzx eax, BYTE PTR [rcx] # 0xff -> int 255
    ret
```

`movsx` sao chép bit dấu khi mở rộng; `movzx` chèn bit 0. Trong bản O0 của `signed_byte`, compiler ban đầu cũng dùng `movzx` để lấy byte thô, rồi lưu byte và dùng `movsx` khi chuyển local thành `int`. Vì vậy, phải theo dõi **cả chuỗi xử lý**, không gán nhãn unsigned chỉ vì gặp một `movzx`.

Một lệnh `mov eax,...` cho biết thao tác 32 bit, chưa chứng minh source là `int`; có thể là unsigned hoặc bit dữ liệu của kiểu khác. `QWORD PTR` cũng không phân biệt được số nguyên 64 bit với địa chỉ.

`wide_local` dùng `long long`, trả qua `rax`; ở O2 chỉ còn `mov rax,rcx; ret`. Trong `floating_local`:

```c
double factor = 1.5;
return input * factor;
```

O2 sinh `mulsd xmm0,QWORD PTR .LC0[rip]`. Hằng `.LC0` chứa biểu diễn double của 1.5; `mulsd` thực hiện phép nhân scalar double. `movsd` trong hàm này là chuyển dữ liệu scalar double giữa thanh ghi XMM và bộ nhớ, không phải phép ép kiểu số nguyên thành double.

## 4. Global, static và extern: dữ liệu có thể tồn tại trước khi hàm chạy

Source có các khai báo/định nghĩa:

```c
int global_initialized = 7;
int global_zero;
const int global_constant = 9;
static int internal_value = 2;
```

O0 bố trí dữ liệu như sau; các chỉ thị assembler được giản lược:

```asm
.data
global_initialized:
    .long 7
internal_value:
    .long 2

.bss
global_zero:
    .space 4

.section .rdata,"dr"
global_constant:
    .long 9
```

`.long`, `.space`, `.section` mô tả dữ liệu/bố trí, **không phải lệnh CPU**. Dữ liệu static được chuẩn bị cho chương trình trước các lần gọi hàm; không có hàm C nào chạy `mov global_zero,0` mỗi lần `read_storage` được gọi. Loader/runtime cung cấp vùng zero-initialized theo quy ước của executable.

Dấu hiệu khi dùng dữ liệu trong hàm O0:

```asm
mov edx, DWORD PTR global_initialized[rip]
mov eax, DWORD PTR global_zero[rip]
```

`[rip+...]` là cách địa chỉ hóa tương đối theo vị trí lệnh trong x86-64; đích có thể là global, static, hằng hay dữ liệu khác. Cần xem symbol/section và cách sử dụng để phân biệt.

`static int internal_value` ở phạm vi file có internal linkage; `static Count visits` bên trong hàm có phạm vi local nhưng static storage duration. Hai cách dùng `static` này không có nghĩa giống hệt nhau về phạm vi.

```c
Count static_local(void)
{
    static Count visits;
    ++visits;
    return visits;
}
```

O0 lẫn O2 đọc `visits.0[rip]`, tăng 1, ghi lại. Symbol nằm trong `.bss`, không nằm ở `[rbp-offset]`. Ba lần gọi trong cùng process trả **1, 2, 3**; nó không tự reset mỗi lần vào hàm. Tên `visits.0` là tên GCC sinh trong mẫu; binary đã strip symbol sẽ khó nhận biết hơn.

Ở O2, `internal_value` không bị sửa trong translation unit nên GCC gộp 2 vào hằng tính toán; cùng với `global_constant=9` thành số 11 trong `read_storage`. Không thấy một lần đọc bộ nhớ không có nghĩa đối tượng chưa từng xuất hiện trong source.

### extern: khai báo địa chỉ/kiểu để dùng, không định nghĩa thêm đối tượng

[declarations.h](declarations.h) khai báo `extern int external_value;`; [verify.c](verify.c) định nghĩa `int external_value=11;` trong translation unit khác. Riêng object của `declarations.c` chưa có định nghĩa cho symbol này.

Trong bản MinGW này, O0 dùng một mục tham chiếu phụ:

```asm
mov rax, QWORD PTR .refptr.external_value[rip] # lấy địa chỉ đối tượng
mov eax, DWORD PTR [rax]                      # đọc giá trị int tại địa chỉ đó
```

Mục `.refptr.external_value` chứa `.quad external_value`, để linker hoàn tất địa chỉ. Đây là cách compiler/toolchain này xử lý tham chiếu; không phải mọi `extern` đều cần hai lệnh hay đều là import từ DLL.

[Symbol table](declarations-symbols.txt) của object ghi `external_value` với `sec 0` (undefined), còn các global đã định nghĩa thuộc `.data`, `.bss` hoặc `.rdata`. Việc chỉ khai báo `extern` không tự sinh lệnh; lệnh ở trên xuất hiện do **sử dụng** biến trong biểu thức.

## 5. const và volatile: khác nhau ở ý nghĩa và ở code sinh ra

```c
const int offset = 3;
return input + offset;
```

O0 ghi `3` vào `[rbp-4]`; O2 chỉ `lea eax,3[rcx]; ret`. `const` giới hạn việc sửa đối tượng qua tên/lvalue đó trong C, không hứa rằng đối tượng luôn nằm trong `.rdata`. Một local không có `const` nhưng cũng không bị sửa có thể sinh cùng các lệnh.

```c
volatile int value = input;
return value + value;
```

Ở O2, sau khi cấp stack, vẫn có:

```asm
mov DWORD PTR 12[rsp], ecx
mov eax, DWORD PTR 12[rsp]
mov edx, DWORD PTR 12[rsp]
add eax, edx
```

Hai lần đọc volatile được giữ thay vì biến toàn bộ biểu thức thành `input*2` trong thanh ghi. Nhưng nhiều lần đọc bộ nhớ tự nó chưa chứng minh source có `volatile`; cần xét context. `volatile` không thay thế atomic hay đồng bộ giữa các thread.

## 6. Mảng, chuỗi và con trỏ: chứa dữ liệu hay chứa địa chỉ?

### Mảng int: dữ liệu liên tiếp, truy cập theo stride

```c
int values[3] = {4, 7, 9};
return values[index];
```

O0 ghi lần lượt DWORD vào `[rbp-12]`, `[rbp-8]`, `[rbp-4]`. Sau khi mở rộng index lên 64 bit, đọc `DWORD PTR -12[rbp+rax*4]`. Offset tăng 4 byte theo index phù hợp với mảng int trên target này.

Ở O2, GCC gộp hai giá trị 4 và 7 thành một lần ghi QWORD, rồi ghi DWORD 9. **Một lần ghi 8 byte không đủ kết luận source có một biến 64 bit**: trong trường hợp này nó khởi tạo hai phần tử int cùng lúc.

### Mảng chuỗi và con trỏ tới literal trông khác nhau

```c
const char text[] = "cat"; // mảng local chứa 4 byte
```

`string_byte` O0 ghi `mov DWORD PTR -4[rbp],7627107`. Số thập phân đó là `0x00746163`; little-endian ghi các byte `63 61 74 00`, tức `c a t \0`. Không phải compiler bỏ chuỗi để thay bằng một số vô nghĩa. Kiểu `const` của mảng không ngăn compiler khởi tạo nó trên stack.

```c
const char *text = "cat";  // con trỏ local tới string literal
```

`literal_byte` O0 có literal `.LC1: .ascii "cat\0"` trong `.rdata`, rồi:

```asm
lea rax, .LC1[rip]         # địa chỉ ký tự đầu, không đọc giá trị ký tự
mov QWORD PTR -8[rbp], rax # text nhận địa chỉ 64 bit
```

Sau đó mới cộng index và đọc BYTE tại địa chỉ tính được. Ở O2, ô lưu con trỏ local bị bỏ nhưng literal vẫn được dùng. Trên target này `sizeof text` là 4 với khai báo mảng trên, còn 8 với khai báo con trỏ. Không được sửa nội dung string literal.

### Con trỏ int: chỉ sao chép địa chỉ, không sao chép cả mảng

```c
const int *pointer = base;
return pointer[index];
```

Ở O0, `pointer` là ô QWORD `[rbp-8]`; phần tử được đọc bằng DWORD. O2 chỉ còn:

```asm
movsx rdx, edx                    # index -> 64 bit
mov eax, DWORD PTR [rcx+rdx*4]    # *(base + index)
ret
```

`const int *pointer` cho phép đổi con trỏ nhưng không sửa int qua con trỏ này. `int *const pointer` thì ngược lại: không đổi con trỏ nhưng có thể sửa int được trỏ tới. Các qualifier này không có opcode riêng để nhận diện chắc chắn từ binary.

`lea` cũng có thể chỉ dùng để tính số như `input+3`; gặp một `lea` riêng lẻ chưa đủ kết luận đang khai báo con trỏ. Theo dõi xem kết quả có được dùng làm địa chỉ truy cập bộ nhớ hay không.

## 7. Struct: nhận biết bằng nhiều offset và độ rộng truy cập

```c
struct Record {
    unsigned char tag;
    int count;
    short code;
};
```

Layout đã được kiểm tra bằng `_Static_assert` trên target này:

| Byte offset | Nội dung |
|---:|---|
| 0 | `tag` (1 byte) |
| 1–3 | Padding để căn chỉnh `count` |
| 4–7 | `count` (4 byte) |
| 8–9 | `code` (2 byte) |
| 10–11 | Padding cuối struct |

Tổng kích thước **12 byte**, không phải `1+4+2=7`. Không đọc padding như một trường dữ liệu; layout có thể đổi theo target, packing và định nghĩa struct.

`record_fields` trả `tag+count+code`. O2:

```asm
movsx edx, WORD PTR 8[rcx] # signed short code
movzx eax, BYTE PTR [rcx]  # unsigned char tag
add eax, DWORD PTR 4[rcx]  # int count
add eax, edx
ret
```

Một địa chỉ base được dùng với offset 0, 4, 8 và độ rộng khác nhau là dấu hiệu để dựng giả thuyết struct. Chưa đủ để khôi phục chính xác tên trường hoặc chứng minh đây không phải một buffer được truy cập bằng cast. Trong O0, việc mở rộng short có thể tách thành đọc WORD rồi `cwde`; đọc cả chuỗi lệnh thay vì chỉ tìm `movsx`.

`typedef unsigned int Count;` chỉ đặt tên khác cho kiểu; việc khai báo kiểu struct cũng không tự khởi tạo một object. Phải có đối tượng hoặc thao tác dùng kiểu đó mới có thể cần storage/lệnh. Macro thay thế trước giai đoạn compiler sinh assembly; nó cũng không có opcode riêng.

## 8. Cách tự nhận biết khi không có source

1. Xác định target/ABI và mức tối ưu trước. Trong bài này Windows x64 dùng `rcx`/`ecx` cho đối số đầu; `xmm0` dùng cho đối số double đầu tiên và kết quả double.
2. Theo dõi nguồn và đích của từng giá trị: immediate, stack, đối số, symbol hay dữ liệu được dereference.
3. Ghi độ rộng mỗi lần truy cập; xem phép mở rộng/cast và phép toán tiếp theo. Tránh suy kiểu chỉ từ một lệnh `mov`.
4. Phân biệt local trên stack, dữ liệu static qua symbol/section, và con trỏ tới dữ liệu. Địa chỉ trên stack cũng có thể chỉ là spill hoặc ô lưu đối số.
5. Kiểm tra nhiều lần gọi hoặc thay đổi input. Trong bài, sửa các global làm đổi `read_storage`; gọi `static_local` ba lần cho 1,2,3.
6. Ghi giả thuyết cùng bằng chứng; phân biệt “đã thấy một lần ghi 4 byte” với “đã biết source khai báo int”.

Trong [disassembly O0](declarations-O0.disasm.txt), những dòng `IMAGE_REL_AMD64_REL32` là relocation để linker sửa tham chiếu. Địa chỉ kiểu `[rip+0]` và chú thích đích tạm trong object **chưa phải địa chỉ runtime cuối cùng**. Dùng relocation và symbol table cùng với lệnh, không suy đích chỉ từ byte placeholder.

## 9. Sinh lại và kiểm tra

Mở PowerShell tại `example/declarations`, với GCC và objdump trong PATH:

```powershell
.\build.ps1
```

Script sinh assembly O0/O2; lắp ráp chính các file `.s` với [verify.c](verify.c); chạy kiểm tra; xuất [disassembly](declarations-O0.disasm.txt) và [symbol table](declarations-symbols.txt). Executable/object ở `artifacts/`, được Git ignore.

Đã chạy đúng ở cả O0/O2, gồm: giá trị biên int/long long; signed/unsigned byte; double; global mặc định 0 và thay đổi global; static qua nhiều lần gọi; const/volatile; toàn bộ index hợp lệ của mảng và hai cách khai báo chuỗi; con trỏ; offset, padding và các trường struct. Kết quả:

```text
signed byte -1 -> -1; unsigned byte 255 -> 255
Record offsets: tag=0 count=4 code=8; size=12
All declaration experiments passed.
```

Giới hạn: các con trỏ phải hợp lệ; index của mảng int là 0..2, chuỗi là 0..3; các phép cộng phải không tràn signed int. Đặc biệt `const_local` cần `input<=INT_MAX-3`, `volatile_local` cần tổng hai lần đọc nằm trong miền int. Ví dụ volatile chạy với biến local không có tác nhân sửa bất đồng bộ. Các kiểm tra này không chứng minh mọi đầu vào hay khôi phục duy nhất source C; chưa mở các mẫu bằng debugger.
