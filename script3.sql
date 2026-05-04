DELIMITER //

CREATE TRIGGER trg_baixa_estoque
AFTER INSERT ON tb_item_venda
for each row
BEGIN
	UPDATE tb_estoque
    SET qt_disponivel = qt_disponivel - NEW.qt_item,
		dt_ultima_atualizacao = NOW()
	WHERE cd_produto = NEW.cd_produto;
    
    INSERT INTO tb_movimentacao_estoque (cd_produto, tp_movimentacao, qt_movimentada, ds_motivo)
    VALUES (NEW.cd_produto, 'Saída', NEW.qt_item, CONCAT('VENDA ID: ', NEW.cd_venda));
END //

CREATE TRIGGER trg_historico_preco
AFTER UPDATE ON tb_produto
FOR EACH ROW
BEGIN
	IF OLD.vl_preco_venda <> NEW.vl_preco_venda THEN
		INSERT INTO historico_preco (cd_produto, vl_preco_antigo, vl_preco_novo)
		VALUES (NEW.cd_produto, OLD.vl_preco_venda, NEW.vl_preco_venda);
    END IF;
END //

CREATE TRIGGER trg_bloqueia_exclusao_venda
BEFORE DELETE ON tb_venda
FOR EACH ROW
BEGIN
	IF OLD.st_venda = 'Finalizada' THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'ERRO: Não é permitido excluir uma venda já finalizada e processada!';
	END IF;
END //

CREATE PROCEDURE sp_abrir_venda (
	IN p_cd_cliente INT,
    IN p_cd_funcionario INT,
    OUT p_cd_venda_gerada INT
)
BEGIN
	INSERT INTO tb_venda (cd_cliente, cd_funcionario, dt_venda, hr_venda, st_venda)
    VALUES (p_cd_cliente, p_cd_funcionario, CURDATE(), CURTIME(), 'EM andamento');
    
    SET p_cd_venda_gerada = LAST_INSERT_ID();
    
END //

CREATE PROCEDURE sp_inserir_item_venda (
	IN p_cd_venda INT,
    IN p_cd_produto INT,
    IN p_qt_item INT,
)
BEGIN
	DECLARE v_preco DECIMAL(10,2);
    
    SELECT vl_preco_venda INTO v_preco FROM tb_produto WHERE cd_produto = p_cd_produto;
    
    INSERT INTO tb_item_venda (cd_venda, cd_produto, qt_item, vl_unitario)
    VALUES (p_cd_venda, p_cd_produto, p_qt_item, v_preco);
    
    UPDATE tb_venda
    SET vl_total_venda = vl_total_venda + (p_qt_item * v_preco)
    WHERE cd_venda = p_cd_venda;
END//

CREATE PROCEDURE sp_reajustar_precos_categoria (
	IN p_cd_categoria INT,
    IN p_percentual DECIMAL(5,2) -- EXEMPLO = 10.00 p 10%
)
BEGIN
    DECLARE v_fator_multiplicacao DECIMAL(10,4);
    SET v_fator_multiplicacao = 1 + (p_percentual / 100);
    UPDATE tb_produto
    SET vl_preco_venda = vl_preco_venda * v_fator_multiplicacao,
    WHERE cd_categoria = p_cd_categoria;
END //

DELIMITER ;

SELECT 
    p.cd_produto,
    p.nm_produto,
    p.vl_preco_venda,
    c.nm_categoria
    f.nm_fantasia AS nm_fornecedor
FROM tb_produto p
INNER JOIN tb_categoria c ON p.cd_categoria = c.cd_categoria
INNER JOIN tb_fornecedor f ON p.cd_fornecedor = f.cd_fornecedor;

SELECT
    cli.nm_cliente,
    v.cd_venda,
    v.dt_venda,
    v.total_venda
FROM tb_cliente cli
LEFT JOIN tb_venda v ON cli.cd_cliente = v.cd_cliente;

SELECT 
    v.cd_venda,
    v.dt_venda,
    v.vl_total_venda,
    func.nm_funcionario
FROM tb_venda v
RIGHT JOIN tb_funcionario func ON v.cd_funcionario = func.cd_funcionario;

SELECT
    v.cd_venda,
    cli.nm_cliente,
    p.nm_produto,
    iv.qt_item,
    iv.vl_subtotal
FROM tb_venda v
JOIN tb_cliente cli ON v.cd_cliente = cli.cd_cliente
JOIN tb_item_venda iv ON v.cd_venda = p.cd_venda
JOIN tb_produto p ON iv.cd_produto = p.cd_produto
ORDER BY v.cd_venda;

SELECT nm_produto, vl_preco_venda FROM tb_produto WHERE cd_produto =1;

UPDATE tb_produto SET vl_preco_venda = 2750.00 WHERE cd_produto =1;

SELECT * FROM tb_historico_preco;

SELECT p.nm_produto, e.qt_disponivel
FROM tb_estoque e
JOIN tb_produto p ON e.cd_produto = p.cd_produto
WHERE e.cd_produto = 2;

CALL sp_abrir_venda(1,1, @v_venda_atual);

CALL sp_inserir_item_venda(@v_venda_atual, 2 , 2);
CALL sp_inserir_item_venda(@v_venda_atual, 3 , 5);

SELECT p.nm_produto, e.qt_disponivel
FROM tb_estoque e 
JOIN tb_produto p ON e.cd_produto = p.cd_produto
WHERE e.cd_produto IN (2,3);

SELECT cd_venda, dt_venda, vl_total_venda, st_venda
FROM tb_venda
WHERE cd_venda = @v_venda_atual;

CALL sp_reajustar_precos_categoria(1, 10.00);
SELECT nm_produto, vl_preco_venda FROM tb_produto WHERE cd_categoria =1;

DELETE FROM tb_venda WHERE cd_venda = 1;

DELETE FROM tb_item_venda WHERE cd_venda = @v_venda_atual;
DELETE FROM tb_venda WHERE cd_venda = @v_venda_atual;

SELECT * FROM tb_venda WHERE cd_venda = @v_venda_atual;