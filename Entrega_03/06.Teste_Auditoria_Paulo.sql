-- ============================================================
-- Entrega 03 - Item 3E: teste/demonstracao da auditoria
-- Execute como NUPPA / senhanuppa @ localhost:1521/XEPDB1
--
-- Fluxo testado:
--   1. UPDATE em BOLETIM  -> trigger de historiamento grava em H_BOLETIM
--   2. DELETE em H_BOLETIM -> trigger de auditoria grava em NUPPA_AUDIT.AUDITORIA
--   3. Reverte o BOLETIM e remove o historico de teste
--
-- Depois de executar, rode 07.Consulta_Auditoria_Paulo.sql como NUPPA_AUDIT.
-- ============================================================
SET PAGESIZE 100
SET LINESIZE 200
SET DEFINE OFF

PROMPT ============================================================
PROMPT 1) Situacao inicial das tabelas historicas
PROMPT ============================================================
SELECT 'H_BOLETIM' AS TABELA, COUNT(*) AS QTD FROM H_BOLETIM
UNION ALL SELECT 'H_COTACAO', COUNT(*) FROM H_COTACAO;

PROMPT ============================================================
PROMPT 2) UPDATE em BOLETIM (dispara o historiamento)
PROMPT ============================================================
UPDATE BOLETIM SET BLT_DATA_CAD = BLT_DATA_CAD + 1 WHERE BLT_ID = 1;
COMMIT;

SELECT HBLT_ID, HBLT_NUM, HBLT_ANO, HBLT_DATA_LEV, HBLT_DATA_CAD, HBLT_DT_ENTRADA
FROM H_BOLETIM
WHERE HBLT_ID = 1
ORDER BY HBLT_DT_ENTRADA;

PROMPT ============================================================
PROMPT 3) DELETE no registro historico (dispara a auditoria)
PROMPT ============================================================
DELETE FROM H_BOLETIM WHERE HBLT_ID = 1;
COMMIT;

PROMPT ============================================================
PROMPT 4) Revertendo o BOLETIM e limpando o historico de teste
PROMPT ============================================================
UPDATE BOLETIM SET BLT_DATA_CAD = BLT_DATA_CAD - 1 WHERE BLT_ID = 1;
COMMIT;

DELETE FROM H_BOLETIM WHERE HBLT_ID = 1;
COMMIT;

SELECT 'H_BOLETIM' AS TABELA, COUNT(*) AS QTD FROM H_BOLETIM
UNION ALL SELECT 'H_COTACAO', COUNT(*) FROM H_COTACAO;

PROMPT ============================================================
PROMPT Teste concluido. Consulte NUPPA_AUDIT.AUDITORIA com o
PROMPT script 07.Consulta_Auditoria_Paulo.sql.
PROMPT ============================================================
