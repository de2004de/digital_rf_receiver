----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/30/2026 09:15:13 PM
-- Design Name: 
-- Module Name: decimator - Behavioral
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

entity decimator is
    Port ( 
           clk       : in  STD_LOGIC;
           rst       : in  STD_LOGIC;
           i_sample  : in  signed (23 downto 0);
           q_sample  : in  signed (23 downto 0);
           i_out     : out signed (23 downto 0);
           q_out     : out signed (23 downto 0);
           out_valid : out std_logic
   );
end decimator;

architecture Behavioral of decimator is
begin
    process(clk)
    variable valid : std_logic := '0';
    begin
        if rising_edge(clk) then
            if rst = '1' then
                i_out     <= (others => '0');
                q_out     <= (others => '0');
                valid     := '0';
                out_valid <= '0';
            else 
                valid := not valid;
                out_valid <= valid;
                
                if valid = '1' then 
                    i_out <= i_sample;
                    q_out <= q_sample;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
