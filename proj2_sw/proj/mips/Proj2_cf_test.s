# control flow tests
.text
.globl main
main:
#beq, bne, j, jal, jr
#This program counts from 0 to 8 in resgister $t0 in an overcomplicated way!
#Have fun and enjoy the ride :)
jal func1 #JAL INSTRUCTION
nop
addi $t0, $zero, 8
j Exit #JUMP INSTRUCTION
nop

func1:
addi $sp, $sp, -4  #allocates space in stack pointer
nop
nop
sw $ra, 0($sp)     #stores $ra value in stack pointer
addi $t0, $zero, 1 #sets $t0 to 1
jal func2          #jumps to func2
nop
lw $ra, 0($sp)     #upon return, loads return address from stack pointer
addi $sp, $sp, 4   #deallocates memory in stack pointer
nop
jr $ra             #jumps to value in jump register
nop

func2:
addi $sp, $sp, -4
nop
nop
sw $ra, 0($sp)
addi $t0, $zero, 2
jal func3
nop
lw $ra, 0($sp)
addi $sp, $sp, 4
nop
jr $ra #JUMP REGISTER INSTRUCTION
nop

func3:
addi $sp, $sp, -4
nop
nop
sw $ra, 0($sp)
addi $t0, $zero, 3
jal func4
nop
lw $ra, 0($sp)
addi $sp, $sp, 4
nop
jr $ra
nop

func4:
addi $sp, $sp, -4
nop
nop
sw $ra, 0($sp)
addi $t0, $zero, 4
jal func5
nop
lw $ra, 0($sp)
addi $sp, $sp, 4
nop
jr $ra
nop

func5:
addi $t0, $zero, 5
nop
nop
beq $t0, $t0, branchForFun #BEQ INSTRUCTION
nop

thatWasFun:
addi $t0, $zero, 7
jr $ra
nop

branchForFun:
addi $t0, $zero, 6
nop
nop
bne $t0, $t1, thatWasFun #BNE INSTRUCTION
nop

Exit:
halt
