.text
main:
add $t0, $zero, $zero #when this instruction is in EX, next will be in ID, so tests if rt matches will it stall
add $t1, $zero, $t0
halt