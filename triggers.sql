-- ============================================
-- TRIGGERS - CS2 Market
-- ============================================

-- ============================================
-- TRIGGER 1: Atualizar saldos dos usuários
-- Quando uma transação é inserida, automaticamente:
--   - O vendedor (id_origem) recebe o valor
--   - O comprador (id_destino) paga o valor
-- ============================================

CREATE OR REPLACE FUNCTION atualiza_saldo_apos_transacao()
RETURNS TRIGGER AS $$
BEGIN
    -- Verifica se o comprador tem saldo suficiente
    IF (SELECT saldo FROM usuario WHERE id_usuario = NEW.id_destino) < NEW.valor THEN
        RAISE EXCEPTION 'Saldo insuficiente! Usuário % tem apenas R$%, mas a transação é de R$%', 
            NEW.id_destino, 
            (SELECT saldo FROM usuario WHERE id_usuario = NEW.id_destino),
            NEW.valor;
    END IF;
    
    -- Comprador paga
    UPDATE usuario SET saldo = saldo - NEW.valor WHERE id_usuario = NEW.id_destino;
    -- Vendedor recebe
    UPDATE usuario SET saldo = saldo + NEW.valor WHERE id_usuario = NEW.id_origem;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualiza_saldo
AFTER INSERT ON transacao
FOR EACH ROW
EXECUTE FUNCTION atualiza_saldo_apos_transacao();


-- ============================================
-- TRIGGER 2: Transferir a skin do inventário
-- Quando uma transação é inserida, a skin (id_instancia)
-- é removida do inventário do vendedor e adicionada ao inventário do comprador.
-- ============================================

CREATE OR REPLACE FUNCTION transfere_skin_inventario()
RETURNS TRIGGER AS $$
BEGIN
    -- Remove a skin do inventário do vendedor (se existir)
    DELETE FROM inventario 
    WHERE id_instancia = NEW.id_instancia 
      AND id_usuario = NEW.id_origem;
    
    -- Se não existia, significa que o vendedor não possuía a skin
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Erro: Usuário % não possui a skin com id_instancia %', NEW.id_origem, NEW.id_instancia;
    END IF;
    
    -- Adiciona a skin ao inventário do comprador com o preço pago
    INSERT INTO inventario (id_usuario, id_instancia, preco_compra, data_aquisicao)
    VALUES (NEW.id_destino, NEW.id_instancia, NEW.valor, CURRENT_TIMESTAMP);
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_transfere_skin
AFTER INSERT ON transacao
FOR EACH ROW
EXECUTE FUNCTION transfere_skin_inventario();