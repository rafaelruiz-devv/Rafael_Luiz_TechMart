/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafael Luiz Soares Ruiz]
   TURMA: [2° Ano ] | DATA: [04/12/2026]
   ARQUIVO: [02_sprint2_ddl.sql]
   ===================================================================== */


USE db_techmart;

INSERT INTO
    regioes (id_regiao, nome)
VALUES
    (1, 'Sudeste'),
    (2, 'Sul'),
    (3, 'Nordeste');

INSERT INTO
    filiais (id_filial, nome, cidade, id_regiao)
VALUES
    (10, 'TechMart SP Paulista', 'São Paulo', 1),
    (20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
    (30, 'TechMart PR Curitiba', 'Curitiba', 2),
    (40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO
    departamentos (id_departamento, nome)
VALUES
    (1, 'TI & Inovação'),
    (2, 'Comercial & Vendas'),
    (3, 'Recursos Humanos'),
    (4, 'Logística & Suprimentos');

INSERT INTO
    colaboradores (
        id_colaborador,
        nome,
        email,
        cargo,
        salario,
        id_filial,
        id_departamento,
        id_supervisor
    )
VALUES
    (
        1,
        'Fernando Silva',
        'fernando@techmart.com',
        'Diretor Geral',
        12000.00,
        10,
        2,
        NULL
    ),
    (
        2,
        'Roberto Costa',
        'roberto@techmart.com',
        'Líder de TI',
        8500.00,
        10,
        1,
        1
    ),
    (
        3,
        'Mariana Souza',
        'mariana@techmart.com',
        'Analista de Sistemas',
        5800.00,
        10,
        1,
        2
    ),
    (
        4,
        'Lucas Oliveira',
        'lucas@techmart.com',
        'Executivo de Vendas',
        4200.00,
        10,
        2,
        1
    ),
    (
        5,
        'Camilla Rocha',
        'camilla@techmart.com',
        'Gerente Regional',
        9000.00,
        20,
        2,
        1
    ),
    (
        6,
        'Gabriel Santos',
        'gabriel@techmart.com',
        'Vendedor Pleno',
        3400.00,
        20,
        2,
        5
    ),
    (
        7,
        'Patricia Melo',
        'patricia@techmart.com',
        'Analista de RH',
        4600.00,
        30,
        3,
        5
    ),
    (
        8,
        'Diego Ferreira',
        'diego@techmart.com',
        'Trainee Corporativo',
        2100.00,
        40,
        NULL,
        3
    );

INSERT INTO
    clientes (id_cliente, nome, documento, tipo_pessoa, cidade)
VALUES
    (
        101,
        'Alpha Tech Solutions SA',
        '11.222.333/0001-01',
        'PJ',
        'São Paulo'
    ),
    (
        102,
        'Ana Beatriz Nogueira',
        '123.456.789-00',
        'PF',
        'São Paulo'
    ),
    (
        103,
        'Carlos Eduardo Lopes',
        '234.567.890-11',
        'PF',
        'Rio de Janeiro'
    ),
    (
        104,
        'SulVarejo Comércio LTDA',
        '44.555.666/0001-99',
        'PJ',
        'Curitiba'
    ),
    (
        105,
        'Fernanda Vasconcelos',
        '345.678.901-22',
        'PF',
        'Belo Horizonte'
    ),
    (
        106,
        'Nordeste Digital ME',
        '77.888.999/0001-55',
        'PJ',
        'Recife'
    );

INSERT INTO
    categorias (id_categoria, nome)
VALUES
    (1, 'Hardware & Notebooks'),
    (2, 'Periféricos & Acessórios'),
    (3, 'Redes & Servidores'),
    (4, 'Mobiliário Corporativo');

INSERT INTO
    produtos (id_produto, nome, preco, estoque, id_categoria)
VALUES
    (1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
    (1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
    (1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
    (1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
    (1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
    (1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

INSERT INTO
    pedidos (
        id_pedido,
        data_pedido,
        id_cliente,
        id_filial,
        id_vendedor,
        valor_total
    )
VALUES
    (5001, '2026-10-01', 101, 10, 4, 13000.00),
    (5002, '2026-10-03', 102, 10, 4, 600.00),
    (5003, '2026-10-05', 103, 20, 6, 3000.00),
    (5004, '2026-10-10', 104, 30, 7, 1600.00),
    (5005, '2026-10-12', 101, 10, 4, 1500.00),
    (5006, '2026-10-15', NULL, 20, 6, 400.00);

INSERT INTO
    itens_pedido (id_pedido, id_produto, quantidade, preco_unitario)
VALUES
    (5001, 1001, 2, 6000.00),
    (5001, 1002, 2, 500.00),
    (5002, 1003, 1, 200.00),
    (5002, 1004, 1, 400.00),
    (5003, 1005, 2, 1500.00),
    (5004, 1006, 2, 800.00),
    (5005, 1002, 3, 500.00),
    (5006, 1003, 2, 200.00);