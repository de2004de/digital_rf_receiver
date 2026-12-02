----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/22/2026 06:06:50 PM
-- Design Name: 
-- Module Name: mixer - Behavioral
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

entity mixer is
    Port ( 
        clk        : in  STD_LOGIC;
        adc_sample : in  signed (11 downto 0);
        nco_cos    : in  signed (11 downto 0);
        nco_sin    : in  signed (11 downto 0);
        i_out      : out signed (23 downto 0);
        q_out      : out signed (23 downto 0)
    );
end mixer;

architecture rtl of mixer is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            -- I calculation
            i_out <= adc_sample*nco_cos;
            
            -- Q calculation
            q_out <= -(adc_sample*nco_sin);

            

        end if;
    end process;
end architecture;
