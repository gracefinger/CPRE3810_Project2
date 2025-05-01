addi $1, $0, 10
addi $2, $0, 9
bne $1, $2, pancake #should be taken
addi $1, $0, 4 # should be skipped

muffin:
addi $1, $0, 100 # should not execute
halt # should not execute

pancake:
addi $1, $1, -1 
bne $1, $2, muffin # should not be taken

halt

# expect $1 and $2 to hold 9