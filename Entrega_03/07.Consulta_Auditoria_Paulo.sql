-- ============================================================
-- Entrega 03 - Item 3E: consulta dos registros de auditoria
-- Execute como NUPPA_AUDIT / nuppaauditsenha @ localhost:1521/XEPDB1
-- ============================================================
SET PAGESIZE 200
SET LINESIZE 220
SET DEFINE OFF

PROMPT ============================================================
PROMPT Totais de auditoria
PROMPT ============================================================
SELECT COUNT(*) AS QTD_AUDITORIA,
       COUNT(DISTINCT AUD_EVENTO_ID) AS EVENTOS,
       MIN(AUD_DATA_ENTRADA) AS PRIMEIRO,
       MAX(AUD_DATA_ENTRADA) AS ULTIMO
FROM AUDITORIA;

PROMPT ============================================================
PROMPT Registros de auditoria (do mais recente para o mais antigo)
PROMPT ============================================================
SELECT AUD_ID, AUD_EVENTO_ID, AUD_REGISTRO_ID, AUD_TABELA, AUD_COLUNA,
       AUD_VALOR_ANTIGO, AUD_VALOR_NOVO, AUD_TP_OPERACAO,
       AUD_BD_USER, AUD_DATA_ENTRADA
FROM AUDITORIA
ORDER BY AUD_ID DESC;
