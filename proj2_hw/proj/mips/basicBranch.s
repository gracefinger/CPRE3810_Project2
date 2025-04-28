addi $t0, $0, 1                           #x00400000
j yee                                     #x00400004

haw:
halt                                      #x00400008

yee:
beq $t0, $0, haw #should not take         #x0040000C
addi $t0, $t0, -1                         #x00400010
beq $t0, $0, haw # should take            #x00400014

addi $t0, $0, 69                          #x00400018

halt                                      #x0040001C
