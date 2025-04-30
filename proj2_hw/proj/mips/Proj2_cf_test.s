# control flow tests
.text
.globl main
main:
addi $sp, $zero, 0x7FFFEFFC
#beq, bne, j, jal, jr
#This program counts from 0 to 8 in resgister $t0 in an overcomplicated way!
#Have fun and enjoy the ride :)
jal func1 #JAL INSTRUCTION
addi $t0, $zero, 8
j Exit #JUMP INSTRUCTION

func1:
addi $sp, $sp, -4  #allocates space in stack pointer
sw $ra, 0($sp)     #stores $ra value in stack pointer
addi $t0, $zero, 1 #sets $t0 to 1
jal func2          #jumps to func2
lw $ra, 0($sp)     #upon return, loads return address from stack pointer
addi $sp, $sp, 4   #deallocates memory in stack pointer
jr $ra             #jumps to value in jump register

func2:
addi $sp, $sp, -4
sw $ra, 0($sp)
addi $t0, $zero, 2
jal func3
lw $ra, 0($sp)
addi $sp, $sp, 4
jr $ra #JUMP REGISTER INSTRUCTION

func3:
addi $sp, $sp, -4
sw $ra, 0($sp)
addi $t0, $zero, 3
jal func4
lw $ra, 0($sp)
addi $sp, $sp, 4
jr $ra

func4:
addi $sp, $sp, -4
sw $ra, 0($sp)
addi $t0, $zero, 4
jal func5
lw $ra, 0($sp)
addi $sp, $sp, 4
jr $ra

func5:
addi $t0, $zero, 5
beq $t0, $t0, branchForFun #BEQ INSTRUCTION

thatWasFun:
addi $t0, $zero, 7
jr $ra

branchForFun:
addi $t0, $zero, 6
bne $t0, $t1, thatWasFun #BNE INSTRUCTION

Exit:
halt
