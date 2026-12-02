----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/27/2026 11:30:52 AM
-- Design Name: 
-- Module Name: NCO - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity NCO is
    Port ( 
           clk     : in  STD_LOGIC;
           rst     : in  STD_LOGIC;
           nco_cos : out signed (11 downto 0);
           nco_sin : out signed (11 downto 0)
   );
end NCO;

architecture Behavioral of NCO is
    signal phase : integer range 0 to 3;
    constant DEPTH : integer := 4;
    type I_lut is array (0 to DEPTH-1) of signed(11 downto 0);
    type Q_lut is array (0 to DEPTH-1) of signed(11 downto 0);
    
    -- I,Q [ 1,0 | 0,1 | -1,0 | 0,-1 ]
    constant I_pair : I_lut := (
        0   => x"001", 
        1   => x"000", 
        2   => x"fff", 
        3   => x"000"
    );
    
    constant Q_pair : Q_lut := (
        0   => x"000", 
        1   => x"001", 
        2   => x"000", 
        3   => x"fff"
    );

begin
    process(clk) 
    begin
        if rising_edge(clk) then 
            if rst = '1' then phase <= 0; 
            else 
                if phase = 3 then 
                    phase <= 0;
                else 
                    phase <= phase + 1;
                end if;
            end if;
        end if;
    end process;
    
    nco_cos <= I_pair(phase);
    nco_sin <= Q_pair(phase);
    
end Behavioral;
