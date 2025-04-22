-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- ID_EX_reg_hw.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a structural implementation of
-- an N-bit register utilizing N D Flip Flops with parallel
-- access and reset signals, this is the ID/EX register specifically.
--
-- NOTES:
-- 04/07/25 - Created
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity ID_EX_reg_hw is
    port(i_w_en        : in std_logic;
         i_stall       : in std_logic;
         i_reset       : in std_logic;
         i_clock       : in std_logic;
         i_RegRead1    : in std_logic_vector(31 downto 0);
         i_RegRead2    : in std_logic_vector(31 downto 0);
         i_Immediate   : in std_logic_vector(31 downto 0);
         i_ALUControl  : in std_logic_vector(3 downto 0);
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
         i_RegWrAddr   : in std_logic_vector(4 downto 0);
         i_Halt        : in std_logic;
         i_jal         : in std_logic;
         i_PCPlus4     : in std_logic_vector(31 downto 0);
         i_ExtenderOut : in std_logic_vector(31 downto 0);
         i_Instr       : in std_logic_vector(31 downto 0);

         o_RegRead1    : out std_logic_vector(31 downto 0);
         o_RegRead2    : out std_logic_vector(31 downto 0);
         o_Immediate   : out std_logic_vector(31 downto 0);
         o_ALUControl  : out std_logic_vector(3 downto 0);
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
         o_RegWrAddr   : out std_logic_vector(4 downto 0);
         o_Halt        : out std_logic;
         o_jal         : out std_logic;
         o_PCPlus4     : out std_logic_vector(31 downto 0);
         o_ExtenderOut : out std_logic_vector(31 downto 0);
         o_Instr       : out std_logic_vector(31 downto 0));
end ID_EX_reg_hw;

