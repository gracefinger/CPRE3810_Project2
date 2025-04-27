# define array
.data
array: .word 10, 9, 8, 7, 6, 5, 4 # array = [10, 9, 8, 7, 6, 5, 4]
.text
.globl main
main:

# define size
addiu $s0, $0, 7   #size = 7;
# store array location
lasw $s1, array 
# define i and j
addiu $t0, $0, 0 # i = 0
addiu $t1, $0, 0 # j = 0

j outerCond
nop
#addiu $s2, $s0, -1 # s2 = size - 1


loopBody:
   # check if array[j+1] < array[j]
   sll $t7, $t1, 2 # must be word aligned
   nop
   nop
   addu $t4, $s1, $t7  # t4 = *array[j]
   nop
   nop
   addiu $t5, $t4, 4   # t5 = *array[j+1]
   lw $s4, 0($t4)  # s4 = &array[j]
   #nop
   nop
   lw $s5, 0($t5)  # s5 = &array[j+1]
   nop
   nop
   slt $t6, $s5, $s4 # t6 = array[j+1] < array[j]
   # if less, swap; else, branch to increment
   nop
   nop
   beq $t6, $0, increment
   nop
   swap:
   sw $s4, 0($t5) # *array[j] = &array[j+1]
   sw $s5, 0($t4) # *array[j+1] = &array[j]
   increment:
   # increment j
   addiu $t1, $t1, 1
innerCond:
# if j < size - i - 1, jump to loopBody
subu $s3, $s2, $t0 # s3 = size - 1 - i
nop
nop
slt $t3, $t1, $s3 # t3 = j < size - 1 - i
nop
nop
bne $t3, $0, loopBody
nop
# else, increment i, reset j, and go to outerCond
addiu $t0, $t0, 1 # i++
addiu $t1, $0, 0 # j = 0

outerCond:
# if i < size - 1, jump to innerCond
addiu $s2, $s0, -1 # s2 = size - 1
nop
nop
slt $t2, $t0, $s2 # t2 = i < size - 1
nop
nop
bne $t2, $0, innerCond
nop
# else, exit

Exit:
# expect: [4, 5, 6, 7, 8, 9, 10]
halt
