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

         i_Instr       : in std_logic_vector(31 downto 0);
         i_RegRead1    : in std_logic_vector(31 downto 0);
         i_RegRead2    : in std_logic_vector(31 downto 0);
         i_ALUSrc      : in std_logic;
         i_OvflDet     : in std_logic;
         i_ShiftVar    : in std_logic;
         i_Shift       : in std_logic;
         i_SignedLoad  : in std_logic;
         i_lb          : in std_logic;
         i_lh          : in std_logic;
         i_DMemWr      : in std_logic;
         i_MemtoReg    : in std_logic;
         i_RegWr       : in std_logic;
         i_RegDst      : in std_logic;
         i_Halt        : in std_logic;

         i_ALUOut      : in std_logic_vector(31 downto 0);
         i_ALUInputB   : in std_logic_vector(31 downto 0);

         o_Instr       : out std_logic_vector(31 downto 0);
         o_RegRead1    : out std_logic_vector(31 downto 0);
         o_RegRead2    : out std_logic_vector(31 downto 0);
         o_ALUSrc      : out std_logic;
         o_OvflDet     : out std_logic;
         o_ShiftVar    : out std_logic;
         o_Shift       : out std_logic;
         o_SignedLoad  : out std_logic;
         o_lb          : out std_logic;
         o_lh          : out std_logic;
         o_DMemWr      : out std_logic;
         o_MemtoReg    : out std_logic;
         o_RegWr       : out std_logic;
         o_RegDst      : out std_logic;
         o_Halt        : out std_logic;
         
         o_ALUOut      : out std_logic_vector(31 downto 0);
         o_ALUInputB   : out std_logic_vector(31 downto 0));
end EX_MEM_reg;

architecture mixed of EX_MEM_reg is
    signal s_InstrD, s_InstrQ             : std_logic_vector(31 downto 0);
    signal s_RegRead1D, s_RegRead1Q       : std_logic_vector(31 downto 0);
    signal s_RegRead2D, s_RegRead2Q       : std_logic_vector(31 downto 0);
    signal s_ALUSrcD, s_ALUSrcQ           : std_logic;
    signal s_OvflDetD, s_OvflDetQ         : std_logic;
    signal s_ShiftVarD, s_ShiftVarQ       : std_logic;
    signal s_ShiftD, s_ShiftQ             : std_logic;
    signal s_SignedLoadD, s_SignedLoadQ   : std_logic;
    signal s_lbD, s_lbQ                   : std_logic;
    signal s_lhD, s_lhQ                   : std_logic;
    signal s_DMemWrD, s_DMemWrQ           : std_logic;
    signal s_MemtoRegD, s_MemtoRegQ       : std_logic;
    signal s_RegWrD, s_RegWrQ             : std_logic;
    signal s_RegDstD, s_RegDstQ           : std_logic;
    signal s_HaltD, s_HaltQ               : std_logic;

    signal s_ALUOutD, s_ALUOutQ           : std_logic_vector(31 downto 0);
    signal s_ALUInputBD, s_ALUInputBQ     : std_logic_vector(31 downto 0);
  
  begin
  
    o_Instr          <= s_InstrQ;
    o_RegRead1       <= s_RegRead1Q;   
    o_RegRead2       <= s_RegRead2Q;  
    o_ALUSrc         <= s_ALUSrcQ;
    o_OvflDet        <= s_OvflDetQ;
    o_ShiftVar       <= s_ShiftVarQ;
    o_Shift          <= s_ShiftQ;
    o_SignedLoad     <= s_SignedLoadQ;
    o_lb             <= s_lbQ;
    o_lh             <= s_lhQ;
    o_DMemWr         <= s_DMemWrQ;
    o_MemtoReg       <= s_MemtoRegQ;
    o_RegWr          <= s_RegWrQ;
    o_RegDst         <= s_RegDstQ;
    o_Halt           <= s_HaltQ;

    o_ALUOut         <= s_ALUOutQ;
    o_ALUInputB      <= s_ALUInputBQ;
    
    -- Create a multiplexed input to the FF based on i_WE   
    with i_w_en select
    s_InstrD <= i_Instr when '1',
        s_InstrQ when others;
    with i_w_en select
    s_RegRead1D <= i_RegRead1 when '1',
        s_RegRead1Q when others;
    with i_w_en select
    s_RegRead2D <= i_RegRead2 when '1',
        s_RegRead2Q when others;
    with i_w_en select
    s_ALUSrcD <= i_ALUSrc when '1',
        s_ALUSrcQ when others;
    with i_w_en select
    s_OvflDetD <= i_OvflDet when '1',
        s_OvflDetQ when others;
    with i_w_en select
    s_ShiftVarD <= i_ShiftVar when '1',
        s_ShiftVarQ when others;
    with i_w_en select
    s_ShiftD <= i_Shift when '1',
        s_ShiftQ when others;
    with i_w_en select
    s_SignedLoadD <= i_SignedLoad when '1',
        s_SignedLoadQ when others;
    with i_w_en select
    s_lbD <= i_lb when '1',
        s_lbQ when others;
    with i_w_en select
    s_lhD <= i_lh when '1',
        s_lhQ when others;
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
        s_InstrQ        <= x"00000000";   
        s_RegRead1Q     <= x"00000000";
        s_RegRead2Q     <= x"00000000";
        s_ALUSrcQ       <= '0';
        s_OvflDetQ      <= '0';
        s_ShiftVarQ     <= '0';
        s_ShiftQ        <= '0';
        s_SignedLoadQ   <= '0';
        s_lbQ           <= '0';
        s_lhQ           <= '0';
        s_DMemWrQ       <= '0';
        s_MemtoRegQ     <= '0';
        s_RegWrQ        <= '0';
        s_RegDstQ       <= '0';
        s_HaltQ         <= '0';
        s_ALUOutQ       <= x"00000000";
        s_ALUInputBQ    <= x"00000000";
      elsif (rising_edge(i_clock)) then
        s_InstrQ        <= s_InstrD;
        s_RegRead1Q     <= s_RegRead1D;     
        s_RegRead2Q     <= s_RegRead2D;       
        s_ALUSrcQ       <= s_ALUSrcD;       
        s_OvflDetQ      <= s_OvflDetD;      
        s_ShiftVarQ     <= s_ShiftVarD;     
        s_ShiftQ        <= s_ShiftD;        
        s_SignedLoadQ   <= s_SignedLoadD;   
        s_lbQ           <= s_lbD;           
        s_lhQ           <= s_lhD;           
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
