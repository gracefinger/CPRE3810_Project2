.text
addi $t0, $zero, 0x1
beq $zero, $zero, branch1
halt

branch1:
addi $t0, $zero, 0x2
j branch2
halt

branch2:
addi $t1, $zero, 0x3
jal branch3
j branch4

branch5:
j branch6

branch4:
j branch5

branch6:
halt

branch3:
addi $t0, $zero, 0x3
jr $ra