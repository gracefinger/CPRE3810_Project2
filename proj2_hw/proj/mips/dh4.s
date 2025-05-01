.text
add $t0, $zero, $zero #using nop to allow first addi instruction to reach MEM before doing add, means rs matches from ID and MEM
nop
add $t1, $zero, $t0
halt 