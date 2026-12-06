# 8086 Assembly Development on Ubuntu with VS Code

This guide documents the working setup for assembling MASM/TASM-style 8086 source files on Ubuntu, linking them into 16-bit DOS executables, and running them in DOSBox.

## 1. Toolchain overview

The workflow uses:

- **Visual Studio Code** — source editor and build-task runner.
- **Open Watcom 2.0 (Linux x64)** — its native Linux `wasm` assembler accepts MASM-compatible syntax, and `wlink` creates the DOS executable.
- **DOSBox** — runs the 16-bit DOS executable.

The build pipeline is:

```text
.ASM source  --WASM-->  .OBJ object  --WLINK (DOS format)-->  .EXE  --DOSBox-->  program output
```

You do not need the original DOS versions of `TASM.EXE`, `TLINK.EXE`, or Microsoft `MASM.EXE` for this configuration.

## 2. Install the tools

### 2.1 Open Watcom

Download the **Open Watcom v2 Linux x64 binary release** "https://release-assets.githubusercontent.com/github-production-release-asset/5390641/587241c1-0587-459e-a8bf-0384443b4c49?sp=r&sv=2018-11-09&sr=b&spr=https&se=2026-12-06T12%3A21%3A36Z&rscd=attachment%3B+filename%3Dopen-watcom-2_0-c-linux-x64&rsct=application%2Foctet-stream&skoid=96c2d410-5711-43a1-aedd-ab1947aa7ab0&sktid=398a6654-997b-47e9-b12b-9515b896b4de&skt=2026-12-06T11%3A20%3A50Z&ske=2026-12-06T12%3A21%3A36Z&sks=b&skv=2018-11-09&sig=h6US0Li%2B4H8VF2nOwTdvSWTEIWOmMECK7kX34IY4MK4%3D&jwt=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJnaXRodWIuY29tIiwiYXVkIjoicmVsZWFzZS1hc3NldHMuZ2l0aHVidXNlcmNvbnRlbnQuY29tIiwia2V5Ijoia2V5MSIsImV4cCI6MTc5NjU2MDIyMSwibmJmIjoxNzk2NTU2NjIxLCJwYXRoIjoicmVsZWFzZWFzc2V0cHJvZHVjdGlvbi5ibG9iLmNvcmUud2luZG93cy5uZXQifQ.8NVj5m77ga5LYEiOe0dUid2PhYTAmbEAgAPX5Tgw9uY&response-content-disposition=attachment%3B%20filename%3Dopen-watcom-2_0-c-linux-x64&response-content-type=application%2Foctet-stream" from the official project releases and run its installer. For installation run these commands :
```bash
chmod +x ./open-watcom-2_0-c-linux-x64
sudo ./open-watcom-2_0-c-linux-x64
```

In the setup used for this guide, it was installed under:

```text
/usr/bin/watcom
```

The native Linux tools are located at:

```text
/usr/bin/watcom/binl64/wasm
/usr/bin/watcom/binl64/wlink
```

If you install Open Watcom somewhere else, substitute your installation root in the configuration below.

### 2.2 DOSBox

Install DOSBox from Ubuntu's package repositories:

```bash
sudo apt update
sudo apt install dosbox
```

VS Code is used as the editor. Open the project folder (not just an individual source file) in VS Code.

## 3. Configure the Open Watcom environment

Add the following to the end of `~/.bashrc`:

```bash
# Open Watcom 2.0
export WATCOM="/usr/bin/watcom"
export PATH="$WATCOM/binl64:$PATH"
export INCLUDE="$WATCOM/h"
```

Reload the shell configuration:

```bash
source ~/.bashrc
```

Verify the tools:

```bash
echo "$WATCOM"
command -v wasm
command -v wlink
wasm
wlink
```

The expected executable paths are:

```text
/usr/bin/watcom/binl64/wasm
/usr/bin/watcom/binl64/wlink
```

Running `wasm` or `wlink` without input files prints their usage/help text; that is normal.

## 4. Prepare a project

For the example program, use a short DOS-friendly filename:

```text
8086/
├── CASECONV.ASM
└── .vscode/
    └── tasks.json
```

For example, create/open the project folder with:

```bash
mkdir -p ~/Desktop/8086/.vscode
cd ~/Desktop/8086
code .
```

Copy the example source into the folder and name it `CASECONV.ASM`. The original file may be named `case_convert.asm`; renaming it to `CASECONV.ASM` keeps the basename within the traditional DOS 8.3 filename limit. The source uses MASM-style directives such as `.model small`, `.data`, `.code`, `PROC`, and `END`.

## 5. Build manually from the VS Code terminal

Run these commands from the project directory (`~/Desktop/8086` in this example).

### 5.1 Assemble the source

```bash
wasm -0 -zcm=masm -fo=CASECONV.OBJ CASECONV.ASM
```

Explanation:

- `-0` selects 8086 instruction compatibility.
- `-zcm=masm` selects MASM syntax compatibility.
- `-fo=CASECONV.OBJ` names the generated object file.

A successful assembly reports zero errors and produces `CASECONV.OBJ`.

