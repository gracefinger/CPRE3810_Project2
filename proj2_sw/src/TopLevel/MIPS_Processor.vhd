-------------------------------------------------------------------------
-- Henry Duwe
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- MIPS_Processor.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a skeleton of a MIPS_Processor  
-- implementation.

-- 01/29/2019 by H3::Design created.
-------------------------------------------------------------------------


library IEEE;
use IEEE.std_logic_1164.all;

library work;
use work.MIPS_types.all;

entity MIPS_Processor is
  generic(N : integer := DATA_WIDTH);
  port(iCLK            : in std_logic;
       iRST            : in std_logic;
       iInstLd         : in std_logic;
       iInstAddr       : in std_logic_vector(N-1 downto 0);
       iInstExt        : in std_logic_vector(N-1 downto 0);
       oALUOut         : out std_logic_vector(N-1 downto 0)); -- Hook this up to the output of the ALU. It is important for synthesis that you have this output that can effectively be impacted by all other components so they are not optimized away.

end  MIPS_Processor;


architecture structure of MIPS_Processor is

  -- Required data memory signals
  signal s_DMemWr       : std_logic;                          -- use this signal as the final active high data memory write enable signal
  signal s_DMemAddr     : std_logic_vector(N-1 downto 0);     -- use this signal as the final data memory address input
  signal s_DMemData     : std_logic_vector(N-1 downto 0);     -- use this signal as the final data memory data input
  signal s_DMemOut      : std_logic_vector(N-1 downto 0);     -- use this signal as the data memory output
    
  -- Required register file signals     
  signal s_RegWr        : std_logic;                          -- use this signal as the final active high write enable input to the register file
  signal s_RegWrAddr    : std_logic_vector(4 downto 0);       -- use this signal as the final destination register address input
  signal s_RegWrData    : std_logic_vector(N-1 downto 0);     -- use this signal as the final data memory data input
    
  -- Required instruction memory signals    
  signal s_IMemAddr     : std_logic_vector(N-1 downto 0);     -- Do not assign this signal, assign to s_NextInstAddr instead
  signal s_NextInstAddr : std_logic_vector(N-1 downto 0);     -- use this signal as your intended final instruction memory address input.
  signal s_Inst         : std_logic_vector(N-1 downto 0);     -- use this signal as the instruction signal 
    
  -- Required halt signal -- for simulation    
  signal s_Halt         : std_logic;                          -- this signal indicates to the simulation that intended program execution has completed. (Opcode: 01 0100)

  -- Required overflow signal -- for overflow exception detection
  signal s_Ovfl         : std_logic;                          -- this signal indicates an overflow exception would have been initiated

  -- Additional Control signals
  signal s_ALUControl     : std_logic_vector(3 downto 0);
  signal s_ALUSrc         : std_logic;
  signal s_MemtoReg       : std_logic; 
  signal s_DMemRead       : std_logic; 
  signal s_RegDst         : std_logic; 
  signal s_Overflow       : std_logic;                        -- this signal indicates that the instruction detects overflow
  signal s_ExtImm         : std_logic; 
  signal s_JumpAndLink    : std_logic; 
  signal s_Jump           : std_logic; 
  signal s_JumpReg        : std_logic; 
  signal s_Branch         : std_logic; 
  signal s_Shift          : std_logic; 
  signal s_ShiftVar       : std_logic; 
  signal s_Signed         : std_logic;
  signal s_lb             : std_logic;
  signal s_lh             : std_logic;

  -- lb and lh signals
  signal s_lb_out         : std_logic_vector(31 downto 0);
  signal s_lh_out         : std_logic_vector(31 downto 0);
  signal s_lb_mux_out     : std_logic_vector(31 downto 0);
  signal s_lh_mux_out     : std_logic_vector(31 downto 0);

  -- Fetch out
  signal s_NextPC       : std_logic_vector(31 downto 0);
  signal s_PC4Const     : std_logic_vector(31 downto 0);

  -- Register File out
  signal s_RegOut1        : std_logic_vector(31 downto 0);
  signal s_RegOut2        : std_logic_vector(31 downto 0); -- DMemData

  -- Extender out
  signal s_ExtenderOut    : std_logic_vector(31 downto 0);

  -- ALU out
  signal s_ALUOut         : std_logic_vector(31 downto 0); -- DMemAddr
  signal s_ALUBranch      : std_logic;

  -- Mux outputs
  signal s_Mux1Out        : std_logic_vector(4 downto 0);
  signal s_Mux4Out        : std_logic_vector(31 downto 0);
  signal s_Mux5Out        : std_logic_vector(31 downto 0);
  signal s_Mux6Out        : std_logic_vector(4 downto 0);
  signal s_Mux7Out        : std_logic_vector(31 downto 0);

  -- ALU Signal Decoder outputs
  signal s_o_AND          : std_logic;
  signal s_o_OR           : std_logic;
  signal s_o_NOR          : std_logic;
  signal s_o_XOR          : std_logic;
  signal s_o_Add          : std_logic;
  signal s_o_Sub          : std_logic;
  signal s_o_sll          : std_logic;
  signal s_o_srl          : std_logic;
  signal s_o_sra          : std_logic;
  signal s_o_slt          : std_logic;
  signal s_o_beq          : std_logic;
  signal s_o_bne          : std_logic;
  signal s_o_lui          : std_logic;
  signal s_o_default      : std_logic;

  component mem is
    generic(ADDR_WIDTH : integer;
            DATA_WIDTH : integer);
    port(
          clk          : in std_logic;
          addr         : in std_logic_vector((ADDR_WIDTH-1) downto 0);
          data         : in std_logic_vector((DATA_WIDTH-1) downto 0);
          we           : in std_logic := '1';
          q            : out std_logic_vector((DATA_WIDTH -1) downto 0));
    end component;

  component PC is
      port(i_w_en        : in std_logic;                        -- write enable input
           i_reset       : in std_logic;                        -- reset input
           i_clock       : in std_logic;                        -- clock signal
           i_Data        : in std_logic_vector(31 downto 0);   -- data vector input
           o_out         : out std_logic_vector(31 downto 0)); -- data vector output
  end component;

  component controlUnit is
    port(i_opcode       : in std_logic_vector(5 downto 0);
         i_funct        : in std_logic_vector(5 downto 0);
         o_ALUControl   : out std_logic_vector(3 downto 0);
         o_ALUSrc       : out std_logic;
         o_MemtoReg     : out std_logic;
         o_DMemWr       : out std_logic;
         o_DMemRead     : out std_logic;
         o_RegWr        : out std_logic;
         o_RegDst       : out std_logic;
         o_Overflow     : out std_logic;
         o_ExtImm       : out std_logic;
         o_JumpAndLink  : out std_logic;
         o_Jump         : out std_logic;
         o_JumpReg      : out std_logic;
         o_Halt         : out std_logic;
         o_Branch       : out std_logic;
         o_ShiftVar     : out std_logic;
         o_Shift        : out std_logic;
         o_Signed       : out std_logic;
         o_lb           : out std_logic;
         o_lh           : out std_logic);
  end component;

  -- component fetchLogic is
  --     Port(pc_input      : in  STD_LOGIC_VECTOR (31 downto 0);   -- INPUT: Output from current PC Register
  --          imem_input    : in  STD_LOGIC_VECTOR (31 downto 0); -- INPUT: Output from Imem for current PC Register
  --          sign_ext      : in STD_LOGIC_VECTOR (31 downto 0);
  --          rData_input   : in STD_LOGIC_VECTOR (31 downto 0); -- INPUT: Output from register file from previous instruction
  --          jump_input    : in STD_LOGIC;                       -- INPUT: Control signal, 1 means its a jump instruction
  --          jumpR_input   : in STD_LOGIC;                      -- INPUT: Control signal, 1 means its a jump register instruction
  --          jumpAL_input  : in STD_LOGIC;                     -- INPUT: Control signal, 1 means its a jump and link instruction
  --          branch_input  : in STD_LOGIC;                   -- INPUT: Control signal, 1 means its a branch if equal instruction
  --          ALUZero_input : in STD_LOGIC;                    -- INPUT: Output from ALU, ANDed with BEQ and BNE signals for branch instructions
  --          pc_output     : out STD_LOGIC_VECTOR (31 downto 0);  -- OUTPUT: Whatever needs to be put into PC register next, could be PC+4 or jump destination
  --          pc4_output    : out STD_LOGIC_VECTOR (31 downto 0));-- OUTPUT: Always outputs PC+4 regardless of instruction for JAL needs
  -- end component;

  component gracieFetch is
    port(i_PC        : in std_logic_vector(31 downto 0);
         i_j         : in std_logic;
         i_jal       : in std_logic;
         i_jr        : in std_logic;
         i_branch    : in std_logic;
         i_ALUBranch : in std_logic;
         i_rs        : in std_logic_vector(31 downto 0);
         i_instr     : in std_logic_vector(31 downto 0);
         i_ext_imm   : in std_logic_vector(31 downto 0);
         o_nextPC    : out std_logic_vector(31 downto 0);
         o_PCplus4   : out std_logic_vector(31 downto 0));
  end component;

  component ALU is
    port(i_inputA      : in std_logic_vector(31 downto 0);
         i_inputB      : in std_logic_vector(31 downto 0);
         i_and         : in std_logic; --second input of first mux
         i_or          : in std_logic; --second input of second mux
         i_nor         : in std_logic; --second input of fourth mux
         i_xor         : in std_logic; --second input of third mux
         i_add         : in std_logic; --first input of first mux
         i_sub         : in std_logic; --first input of first mux
         i_sll         : in std_logic; --second input of fifth mux
         i_srl         : in std_logic; --second input of fifth mux
         i_sra         : in std_logic; --second input of fifth mux
         i_slt         : in std_logic; --first input of first mux
         i_beq         : in std_logic; --first input of first mux
         i_bne         : in std_logic; --first input of first mux
         i_lui         : in std_logic; --second input of fifth mux
         i_default     : in std_logic; --second input of sixth mux
         i_overflow    : in std_logic;
         i_shamt       : in std_logic_vector(4 downto 0);
         o_overflowOut : out std_logic;
         o_branchFlag      : out std_logic;
         o_output      : out std_logic_vector(31 downto 0));
  end component;

  -- component reg_N is
  --   port(i_w_en        : in std_logic;                          -- write enable input
  --        i_reset       : in std_logic;                          -- reset input
  --        i_clock       : in std_logic;                          -- clock signal
  --        i_Data        : in std_logic_vector(31 downto 0);      -- data vector input
  --        o_out         : out std_logic_vector(31 downto 0));    -- data vector output
  -- end component;

  component signExtender_N is
    port(imm      : in std_logic_vector(15 downto 0);
         ctrl     : in std_logic;
         ext_imm  : out std_logic_vector(31 downto 0));
  end component;

  component regFile is
    port(i_data : in std_logic_vector(31 downto 0);
         rd     : in std_logic_vector(4 downto 0);
         rs     : in std_logic_vector(4 downto 0);
         rt     : in std_logic_vector(4 downto 0);
         w_en   : in std_logic;
         RST    : in std_logic;
         CLK    : in std_logic;
         out_1  : out std_logic_vector(31 downto 0);
         out_2  : out std_logic_vector(31 downto 0));
  end component;

  component mux2t1_N is
    generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
    port(i_S          : in std_logic;
         i_D0         : in std_logic_vector(N-1 downto 0);
         i_D1         : in std_logic_vector(N-1 downto 0);
         o_O          : out std_logic_vector(N-1 downto 0));
  end component;

  component mux8t1_32 is
    port(i_D0     : in std_logic_vector(31 downto 0);
         i_D1     : in std_logic_vector(31 downto 0);
         i_D2     : in std_logic_vector(31 downto 0);
         i_D3     : in std_logic_vector(31 downto 0);
         i_D4     : in std_logic_vector(31 downto 0);
         i_D5     : in std_logic_vector(31 downto 0);
         i_D6     : in std_logic_vector(31 downto 0);
         i_D7     : in std_logic_vector(31 downto 0);
         i_S      : in std_logic_vector(2 downto 0);
         o_O      : out std_logic_vector(31 downto 0));
  end component;

  component mux4t1_32 is
    port(i_D0     : in std_logic_vector(31 downto 0);
         i_D1     : in std_logic_vector(31 downto 0);
         i_D2     : in std_logic_vector(31 downto 0);
         i_D3     : in std_logic_vector(31 downto 0);
         i_S      : in std_logic_vector(1 downto 0);
         o_O      : out std_logic_vector(31 downto 0));
  end component;

  component ALUSignalDecoder is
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
  end component;