architecture mixed of ID_EX_reg_hw is
    signal s_RegRead1D, s_RegRead1Q       : std_logic_vector(31 downto 0) := x"00000000";
    signal s_RegRead2D, s_RegRead2Q       : std_logic_vector(31 downto 0) := x"00000000";
    signal s_ImmediateD, s_ImmediateQ     : std_logic_vector(31 downto 0) := x"00000000";
    signal s_ALUControlD, s_ALUControlQ   : std_logic_vector(3 downto 0) := "1111";
    signal s_ALUSrcD, s_ALUSrcQ           : std_logic := '0';
    signal s_OvflDetD, s_OvflDetQ         : std_logic := '0';
    signal s_ShiftVarD, s_ShiftVarQ       : std_logic := '0';
    signal s_ShiftD, s_ShiftQ             : std_logic := '0';
    signal s_SignedLoadD, s_SignedLoadQ   : std_logic := '0';
    signal s_lbD, s_lbQ                   : std_logic := '0';
    signal s_lhD, s_lhQ                   : std_logic := '0';
    signal s_DMemWrD, s_DMemWrQ           : std_logic := '0';
    signal s_MemtoRegD, s_MemtoRegQ       : std_logic := '0';
    signal s_RegWrD, s_RegWrQ             : std_logic := '0';
    signal s_RegWrAddrD, s_RegWrAddrQ     : std_logic_vector(4 downto 0) := "00000";
    signal s_HaltD, s_HaltQ               : std_logic := '0';
    signal s_jalD, s_jalQ                 : std_logic := '0';
    signal s_PCPlus4D, s_PCPlus4Q         : std_logic_vector(31 downto 0) := x"00000000";
    signal s_ExtenderOutD, s_ExtenderOutQ : std_logic_vector(31 downto 0) := x"00000000";
    signal s_InstrD, s_InstrQ             : std_logic_vector(31 downto 0) := x"00000000";
      
  begin
  
    o_RegRead1       <= s_RegRead1Q;   
    o_RegRead2       <= s_RegRead2Q;   
    o_Immediate      <= s_ImmediateQ;  
    o_ALUControl     <= s_ALUControlQ; 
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
    o_RegWrAddr      <= s_RegWrAddrQ;
    o_Halt           <= s_HaltQ;
    o_jal            <= s_jalQ;
    o_PCPlus4        <= s_PCPlus4Q;
    o_ExtenderOut    <= s_ExtenderOutQ;
    o_Instr          <= s_InstrQ;
    
    -- Create a multiplexed input to the FF based on i_WE and i_stall   
    process (i_w_en, i_stall)
    begin
        if (i_stall = '1') then 
          s_RegRead1D     <= x"00000000";
          s_RegRead2D     <= x"00000000";
          s_ImmediateD    <= x"00000000";
          s_ALUControlD   <= "1111"; --default
          s_ALUSrcD       <= '0';
          s_OvflDetD      <= '0';
          s_ShiftVarD     <= '0';
          s_ShiftD        <= '0';
          s_SignedLoadD   <= '0';
          s_lbD           <= '0';
          s_lhD           <= '0';
          s_DMemWrD       <= '0';
          s_MemtoRegD     <= '0';
          s_RegWrD        <= '0';
          s_RegWrAddrD    <= "00000";
          s_HaltD         <= '0';
          s_jalD          <= '0';
          s_PCPlus4D      <= x"00000000";
          s_ExtenderOutD  <= x"00000000";
          s_InstrD        <= x"00000000";
        elsif (i_w_en = '1') then
          s_RegRead1D     <= i_RegRead1;     
          s_RegRead2D     <= i_RegRead2;     
          s_ImmediateD    <= i_Immediate;   
          s_ALUControlD   <= i_ALUControl;   
          s_ALUSrcD       <= i_ALUSrc;       
          s_OvflDetD      <= i_OvflDet;      
          s_ShiftVarD     <= i_ShiftVar;     
          s_ShiftD        <= i_Shift;        
          s_SignedLoadD   <= i_SignedLoad;   
          s_lbD           <= i_lb;           
          s_lhD           <= i_lh;           
          s_DMemWrD       <= i_DMemWr;       
          s_MemtoRegD     <= i_MemtoReg;     
          s_RegWrD        <= i_RegWr;  
          s_RegWrAddrD    <= i_RegWrAddr;
          s_HaltD         <= i_Halt;
          s_jalD          <= i_jal;
          s_PCPlus4D      <= i_PCPlus4;
          s_ExtenderOutD  <= i_ExtenderOut;
          s_InstrD        <= i_Instr;   
        else
          s_RegRead1D     <= s_RegRead1Q;
          s_RegRead2D     <= s_RegRead2Q;
          s_ImmediateD    <= s_ImmediateQ;
          s_ALUControlD   <= s_ALUControlQ;
          s_ALUSrcD       <= s_ALUSrcQ;
          s_OvflDetD      <= s_OvflDetQ;
          s_ShiftVarD     <= s_ShiftVarQ;
          s_ShiftD        <= s_ShiftQ;
          s_SignedLoadD   <= s_SignedLoadQ;
          s_lbD           <= s_lbQ;
          s_lhD           <= s_lhQ;
          s_DMemWrD       <= s_DMemWrQ;
          s_MemtoRegD     <= s_MemtoRegQ;
          s_RegWrD        <= s_RegWrQ;
          s_RegWrAddrD    <= s_RegWrAddrQ;
          s_HaltD         <= s_HaltQ;
          s_jalD          <= s_jalQ;
          s_PCPlus4D      <= s_PCPlus4Q;
          s_ExtenderOutD  <= s_ExtenderOutQ;
          s_InstrD        <= s_InstrQ; 
        end if;
      end process;

    -- This process handles the asyncrhonous reset and
    -- synchronous write. We want to be able to reset 
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, i_reset)
    begin
      if (i_reset = '1') then 
        s_RegRead1Q     <= x"00000000";
        s_RegRead2Q     <= x"00000000";
        s_ImmediateQ    <= x"00000000";
        s_ALUControlQ   <= "1111"; --default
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
        s_RegWrAddrQ    <= "00000";
        s_HaltQ         <= '0';
        s_jalQ          <= '0';
        s_PCPlus4Q      <= x"00000000";
        s_ExtenderOutQ  <= x"00000000";
        s_InstrQ        <= x"00000000";
      elsif (rising_edge(i_clock)) then
        s_RegRead1Q     <= s_RegRead1D;     
        s_RegRead2Q     <= s_RegRead2D;     
        s_ImmediateQ    <= s_ImmediateD;   
        s_ALUControlQ   <= s_ALUControlD;   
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
        s_RegWrAddrQ    <= s_RegWrAddrD;
        s_HaltQ         <= s_HaltD;
        s_jalQ          <= s_jalD;
        s_PCPlus4Q      <= s_PCPlus4D;
        s_ExtenderOutQ  <= s_ExtenderOutD;
        s_InstrQ        <= s_InstrD;         
      end if;
  
    end process;
    
  end mixed;