.text
main:
addi $t0, $zero, 0x1 #when this instruction is in EX, next will be in ID, so tests if rs matches will it stall
add $t1, $t0, $zero
halt