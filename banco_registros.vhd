library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity banco_registros is
    port (
        reloj               : in  std_logic;
        reinicio_n          : in  std_logic;
        habilitar_escritura : in  std_logic;
        selector_reg_a      : in  std_logic_vector(1 downto 0); -- registro destino y primer operando
        selector_reg_b      : in  std_logic_vector(1 downto 0); -- segundo operando o puntero de direccion
        dato_escritura      : in  std_logic_vector(7 downto 0);
        salida_reg_a        : out std_logic_vector(7 downto 0);
        salida_reg_b        : out std_logic_vector(7 downto 0)
    );
end banco_registros;

architecture comportamiento of banco_registros is
    type arreglo_registros is array (0 to 3) of std_logic_vector(7 downto 0);
    signal registros : arreglo_registros;
begin

    -- Escritura sincrona en el registro seleccionado por selector_reg_a
    process (reloj, reinicio_n)
    begin
        if reinicio_n = '0' then
            -- Valores iniciales base al reiniciar el sistema
            registros(0) <= x"00";
            registros(1) <= x"0E"; -- direccion de lectura de estado/entradas
            registros(2) <= x"0F"; -- direccion de escritura de luz y ventilador
            registros(3) <= x"00"; -- direccion de salto al inicio del ciclo
        elsif rising_edge(reloj) then
            if habilitar_escritura = '1' then
                registros(to_integer(unsigned(selector_reg_a))) <= dato_escritura;
            end if;
        end if;
    end process;

    -- Lectura combinacional simultanea de dos registros
    salida_reg_a <= registros(to_integer(unsigned(selector_reg_a)));
    salida_reg_b <= registros(to_integer(unsigned(selector_reg_b)));

end comportamiento;