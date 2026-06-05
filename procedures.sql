-- ============================================
-- PROCEDURES - CS2 Market
-- ============================================

-- ============================================
-- PROCEDURE 1: Realizar uma venda completa
-- Encapsula a inserção da transação e já aplica as triggers.
-- Parâmetros: vendedor, comprador, id_instancia, valor, tipo
-- ============================================

CREATE OR REPLACE PROCEDURE realizar_venda(
    p_id_vendedor INTEGER,
    p_id_comprador INTEGER,
    p_id_instancia INTEGER,
    p_valor DECIMAL(12,2),
    p_tipo VARCHAR(20)
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Insere a transação (as triggers cuidam de saldo e inventário)
    INSERT INTO transacao (id_origem, id_destino, id_instancia, valor, tipo, data_transacao)
    VALUES (p_id_vendedor, p_id_comprador, p_id_instancia, p_valor, p_tipo, CURRENT_TIMESTAMP);
    
    RAISE NOTICE 'Venda realizada com sucesso!';
    RAISE NOTICE 'Vendedor: %, Comprador: %, Skin: %, Valor: R$%', 
                 p_id_vendedor, p_id_comprador, p_id_instancia, p_valor;
END;
$$;


-- ============================================
-- PROCEDURE 2: Calcular e exibir o valor total do inventário de um usuário
-- Retorna o valor atual somando os preco_base de todas as skins que ele possui.
-- ============================================

CREATE OR REPLACE FUNCTION calcular_valor_inventario(p_id_usuario INTEGER)
RETURNS DECIMAL(12,2) AS $$
DECLARE
    total DECIMAL(12,2);
BEGIN
    SELECT COALESCE(SUM(s.preco_base), 0)
    INTO total
    FROM inventario i
    JOIN instancia_skin ins ON i.id_instancia = ins.id_instancia
    JOIN skin s ON ins.id_skin = s.id_skin
    WHERE i.id_usuario = p_id_usuario;
    
    RETURN total;
END;
$$ LANGUAGE plpgsql;


-- ============================================
-- PROCEDURE 3 (extra): Aplicar um sticker a uma skin (opcional, mas útil)
-- Demonstra uso de procedure com mais de uma operação.
-- ============================================

CREATE OR REPLACE PROCEDURE aplicar_sticker(
    p_id_instancia INTEGER,
    p_id_sticker INTEGER,
    p_slot INTEGER
)
LANGUAGE plpgsql AS $$
DECLARE
    v_nome_skin VARCHAR;
    v_nome_sticker VARCHAR;
BEGIN
    -- Verifica se o slot já está ocupado
    IF EXISTS (SELECT 1 FROM skin_sticker WHERE id_instancia = p_id_instancia AND slot_aplicacao = p_slot) THEN
        RAISE EXCEPTION 'Slot % já possui um sticker nesta skin!', p_slot;
    END IF;
    
    -- Busca nomes para a mensagem de confirmação
    SELECT s.nome INTO v_nome_skin
    FROM instancia_skin ins
    JOIN skin s ON ins.id_skin = s.id_skin
    WHERE ins.id_instancia = p_id_instancia;
    
    SELECT nome INTO v_nome_sticker
    FROM sticker WHERE id_sticker = p_id_sticker;
    
    -- Aplica o sticker
    INSERT INTO skin_sticker (id_instancia, id_sticker, slot_aplicacao)
    VALUES (p_id_instancia, p_id_sticker, p_slot);
    
    RAISE NOTICE 'Sticker "%" aplicado na skin "%" no slot %', v_nome_sticker, v_nome_skin, p_slot;
END;
$$;