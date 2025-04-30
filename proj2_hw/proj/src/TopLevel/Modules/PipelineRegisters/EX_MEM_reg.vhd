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

         i_SignedLoad  : in std_logic;
         i_lb          : in std_logic;
         i_lh          : in std_logic;
         i_DMemWr      : in std_logic;
         i_MemtoReg    : in std_logic;
         i_RegWr       : in std_logic;
         i_RegWrAddr   : in std_logic_vector(4 downto 0);
         --i_RegWrData   : in std_logic_vector(31 downto 0);
         i_Halt        : in std_logic;

         i_ALUOut      : in std_logic_vector(31 downto 0);
         i_ALUInputB   : in std_logic_vector(31 downto 0);
         i_RegRead2    : in std_logic_vector(31 downto 0);
         
         i_jal         : in std_logic;
         i_PCPlus4     : in std_logic_vector(31 downto 0);
         i_ALUOvflw    : in std_logic;
         o_ALUOvflw    : out std_logic;
         o_SignedLoad  : out std_logic;
         o_lb          : out std_logic;
         o_lh          : out std_logic;
         o_DMemWr      : out std_logic;
         o_MemtoReg    : out std_logic;
         o_RegWr       : out std_logic;
         o_RegWrAddr   : out std_logic_vector(4 downto 0);
         --o_RegWrData   : out std_logic_vector(31 downto 0);
         o_Halt        : out std_logic;
         
         o_ALUOut      : out std_logic_vector(31 downto 0);
         o_ALUInputB   : out std_logic_vector(31 downto 0);
         o_RegRead2    : out std_logic_vector(31 downto 0);

         o_jal         : out std_logic;
         o_PCPlus4     : out std_logic_vector(31 downto 0));
end EX_MEM_reg;

architecture mixed of EX_MEM_reg is
    signal s_SignedLoadD, s_SignedLoadQ   : std_logic;
    signal s_lbD, s_lbQ                   : std_logic;
    signal s_lhD, s_lhQ                   : std_logic;
    signal s_DMemWrD, s_DMemWrQ           : std_logic;
    signal s_MemtoRegD, s_MemtoRegQ       : std_logic;
    signal s_RegWrD, s_RegWrQ             : std_logic;
    signal s_RegWrAddrD, s_RegWrAddrQ     : std_logic_vector(4 downto 0);
   -- signal s_RegWrDataD, s_RegWrDataQ     : std_logic_vector(31 downto 0); 
    signal s_HaltD, s_HaltQ               : std_logic;

    signal s_ALUOutD, s_ALUOutQ           : std_logic_vector(31 downto 0);
    signal s_ALUInputBD, s_ALUInputBQ     : std_logic_vector(31 downto 0);
    signal s_RegRead2D, s_RegRead2Q       : std_logic_vector(31 downto 0);

    signal s_jalD, s_jalQ                 : std_logic;
    signal s_PCPlus4D, s_PCPlus4Q         : std_logic_vector(31 downto 0);
    signal s_ALUOvflwD, s_ALUOvflwQ       : std_logic;
  
  begin
  
    o_SignedLoad     <= s_SignedLoadQ;
    o_lb             <= s_lbQ;
    o_lh             <= s_lhQ;
    o_DMemWr         <= s_DMemWrQ;
    o_MemtoReg       <= s_MemtoRegQ;
    o_RegWr          <= s_RegWrQ;
    o_RegWrAddr      <= s_RegWrAddrQ;
   -- o_RegWrData      <= s_RegWrDataQ;
    o_Halt           <= s_HaltQ;

    o_ALUOut         <= s_ALUOutQ;
    o_ALUInputB      <= s_ALUInputBQ;
    o_RegRead2       <= s_RegRead2Q;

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
    s_DMemWrD <= i_DMemWr when '1',
        s_DMemWrQ when others;
    with i_w_en select
    s_MemtoRegD <= i_MemtoReg when '1',
        s_MemtoRegQ when others;
    with i_w_en select
    s_RegWrD <= i_RegWr when '1',
        s_RegWrQ when others;
    with i_w_en select
    s_RegWrAddrD <= i_RegWrAddr when '1',
        s_RegWrAddrQ when others;
   -- with i_w_en select
   -- s_RegWrDataD <= i_RegWrData when '1',
    --    s_RegWrDataQ when others;
    with i_w_en select
    s_HaltD <= i_Halt when '1',
        s_HaltQ when others;
    with i_w_en select
    s_ALUOutD <= i_ALUOut when '1',
        s_ALUOutQ when others;
    with i_w_en select
    s_ALUInputBD <= i_ALUInputB when '1',
        s_ALUInputBQ when others;
    with i_w_en select
    s_RegRead2D <= i_RegRead2 when '1',
        s_RegRead2Q when others;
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
        s_DMemWrQ       <= '0';
        s_MemtoRegQ     <= '0';
        s_RegWrQ        <= '0';
        s_RegWrAddrQ    <= "00000";
    --    s_RegWrDataQ    <= x"00000000";
        s_HaltQ         <= '0';
        s_ALUOutQ       <= x"00000000";
        s_ALUInputBQ    <= x"00000000";
        s_RegRead2Q     <= x"00000000";
        s_jalQ          <= '0';
        s_PCPlus4Q      <= x"00000000";
        s_ALUOvflwQ     <= '0';
      elsif (rising_edge(i_clock)) then    
        s_SignedLoadQ   <= s_SignedLoadD; 
        s_lbQ           <= s_lbD;
        s_lhQ           <= s_lhD;            
        s_DMemWrQ       <= s_DMemWrD;       
        s_MemtoRegQ     <= s_MemtoRegD;     
        s_RegWrQ        <= s_RegWrD;        
        s_RegWrAddrQ    <= s_RegWrAddrD;
    --    s_RegWrDataQ    <= s_RegWrDataD;     
        s_HaltQ         <= s_HaltD;  
        s_ALUOutQ       <= s_ALUOutD;
        s_ALUInputBQ    <= s_ALUInputBD;
        s_RegRead2Q     <= s_RegRead2D;
        s_jalQ          <= s_jalD;
        s_PCPlus4Q      <= s_PCPlus4D; 
        s_ALUOvflwQ     <= s_ALUOvflwD;     
      end if;
  
    end process;
    
  end mixed;
