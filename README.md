# Case-Convert
Case-Covert is a simple algorithm written in Assembly Language for converting characters in a string to UpperCase from LowerCase or vice-versa

<ins>For running the `Case_Convert.asm` open the folder `MIC_8086_processor` in VScode and use command CTRL+SHIFT+B to run the task of assemble -> link -> execute in `dosbox` using open-watcom</ins>.

# Running Without VSCode (CLI only Usage)
- Assemble the .asm file using `wasm`:
  ```bash
  wasm -0 -zcm=masm -fo=CASECONV.OBJ case_convert.asm
  ```
  - CASECONV.OBJ will be generated

- Link the .obj file to generate the executable:
  ```bash
  wlink format dos name CASECONV.EXE file CASECONV.OBJ
  ```
  - CASECONV.EXE will be generated
    
- Now run the executable using dosbox:
  ```bash
  dosbox -c "mount c $PWD" \
       -c "c:" \
       -c "CASECONV.EXE"
  ```
  - Now a dosbox window will popup displaying the output

# Note/Warning
- If you have saved the assembly source code(.asm) ending with `.ASM` then the file-name should also be in uppercase `CASECONV` , e.g., `CASECONV.ASM`
- If you have saved as ending with `.asm` then the file-name should be also in lowercase `case_convert`, e.g., `case_convert.asm`

Thus change the name in terminal command likewise

_Refer to the README-8086 for installing those toolchains and setting up them with VSCode_

Also, if you're building and running the source code using VSCode automation, save your source code name in capitalised letters, e.g., `CASECONVERT.ASM`
