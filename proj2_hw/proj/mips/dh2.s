.text
addi $t0, $zero, 0x1 #using nop to allow first addi instruction to reach MEM before doing add, means rs matches from ID and MEM
nop
add $t1, $t0, $zero
halt 