library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity memoria_programa is
    port (
        direccion : in  std_logic_vector(7 downto 0);
        dato_out  : out std_logic_vector(7 downto 0)
    );
end memoria_programa;

architecture comportamiento of memoria_programa is
    type arreglo_rom is array (0 to 15) of std_logic_vector(7 downto 0);

    -- Formato de instruccion: [ codigo_operacion (4 bits) | reg_a (2 bits) | reg_b (2 bits) ]
    -- Codigos: 0001 SUMAR, 0010 RESTAR, 0011 Y_LOGICO, 0100 O_LOGICO, 0101 INCREMENTAR, 0110 CARGAR, 0111 GUARDAR, 1000 SALTAR
    -- Registros: 00 = R0 (dato/salida), 01 = R1 (dir 0x0E), 10 = R2 (dir 0x0F), 11 = R3 (dir salto 0x06)
    constant contenido_rom : arreglo_rom := (
        -- Prepara R1 = 0x0E (14 incrementos sobre R1)
        0  => "01010100", -- incrementar R1 (1)
        1  => "01010100", -- incrementar R1 (2)
        2  => "01010100", -- incrementar R1 (3)
        3  => "01010100", -- incrementar R1 (4)
        4  => "01010100", -- incrementar R1 (5)
        5  => "01010100", -- incrementar R1 (6)
        6  => "01010100", -- incrementar R1 (7)
        7  => "01010100", -- incrementar R1 (8)
        8  => "01010100", -- incrementar R1 (9)
        9  => "01010100", -- incrementar R1 (10)
        10 => "01010100", -- incrementar R1 (11)
        11 => "01010100", -- incrementar R1 (12)
        12 => "01010100", -- incrementar R1 (13)
        13 => "01010100", -- incrementar R1 (14 = 0x0E)
        14 => "01100001", -- cargar R0 desde direccion en R1 (lee estado de 0x0E)
        15 => "01110010", -- guardar R0 en direccion en R2 (escribe en 0x0F; R2 queda en 0x00 -> salta a 0x00 si se usa JUMP [R2])
        others => "00000000"
    );

    signal indice_dir : integer range 0 to 15;
begin

    -- Usa los 4 bits bajos para direccionar las 16 palabras de la rom
    indice_dir <= to_integer(unsigned(direccion(3 downto 0)));
    dato_out   <= contenido_rom(indice_dir);

end comportamiento;