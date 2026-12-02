
----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/27/2026 06:10:05 PM
-- Design Name: 
-- Module Name: mixer_top - Behavioral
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

entity mixer_top is
    Port ( 
           clk        : in  STD_LOGIC;
           rst        : in  STD_LOGIC;
           adc_sample : in  signed (11 downto 0);
           i_out      : out signed (23 downto 0);
           q_out      : out signed (23 downto 0)
   );
end mixer_top;

architecture Behavioral of mixer_top is
    signal sin : signed (11 downto 0);
    signal cos : signed (11 downto 0);
    
    -- NCO component
    component NCO is
        Port ( 
           clk     : in  STD_LOGIC;
           rst     : in  STD_LOGIC;
           nco_cos : out signed (11 downto 0);
           nco_sin : out signed (11 downto 0)
        );
    end component;
        
    -- mixer component
    component mixer is
        Port ( 
            clk        : in  STD_LOGIC;
            adc_sample : in  signed (11 downto 0);
            nco_cos    : in  signed (11 downto 0);
            nco_sin    : in  signed (11 downto 0);
            i_out      : out signed (23 downto 0);
            q_out      : out signed (23 downto 0)
        );
    end component;

begin
    -- map the NCO
    u1: NCO port map(
        clk     => clk,
        rst     => rst,
        nco_cos => cos, 
        nco_sin => sin
        );
        
        -- map the NCO
    u2: mixer port map(
        clk        => clk,
        adc_sample => adc_sample,
        nco_cos    => cos, 
        nco_sin    => sin,
        i_out      => i_out,
        q_out      => q_out
        );

end Behavioral;
