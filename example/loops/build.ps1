$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    New-Item -ItemType Directory -Force artifacts | Out-Null
    foreach ($level in @('O0', 'O2')) {
        gcc -std=c17 -Wall -Wextra -Werror -pedantic "-$level" -fno-inline -S -masm=intel loops.c -o "loops-$level.s"
        if ($LASTEXITCODE -ne 0) { throw "Assembly generation failed: $level" }

        gcc -std=c17 -Wall -Wextra -Werror -pedantic "-$level" "loops-$level.s" verify.c -o "artifacts/verify-$level.exe"
        if ($LASTEXITCODE -ne 0) { throw "Build failed: $level" }

        & ".\artifacts\verify-$level.exe"
        if ($LASTEXITCODE -ne 0) { throw "Verification failed: $level" }
    }

    gcc -std=c17 -Wall -Wextra -Werror -pedantic -O0 -fno-inline -c loops.c -o artifacts/loops.o
    if ($LASTEXITCODE -ne 0) { throw 'Object build failed' }
    $disassembly = objdump -dr -Mintel artifacts/loops.o
    if ($LASTEXITCODE -ne 0) { throw 'Disassembly failed' }
    $disassembly | ForEach-Object { $_.TrimEnd() } | Set-Content -Encoding utf8 loops-O0.disasm.txt
}
finally {
    Pop-Location
}
