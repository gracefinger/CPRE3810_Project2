.text
main:
jal branch1
jal branch2
jal branch3
halt
branch3:
jr $ra
branch2:
jr $ra
branch1:
jr $ra