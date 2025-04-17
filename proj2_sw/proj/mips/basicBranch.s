addi $t0, $0, 1                           #x00400000
j yee                                     #x00400004
nop

haw:
halt                                      #x00400008

yee:
beq $t0, $0, haw #should not take         #x0040000C
nop
addi $t0, $t0, -1                         #x00400010
nop
nop
beq $t0, $0, haw # should take            #x00400014
nop                                       #x00400018

addi $t0, $0, 69

halt                                      #x0040001C
