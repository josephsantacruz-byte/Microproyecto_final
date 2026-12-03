library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity memoria_datos is
    port (
        reloj               : in  std_logic;
        habilitar_escritura : in  std_logic;
        direccion           : in  std_logic_vector(7 downto 0);
        dato_entrada        : in  std_logic_vector(7 downto 0);
        dato_salida         : out std_logic_vector(7 downto 0)
    );
end memoria_datos;

architecture comportamiento of memoria_datos is
    type arreglo_ram is array (0 to 15) of std_logic_vector(7 downto 0);
    signal contenido_ram : arreglo_ram := (others => (others => '0'));
    signal indice_dir    : integer range 0 to 15;
begin

    indice_dir <= to_integer(unsigned(direccion(3 downto 0)));

    -- Escritura sincrona en memoria de datos
    process (reloj)
    begin
        if rising_edge(reloj) then
            if habilitar_escritura = '1' then
                contenido_ram(indice_dir) <= dato_entrada;
            end if;
        end if;
    end process;

    -- Lectura combinacional de la posicion direccionada
    dato_salida <= contenido_ram(indice_dir);

end comportamiento;