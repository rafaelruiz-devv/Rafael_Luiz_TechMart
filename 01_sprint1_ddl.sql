/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafael Luiz Soares Ruiz]
   TURMA: [2° Ano ] | DATA: [04/12/2026]
   ARQUIVO: [01_sprint1_ddl.sql]
   ===================================================================== */


CREATE DATABASE db_techmart;

USE db_techmart;

CREATE TABLE
    regioes (
        id_regiao INT PRIMARY KEY AUTO_INCREMENT,
        nome VARCHAR(50) NOT NULL UNIQUE
    );

CREATE TABLE
    filiais (
        id_filial INT PRIMARY KEY,
        nome VARCHAR(100) NOT NULL UNIQUE,
        cidade VARCHAR(100) NOT NULL,
        id_regiao INT NOT NULL,
        CONSTRAINT fk_filial_regiao FOREIGN KEY (id_regiao) REFERENCES regioes (id_regiao)
    );

CREATE TABLE
    departamentos (
        id_departamento INT PRIMARY KEY AUTO_INCREMENT,
        nome VARCHAR(100) NOT NULL UNIQUE
    );

CREATE TABLE
    colaboradores (
        id_colaborador INT PRIMARY KEY,
        nome VARCHAR(100) NOT NULL,
        email VARCHAR(100) NOT NULL UNIQUE,
        cargo VARCHAR(100) NOT NULL,
        salario DECIMAL(10, 2) NOT NULL,
        id_filial INT NOT NULL,
        id_departamento INT NULL,
        id_supervisor INT NULL,
        CONSTRAINT fk_colab_filial FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
        CONSTRAINT fk_colab_departamento FOREIGN KEY (id_departamento) REFERENCES departamentos (id_departamento),
        CONSTRAINT fk_colab_supervisor FOREIGN KEY (id_supervisor) REFERENCES colaboradores (id_colaborador)
    );

CREATE TABLE
    clientes (
        id_cliente INT PRIMARY KEY,
        nome VARCHAR(150) NOT NULL,
        documento VARCHAR(20) NOT NULL UNIQUE,
        tipo_pessoa CHAR(2) NOT NULL CHECK (tipo_pessoa IN ('PF', 'PJ')),
        cidade VARCHAR(100) NOT NULL
    );

CREATE TABLE
    categorias (
        id_categoria INT PRIMARY KEY AUTO_INCREMENT,
        nome VARCHAR(100) NOT NULL UNIQUE
    );

CREATE TABLE
    produtos (
        id_produto INT PRIMARY KEY,
        nome VARCHAR(150) NOT NULL UNIQUE,
        preco DECIMAL(10, 2) NOT NULL,
        estoque INT NOT NULL DEFAULT 0,
        id_categoria INT NOT NULL,
        CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
    );

CREATE TABLE
    pedidos (
        id_pedido INT PRIMARY KEY,
        data_pedido DATE NOT NULL,
        id_cliente INT NULL,
        id_filial INT NOT NULL,
        id_vendedor INT NOT NULL,
        valor_total DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
        CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente),
        CONSTRAINT fk_pedido_filial FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
        CONSTRAINT fk_pedido_vendedor FOREIGN KEY (id_vendedor) REFERENCES colaboradores (id_colaborador)
    );

CREATE TABLE
    itens_pedido (
        id_pedido INT NOT NULL,
        id_produto INT NOT NULL,
        quantidade INT NOT NULL CHECK (quantidade > 0),
        preco_unitario DECIMAL(10, 2) NOT NULL,
        PRIMARY KEY (id_pedido, id_produto),
        CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido),
        CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produtos (id_produto)
    );

CREATE TABLE
    log_auditoria_operacoes (
        id_log INT PRIMARY KEY AUTO_INCREMENT,
        data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        tipo_operacao VARCHAR(50) NOT NULL,
        descricao VARCHAR(120) NOT NULL,
        usuario_banco VARCHAR(100) NOT NULL
    );