library ieee;
use ieee.std_logic_1164.all;

entity registro_instruccion is
    port (
        reloj               : in  std_logic;
        reinicio_n          : in  std_logic;
        habilitar_carga     : in  std_logic; -- guarda la instruccion leida de la rom
        instruccion_entrada : in  std_logic_vector(7 downto 0);
        instruccion_actual  : out std_logic_vector(7 downto 0)
    );
end registro_instruccion;

architecture comportamiento of registro_instruccion is
    signal dato_guardado : std_logic_vector(7 downto 0);
begin

    -- Retiene la instruccion actual durante las etapas de decodificacion y ejecucion
    process (reloj, reinicio_n)
    begin
        if reinicio_n = '0' then
            dato_guardado <= (others => '0');
        elsif rising_edge(reloj) then
            if habilitar_carga = '1' then
                dato_guardado <= instruccion_entrada;
            end if;
        end if;
    end process;

    instruccion_actual <= dato_guardado;

end comportamiento;