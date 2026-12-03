library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador_programa is
    port (
        reloj               : in  std_logic;
        reinicio_n          : in  std_logic;
        incrementar_dir     : in  std_logic; -- avanza a la siguiente direccion
        cargar_salto        : in  std_logic; -- carga una direccion de salto
        direccion_salto     : in  std_logic_vector(7 downto 0);
        direccion_programa  : out std_logic_vector(7 downto 0)
    );
end contador_programa;

architecture comportamiento of contador_programa is
    signal registro_dir : unsigned(7 downto 0);
begin

    -- Actualiza la direccion de programa de forma sincrona con reinicio asincrono
    process (reloj, reinicio_n)
    begin
        if reinicio_n = '0' then
            registro_dir <= (others => '0');
        elsif rising_edge(reloj) then
            if cargar_salto = '1' then
                registro_dir <= unsigned(direccion_salto);
            elsif incrementar_dir = '1' then
                registro_dir <= registro_dir + 1;
            end if;
        end if;
    end process;

    direccion_programa <= std_logic_vector(registro_dir);

end comportamiento;