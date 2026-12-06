# Thí nghiệm for và while: bỏ phần nào thì điều gì xảy ra?

Đọc [bài C → assembly](../README.md) trước. **Nhớ ôn thêm [Assembly with emu8086](https://github.com/THanhPhan356/assembly-with-emu-8086)**, nhất là flags, `cmp`, lệnh nhảy và stack.

## 1. for có ba phần, chỉ phần giữa là điều kiện

```c
for (int i = 1; i <= n; ++i) {
    total += i;
}
//   khởi tạo   điều kiện  cập nhật
```

Thứ tự thực hiện:

```text
khởi tạo (một lần)
  -> kiểm tra điều kiện -> sai: thoát
                       -> đúng: thân -> cập nhật -> kiểm tra lại
```

- Khởi tạo: có thể là khai báo như `int i=1`, hoặc biểu thức như `i=1`.
- Điều kiện: 0 là sai, khác 0 là đúng; kiểm tra trước mỗi lượt.
- Cập nhật: biểu thức chạy sau thân mỗi lượt; không nhất thiết là tăng biến.
- Cả ba phần đều có thể để trống, nhưng **vẫn giữ hai dấu `;`**.
- Bỏ điều kiện nghĩa là điều kiện luôn đúng. Bỏ khởi tạo/cập nhật nghĩa là không làm thao tác ở vị trí đó; compiler không tự bổ sung.

`break` thoát vòng lặp ngay, bỏ qua phần cập nhật. `return` thoát cả hàm. `continue` của `for` chuyển tới phần cập nhật rồi mới kiểm tra điều kiện.

## 2. Đủ 8 tổ hợp: giữ nguyên bài toán bằng cách chuyển thao tác

Mục tiêu là tính `1 + 2 + ... + n`, với `0 <= n <= 1000`. `total` bắt đầu bằng 0. Xem toàn bộ các hàm trong [loops.c](loops.c).

| Hàm | Header | Phần chuyển ra khỏi header |
|---|---|---|
| `for_complete` | `for (int i=1; i<=n; ++i)` | Không có |
| `for_no_init` | `for (; i<=n; ++i)` | `int i=1;` trước vòng lặp |
| `for_no_condition` | `for (int i=1; ; ++i)` | `if (i>n) break;` đầu thân |
| `for_no_update` | `for (int i=1; i<=n; )` | `++i;` cuối thân |
| `for_no_init_condition` | `for (; ; ++i)` | Khởi tạo trước; kiểm tra/break đầu thân |
| `for_no_init_update` | `for (; i<=n; )` | Khởi tạo trước; cập nhật cuối thân |
| `for_no_condition_update` | `for (int i=1; ; )` | Kiểm tra/break đầu thân; cập nhật cuối thân |
| `for_empty_header` | `for (;;)` | Cả ba thao tác chuyển ra ngoài header |

Ví dụ bỏ cả điều kiện và cập nhật:

```c
int total = 0;
for (int i = 1; ; ) {
    if (i > n) {
        break;
    }
    total += i;
    ++i;
}
```

`for (;;)` không nhất thiết chạy mãi: nó vẫn có thể thoát bằng `break` hay `return`. Trong các hàm trên, việc chuyển thao tác giữ nguyên kết quả vì thân không có `continue`, và kiểm tra `i>n` diễn ra **trước** phép cộng.

Với `n=3`, cả 8 hàm đi qua `i=1,2,3`, trả 6. Với `n=0`, không thực hiện phép cộng nào và trả 0. Biến `i` khai báo trong header chỉ thuộc phạm vi vòng `for`; khai báo trước vòng lặp thì còn dùng được sau vòng trong cùng block.

## 3. Nếu bỏ hẳn mà không chuyển thao tác thì sao?

Giả sử ban đầu `i=1`, `n=3`, thân không thay đổi `i` hay `n`, không có lối thoát khác:

| Phần bị bỏ | Hệ quả |
|---|---|
| Khởi tạo | Phải có `i` được khai báo và gán giá trị trước đó; không có thì có thể lỗi biên dịch hoặc đọc giá trị chưa khởi tạo |
| Điều kiện | Không còn tự dừng tại `n`; tiếp tục tăng `i` |
| Cập nhật | `i` luôn là 1; `i<=3` luôn đúng |
| Khởi tạo + điều kiện | Dùng `i` có sẵn; không còn giới hạn theo `n` |
| Khởi tạo + cập nhật | Dùng `i` có sẵn; nếu điều kiện ban đầu đúng và không đổi, vòng không tự kết thúc |
| Điều kiện + cập nhật | Không có kiểm tra giới hạn; `i` không đổi |
| Cả ba | Header không khởi tạo, kiểm tra hay cập nhật; thân quyết định công việc và cách thoát |

Không gọi mọi trường hợp là “vòng lặp vô hạn”: nếu vẫn có điều kiện và nó sai ngay từ đầu, thân chạy **0 lần**. Nếu thân thay đổi biến hoặc có `break`, kết luận cũng có thể khác.

### Thí nghiệm A: bỏ cập nhật, không bù trong thân

`observe_no_update(3, trace, 5)` ghi giá trị `i` trong từng lượt:

```c
for (int i = 1; i <= n; ) {
    trace[count++] = i;
    if (count == capacity) {
        break;  // giới hạn quan sát, không phải điều kiện của bài toán
    }
}
```

Kết quả chạy: **`1 1 1 1 1`**, sau đó dừng vì đủ 5 lần quan sát. Không có thao tác nào cập nhật `i`. Với `n=0`, hàm ghi 0 phần tử.

### Thí nghiệm B: bỏ điều kiện, vẫn cập nhật

`observe_no_condition(trace, 5)`:

```c
for (unsigned int i = 1; ; ++i) {
    trace[count++] = i;
    if (count == capacity) {
        break;
    }
}
```

Kết quả chạy: **`1 2 3 4 5`**. Hàm không có tham số `n` hay phép kiểm tra với 3; nó đi qua 3 và chỉ dừng vì giới hạn quan sát.

Hai probe có chủ ý thêm `break` để xem hữu hạn lượt, không treo chương trình. Một trace hữu hạn không chứng minh một chương trình chạy vô hạn. Không dùng `total += i` để quan sát mãi vì signed overflow là undefined behavior; vòng `for` dùng `int` tăng mãi cũng có vấn đề này. Probe B dùng unsigned cho `i`.

### Bỏ khởi tạo không có nghĩa là tự khởi tạo bằng 0

```c
int i = 1;                 // hợp lệ: giá trị đã được xác định
for (; i <= n; ++i) { /* ... */ }
```

```c
int i;                     // không chạy ví dụ lỗi này
for (; i <= n; ++i) { /* ... */ } // đọc local chưa khởi tạo: undefined behavior
```

Nếu bỏ cả khai báo `i` và không có khai báo nào trong phạm vi, compiler sẽ báo lỗi. Không suy diễn kết quả từ một lần chạy code đọc biến chưa khởi tạo.

## 4. while: điều kiện ở header, khởi tạo/cập nhật tự viết

Hai hàm có thể đối chiếu trực tiếp trong source:

```c
int total = 0;
int i = 1;
while (i <= n) {
    total += i;
    ++i;
}
```

```c
int total = 0;
int i = 1;
while (1) {
    if (i > n) {
        break;
    }
    total += i;
    ++i;
}
```

`while_sum` kiểm tra trước mỗi lượt; `n=0` thì không vào thân. `while_with_break` vào thân nhưng thoát ngay ở kiểm tra đầu tiên, cũng không cộng lần nào. Cả hai trả 6 với `n=3`.

`while ()` là lỗi cú pháp C; muốn điều kiện luôn đúng thì viết `while (1)`. Với `while (i<=n)`, nếu bỏ `++i` và không thay đổi điều kiện ở đâu khác, sẽ có cùng hiện tượng như probe A khi điều kiện ban đầu đúng.

### Bẫy khi đổi for thành while: continue

```c
for (int i = 1; i <= 3; ++i) {
    if (i == 2) continue;  // vẫn đi qua ++i
    /* công việc */
}
```

Nếu chuyển nguyên xi `++i` xuống cuối thân `while`, `continue` sẽ bỏ qua nó, khiến `i` mắc ở 2. Với bài toán chỉ bỏ qua phần công việc khi `i==2`, có thể viết:

```c
int i = 1;
while (i <= 3) {
    if (i != 2) {
        /* công việc */
    }
    ++i;
}
```

Đây là lý do không áp dụng máy móc phép đổi `for` → `while` khi trong thân có `continue`. Các hàm tính tổng trong thí nghiệm không chứa lệnh này.

## 5. Assembly: compiler giữ logic, không giữ nguyên hình thức C

Môi trường mẫu: GCC 15.2.0 MSYS2 UCRT64, Windows x86-64, cú pháp Intel, `-fno-inline`. Cùng môi trường với bài trước; assembly này không chạy trực tiếp trên emu8086.

Trong [loops-O0.s](loops-O0.s), `for_complete` dùng `[rbp-4]` cho `total`, `[rbp-8]` cho `i`, `[rbp+16]` cho `n`:

```asm
mov DWORD PTR -4[rbp], 0   # total = 0
mov DWORD PTR -8[rbp], 1   # i = 1
jmp .L2                   # kiểm tra trước
.L3:
mov eax, DWORD PTR -8[rbp]
add DWORD PTR -4[rbp], eax # total += i
add DWORD PTR -8[rbp], 1   # ++i
.L2:
mov eax, DWORD PTR -8[rbp]
cmp eax, DWORD PTR 16[rbp]
jle .L3                   # quay lại nếu i <= n
```

`for_no_init`, `for_no_update` và `while_sum` có cùng chuỗi lệnh phần thân/kiểm tra này, chỉ khác nhãn: khởi tạo hoặc cập nhật đã được chuyển vị trí trong C, không bị xóa khỏi công việc.

`for_no_condition` dùng một hình thức khác:

```asm
.L12:
mov eax, DWORD PTR -8[rbp]
cmp eax, DWORD PTR 16[rbp]
jg .L15                   # if (i > n) break
mov eax, DWORD PTR -8[rbp]
add DWORD PTR -4[rbp], eax
add DWORD PTR -8[rbp], 1
jmp .L12                  # header không có điều kiện; quay lại đầu thân
.L15:
```

Bỏ điều kiện ở header **không làm biến mất `cmp`** khi trong thân vẫn có `if (i>n) break`. Trong probe A, không có phép cộng 1 vào ô lưu `i`; phép tăng `count` chỉ quản lý bộ đệm quan sát.

Trong [loops-O2.s](loops-O2.s), GCC còn gộp nhiều hàm tương đương. Ví dụ thực tế:

```asm
for_no_init:
    # metadata được lược khỏi trích đoạn
    jmp for_complete

while_sum:
    # metadata được lược khỏi trích đoạn
    jmp for_complete
```

Đây là chuyển thẳng đến implementation dùng chung, không phải đệ quy. `-fno-inline` ngăn inline nhưng không ngăn compiler nhận diện các hàm tương đương. Không thể khẳng định source dùng `for` hay `while` chỉ từ một nhánh nhảy ngược.

Trong [disassembly O0](loops-O0.disasm.txt), nhánh cuối của `for_complete` là `2b: 7e ee`, tức short `jle` với displacement signed `0xee = -18`. Đích là cuối lệnh `0x2d - 18 = 0x1b`, đúng vị trí thân vòng lặp.

## 6. Tự chạy lại

Mở PowerShell trong `example/loops`, với GCC và objdump trong PATH:

```powershell
.\build.ps1
```

Script sinh O0/O2, lắp ráp các file `.s` với [verify.c](verify.c), chạy executable, rồi xuất object/disassembly O0. File thực thi và object ở `artifacts/`, được Git ignore. Có thể mở source, assembly và disassembly cạnh nhau để theo dõi từng hàm.

Đã chạy thành công ở cả O0 và O2:

- 10 hàm tính tổng, mỗi hàm đối chiếu với `n*(n+1)/2` cho `n=0..1000` (10.010 phép kiểm tra mỗi mức tối ưu).
- Probe không cập nhật: kiểm tra trace 5 lượt, điều kiện sai ngay, và bộ đệm chỉ có 1 phần tử.
- Probe không điều kiện: kiểm tra trace 5 lượt và bộ đệm 1 phần tử.
- Mỗi lần chạy kết thúc bằng `All loop experiments passed.`.

Giới hạn: chỉ dùng miền `n=0..1000` để tránh tràn signed int; probe yêu cầu `capacity>=1` và bộ đệm hợp lệ, đủ `capacity` phần tử. Kiểm tra này không chứng minh cho mọi đầu vào và không chạy phiên bản không có lối thoát. Assembly/nhãn có thể thay đổi theo compiler, target và flags.
