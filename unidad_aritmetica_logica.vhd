library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity unidad_aritmetica_logica is
    port (
        operando_a          : in  std_logic_vector(7 downto 0);
        operando_b          : in  std_logic_vector(7 downto 0);
        selector_operacion  : in  std_logic_vector(2 downto 0);
        resultado           : out std_logic_vector(7 downto 0);
        bandera_cero        : out std_logic -- se activa cuando el resultado es cero
    );
end unidad_aritmetica_logica;

architecture comportamiento of unidad_aritmetica_logica is
    signal a_sin_signo, b_sin_signo, res_sin_signo : unsigned(7 downto 0);
begin

    a_sin_signo <= unsigned(operando_a);
    b_sin_signo <= unsigned(operando_b);

    -- Selecciona la operacion aritmetica o logica
    process (a_sin_signo, b_sin_signo, selector_operacion)
    begin
        case selector_operacion is
            when "000"  => res_sin_signo <= a_sin_signo + b_sin_signo;   -- suma
            when "001"  => res_sin_signo <= a_sin_signo - b_sin_signo;   -- resta
            when "010"  => res_sin_signo <= a_sin_signo and b_sin_signo; -- y logica
            when "011"  => res_sin_signo <= a_sin_signo or b_sin_signo;  -- o logica
            when "100"  => res_sin_signo <= a_sin_signo xor b_sin_signo; -- o exclusiva
            when "101"  => res_sin_signo <= not a_sin_signo;             -- negacion
            when "110"  => res_sin_signo <= a_sin_signo + 1;             -- incremento
            when "111"  => res_sin_signo <= a_sin_signo - 1;             -- decremento
            when others => res_sin_signo <= (others => '0');
        end case;
    end process;

    resultado <= std_logic_vector(res_sin_signo);
    bandera_cero <= '1' when res_sin_signo = 0 else '0';

end comportamiento;