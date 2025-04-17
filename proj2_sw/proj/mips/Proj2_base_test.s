.text
.globl main
main:
addi $t0, $t0, 0x01
addi $t1, $t1, 0x02
nop #two nop instructions for 5 cycle sw pipeline design
nop

#tests
add $t2, $t0, $t1
addi $t3, $t0, 10
addiu $t4, $t0, 20
addu $t5, $t0, $t1
and $t6, $t0, $t1
andi $t7, $t0, 0xFF
lui $t8, 0x1234
nor $t9, $t0, $t1
xor $t2, $t0, $t1
xori $t3, $t0, 0xF0
or $t4, $t0, $t1
ori $t5, $t0, 0xF0
slt $t6, $t0, $t1
slti $t7, $t0, 100

beq $t0, $t0, label1
nop #branch instructions only need one nop
halt

label1:
bne $t0, $t1, label2
nop #branch instructions only need one nop
halt

label2:
sll $t8, $t0, 2
sllv $t4, $t0, $t1
sub $t2, $t1, $t0
subu $t3, $t0, $t1

add $t0, $zero, $zero
nop
nop
lui $t0, 0x8000
nop
nop

srl $t9, $t0, 3
srlv $t5, $t0, $t1
sra $t2, $t0, 4
srav $t6, $t0, $t1
halt
