/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafael Luiz Soares Ruiz]
   TURMA: [2° Ano ] | DATA: [04/12/2026]
   ARQUIVO: [04_sprint3_ddl.sql]
   ===================================================================== */

USE db_techmart;


SHOW TABLES;
SELECT * FROM produtos LIMIT 5;


SHOW PROCEDURE STATUS WHERE Db = 'db_techmart';
SHOW FUNCTION STATUS WHERE Db = 'db_techmart';
SHOW TRIGGERS;

SELECT id_cliente, nome, fn_classificar_fidelidade_cliente(id_cliente) AS selo_fidelidade
FROM clientes LIMIT 5;
