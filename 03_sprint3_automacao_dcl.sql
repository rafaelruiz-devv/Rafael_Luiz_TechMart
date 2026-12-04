/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafael Luiz Soares Ruiz]
   TURMA: [2° Ano ] | DATA: [04/12/2026]
   ARQUIVO: [03_sprint3_ddl.sql]
   ===================================================================== */

USE db_techmart;

DELIMITER / / CREATE PROCEDURE sp_aplicar_desconto_categoria (
    DECLARE p_id_categoria INT,
    DECLARE p_percentual DECIMAL(5, 2)
) BEGIN DECLARE v_qtd_afetada INT DEFAULT 0;

- IF p_percentual <= 0
OR p_percentual > 50 THEN SIGNAL SQLSTATE '45000'
SET
    MESSAGE_TEXT = 'Erro: O percentual de desconto deve ser maior que 0% e no máximo 50%.';

ELSE
UPDATE produtos
SET
    preco = preco - (preco * (p_percentual / 100))
WHERE
    id_categoria = p_id_categoria;

INSERT INTO
    log_auditoria_operacoes (tipo_operacao, descricao, data_hora)
VALUES
    (
        'DESCONTO_CATEGORIA',
        CONCAT (
            'Desconto de ',
            p_percentual,
            '% aplicado na categoria ID ',
            p_id_categoria,
            '. Produtos remarcados: ',
            v_qtd_afetada
        ),
        NOW ()
    );

END IF;

END / / DELIMITER;

DELIMITER / / CREATE FUNCTION fn_classificar_fidelidade_cliente (p_id_cliente INT) BEGIN DECLARE v_total_gasto DECIMAL(12, 2) DEFAULT 0.00;

DECLARE v_qtd_pedidos INT DEFAULT 0;

SELECT
    COUNT(*),
    COALESCE(SUM(valor_total), 0.00) INTO v_qtd_pedidos,
    v_total_gasto
FROM
    pedidos
WHERE
    id_cliente = p_id_cliente;

IF v_qtd_pedidos = 0
OR v_total_gasto = 0 THEN RETURN 'PROSPECT (SEM COMPRAS)';

ELSEIF v_total_gasto > 10000.00 THEN 'DIAMANTE';

ELSEIF v_total_gasto >= 2000.00 THEN 'OURO';

ELSE 'PRATA';

END IF;

END / / DELIMITER;

DELIMITER / / CREATE TRIGGER trg_antes_inserir_item_pedido BEFORE INSERT ON itens_pedido FOR EACH ROW BEGIN DECLARE v_estoque_atual INT;

DECLARE v_preco_oficial DECIMAL(10, 2);

SELECT
    estoque,
    preco INTO v_estoque_atual,
    v_preco_oficial
FROM
    produtos
WHERE
    id_produto = NEW.id_produto;

IF NEW.quantidade > v_estoque_atual THEN SIGNAL SQLSTATE '45000'
SET
    MESSAGE_TEXT = 'Operação bloqueada: Quantidade solicitada excede o estoque disponivel na prateleira.';

END IF;

IF NEW.preco_unitario
OR NEW.preco_unitario <= 0 THEN
SET
    NEW.preco_unitario = v_preco_oficial;

END IF;

END / / DELIMITER;

DELIMITER / / CREATE TRIGGER trg_apos_inserir_item_pedido AFTER INSERT ON itens_pedido FOR EACH ROW BEGIN
UPDATE produtos
SET
    estoque = estoque - NEW.quantidade
WHERE
    id_produto = NEW.id_produto;

UPDATE pedidos
SET
    valor_total = COALESCE(valor_total, 0) + (NEW.quantidade * NEW.preco_unitario)
WHERE
    id_pedido = NEW.id_pedido;

INSERT INTO
    log_auditoria_operacoes (tipo_operacao, descricao, data_hora)
VALUES
    (
        'BAIXA_ESTOQUE',
        CONCAT (
            'Venda registrada - Pedido ID ',
            NEW.id_pedido,
            ': baixa de ',
            NEW.quantidade,
            ' un. do Produto ID ',
            NEW.id_produto
        ),
        NOW ()
    );

END / / DELIMITER;

DELIMITER //

CREATE TRIGGER trg_apos_excluir_item_pedido
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN

    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

 
    UPDATE pedidos
    SET valor_total = GREATEST(0, COALESCE(valor_total, 0) - (OLD.quantidade * OLD.preco_unitario))
    WHERE id_pedido = OLD.id_pedido;


    INSERT INTO log_auditoria_operacoes (acao, descricao, data_hora)
    VALUES (
        'ESTORNO_ESTOQUE',
        CONCAT('Item removido - Pedido ID ', OLD.id_pedido, ': estorno de ', OLD.quantidade, ' un. do Produto ID ', OLD.id_produto),
        NOW()
    );
END //

DELIMITER ;


CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';


GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;


GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT INSERT, UPDATE, DELETE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';


GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';


REVOKE INSERT, UPDATE, DELETE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';


FLUSH PRIVILEGES;
