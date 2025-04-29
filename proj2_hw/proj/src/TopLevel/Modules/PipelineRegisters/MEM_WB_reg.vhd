-------------------------------------------------------------------------
-- Grace Finger
-- CPR E 3810 - Spring 2025
-- Project 2
-------------------------------------------------------------------------

-- MEM_WB_reg.vhd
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

entity MEM_WB_reg is
    port(i_w_en        : in std_logic;
         i_reset       : in std_logic;
         i_clock       : in std_logic;

         i_SignedLoad  : in std_logic;
         i_lb          : in std_logic;
         i_lh          : in std_logic;
         i_MemtoReg    : in std_logic;
         i_RegWr       : in std_logic;
         --i_RegDst      : in std_logic;
         i_RegWrAddr   : in std_logic_vector(4 downto 0);
         --i_RegWrData   : in std_logic_vector(31 downto 0);
         i_Halt        : in std_logic;

         i_DMemAddr    : in std_logic_vector(31 downto 0);
         i_DMemOut     : in std_logic_vector(31 downto 0);

         i_jal         : in std_logic;
         i_PCPlus4     : in std_logic_vector(31 downto 0);
         i_ALUOvflw    : in std_logic;
         o_ALUOvflw    : out std_logic;

         o_SignedLoad  : out std_logic;
         o_lb          : out std_logic;
         o_lh          : out std_logic;
         o_MemtoReg    : out std_logic;
         o_RegWr       : out std_logic;
         --o_RegDst      : out std_logic;
         o_RegWrAddr   : out std_logic_vector(4 downto 0);
         --o_RegWrData   : out std_logic_vector(31 downto 0);
         o_Halt        : out std_logic;
         
         o_DMemAddr    : out std_logic_vector(31 downto 0);
         o_DMemOut     : out std_logic_vector(31 downto 0);
         o_jal         : out std_logic;
         o_PCPlus4     : out std_logic_vector(31 downto 0));
end MEM_WB_reg;

architecture mixed of MEM_WB_reg is
    signal s_SignedLoadD, s_SignedLoadQ   : std_logic;
    signal s_lbD, s_lbQ                   : std_logic;
    signal s_lhD, s_lhQ                   : std_logic;
    signal s_MemtoRegD, s_MemtoRegQ       : std_logic;
    signal s_RegWrD, s_RegWrQ             : std_logic;
    --signal s_RegDstD, s_RegDstQ           : std_logic;
    signal s_RegWrAddrD, s_RegWrAddrQ     : std_logic_vector(4 downto 0);
    --signal s_RegWrDataD, s_RegWrDataQ     : std_logic_vector(31 downto 0); 
    signal s_HaltD, s_HaltQ               : std_logic;
    signal s_DMemAddrD, s_DMemAddrQ       : std_logic_vector(31 downto 0);
    signal s_DMemOutD, s_DMemOutQ         : std_logic_vector(31 downto 0);
    signal s_jalD, s_jalQ                 : std_logic;
    signal s_PCPlus4D, s_PCPlus4Q         : std_logic_vector(31 downto 0);
    signal s_ALUOvflwD, s_ALUOvflwQ       : std_logic;
  
  begin
  
    o_SignedLoad     <= s_SignedLoadQ;
    o_lb             <= s_lbQ;
    o_lh             <= s_lhQ;
    o_MemtoReg       <= s_MemtoRegQ;
    o_RegWr          <= s_RegWrQ;
    --o_RegDst         <= s_RegDstQ;
    o_RegWrAddr      <= s_RegWrAddrQ;
  --  o_RegWrData      <= s_RegWrDataQ;
    o_Halt           <= s_HaltQ;
    o_DMemAddr       <= s_DMemAddrQ;
    o_DMemOut        <= s_DMemOutQ;
    o_jal            <= s_jalQ;
    o_PCPlus4        <= s_PCPlus4Q;
    o_ALUOvflw       <= s_ALUOvflwQ;
    
    -- Create a multiplexed input to the FF based on i_WE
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
    s_MemtoRegD <= i_MemtoReg when '1',
        s_MemtoRegQ when others;
    with i_w_en select
    s_RegWrD <= i_RegWr when '1',
        s_RegWrQ when others;
    --with i_w_en select
    --s_RegDstD <= i_RegDst when '1',
        --s_RegDstQ when others;
    with i_w_en select
    s_RegWrAddrD <= i_RegWrAddr when '1',
        s_RegWrAddrQ when others;
   -- with i_w_en select
   -- s_RegWrDataD <= i_RegWrData when '1',
   --     s_RegWrDataQ when others;
    with i_w_en select
    s_HaltD <= i_Halt when '1',
        s_HaltQ when others;
    with i_w_en select
    s_DMemAddrD <= i_DMemAddr when '1',
        s_DMemAddrQ when others;
    with i_w_en select
    s_DMemOutD <= i_DMemOut when '1',
        s_DMemOutQ when others;
    with i_w_en select
    s_jalD <= i_jal when '1',
        s_jalQ when others;
    with i_w_en select
    s_PCPlus4D <= i_PCPlus4 when '1',
        s_PCPlus4Q when others;
    with i_w_en select
    s_ALUOvflwD <= i_ALUOvflw when '1',
        s_ALUOvflwQ when others;


    -- This process handles the asyncrhonous reset and
    -- synchronous write. We want to be able to reset 
    -- our processor's registers so that we minimize
    -- glitchy behavior on startup.
    process (i_clock, i_reset)
    begin
      if (i_reset = '1') then
        s_SignedLoadQ   <= '0';
        s_lbQ           <= '0';
        s_lhQ           <= '0';
        s_MemtoRegQ     <= '0';
        s_RegWrQ        <= '0';
        --s_RegDstQ       <= '0';
        s_RegWrAddrQ    <= "00000";
       -- s_RegWrDataQ    <= x"00000000";
        s_HaltQ         <= '0';
        s_DMemAddrQ     <= x"00000000";
        s_DMemOutQ      <= x"00000000";
        s_jalQ          <= '0';
        s_PCPlus4Q      <= x"00000000";
        s_ALUOvflwQ     <= '0';
      elsif (rising_edge(i_clock)) then
        s_SignedLoadQ   <= s_SignedLoadD;  
        s_lbQ           <= s_lbD;
        s_lhQ           <= s_lhD;   
        s_MemtoRegQ     <= s_MemtoRegD;     
        s_RegWrQ        <= s_RegWrD;        
        --s_RegDstQ       <= s_RegDstD;   
        s_RegWrAddrQ    <= s_RegWrAddrD;
       -- s_RegWrDataQ    <= s_RegWrDataD;       
        s_HaltQ         <= s_HaltD; 
        s_DMemAddrQ     <= s_DMemAddrD;
        s_DMemOutQ      <= s_DMemOutD;
        s_jalQ          <= s_jalD;
        s_PCPlus4Q      <= s_PCPlus4D;
        s_ALUOvflwQ     <= s_ALUOvflwD;
      end if;
  
    end process;
    
  end mixed;
