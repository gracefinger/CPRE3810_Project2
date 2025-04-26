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

architecture dataflow of hazardDetectionUnit is
    signal s_forwarding    : std_logic;
    signal s_controlHazard : std_logic;
    signal s_rtHazard      : std_logic;
    signal s_rsHazard      : std_logic;

    signal s_dataHazard    : std_logic;
    signal s_cHazardFinal  : std_logic;
    signal s_dataHazardLW  : std_logic;

    signal s_EX_rsXOR      : std_logic_vector(4 downto 0);
    signal s_EX_rtXOR      : std_logic_vector(4 downto 0);
    signal s_MEM_rsXOR     : std_logic_vector(4 downto 0);
    signal s_MEM_rtXOR     : std_logic_vector(4 downto 0);

    signal s_EX_rsEqual    : std_logic;
    signal s_EX_rtEqual    : std_logic;
    signal s_MEM_rsEqual   : std_logic;
    signal s_MEM_rtEqual   : std_logic;

    signal s_EX_rsWrite    : std_logic;
    signal s_EX_rtWrite    : std_logic;
    signal s_MEM_rsWrite   : std_logic;
    signal s_MEM_rtWrite   : std_logic;

    signal s_rs_OR         : std_logic;
    signal s_rt_OR         : std_logic;
    signal s_rs_rt_OR      : std_logic;

begin

    process (i_opcode, i_funct) is
    begin
        case i_opcode is
            when "000000" =>
                case i_funct is
                    when "100000" => --add
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100001" => --addu
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100010" => --sub
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100011" => --subu
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100100" => --and
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100101" => --or
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100110" => --xor
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "100111" => --nor
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "101010" => --slt
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '1';
                    when "000000" => --sll
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '0';
                    when "000010" => --srl
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '0';
                    when "000011" => --sra
                        s_forwarding <= '1';
                        s_controlHazard <= '0';
                        s_rtHazard <= '1';
                        s_rsHazard <= '0';
                    when "001000" => --jr
                        s_forwarding <= '0';
                        s_controlHazard <= '1';
                        s_rtHazard <= '0';
                        s_rsHazard <= '1';
                    when others => --default
                        s_forwarding <= '0';
                        s_controlHazard <= '0';
                        s_rtHazard <= '0';
                        s_rsHazard <= '0';
                end case;
            when "001000" => --addi
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "001001" => --addiu
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "001100" => --andi
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "001111" => --lui
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '0';
            when "100011" => --lw
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "001110" => --xori
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "001101" => --ori
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "001010" => --slti
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '1';
            when "101011" => --sw
                s_forwarding <= '1';
                s_controlHazard <= '0';
                s_rtHazard <= '1';
                s_rsHazard <= '1';
            when "000100" => --beq
                s_forwarding <= '0';
                s_controlHazard <= '0';
                s_rtHazard <= '1';
                s_rsHazard <= '1';
            when "000101" => --bne
                s_forwarding <= '0';
                s_controlHazard <= '0';
                s_rtHazard <= '1';
                s_rsHazard <= '1';
            when "000010" => --j
                s_forwarding <= '0';
                s_controlHazard <= '1';
                s_rtHazard <= '0';
                s_rsHazard <= '0';
            when "000011" => --jal
                s_forwarding <= '0';
                s_controlHazard <= '1';
                s_rtHazard <= '0';
                s_rsHazard <= '0';
            when "010100" => --halt
                s_forwarding <= '0';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '0';
            when others => --default
                s_forwarding <= '0';
                s_controlHazard <= '0';
                s_rtHazard <= '0';
                s_rsHazard <= '0';
        end case;
    end process;

    --compares the addresses being written to of the instruction in other stages to the address being read in the ID stage, if any == "00000", theres a hazard
    s_EX_rsXOR  <= i_rsAddress xor i_EX_RegWrAddr;
    s_EX_rtXOR  <= i_rtAddress xor i_EX_RegWrAddr;
    s_MEM_rsXOR <= i_rsAddress xor i_MEM_RegWrAddr;
    s_MEM_rtXOR <= i_rtAddress xor i_MEM_RegWrAddr;

    --sets a signal to high or low depending on if there is a hazard present
    s_EX_rsEqual <= '1' when (s_EX_rsXOR = "00000") and (i_rsAddress /= "00000")else
        '0';
    s_EX_rtEqual <= '1' when (s_EX_rtXOR = "00000") and (i_rtAddress /= "00000")else
        '0';
    s_MEM_rsEqual <= '1' when (s_MEM_rsXOR = "00000") and (i_rsAddress /= "00000")else
        '0';
    s_MEM_rtEqual <= '1' when (s_MEM_rtXOR = "00000") and (i_rtAddress /= "00000")else
        '0';

    --if there is a hazard present and its trying to write in the EX or MEM stage, set those signals to high
    s_EX_rsWrite  <= s_EX_rsEqual and i_EX_RegWr;
    s_EX_rtWrite  <= s_EX_rtEqual and i_EX_RegWr;
    s_MEM_rsWrite <= s_MEM_rsEqual and i_MEM_RegWr;
    s_MEM_rtWrite <= s_MEM_rtEqual and i_MEM_RegWr;

    --bring all hazard signals together
    s_rs_OR <= s_EX_rsWrite or s_MEM_rsWrite;
    s_rt_OR <= s_EX_rtWrite or s_MEM_rtWrite;
    s_rs_rt_OR <= s_EX_rsWrite or s_EX_rtWrite or s_MEM_rsWrite or s_MEM_rtWrite;

    process (s_rtHazard, s_rsHazard) is
    begin
        case s_rtHazard is
            when '0' =>
                case s_rsHazard is
                    when '0' =>
                        s_dataHazard <= '0';
                    when '1' =>
                        s_dataHazard <= s_rs_OR;
                    when others =>
                        s_dataHazard <= '0';
                end case;
            when '1' =>
                case s_rtHazard is
                    when '0' =>
                        s_dataHazard <= s_rt_OR;
                    when '1' =>
                        s_dataHazard <= s_rs_rt_OR;
                    when others =>
                        s_dataHazard <= '0';
                end case;
            when others =>
                s_dataHazard <= '0';
        end case;
    end process;
    
    --final control hazard signal, if branching or control hazard otherwise determined
    s_cHazardFinal <= s_controlHazard or i_branch;

    --if is a data hazard and no control hazard present or stall from lw or any halt signals then for sure a data hazard
    s_dataHazardLW <= (s_dataHazard and not s_controlHazard) or i_lw_stall or i_EX_halt or i_MEM_halt;

    o_IF_ID_flush  <= s_dataHazardLW;
    o_ID_EX_flush  <= '0';
    o_EX_MEM_flush <= '0';
    o_MEM_WB_flush <= '0';
    o_IF_ID_stall  <= not s_dataHazardLW and s_cHazardFinal;
    o_ID_EX_stall  <= s_dataHazardLW;
    o_EX_MEM_stall <= '0';
    o_MEM_WB_stall <= '0';
    o_PC_stall     <= s_dataHazardLW;
end dataflow;