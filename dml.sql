-- ============================================
-- DML - Dados de Teste
-- CS2 Market
-- ============================================

-- 1. USUARIO (5 registros)
INSERT INTO usuario (nome, email, saldo, reputacao) VALUES
('Gustavo', 'gustavo@email.com', 1200.00, 4.8),
('Lucas', 'lucas@email.com', 800.00, 4.5),
('Ana', 'ana@email.com', 1500.00, 5.0),
('Kelvin', 'kelvin@email.com', 2000.00, 4.9),
('Joao Pedro', 'joaopedro@email.com', 600.00, 4.2);

-- 2. COLECAO (3 registros)
INSERT INTO colecao (nome, data_lancamento, descricao) VALUES
('Dreams and Nightmares', '2022-01-20', 'Colecao oficial tematica de sonhos e pesadelos'),
('Revolution', '2023-02-10', 'Colecao recente com skins revolucionarias'),
('Fracture', '2021-08-15', 'Colecao inspirada em fraturas e vidro quebrado');

-- 3. SKIN (6 registros)
-- id_colecao: 1=Dreams, 2=Revolution, 3=Fracture
INSERT INTO skin (id_colecao, nome, arma, raridade, preco_base) VALUES
(1, 'Nightwish', 'AK-47', 'Covert', 850.00),
(1, 'Melondrama', 'MP9', 'Classified', 150.00),
(2, 'Temukau', 'M4A4', 'Covert', 1200.00),
(2, 'Revolution Printstream', 'USP-S', 'Mil-Spec', 45.00),
(3, 'Fracture Hazard', 'AWP', 'Classified', 680.00),
(3, 'Broken Glass', 'Glock-18', 'Industrial', 12.00);

-- 4. INSTANCIA_SKIN (10 registros, variando float e desgaste)
INSERT INTO instancia_skin (id_skin, float_value, desgaste, pattern_index) VALUES
(1, 0.0321, 'Factory New', 12),
(1, 0.0920, 'Minimal Wear', 73),
(2, 0.1450, 'Minimal Wear', 34),
(2, 0.4300, 'Field-Tested', 88),
(3, 0.2780, 'Field-Tested', 78),
(3, 0.0120, 'Factory New', 101),
(4, 0.0510, 'Factory New', 3),
(5, 0.2100, 'Field-Tested', 44),
(5, 0.6800, 'Well-Worn', 99),
(6, 0.8800, 'Battle-Scarred', 57);

-- 5. STICKER (5 registros)
INSERT INTO sticker (nome, raridade, preco) VALUES
('Crown', 'Legendary', 500.00),
('Titan', 'Rare', 1200.00),
('Team Liquid', 'Mil-Spec', 25.00),
('NAVI', 'Classified', 80.00),
('Howl', 'Covert', 350.00);

-- 6. INVENTARIO (8 registros - nem todas skins estao com usuario, algumas ainda nao foram compradas)
INSERT INTO inventario (id_usuario, id_instancia, preco_compra) VALUES
(1, 1, 900.00),   -- Gustavo possui Nightwish FN
(1, 3, 170.00),   -- Gustavo possui Melondrama MW
(2, 5, 1250.00),  -- Lucas possui Temukau FT
(3, 6, 1300.00),  -- Ana possui Temukau FN
(3, 8, 710.00),   -- Ana possui Fracture Hazard FT
(4, 2, 880.00),   -- Kelvin possui Nightwish MW
(4, 9, 650.00),   -- Kelvin possui Fracture Hazard WW
(5, 10, 10.00);   -- Joao Pedro possui Broken Glass BS

-- 7. TRANSACAO (7 registros - incluindo id_instancia)
INSERT INTO transacao (id_origem, id_destino, id_instancia, valor, tipo, data_transacao) VALUES
(1, 2, 1, 950.00, 'Venda', '2026-05-01 10:00:00'),
(2, 3, 5, 200.00, 'Compra', '2026-05-02 14:30:00'),
(4, 1, 2, 870.00, 'Venda', '2026-05-10 09:15:00'),
(3, 4, 8, 700.00, 'Venda', '2026-05-15 16:45:00'),
(1, 5, 3, 180.00, 'Venda', '2026-05-20 11:00:00'),
(5, 2, 10, 15.00, 'Venda', '2026-05-25 08:20:00'),
(2, 3, 6, 1350.00, 'Venda', '2026-05-28 19:10:00');

-- 8. HISTORICO_PRECO (10 registros)
INSERT INTO historico_preco (id_skin, data_registro, preco) VALUES
(1, '2026-05-01', 820.00),
(1, '2026-05-10', 850.00),
(1, '2026-05-20', 880.00),
(2, '2026-05-10', 145.00),
(2, '2026-05-20', 160.00),
(3, '2026-05-01', 1150.00),
(3, '2026-05-15', 1200.00),
(5, '2026-05-10', 670.00),
(5, '2026-05-25', 690.00),
(6, '2026-05-18', 13.00);

-- 9. SKIN_STICKER (aplicacao de stickers em instancias)
INSERT INTO skin_sticker (id_instancia, id_sticker, slot_aplicacao) VALUES
(1, 1, 1),   -- Nightwish FN tem Crown no slot 1
(1, 3, 2),   -- Nightwish FN tem Team Liquid no slot 2
(3, 2, 1),   -- Melondrama MW tem Titan no slot 1
(5, 4, 1),   -- Temukau FT tem NAVI no slot 1
(5, 5, 2),   -- Temukau FT tem Howl no slot 2
(5, 1, 3),   -- Temukau FT tem Crown no slot 3
(6, 3, 1),   -- Temukau FN tem Team Liquid no slot 1
(6, 4, 2),   -- Temukau FN tem NAVI no slot 2
(6, 5, 3),   -- Temukau FN tem Howl no slot 3
(6, 1, 4),   -- Temukau FN tem Crown no slot 4 (mais de 3 stickers)
(2, 5, 1);   -- Nightwish MW tem Howl no slot 1