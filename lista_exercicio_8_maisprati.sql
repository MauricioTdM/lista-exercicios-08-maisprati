CREATE DATABASE cafeteriabomgosto;

-- Depois que criar o banco de dados, selecione o mesmo na aba a esquerda, 
-- pois o PostgreSQL não utiliza o comando USE como o MySQL

CREATE TABLE Comanda(
	id_comanda SERIAL PRIMARY KEY,
	data DATE NOT NULL,
	nr_mesa INT NOT NULL,
	nome_cliente VARCHAR(100) NOT NULL
);

CREATE TABLE Cardapio (
	id_cardapio SERIAL PRIMARY KEY,
	nome_item VARCHAR(100) UNIQUE NOT NULL,
	descricao TEXT,
	preco_unitario DECIMAL (10, 2) NOT NULL
);

CREATE TABLE Item_Comanda (
	id_item_comanda SERIAL PRIMARY KEY,
	quantidade INT NOT NULL,
	id_comanda INT NOT NULL,
	id_cardapio INT NOT NULL,
	FOREIGN KEY(id_comanda) REFERENCES Comanda(id_comanda),
	FOREIGN KEY(id_cardapio) REFERENCES Cardapio(id_cardapio),
    UNIQUE (id_comanda, id_cardapio)
);

INSERT INTO Cardapio (nome_item, descricao, preco_unitario)
VALUES 
('Café Expresso', 'Café puro e intenso.', 6.00),
('Café Coado', 'Café tradicional filtrado.', 5.00),
('Capuccino', 'Expresso, leite vaporizado e um toque de chocolate.', 10.00),
('Mocaccino', 'Expresso, chocolate, leite vaporizado e espuma.', 12.00),
('Frappuccino', 'Café batido com gelo, leite e chantilly.', 15.00),
('Pão de Queijo', 'Porção com 3 unidades.', 7.00),
('Croissant', 'Massa folhada com manteiga.', 8.00),
('Bolo de Fubá', 'Fatia generosa.', 9.00);

INSERT INTO Comanda (data, nr_mesa, nome_cliente)
VALUES 
('2025-10-20', 3, 'Carlos Silva'),
('2025-10-20', 5, 'Maria Oliveira'),
('2025-10-21', 1, 'João Pereira'),
('2025-10-22', 3, 'Ana Clara'),
('2025-10-22', 2, 'Bruno Costa'),
('2025-10-22', 5, 'Larissa Mendes');

INSERT INTO Item_Comanda (quantidade, id_comanda, id_cardapio)
VALUES 
-- Comanda 1 (Carlos)
(1, 1, 1), -- 1x Café Expresso
(1, 1, 6), -- 1x Pão de Queijo

-- Comanda 2 (Maria)
(2, 2, 3), -- 2x Capuccino

-- Comanda 3 (João)
(1, 3, 2), -- 1x Café Coado

-- Comanda 4 (Ana)
(1, 4, 4), -- 1x Mocaccino
(1, 4, 8), -- 1x Bolo de Fubá

-- Comanda 5 (Bruno)
(1, 5, 5), -- 1x Frappuccino

-- Comanda 6 (Larissa)
(1, 6, 1), -- 1x Café Expresso
(1, 6, 3), -- 1x Capuccino
(2, 6, 6); -- 2x Pão de Queijo


-- Exercício 1 - Faça uma listagem do cardápio ordenada por nome;
SELECT nome_item, descricao, preco_unitario FROM Cardapio ORDER BY nome_item;


-- Exercício 2 -  Apresente todas as comandas (código, data, mesa e nome do cliente) 
-- e os itens da comanda (código comanda, nome do café, descricão, quantidade, 
-- preço unitário e preço total do café) destas ordenados data e código da comanda e, 
-- também o nome do café;

SELECT C.id_comanda, C.data, C.nr_mesa, C.nome_cliente, CA.nome_item, CA.descricao, IC.quantidade, CA.preco_unitario, (IC.quantidade * CA.preco_unitario) AS preco_total_item
FROM Comanda AS C
JOIN Item_Comanda AS IC ON C.id_comanda = IC.id_comanda
JOIN Cardapio AS CA ON IC.id_cardapio = CA.id_cardapio
ORDER BY C.data, C.id_comanda, CA.nome_item;


-- Exercício 3 - Liste todas as comandas (código, data, mesa e nome do cliente) 
-- mais uma coluna com o valor total da comanda. Ordene por data esta listagem;

SELECT C.id_comanda, C.data, C.nr_mesa, C.nome_cliente, SUM(IC.quantidade * CA.preco_unitario) AS valor_total_comanda
FROM Comanda AS C
JOIN Item_Comanda AS IC ON C.id_comanda = IC.id_comanda
JOIN Cardapio AS CA ON IC.id_cardapio = CA.id_cardapio
GROUP BY C.id_comanda
ORDER BY C.data;


-- Exercício 4 - Faça a mesma listagem das comandas da questão anterior (6), mas 
-- traga apenas as comandas que possuem mais do que um tipo de café na comanda;

SELECT comanda.id_comanda, comanda.nome_cliente, comanda.nr_mesa, comanda.data, SUM(item_comanda.quantidade * cardapio.preco_unitario) AS total_comanda, COUNT(DISTINCT cardapio.id_cardapio) AS qtd_itens
FROM Comanda comanda
JOIN Item_Comanda item_comanda  ON comanda.id_comanda = item_comanda.id_comanda
JOIN Cardapio cardapio  ON item_comanda.id_cardapio = cardapio.id_cardapio
GROUP BY comanda.id_comanda, comanda.nome_cliente, comanda.nr_mesa, comanda.data
HAVING COUNT(DISTINCT cardapio.id_cardapio) > 1
ORDER BY comanda.data;


-- Exercício 5 - Qual o total de faturamento por data? ordene por data esta consulta.

SELECT C.data, SUM(IC.quantidade * CA.preco_unitario) AS faturamento_total_dia
FROM Comanda AS C
JOIN Item_Comanda AS IC ON C.id_comanda = IC.id_comanda
JOIN Cardapio AS CA ON IC.id_cardapio = CA.id_cardapio
GROUP BY C.data
ORDER BY C.data;
