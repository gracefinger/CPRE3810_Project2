-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- EX_MEM_reg.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals, this is the EX/MEM register specifically.
--
-- NOTES:
-- 04/08/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity EX_MEM_reg is
    port(i_w_en        : in std_logic;
         i_reset       : in std_logic;
         i_clock       : in std_logic;

         i_DMemWr      : in std_logic;
         i_MemtoReg    : in std_logic;
         i_RegWr       : in std_logic;
         i_RegDst      : in std_logic;
         i_Halt        : in std_logic;

         i_ALUOut      : in std_logic_vector(31 downto 0);
         i_ALUInputB   : in std_logic_vector(31 downto 0);

         o_DMemWr      : out std_logic;
         o_MemtoReg    : out std_logic;
         o_RegWr       : out std_logic;
         o_RegDst      : out std_logic;
         o_Halt        : out std_logic;
         
         o_ALUOut      : out std_logic_vector(31 downto 0);
         o_ALUInputB   : out std_logic_vector(31 downto 0));
end EX_MEM_reg;

architecture mixed of EX_MEM_reg is
    signal s_DMemWrD, s_DMemWrQ           : std_logic;
    signal s_MemtoRegD, s_MemtoRegQ       : std_logic;
    signal s_RegWrD, s_RegWrQ             : std_logic;
    signal s_RegDstD, s_RegDstQ           : std_logic;
    signal s_HaltD, s_HaltQ               : std_logic;

    signal s_ALUOutD, s_ALUOutQ           : std_logic_vector(31 downto 0);
    signal s_ALUInputBD, s_ALUInputBQ     : std_logic_vector(31 downto 0);
  
  begin
  
    o_DMemWr         <= s_DMemWrQ;
    o_MemtoReg       <= s_MemtoRegQ;
    o_RegWr          <= s_RegWrQ;
    o_RegDst         <= s_RegDstQ;
    o_Halt           <= s_HaltQ;

    o_ALUOut         <= s_ALUOutQ;
    o_ALUInputB      <= s_ALUInputBQ;
    
    -- Create a multiplexed input to the FF based on i_WE
    with i_w_en select
    s_DMemWrD <= i_DMemWr when '1',
        s_DMemWrQ when others;
    with i_w_en select
    s_MemtoRegD <= i_MemtoReg when '1',
        s_MemtoRegQ when others;
    with i_w_en select
    s_RegWrD <= i_RegWr when '1',
        s_RegWrQ when others;
    with i_w_en select
    s_RegDstD <= i_RegDst when '1',
        s_RegDstQ when others;
    with i_w_en select
    s_HaltD <= i_Halt when '1',
        s_HaltQ when others;
    with i_w_en select
    s_ALUOutD <= i_ALUOut when '1',
        s_ALUOutQ when others;
    with i_w_en select
    s_ALUInputBD <= i_ALUInputB when '1',
        s_ALUInputBQ when others;


    -- This process handles the asyncrhonous reset and
    -- synchronous write. We want to be able to reset 
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, i_reset)
    begin
      if (i_reset = '1') then
        s_DMemWrQ       <= '0';
        s_MemtoRegQ     <= '0';
        s_RegWrQ        <= '0';
        s_RegDstQ       <= '0';
        s_HaltQ         <= '0';
        s_ALUOutQ       <= x"00000000";
        s_ALUInputBQ    <= x"00000000";
      elsif (rising_edge(i_clock)) then         
        s_DMemWrQ       <= s_DMemWrD;       
        s_MemtoRegQ     <= s_MemtoRegD;     
        s_RegWrQ        <= s_RegWrD;        
        s_RegDstQ       <= s_RegDstD;       
        s_HaltQ         <= s_HaltD;  
        s_ALUOutQ       <= s_ALUOutD;
        s_ALUInputBQ    <= s_ALUInputBD;       
      end if;
  
    end process;
    
  end mixed;