### 5.2 Link as a DOS executable

```bash
wlink format dos name CASECONV.EXE file CASECONV.OBJ
```

**Important:** explicitly use `format dos`. In this setup, the earlier command using `system dos` produced an executable that DOSBox identified as an OS/2 executable. The explicit `format dos` command produced a DOS MZ executable.

Also, do not add `option start=main` for this example. That caused `E2028: main is an undefined reference` because `main` was not exported as a public linker symbol. The source already ends with `END main`.

### 5.3 Verify the executable format

```bash
file CASECONV.EXE
```

The expected identification is similar to:

```text
CASECONV.EXE: MS-DOS executable, MZ for MS-DOS
```

If it reports an OS/2 executable, check that you used `wlink format dos` and rebuilt the EXE.

### 5.4 Run it in DOSBox

From the project directory:

```bash
dosbox -c "mount c $PWD" \
       -c "c:" \
       -c "CASECONV.EXE"
```

DOSBox mounts the current project folder as drive `C:`, changes to that drive, and runs the executable.

For the provided case-conversion example, expected output is:

```text
Original   : Hello World 123
Upper case : HELLO WORLD 123
Lower case : hello world 123
```

## 6. Automate Build & Run in VS Code

Create the file `.vscode/tasks.json` inside the project and use this configuration:

```json

{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "8086: Assemble",
            "type": "process",
            "command": "/usr/bin/watcom/binl64/wasm",
            "args": [
                "-0",
                "-zcm=masm",
                "-fo=${fileBasenameNoExtension}.OBJ",
                "${file}"
            ],
            "options": {
                "cwd": "${fileDirname}"
            },
            "problemMatcher": []
        },
        {
            "label": "8086: Link",
            "type": "process",
            "command": "/usr/bin/watcom/binl64/wlink",
            "args": [
                "format",
                "dos",
                "name",
                "${fileBasenameNoExtension}.EXE",
                "file",
                "${fileBasenameNoExtension}.OBJ"
             ],
            "options": {
                "cwd": "${fileDirname}"
            },
            "dependsOn": "8086: Assemble",
            "dependsOrder": "sequence",
            "problemMatcher": []
        },
        {
            "label": "8086: Build and Run",
            "type": "process",
            "command": "/usr/bin/dosbox",
            "args": [
                "-c",
                "mount c \"${fileDirname}\"",
                "-c",
                "c:",
                "-c",
                "${fileBasenameNoExtension}.EXE"
            ],
            "options": {
                "cwd": "${fileDirname}"
            },
            "dependsOn": "8086: Link",
            "dependsOrder": "sequence",
            "problemMatcher": [],
            "group": {
                "kind": "build",
                "isDefault": true
            }
        }
    ]
}
```

### Run from VS Code

1. Open the whole project folder in VS Code, for example `~/Desktop/8086`.
2. Open the `.ASM` file you want to build in the editor. The tasks use the active editor's file name and directory.
3. Press **Ctrl + Shift + B**.
4. VS Code runs the tasks in order: assemble, link as DOS, and launch DOSBox.

The task assumes the tools are installed at `/usr/bin/watcom/binl64` and DOSBox is at `/usr/bin/dosbox`. Change those command paths if your installation differs.

For the simplest DOSBox compatibility, keep source basenames to eight characters or fewer and avoid spaces, for example `CASECONV.ASM`, `ADD.ASM`, or `MULT.ASM`.

## 7. Troubleshooting

| Symptom | Cause / resolution |
|---|---|
| `wasm: command not found` | Reload `~/.bashrc`; check `WATCOM` and `PATH`, or invoke `/usr/bin/watcom/binl64/wasm` directly. |
| `wlink: command not found` | Check that `/usr/bin/watcom/binl64` is on `PATH`, or invoke `/usr/bin/watcom/binl64/wlink` directly. |
| `E2028: main is an undefined reference` | Remove `option start=main` from the WLINK command. For this source, use `wlink format dos name CASECONV.EXE file CASECONV.OBJ`. |
| DOSBox says `This is an OS/2 executable` | Re-link using `wlink format dos name CASECONV.EXE file CASECONV.OBJ`, then verify with `file CASECONV.EXE`. |
| DOSBox says the EXE cannot be found | Confirm the mounted directory is the one containing the EXE; check spelling and filename case. |
| VS Code task cannot find a tool | Check the absolute executable paths in `.vscode/tasks.json`; VS Code tasks may not inherit the same shell environment as an interactive terminal. |

## 8. Useful commands at a glance

```bash
# Assemble
wasm -0 -zcm=masm -fo=CASECONV.OBJ CASECONV.ASM

# Link to a 16-bit DOS executable
wlink format dos name CASECONV.EXE file CASECONV.OBJ

# Verify executable format
file CASECONV.EXE

# Run using DOSBox
dosbox -c "mount c $PWD" -c "c:" -c "CASECONV.EXE"
```

---

**Result:** a Linux-native MASM-compatible assembly workflow using VS Code, Open Watcom WASM/WLINK, and DOSBox to build and run 8086 DOS programs on Ubuntu.