begin

  -- This is required to be your final input to your instruction memory. This provides a feasible method to externally load the memory module which means that the synthesis tool must assume it knows nothing about the values stored in the instruction memory. If this is not included, much, if not all of the design is optimized out because the synthesis tool will believe the memory to be all zeros.
  with iInstLd select
    s_IMemAddr <= s_NextInstAddr when '0',
      iInstAddr when others;

  oALUOut     <=  s_ALUOut;
  s_DMemAddr  <=  s_ALUOut;
  s_DMemData  <=  s_RegOut2;

  IMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_IMemAddr(11 downto 2),
             data => iInstExt,
             we   => iInstLd,
             q    => s_Inst);
  
  DMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_DMemAddr(11 downto 2),
             data => s_DMemData,
             we   => s_DMemWr,
             q    => s_DMemOut);

  -- TODO: Ensure that s_Halt is connected to an output control signal produced from decoding the Halt instruction (Opcode: 01 0100)
  -- TODO: Ensure that s_Ovfl is connected to the overflow output of your ALU

  Control: controlUnit
  port map(i_opcode       => s_Inst(31 downto 26),
           i_funct        => s_Inst(5 downto 0),
           o_ALUControl   => s_ALUControl,  
           o_ALUSrc       => s_ALUSrc,      
           o_MemtoReg     => s_MemtoReg,    
           o_DMemWr       => s_DMemWr,   
           o_DMemRead     => s_DMemRead,    
           o_RegWr        => s_RegWr,    
           o_RegDst       => s_RegDst,      
           o_Overflow     => s_Overflow,    
           o_ExtImm       => s_ExtImm,      
           o_JumpAndLink  => s_JumpAndLink, 
           o_Jump         => s_Jump,        
           o_JumpReg      => s_JumpReg,     
           o_Branch       => s_Branch,      
           o_Halt         => s_Halt,
           o_ShiftVar     => s_ShiftVar,   
           o_Shift        => s_Shift,
           o_Signed       => s_Signed,
           o_lb           => s_lb,
           o_lh           => s_lh);     

  -- FetchUnit: fetchLogic
  -- port map(pc_input       => s_NextInstAddr,   
  --          imem_input     => s_Inst,
  --          sign_ext       => s_ExtenderOut,           
  --          rData_input    => s_RegOut1,        
  --          jump_input     => s_Jump,           
  --          jumpR_input    => s_JumpReg,        
  --          jumpAL_input   => s_JumpAndLink, 
  --          branch_input   => s_Branch, -- branch signal from Control         
  --          ALUZero_input  => s_ALUBranch, -- branch result from ALU                  
  --          pc_output      => s_NextPC,         
  --          pc4_output     => s_PC4Const);  
  
  FetchUnit: gracieFetch
  port map(i_PC        => s_NextInstAddr,
           i_j         => s_Jump,
           i_jal       => s_JumpAndLink,
           i_jr        => s_JumpReg,
           i_branch    => s_Branch,
           i_ALUBranch => s_ALUBranch,
           i_rs        => s_RegOut1,
           i_instr     => s_Inst,
           i_ext_imm   => s_ExtenderOut,
           o_nextPC    => s_NextPC,
           o_PCplus4   => s_PC4Const);
  
  SignalDecoder: ALUSignalDecoder
  port map(i_ALUControl  => s_ALUControl,
           o_AND         => s_o_AND,
           o_OR          => s_o_OR,     
           o_NOR         => s_o_NOR,    
           o_XOR         => s_o_XOR,    
           o_Add         => s_o_Add,    
           o_Sub         => s_o_Sub,    
           o_sll         => s_o_sll,    
           o_srl         => s_o_srl,    
           o_sra         => s_o_sra,    
           o_slt         => s_o_slt,    
           o_beq         => s_o_beq,    
           o_bne         => s_o_bne,    
           o_lui         => s_o_lui,     
           o_default     => s_o_default);

  ALUnit: ALU   
  port map(i_inputA      => s_Mux4Out,
           i_inputB      => s_Mux5Out,
           i_and         => s_o_AND,
           i_or          => s_o_OR,
           i_nor         => s_o_NOR,
           i_xor         => s_o_XOR,
           i_add         => s_o_Add,
           i_sub         => s_o_Sub,
           i_sll         => s_o_sll,
           i_srl         => s_o_srl,
           i_sra         => s_o_sra,
           i_slt         => s_o_slt,
           i_beq         => s_o_beq,
           i_bne         => s_o_bne,
           i_lui         => s_o_lui,
           i_default     => s_o_default,
           i_overflow    => s_Overflow,
           i_shamt       => s_Mux6Out,
           o_branchFlag  => s_ALUBranch,
           o_output      => s_ALUOut,
           o_overflowOut => s_Ovfl);

  programCounter: PC
  port map(i_w_en         => '1',
           i_reset        => iRST,
           i_clock        => iCLK,
           i_Data         => s_NextPC,
           o_out          => s_NextInstAddr);

  Extender: signExtender_N
  port map(imm            => s_Inst(15 downto 0),
           ctrl           => s_ExtImm,
           ext_imm        => s_ExtenderOut);

  Mux1: mux2t1_N
  generic map(N => 5)
    port map(i_S          => s_RegDst,
             i_D0         => s_Inst(20 downto 16),
             i_D1         => s_Inst(15 downto 11),
             o_O          => s_Mux1Out); 

  Mux2: mux2t1_N
  generic map(N => 5)
    port map(i_S          => s_JumpAndLink,
             i_D0         => s_Mux1Out,
             i_D1         => "11111",
             o_O          => s_RegWrAddr); 

  Mux3: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_JumpAndLink,
             i_D0         => s_Mux7Out,
             i_D1         => s_PC4Const,
             o_O          => s_RegWrData); 

  Mux4: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_Shift,
             i_D0         => s_RegOut1,
             i_D1         => s_RegOut2,
             o_O          => s_Mux4Out);

  Mux5: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_ALUSrc,
             i_D0         => s_RegOut2,
             i_D1         => s_ExtenderOut,
             o_O          => s_Mux5Out);

  Mux6: mux2t1_N
  generic map(N => 5)
    port map(i_S          => s_ShiftVar,
             i_D0         => s_Inst(10 downto 6),
             i_D1         => s_RegOut1(4 downto 0),
             o_O          => s_Mux6Out);

  LB_MUX: mux8t1_32
    port map(i_D0         => x"000000" & s_DMemOut(7 downto 0),
             i_D1         => x"000000" & s_DMemOut(15 downto 8),
             i_D2         => x"000000" & s_DMemOut(23 downto 16),
             i_D3         => x"000000" & s_DMemOut(31 downto 24),
             i_D4         => s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7) & s_DMemOut(7 downto 0),
             i_D5         => s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15 downto 8),
             i_D6         => s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23) & s_DMemOut(23 downto 16),
             i_D7         => s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31 downto 24),
             i_S          => s_Signed & s_DMemAddr(1 downto 0),
             o_O          => s_lb_out);

  LH_MUX: mux4t1_32
    port map(i_D0         => x"0000" & s_DMemOut(15 downto 0),
             i_D1         => x"0000" & s_DMemOut(31 downto 16),
             i_D2         => s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15) & s_DMemOut(15 downto 0),
             i_D3         => s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31) & s_DMemOut(31 downto 16),
             i_S          => s_Signed & s_DMemAddr(1),
             o_O          => s_lh_out);

  LB_Select_Mux: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_lb,
             i_D0         => s_DMemOut,
             i_D1         => s_lb_out,
             o_O          => s_lb_mux_out);

  LH_Select_Mux: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_lh,
             i_D0         => s_lb_mux_out,
             i_D1         => s_lh_out,
             o_O          => s_lh_mux_out);
 
  Mux7: mux2t1_N
  generic map(N => 32)
    port map(i_S          => s_MemtoReg,
             i_D0         => s_ALUOut,
             i_D1         => s_lh_mux_out,
             o_O          => s_Mux7Out);

  RegisterFile: regFile
  port map(i_data         => s_RegWrData,
           rd             => s_RegWrAddr,
           rs             => s_Inst(25 downto 21),
           rt             => s_Inst(20 downto 16),
           w_en           => s_RegWr,
           RST            => iRST,
           CLK            => iCLK,
           out_1          => s_RegOut1,
           out_2          => s_RegOut2);

end structure;

