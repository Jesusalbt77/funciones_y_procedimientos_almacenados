-- CREACIÓN DE TABLA
CREATE TABLE customers (
 id_user SERIAL PRIMARY KEY, 
 fname VARCHAR NOT NULL, 
 lname VARCHAR NOT NULL, 
 balance NUMERIC(10, 2) NOT NULL
);

-- INSERTS INICIALES
INSERT INTO customers (fname, lname, balance) VALUES
 ('Juan', 'Santana', 10000),
 ('Pablo', 'Sánchez', 500),
 ('María', 'Sosa', 500);

-- FUNCIÓN PARA CAPTURAR BALANCE
CREATE OR REPLACE FUNCTION capturar_balance(p_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    current_balance NUMERIC;
BEGIN
    SELECT balance INTO current_balance
    FROM customers
    WHERE id_user = p_id;

    IF current_balance IS NULL THEN
        RAISE EXCEPTION 'El usuario con ID % no existe', p_id;
    END IF;

    RETURN current_balance;
END;
$$ LANGUAGE plpgsql;

-- PROCEDIMIENTO PARA TRANSFERIR MONTOS
CREATE OR REPLACE PROCEDURE transferir_monto(
    p_origen INTEGER,
    p_destino INTEGER,
    p_monto NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    origin_balance NUMERIC;
    destino_balance NUMERIC;
BEGIN
    BEGIN
        SELECT balance INTO origin_balance
        FROM customers
        WHERE id_user = p_origen;

        IF origin_balance IS NULL THEN
            RAISE EXCEPTION 'El usuario origen % no existe', p_origen;
        END IF;

        SELECT balance INTO destino_balance
        FROM customers
        WHERE id_user = p_destino;

        IF destino_balance IS NULL THEN
            RAISE EXCEPTION 'El usuario destino % no existe', p_destino;
        END IF;

        IF origin_balance < p_monto THEN
            RAISE EXCEPTION 'Fondos insuficientes. Balance: %, Monto requerido: %', origin_balance, p_monto;
        END IF;

        UPDATE customers
        SET balance = balance - p_monto
        WHERE id_user = p_origen;

        UPDATE customers
        SET balance = balance + p_monto
        WHERE id_user = p_destino;

        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;

END;
$$;

-- PRUEBAS
SELECT capturar_balance(1);
CALL transferir_monto(1, 2, 200);
SELECT * FROM customers;
CALL transferir_monto(2, 1, 999999);