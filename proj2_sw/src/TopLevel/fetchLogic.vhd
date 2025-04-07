-----------------------------------------------------------------------
-- Emmett Cortese
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- fetchLogic.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains the strucutural vhdl of the fetch unit
-- 
-- 03/05/2025::Design created.
-------------------------------------------------------------------------
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity fetchLogic is
    Port(pc_input : in  STD_LOGIC_VECTOR (31 downto 0);   -- INPUT: Output from current PC Register
         imem_input : in  STD_LOGIC_VECTOR (31 downto 0); -- INPUT: Output from Imem for current PC Register
         sign_ext      : in STD_LOGIC_VECTOR (31 downto 0);
         rData_input : in STD_LOGIC_VECTOR (31 downto 0); -- INPUT: Output from register file from previous instruction
         jump_input : in STD_LOGIC;                       -- INPUT: Control signal, 1 means its a jump instruction
         jumpR_input : in STD_LOGIC;                      -- INPUT: Control signal, 1 means its a jump register instruction
         jumpAL_input : in STD_LOGIC;                     -- INPUT: Control signal, 1 means its a jump and link instruction
         branch_input : in STD_LOGIC;                   -- INPUT: Control signal, 1 means its a branch if equal instruction
         ALUZero_input : in STD_LOGIC;                    -- INPUT: Output from ALU, ANDed with BEQ and BNE signals for branch instructions
         pc_output : out STD_LOGIC_VECTOR (31 downto 0);  -- OUTPUT: Whatever needs to be put into PC register next, could be PC+4 or jump destination
         pc4_output : out STD_LOGIC_VECTOR (31 downto 0));-- OUTPUT: Always outputs PC+4 regardless of instruction for JAL needs
end fetchLogic;

architecture structural of fetchLogic is

    signal s_jump : STD_LOGIC;                            -- signal out of OR of (jump_input + jumpAL_input)
    signal s_beq : STD_LOGIC;                             -- signal out of AND of (branchEQ_input * ALUZero_input)
    signal s_bne : STD_LOGIC;                             -- signal out of AND of (branchNE_input * ALUZero_input)
    signal s_branch : STD_LOGIC;                          -- signal out of OR of (s_beq + s_bne)
    signal s_PCplus4 : STD_LOGIC_VECTOR(31 downto 0);     -- signal out of adder, pc_input incremented by 4
    signal s_branchOut : STD_LOGIC_VECTOR(31 downto 0);
    signal s_adderCout : STD_LOGIC_VECTOR(31 downto 0);   -- signal out of adder, c_out of adder, not wired to anything
    signal s_adderCout2 : STD_LOGIC_VECTOR(31 downto 0);
    signal s_mux1 : STD_LOGIC_VECTOR(31 downto 0);        -- signal out of first mux, either PC+4 or read Data for JR
    signal s_mux2 : STD_LOGIC_VECTOR(31 downto 0);        -- signal out of second mux, either s_mux1 or jump address for J/JAL
    signal s_brInfo : STD_LOGIC_VECTOR(31 downto 0);
    signal s_jInfo : STD_LOGIC_VECTOR(31 downto 0);
    signal s_signExt : std_logic_vector(31 downto 0);

    component org2 is
        port(
             i_A : in STD_LOGIC;
             i_B : in STD_LOGIC;
             o_F : out STD_LOGIC);
    end component;

    component andg2 is
        port(
             i_A : in STD_LOGIC;
             i_B : in STD_LOGIC;
             o_F : out STD_LOGIC);
    end component;

    component mux2t1_N is
        generic(N : integer := 32);
        port(
             i_S : in STD_LOGIC;
             i_D0 : in STD_LOGIC_VECTOR(31 downto 0);
             i_D1 : in STD_LOGIC_VECTOR(31 downto 0);
             o_O : out STD_LOGIC_VECTOR(31 downto 0));
    end component;

    component ripple_carry_adder is
        generic(N : integer := 32);
        port(
             i_A : in STD_LOGIC_VECTOR(31 downto 0);
             i_B : in STD_LOGIC_VECTOR(31 downto 0);
             C_in : in STD_LOGIC;
             S_out : out STD_LOGIC_VECTOR(31 downto 0);
             C_out : out STD_LOGIC_VECTOR(31 downto 0));
    end component;
begin
    
    s_brInfo <= (sign_ext(29 downto 0) & "00");
    s_jInfo <= s_PCplus4(31 downto 28) & imem_input(25 downto 0) & "00";

    orGate: org2 port map(                       -- ORs the jump signal and JAL signal
            i_A => jump_input,
            i_B => jumpAL_input,
            o_F => s_jump);

    andGate1: andg2 port map(                     -- ANDs the Branch signal and the ALUZero flag
            i_A => branch_input,
            i_B => ALUZero_input,
            o_F => s_branch);

    adder1: ripple_carry_adder 
      generic MAP(N => 32)
      port map(          -- Increments the PC value by 4 to create a PC value that points to the next instruction
            i_A => pc_input,
            i_B => x"00000004",
            C_in => '0',
            S_out => s_PCplus4,
            C_out => s_adderCout);

    adder2: ripple_carry_adder 
       generic MAP(N => 32) 
       port map(          -- Adder to add PC+4 bits with the target address from Imem for branch instructions
            i_A => s_PCplus4,
            i_B => s_brInfo,
            C_in => '0',
            S_out => s_branchOut,
            C_out => s_adderCout2);

    mux1: mux2t1_N 
       generic MAP(N => 32)
       port map(                     -- MUX to select between outputing PC+4 or outputing Read Data for JR (JR MUX)
            i_S => jumpR_input,
            i_D0 => s_PCplus4,
            i_D1 => rData_input,
            o_O => s_mux1);

    mux2: mux2t1_N 
       generic MAP(N => 32)
       port map(                     -- MUX to select between choice from mux1 or jump destination from imem for J and JAL (J/JAL MUX)
            i_S => s_jump,
            i_D0 => s_mux1,
            i_D1 => s_jInfo,
            o_O => s_mux2);

    mux3: mux2t1_N 
       generic MAP(N => 32)
       port map(                     -- MUX to select between choice from mux2 or branch destination from second adder for BEQ and BNE (BEQ/BNE MUX)
            i_S => s_branch,
            i_D0 => s_mux2,
            i_D1 => s_branchOut,
            o_O => pc_output);

    mux4: mux2t1_N 
       generic MAP(N => 32)
       port map(                     -- MUX to select between choice from mux2 or branch destination from second adder for BEQ and BNE (BEQ/BNE MUX)
            i_S => jumpAL_input,
            i_D0 => x"00000000",
            i_D1 => s_PCplus4,
            o_O => pc4_output);
    end structural;
