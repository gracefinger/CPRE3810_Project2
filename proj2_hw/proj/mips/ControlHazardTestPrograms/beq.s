addi $1, $0, 10
addi $2, $0, 9
beq $1, $2, pancake #should not be taken
addi $1, $1, -1

pancake:
beq $1, $2, muffin # should be taken
addi $1, $0, 4 # should be skipped

muffin:
halt

# expect $1 and $2 to hold 9