-- ============================================
-- Consultas - CS2 Market Analytics
-- ============================================

-- 1. Qual a média de preço de skins com float "Factory New" (<=0.07) 
--    vs "Minimal Wear" (0.07 < float <= 0.15) dentro da coleção 'Dreams and Nightmares'?
--    (JOIN, GROUP BY, CASE WHEN)
SELECT 
    CASE 
        WHEN ins.float_value <= 0.07 THEN 'Factory New'
        WHEN ins.float_value <= 0.15 THEN 'Minimal Wear'
    END AS categoria_desgaste,
    ROUND(AVG(i.preco_compra), 2) AS preco_medio_compra,
    COUNT(*) AS quantidade_skins
FROM inventario i
JOIN instancia_skin ins ON i.id_instancia = ins.id_instancia
JOIN skin s ON ins.id_skin = s.id_skin
JOIN colecao c ON s.id_colecao = c.id_colecao
WHERE c.nome = 'Dreams and Nightmares'
  AND ins.float_value <= 0.15  -- apenas Factory New e Minimal Wear
GROUP BY categoria_desgaste
ORDER BY categoria_desgaste;

-- 2. Top 3 usuários com maior valorização de inventário (lucro estimado),
--    considerando apenas skins adquiridas nos últimos 30 dias.
--    (JOIN, GROUP BY, ORDER BY, LIMIT, subconsulta indireta)
SELECT 
    u.id_usuario,
    u.nome,
    SUM(s.preco_base - i.preco_compra) AS valorizacao_estimada,
    COUNT(i.id_instancia) AS qtd_skins_compradas
FROM usuario u
JOIN inventario i ON u.id_usuario = i.id_usuario
JOIN instancia_skin ins ON i.id_instancia = ins.id_instancia
JOIN skin s ON ins.id_skin = s.id_skin
WHERE i.data_aquisicao >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY u.id_usuario, u.nome
HAVING SUM(s.preco_base - i.preco_compra) > 0
ORDER BY valorizacao_estimada DESC
LIMIT 3;

-- 3. Volume total de transações (em valor) de skins que possuem MAIS DE 3 stickers aplicados,
--    agrupado por categoria de arma (Rifle, Faca, Pistola, Outros).
--    (JOIN, GROUP BY, subconsulta com HAVING COUNT)
SELECT 
    CASE 
        WHEN s.arma IN ('AK-47', 'M4A4', 'M4A1-S', 'AWP', 'FAMAS', 'Galil', 'SG 553', 'AUG') THEN 'Rifle'
        WHEN s.arma ILIKE '%knife%' OR s.arma ILIKE '%faca%' THEN 'Faca'
        WHEN s.arma IN ('USP-S', 'Glock-18', 'Desert Eagle', 'P250') THEN 'Pistola'
        ELSE 'Outros'
    END AS categoria_arma,
    COUNT(t.id_transacao) AS total_transacoes,
    SUM(t.valor) AS volume_financeiro,
    ROUND(AVG(t.valor), 2) AS ticket_medio
FROM transacao t
JOIN instancia_skin ins ON t.id_instancia = ins.id_instancia
JOIN skin s ON ins.id_skin = s.id_skin
WHERE ins.id_instancia IN (
    -- Subconsulta: skins com mais de 3 stickers
    SELECT id_instancia
    FROM skin_sticker
    GROUP BY id_instancia
    HAVING COUNT(*) > 3
)
GROUP BY categoria_arma
ORDER BY volume_financeiro DESC;

-- 4. Skins cujo preço atual (preco_base) está abaixo da média histórica da sua coleção 
--    nos últimos 6 meses. Exibe também o percentual de diferença.
--    (JOIN, subconsulta no FROM, GROUP BY, cálculo percentual)
SELECT 
    s.nome AS nome_skin,
    s.arma,
    c.nome AS colecao,
    s.preco_base AS preco_atual,
    ROUND(mc.preco_medio_colecao, 2) AS preco_medio_colecao_6m,
    ROUND((mc.preco_medio_colecao - s.preco_base) / mc.preco_medio_colecao * 100, 2) AS percentual_abaixo
FROM skin s
JOIN colecao c ON s.id_colecao = c.id_colecao
JOIN (
    -- Subconsulta que calcula média por coleção nos últimos 6 meses
    SELECT 
        c.id_colecao,
        AVG(hp.preco) AS preco_medio_colecao
    FROM historico_preco hp
    JOIN skin s2 ON hp.id_skin = s2.id_skin
    JOIN colecao c ON s2.id_colecao = c.id_colecao
    WHERE hp.data_registro >= CURRENT_DATE - INTERVAL '6 months'
    GROUP BY c.id_colecao
) mc ON c.id_colecao = mc.id_colecao
WHERE s.preco_base < mc.preco_medio_colecao
ORDER BY percentual_abaixo DESC;

-- 5. Relatório geral: usuários, quantidade de skins em inventário, 
--    valor total investido e valor total atual (baseado no preco_base).
--    (JOIN, GROUP BY, LEFT JOIN para incluir usuários sem skins)
SELECT 
    u.id_usuario,
    u.nome,
    u.email,
    u.saldo,
    COALESCE(COUNT(i.id_instancia), 0) AS qtd_skins,
    COALESCE(SUM(i.preco_compra), 0) AS total_investido,
    COALESCE(SUM(s.preco_base), 0) AS valor_atual_estimado,
    CASE 
        WHEN SUM(i.preco_compra) IS NULL OR SUM(i.preco_compra) = 0 THEN 0
        ELSE ROUND(((SUM(s.preco_base) - SUM(i.preco_compra)) / SUM(i.preco_compra)) * 100, 2)
    END AS roi_percentual
FROM usuario u
LEFT JOIN inventario i ON u.id_usuario = i.id_usuario
LEFT JOIN instancia_skin ins ON i.id_instancia = ins.id_instancia
LEFT JOIN skin s ON ins.id_skin = s.id_skin
GROUP BY u.id_usuario, u.nome, u.email, u.saldo
ORDER BY roi_percentual DESC, total_investido DESC;