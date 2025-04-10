-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 1
-- Updated for Project 2
-------------------------------------------------------------------------

-- controlUnit.vhd

-------------------------------------------------------------------------
-- DESCRIPTION: This file contains the control unit for a single
-- cycle MIPS processor.
--
-- NOTES:
-- 03/05/25 - Created
-- 04/10/25 - Updated for Project 2
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity controlUnit is 
    port(i_opcode       : in std_logic_vector(5 downto 0);
         i_funct        : in std_logic_vector(5 downto 0);
         o_ALUControl   : out std_logic_vector(3 downto 0);
         o_ALUSrc       : out std_logic;
         o_MemtoReg     : out std_logic;
         o_DMemWr       : out std_logic;
         o_DMemRead     : out std_logic;
         o_RegWr        : out std_logic;
         o_RegDst       : out std_logic;
         o_Overflow     : out std_logic;
         o_ExtImm       : out std_logic;
         o_JumpAndLink  : out std_logic;
         o_Jump         : out std_logic;
         o_JumpReg      : out std_logic;
         o_Halt         : out std_logic;
         o_Beq          : out std_logic;
         o_Bne          : out std_logic;
         o_ShiftVar     : out std_logic;
         o_Shift        : out std_logic;
         o_Signed       : out std_logic;
         o_lb           : out std_logic;
         o_lh           : out std_logic);
end controlUnit;

architecture behavioral of controlUnit is

