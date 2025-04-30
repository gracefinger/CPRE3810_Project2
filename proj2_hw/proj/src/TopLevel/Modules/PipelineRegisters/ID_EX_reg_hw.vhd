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
    signal s_RegRead1D, s_RegRead1Q       : std_logic_vector(31 downto 0);
    signal s_RegRead2D, s_RegRead2Q       : std_logic_vector(31 downto 0);
    signal s_ImmediateD, s_ImmediateQ     : std_logic_vector(31 downto 0);
    signal s_ALUControlD, s_ALUControlQ   : std_logic_vector(3 downto 0);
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
    signal s_RegWrAddrD, s_RegWrAddrQ     : std_logic_vector(4 downto 0);
    signal s_HaltD, s_HaltQ               : std_logic;
    signal s_jalD, s_jalQ                 : std_logic;
    signal s_PCPlus4D, s_PCPlus4Q         : std_logic_vector(31 downto 0);
    signal s_ExtenderOutD, s_ExtenderOutQ : std_logic_vector(31 downto 0);
    signal s_InstrD, s_InstrQ             : std_logic_vector(31 downto 0);

    signal s_effective_w_en : std_logic;

    signal s_stall_RegRead1    : std_logic_vector(31 downto 0);
    signal s_stall_RegRead2    : std_logic_vector(31 downto 0);
    signal s_stall_Immediate   : std_logic_vector(31 downto 0);
    signal s_stall_ALUControl  : std_logic_vector(3 downto 0);
    signal s_stall_ALUSrc      : std_logic;
    signal s_stall_OvflDet     : std_logic;
    signal s_stall_ShiftVar    : std_logic;
    signal s_stall_Shift       : std_logic;
    signal s_stall_SignedLoad  : std_logic;
    signal s_stall_lb          : std_logic;
    signal s_stall_lh          : std_logic;
    signal s_stall_DMemWr      : std_logic;
    signal s_stall_MemtoReg    : std_logic;
    signal s_stall_RegWr       : std_logic;
    signal s_stall_RegWrAddr   : std_logic_vector(4 downto 0);
    signal s_stall_Halt        : std_logic;
    signal s_stall_jal         : std_logic;
    signal s_stall_PCPlus4     : std_logic_vector(31 downto 0);
    signal s_stall_ExtenderOut : std_logic_vector(31 downto 0);
    signal s_stall_Instr       : std_logic_vector(31 downto 0);
  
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

    s_effective_w_en <= i_w_en and (not i_stall);         

    --SIGNALS TO SET OUTPUTS TO ZERO; KEEPS VALUE STORED
    --with i_stall select
    --s_stall_RegRead1 <= x"00000000" when '1',
    --    s_RegRead1Q when others;
    --with i_stall select
    --s_stall_RegRead2 <= x"00000000" when '1',
    --    s_RegRead2Q when others;
    --with i_stall select
    --s_stall_Immediate <= x"00000000" when '1',
    --    s_ImmediateQ when others;
    --with i_stall select
    --s_stall_ALUControl <= "1111" when '1',
    --    s_ALUControlQ when others;
    --with i_stall select
    --s_stall_ALUSrc <= '0' when '1',
    --    s_ALUSrcQ when others;
    --with i_stall select
    --s_stall_OvflDet <= '0' when '1',
    --    s_OvflDetQ when others;
    --with i_stall select
    --s_stall_ShiftVar <= '0' when '1',
    --    s_ShiftVarQ when others;
    --with i_stall select
    --s_stall_Shift <= '0' when '1',
    --    s_ShiftQ when others;
    --with i_stall select
    --s_stall_SignedLoad <= '0' when '1',
    --    s_SignedLoadQ when others;
    --with i_stall select
    --s_stall_lb <= '0' when '1',
    --    s_lbQ when others;
    --with i_stall select
    --s_stall_lh <= '0' when '1',
    --    s_lhQ when others;
    --with i_stall select
    --s_stall_DMemWr <= '0' when '1',
    --    s_DMemWrQ when others;
    --with i_stall select
    --s_stall_MemtoReg <= '0' when '1',
    --    s_MemtoRegQ when others;
    --with i_stall select
    --s_stall_RegWr <= '0' when '1',
    --    s_RegWrQ when others;
    --with i_stall select
    --s_stall_RegWrAddr <= "00000" when '1',
    --    s_RegWrAddrQ when others;
    --with i_stall select
    --s_stall_Halt <= '0' when '1',
    --    s_HaltQ when others;
    --with i_stall select
    --s_stall_jal <= '0' when '1',
    --    s_jalQ when others;
    --with i_stall select
    --s_stall_PCPlus4 <= x"00000000" when '1',
    --    s_PCPlus4Q when others;
    --with i_stall select
    --s_stall_ExtenderOut <= x"00000000" when '1',
    --    s_ExtenderOutQ when others;
    --with i_stall select
    --s_stall_Instr <= x"00000000" when '1',
    --    s_InstrQ when others;
    
    -- Create a multiplexed input to the FF based on i_WE       
    with s_effective_w_en select
        s_RegRead1D <= i_RegRead1 when '1',
            s_RegRead1Q when others;
    with s_effective_w_en select
        s_RegRead2D <= i_RegRead2 when '1',
            s_RegRead2Q when others;
    with s_effective_w_en select
        s_ImmediateD <= i_Immediate when '1',
            s_ImmediateQ when others;
    with s_effective_w_en select
        s_ALUControlD <= i_ALUControl when '1',
            s_ALUControlQ when others;
    with s_effective_w_en select
        s_ALUSrcD <= i_ALUSrc when '1',
            s_ALUSrcQ when others;
    with s_effective_w_en select
        s_OvflDetD <= i_OvflDet when '1',
            s_OvflDetQ when others;
    with s_effective_w_en select
        s_ShiftVarD <= i_ShiftVar when '1',
            s_ShiftVarQ when others;
    with s_effective_w_en select
        s_ShiftD <= i_Shift when '1',
            s_ShiftQ when others;
    with s_effective_w_en select
        s_SignedLoadD <= i_SignedLoad when '1',
            s_SignedLoadQ when others;
    with s_effective_w_en select
        s_lbD <= i_lb when '1',
            s_lbQ when others;
    with s_effective_w_en select
        s_lhD <= i_lh when '1',
            s_lhQ when others;
    with s_effective_w_en select
        s_DMemWrD <= i_DMemWr when '1',
            s_DMemWrQ when others;
    with s_effective_w_en select
        s_MemtoRegD <= i_MemtoReg when '1',
            s_MemtoRegQ when others;
    with s_effective_w_en select
        s_RegWrD <= i_RegWr when '1',
            s_RegWrQ when others;
    with s_effective_w_en select
        s_RegWrAddrD <= i_RegWrAddr when '1',
            s_RegWrAddrQ when others;
    with s_effective_w_en select
        s_HaltD <= i_Halt when '1',
            s_HaltQ when others;
    with s_effective_w_en select
        s_jalD <= i_jal when '1',
            s_jalQ when others;
    with s_effective_w_en select
        s_PCPlus4D <= i_PCPlus4 when '1',
            s_PCPlus4Q when others;
    with s_effective_w_en select
        s_ExtenderOutD <= i_ExtenderOut when '1',
            s_ExtenderOutQ when others;
    with s_effective_w_en select
        s_InstrD <= i_Instr when '1',
            s_InstrQ when others;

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
