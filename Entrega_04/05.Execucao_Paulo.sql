-- ============================================================
-- Entrega 04 - Data Warehouse NUPPA
-- Execucao completa: views dinamicas, views materializadas,
-- validacao e consultas analiticas (Paulo)
--
-- Conexao: DW_NUPPA / dwnuppasenha @ localhost:1521/XEPDB1
-- Execute como script (F5 / @arquivo), nao como statement (F9).
-- ============================================================
SET PAGESIZE 100
SET LINESIZE 200
SET DEFINE OFF
SET FEEDBACK ON

PROMPT
PROMPT ============================================================
PROMPT 1) VIEWS DINAMICAS (item 4B)
PROMPT ============================================================
@@02_views_dinamicas.sql

PROMPT
PROMPT ============================================================
PROMPT 2) VIEWS MATERIALIZADAS (item 4C)
PROMPT ============================================================
BEGIN
  EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW MV_PRECOS_MENSAIS';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE NOT IN (-12003, -942) THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP MATERIALIZED VIEW MV_PRECOS_ANUAIS';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE NOT IN (-12003, -942) THEN RAISE; END IF;
END;
/
@@03_views_materializadas.sql

-- Garante que as MVs fiquem VALID/FRESH apos o DROP/CREATE
ALTER MATERIALIZED VIEW MV_PRECOS_MENSAIS COMPILE;
ALTER MATERIALIZED VIEW MV_PRECOS_ANUAIS COMPILE;

PROMPT
PROMPT ============================================================
PROMPT 3) VALIDACAO DAS VIEWS E VIEWS MATERIALIZADAS
PROMPT ============================================================
SELECT 'VW_COTACOES_UNIFICADAS' AS OBJETO, COUNT(*) AS QTD FROM VW_COTACOES_UNIFICADAS
UNION ALL SELECT 'VW_COTACOES_DETALHADAS', COUNT(*) FROM VW_COTACOES_DETALHADAS
UNION ALL SELECT 'VW_PRECOS_MENSAIS', COUNT(*) FROM VW_PRECOS_MENSAIS
UNION ALL SELECT 'VW_VARIACAO_BOLETINS', COUNT(*) FROM VW_VARIACAO_BOLETINS
UNION ALL SELECT 'VW_DISPERSAO_PRECOS', COUNT(*) FROM VW_DISPERSAO_PRECOS
UNION ALL SELECT 'MV_PRECOS_MENSAIS', COUNT(*) FROM MV_PRECOS_MENSAIS
UNION ALL SELECT 'MV_PRECOS_ANUAIS', COUNT(*) FROM MV_PRECOS_ANUAIS;

PROMPT
PROMPT ============================================================
PROMPT 4) CONSULTAS ANALITICAS (item 4D) - Paulo
PROMPT ============================================================
@@04.Consultas_Paulo.sql

PROMPT
PROMPT ============================================================
PROMPT FIM DA EXECUCAO DA ENTREGA 04
PROMPT ============================================================
