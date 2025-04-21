-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 1
-------------------------------------------------------------------------

-- ALUSignalDecoder.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a signal decoder for the ALU
--
-- NOTES:
-- 03/18/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity ALUSignalDecoder is
    port(i_ALUControl  : in std_logic_vector(3 downto 0);
         o_AND         : out std_logic;
         o_OR          : out std_logic;
         o_NOR         : out std_logic;
         o_XOR         : out std_logic;
         o_Add         : out std_logic;
         o_Sub         : out std_logic;
         o_sll         : out std_logic;
         o_srl         : out std_logic;
         o_sra         : out std_logic;
         o_slt         : out std_logic;
         o_beq         : out std_logic;
         o_bne         : out std_logic;
         o_lui         : out std_logic;
         o_lb          : out std_logic;
         o_lh          : out std_logic;
         o_default     : out std_logic);
end ALUSignalDecoder;

architecture dataflow of ALUSignalDecoder is
    begin
      o_AND <= '1' when (i_ALUControl = "0000") else '0';
      o_OR  <= '1' when (i_ALUControl = "0001") else '0';
      o_NOR <= '1' when (i_ALUControl = "0010") else '0';
      o_XOR <= '1' when (i_ALUControl = "0011") else '0';
      o_Add <= '1' when (i_ALUControl = "0100") else '0';
      o_Sub <= '1' when (i_ALUControl = "0101") else '0';
      o_sll <= '1' when (i_ALUControl = "0110") else '0';
      o_srl <= '1' when (i_ALUControl = "0111") else '0';
      o_sra <= '1' when (i_ALUControl = "1000") else '0';
      o_slt <= '1' when (i_ALUControl = "1001") else '0';
      o_beq <= '1' when (i_ALUControl = "1010") else '0';
      o_bne <= '1' when (i_ALUControl = "1011") else '0';
      o_lui <= '1' when (i_ALUControl = "1100") else '0';
      o_lb <= '1' when (i_ALUControl = "1101") else '0';
      o_lh <= '1' when (i_ALUControl = "1110") else '0';
      o_default <= '1' when (i_ALUControl = "1111") else '0';
end dataflow;