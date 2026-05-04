USE db_sistema_vendas;
INSERT INTO tb_cargo (nm_cargo, ds_cargo) VALUES
('Vendedor', 'Atendimento ao cliente e vendas diretas'),
('Gerente', 'Gestão de loja e equipe');

INSERT INTO tb_forma_pagamento (nm_forma_pagamento) VALUES
('Cartão de Crédito'), ('PIX'), ('Dinheiro');

INSERT INTO tb_categoria (nm_categoria, ds_categoria) VALUES
('Eletrônicos', 'Dipositivos de tecnologia e informática'),
('Acessórios', 'Caos, capas e periféricos');

INSERT INTO tb_fornecedor (nm_razao_social, nm_fantasia) VALUES
('TECH CORP S.A','TechCorp'),
('Gigabyte Distribuidora LTDA','GigaDistribuidora');

INSERT INTO tb_endereco (nm_logradouro, nm_bairro, nm_cidade, nm_estado) VALUES
('Av Ana costa, 100','Gonzaga','Santos','SP'),
('Rua Carvalho de Mendonça, 267','Vila Belmiro','Santos','SP');

INSERT INTO tb_cliente(nm_cliente, dt_nascimento) VALUES
('Joao Gaspar','2008-11-04'), ('Maria Oliveira','1985-10-22'),
('Carlos Mendes','1997-02-10');

INSERT INTO tb_cliente_endereco (cd_cliente, cd_endereco, tp_endereco) VALUES
(1,1, 'Residencial'), (2,2, 'Comercial');

INSERT INTO tb_funcionario (cd_cargo, nm_funcionario, dt_admissao, vl_salario) VALUES
(1, 'Pedro ALves', '2022-01-10', 2500.00), (2, 'Ana Costa', '2020-03-15', 5000.00);

INSERT INTO tb_produto (cd_categoria, cd_fornecedor, nm_produto, vl_preco_venda) VALUES
(1,1,'Iphone 14','4799.99'), (1,2, 'Macbook Pro', 6767.67),
(2,1,'Cabo USB-C', 69.99);

INSERT INTO tb_estoque(cd_produto, qt_disponivel) VALUES (1, 50), (2, 20), (3, 100);
*/
INSERT INTO tb_venda(cd_cliente, cd_funcionario, dt_venda, hr_venda, vl_total_venda, st_venda) VALUES
(1,1, '2023-10-01','14:30:02', 2550.00, 'Finalizada'),
(2,1, '2023-10-02', '10:07:09', 4500.00, 'Finalizada');

INSERT INTO tb_item_venda (cd_venda, cd_produto, qt_item, vl_unitario) VALUES
(1,1,1, 2500.00), (1,3,1, 50.00), (2,2,1, 4500.00);

INSERT INTO tb_pagamento(cd_venda, cd_forma_pagamento, vl_pago) VALUES
(1,1,2550.00), (2,2,4500.00);