begin
    process(i_opcode, i_funct)
    begin 
        case i_opcode is        when "000000"  =>  -- R-type
                        case i_funct is 
                            when "100000"  =>  -- add
                            o_ALUControl    <= "0100"; -- ALU should perform add operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '1';    -- detects overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_JumpReg       <= '0';    -- not a jr
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100001"  =>  -- addu
                            o_ALUControl    <= "0100"; -- ALU should perform add operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_JumpReg       <= '0';    -- not a jr
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100100"  => -- and
                            o_ALUControl    <= "0000"; -- ALU should perform AND operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100111"  => -- nor
                            o_ALUControl    <= "0010"; -- ALU should perform NOR operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100110"  => -- xor
                            o_ALUControl    <= "0011"; -- ALU should perform XOR operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100101"  => -- or
                            o_ALUControl    <= "0001"; -- ALU should perform OR operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "101010"  => -- slt
                            o_ALUControl    <= "1001"; -- ALU should perform set on less than operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "000000"  => -- sll
                            o_ALUControl    <= "0110"; -- ALU should perform sll operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a ShiftVar
                            o_Shift         <= '1';    -- Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "000010"  => -- srl
                            o_ALUControl    <= "0111"; -- ALU should perform srl operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a ShiftVar
                            o_Shift         <= '1';    -- Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "000011"  => -- sra
                            o_ALUControl    <= "1000"; -- ALU should perform sra operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a ShiftVar
                            o_Shift         <= '1';    -- Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100010"  => -- sub
                            o_ALUControl    <= "0101"; -- ALU should perform subtract operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '1';    -- detects overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "100011"  => -- subu
                            o_ALUControl    <= "0101"; -- ALU should perform subtract operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "001000"  => -- jr 
                            o_ALUControl    <= "1111"; -- default (do nothing)
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '0';    -- not writing to a register
                            o_RegDst        <= '0';    -- 0 by default
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '1';    -- jr
                            o_ShiftVar      <= '0';    -- not a Shift
                            o_Shift         <= '0';    -- not a Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "000100"  =>  -- sllv
                            o_ALUControl    <= "0110"; -- ALU should perform sll operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '1';    -- ShiftVar
                            o_Shift         <= '1';    -- Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "000110"  =>  -- srlv
                            o_ALUControl    <= "0111"; -- ALU should perform srl operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '1';    -- ShiftVar
                            o_Shift         <= '1';    -- Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when "000111"  =>  -- srav
                            o_ALUControl    <= "1000"; -- ALU should perform sra operation
                            o_ALUSrc        <= '0';    -- ALU source B should be from regFile
                            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
                            o_DMemWr        <= '0';    -- not writing to dmem
                            o_DMemRead      <= '0';    -- not reading from dmem
                            o_RegWr         <= '1';    -- writing to a register
                            o_RegDst        <= '1';    -- rd is our dest
                            o_Overflow      <= '0';    -- does not detect overflow
                            o_ExtImm        <= '0';    -- don't care (zero extended default)
                            o_JumpAndLink   <= '0';    -- not a jal
                            o_Jump          <= '0';    -- not a jump
                            o_Halt          <= '0';    -- not halt
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch
                            o_JumpReg       <= '0';    -- not a jr
                            o_ShiftVar      <= '1';    -- ShiftVar
                            o_Shift         <= '1';    -- Shift
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh

                            when others => --all zeroes
                            o_ALUControl    <= "1111";
                            o_ALUSrc        <= '0';   
                            o_MemtoReg      <= '0';   
                            o_DMemWr        <= '0';   
                            o_DMemRead      <= '0';   
                            o_RegWr         <= '0';   
                            o_RegDst        <= '0';   
                            o_Overflow      <= '0';   
                            o_ExtImm        <= '0';   
                            o_JumpAndLink   <= '0';   
                            o_Jump          <= '0';   
                            o_Halt          <= '0';   
                            o_Beq           <= '0';    -- not a Branch
                            o_Bne           <= '0';    -- not a Branch  
                            o_JumpReg       <= '0'; 
                            o_Signed        <= '0';    -- not lb or lh
                            o_lb            <= '0';    -- not lb
                            o_lh            <= '0';    -- not lh
                            
                        end case;

            when "010100"  => -- halt
            o_ALUControl    <= "1111"; 
            o_ALUSrc        <= '0';    
            o_MemtoReg      <= '0';    
            o_DMemWr        <= '0';    
            o_DMemRead      <= '0';    
            o_RegWr         <= '0';    
            o_RegDst        <= '0';    
            o_Overflow      <= '0';    
            o_ExtImm        <= '0';    
            o_JumpAndLink   <= '0';    
            o_Jump          <= '0';    
            o_Halt          <= '1';    
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch    
            o_JumpReg       <= '0';   
            o_ShiftVar      <= '0';
            o_Shift         <= '0';
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh

            when "001000"  => -- addi
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '1';    -- detects overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "001001"  => -- addiu
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "001100"  => -- andi
            o_ALUControl    <= "0000"; -- ALU should perform AND operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '0';    -- zero extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "001111"  => -- lui 
            o_ALUControl    <= "1100"; -- ALU should perform lui operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '0';    -- zero extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "100011"  => -- lw 
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '1';    -- Dmem result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '1';    -- reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "001110"  => -- xori 
            o_ALUControl    <= "0011"; -- ALU should perform XOR operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '0';    -- zero extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "001101"  => -- ori 
            o_ALUControl    <= "0001"; -- ALU should perform OR operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '0';    -- zero extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "001010"  => -- slti 
            o_ALUControl    <= "1001"; -- ALU should perform set on less than operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "101011"  => -- sw 
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port (default)
            o_DMemWr        <= '1';    -- writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '0';    -- not writing to a register
            o_RegDst        <= '0';    -- rt is our dest (default)
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "000100"  => -- beq 
            o_ALUControl    <= "1111"; -- default (do nothing)
            o_ALUSrc        <= '0';    -- ALU source B should be from rt
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port (default)
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '0';    -- not writing to a register
            o_RegDst        <= '0';    -- rt is our dest (default)
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- zero extended immediate (dont care)
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '1';    -- is a Branch Equal To
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh
            
            when "000101"  => -- bne 
            o_ALUControl    <= "1111"; -- default (do nothing)
            o_ALUSrc        <= '0';    -- ALU source B should be from rt
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port (default)
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '0';    -- not writing to a register
            o_RegDst        <= '0';    -- rt is our dest (default)
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- zero extended immediate (dont care)
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '1';    -- is a Branch Not Equal To
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh

            when "000010"  => -- jump 
            o_ALUControl    <= "1111"; -- default (do nothing)
            o_ALUSrc        <= '0';    -- default
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port (default)
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '0';    -- not writing to a register
            o_RegDst        <= '0';    -- rt is our dest (default)
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '0';    -- zero extended immediate (dont care)
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '1';    -- jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh

            when "000011"  => -- jal 
            o_ALUControl    <= "1111"; -- default (do nothing)
            o_ALUSrc        <= '0';    -- default (don't care)
            o_MemtoReg      <= '0';    -- ALU result goes to regFile write port (default)
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '0';    -- not reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest (default)
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '0';    -- don't care (zero extended default)
            o_JumpAndLink   <= '1';    -- jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh

            when "100000"  => -- lb R[rt] = {24'b(MSB),M[R[rs]+SignExtImm(7:0)]}
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '1';    -- Memory value result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '1';    -- reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '1';    -- signed lb
            o_lb            <= '1';    -- lb
            o_lh            <= '0';    -- not lh

            when "100001"  => -- lh R[rt] = {16'b(MSB),M[R[rs]+SignExtImm(15:0)]}
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '1';    -- Memory value result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '1';    -- reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '1';    -- signed lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '1';    -- lh

            when "100100"  => -- lbu R[rt] = {24'b0,M[R[rs]+SignExtImm(7:0)]}
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '1';    -- Memory value result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '1';    -- reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- unsigned lb
            o_lb            <= '1';    -- lb
            o_lh            <= '0';    -- not lh

            when "100101"  => -- lhu R[rt] = {16'b0,M[R[rs]+SignExtImm(15:0)]}
            o_ALUControl    <= "0100"; -- ALU should perform add operation
            o_ALUSrc        <= '1';    -- ALU source B should be from immediate
            o_MemtoReg      <= '1';    -- Memory value result goes to regFile write port
            o_DMemWr        <= '0';    -- not writing to dmem
            o_DMemRead      <= '1';    -- reading from dmem
            o_RegWr         <= '1';    -- writing to a register
            o_RegDst        <= '0';    -- rt is our dest
            o_Overflow      <= '0';    -- does not detect overflow
            o_ExtImm        <= '1';    -- sign extended immediate
            o_JumpAndLink   <= '0';    -- not a jal
            o_Jump          <= '0';    -- not a jump
            o_Halt          <= '0';    -- not halt
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch
            o_JumpReg       <= '0';    -- not a jr
            o_ShiftVar      <= '0';    -- not a Shift
            o_Shift         <= '0';    -- not a Shift
            o_Signed        <= '0';    -- unsigned lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '1';    -- lh

            when others => --all zeroes
            o_ALUControl    <= "1111";
            o_ALUSrc        <= '0';   
            o_MemtoReg      <= '0';   
            o_DMemWr        <= '0';   
            o_DMemRead      <= '0';   
            o_RegWr         <= '0';   
            o_RegDst        <= '0';   
            o_Overflow      <= '0';   
            o_ExtImm        <= '0';   
            o_JumpAndLink   <= '0';   
            o_Jump          <= '0';   
            o_Halt          <= '0';   
            o_Beq           <= '0';    -- not a Branch
            o_Bne           <= '0';    -- not a Branch   
            o_JumpReg       <= '0';   
            o_ShiftVar      <= '0';    
            o_Shift         <= '0';   
            o_Signed        <= '0';    -- not lb or lh
            o_lb            <= '0';    -- not lb
            o_lh            <= '0';    -- not lh

        end case;
    end process;

end behavioral;