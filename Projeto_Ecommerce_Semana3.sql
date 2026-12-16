SELECT current_database(), current_schema();

CREATE TABLE IF NOT EXISTS public.vendas (
    id_venda SERIAL PRIMARY KEY,
    id_cliente INTEGER NOT NULL,
    id_produto INTEGER NOT NULL,
    data_venda TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES public.clientes(id_cliente),

    CONSTRAINT fk_produto
        FOREIGN KEY (id_produto)
        REFERENCES public.produtos(id_produto)
);SELECT * FROM public.vendas;CREATE OR REPLACE FUNCTION atualizar_estoque()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE public.produtos
    SET quantidade_estoque = quantidade_estoque - 1
    WHERE id_produto = NEW.id_produto
      AND quantidade_estoque > 0;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Produto inexistente ou sem estoque!';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trigger_atualizar_estoque
AFTER INSERT ON public.vendas
FOR EACH ROW
EXECUTE FUNCTION atualizar_estoque();

SELECT id_produto, nome, quantidade_estoque
FROM public.produtos;

INSERT INTO public.vendas (id_cliente, id_produto)
VALUES (1, 1);

SELECT nome, quantidade_estoque
FROM public.produtos
WHERE id_produto = 1;

SELECT
    v.id_venda,
    c.nome AS cliente,
    p.nome AS produto,
    p.preco,
    v.data_venda
FROM public.vendas v
JOIN public.clientes c ON v.id_cliente = c.id_cliente
JOIN public.produtos p ON v.id_produto = p.id_produto;

INSERT INTO public.vendas (id_cliente, id_produto, data_venda)
VALUES
(2, 2, '2026-12-10 10:00:00'),
(3, 3, '2026-12-11 11:30:00'),
(4, 4, '2026-12-12 14:00:00'),
(5, 5, '2026-12-13 15:00:00'),
(1, 2, '2026-12-14 09:30:00'),
(2, 3, '2026-12-15 12:00:00'),
(3, 4, '2026-12-15 16:00:00'),
(4, 5, '2026-12-15 17:00:00');

SELECT * FROM public.vendas ORDER BY id_venda;

SELECT
    v.id_venda,
    c.nome AS cliente,
    p.nome AS produto,
    p.preco,
    p.quantidade_estoque,
    v.data_venda
FROM public.vendas v
JOIN public.clientes c ON v.id_cliente = c.id_cliente
JOIN public.produtos p ON v.id_produto = p.id_produto;
