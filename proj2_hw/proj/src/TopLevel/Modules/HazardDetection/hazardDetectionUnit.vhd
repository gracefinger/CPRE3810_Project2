library IEEE;
use IEEE.std_logic_1164.all;

entity hazardDetectionUnit is
    port(
        i_opcode        : in std_logic_vector(5 downto 0);
        i_funct         : in std_logic_vector(5 downto 0);
        i_rsAddress     : in std_logic_vector(4 downto 0);
        i_rtAddress     : in std_logic_vector(4 downto 0);
        i_EX_RegWrAddr  : in std_logic_vector(4 downto 0); --address of instruction in EX
        i_EX_RegWr      : in std_logic;
        i_MEM_RegWrAddr : in std_logic_vector(4 downto 0);
        i_MEM_RegWr     : in std_logic;
        i_branch        : in std_logic;
        i_branch_chk    : in std_logic;
        i_lw_stall      : in std_logic;
        i_EX_halt       : in std_logic;
        i_MEM_halt      : in std_logic;
        o_IF_ID_stall   : out std_logic;
        o_ID_EX_stall   : out std_logic; --always 0
        o_EX_MEM_stall  : out std_logic; --always 0
        o_MEM_WB_stall  : out std_logic; --always 0
        o_PC_stall      : out std_logic;
        o_IF_ID_flush   : out std_logic;
        o_ID_EX_flush   : out std_logic;
        o_EX_MEM_flush  : out std_logic; --always 0
        o_MEM_WB_flush  : out std_logic);--always 0
    end hazardDetectionUnit;