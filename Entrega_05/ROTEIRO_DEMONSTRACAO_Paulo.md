# Roteiro de demonstração — Trabalho NUPPA

**Aluno:** Paulo Gustavo Lisboa da Silva
**Tempo estimado:** 6 a 8 minutos
**Pré-requisito:** Oracle XE no ar e SQL Developer aberto

---

## 0. Antes de começar (1 min)

1. Confirme os serviços do Oracle:
   - `Win + R` → `services.msc`
   - `OracleServiceXE` e `OracleOraDB21Home1TNSListener` devem estar **Running**.
2. No SQL Developer, tenha as conexões prontas:

| Conexão | Usuário | Senha |
|---|---|---|
| `NUPPA` | `NUPPA` | `senhanuppa` |
| `NUPPA_AUDIT` | `NUPPA_AUDIT` | `nuppaauditsenha` |
| `DW_NUPPA` | `DW_NUPPA` | `dwnuppasenha` |

Host `localhost`, porta `1521`, **Nome do Serviço** `XEPDB1`.

---

## 1. Entrega 01 — Banco relacional (1 min)

**Conexão:** `NUPPA`

```sql
SELECT 'BOLETIM' AS TABELA, COUNT(*) AS QTD FROM BOLETIM
UNION ALL SELECT 'COTACAO', COUNT(*) FROM COTACAO
UNION ALL SELECT 'PRODUTO', COUNT(*) FROM PRODUTO
UNION ALL SELECT 'PRODUTO_APRESENTACAO', COUNT(*) FROM PRODUTO_APRESENTACAO
UNION ALL SELECT 'CATEGORIA', COUNT(*) FROM CATEGORIA
UNION ALL SELECT 'GRUPO_ALIMENTAR', COUNT(*) FROM GRUPO_ALIMENTAR;
```

**Fale:** “O banco tem 128 boletins, 4.940 cotações, 40 produtos e 40 apresentações. As sequences e triggers geram as chaves automaticamente.”

Mostre também uma consulta estratégica:

```sql
SELECT p.prd_nome, b.blt_data_lev, co.cot_prc_med
FROM cotacao co
JOIN boletim b ON b.blt_id = co.cot_blt_id
JOIN produto_apresentacao pa ON pa.pap_id = co.cot_pap_id
JOIN produto p ON p.prd_id = pa.pap_prd_id
WHERE p.prd_nome = 'Alface'
ORDER BY b.blt_data_lev DESC
FETCH FIRST 5 ROWS ONLY;
```

---

## 2. Entrega 02 — Historiamento (1 min)

**Conexão:** `NUPPA`

```sql
UPDATE BOLETIM SET BLT_DATA_CAD = BLT_DATA_CAD + 1 WHERE BLT_ID = 1;
COMMIT;

SELECT HBLT_ID, HBLT_NUM, HBLT_ANO, HBLT_DATA_LEV, HBLT_DATA_CAD, HBLT_DT_ENTRADA
FROM H_BOLETIM
WHERE HBLT_ID = 1;
```

**Fale:** “Antes de alterar o boletim, o trigger `TG_HBLT` copiou o registro antigo para `H_BOLETIM`, preservando o histórico.”

Depois reverta:

```sql
UPDATE BOLETIM SET BLT_DATA_CAD = BLT_DATA_CAD - 1 WHERE BLT_ID = 1;
COMMIT;
DELETE FROM H_BOLETIM WHERE HBLT_ID = 1;
COMMIT;
```

---

## 3. Entrega 03 — Auditoria / item 3E (1,5 min)

**Conexão:** `NUPPA`

```sql
UPDATE BOLETIM SET BLT_DATA_CAD = BLT_DATA_CAD + 1 WHERE BLT_ID = 1;
COMMIT;

DELETE FROM H_BOLETIM WHERE HBLT_ID = 1;
COMMIT;

UPDATE BOLETIM SET BLT_DATA_CAD = BLT_DATA_CAD - 1 WHERE BLT_ID = 1;
COMMIT;
DELETE FROM H_BOLETIM WHERE HBLT_ID = 1;
COMMIT;
```

**Conexão:** `NUPPA_AUDIT`

```sql
SELECT COUNT(*) AS QTD_AUDITORIA,
       COUNT(DISTINCT AUD_EVENTO_ID) AS EVENTOS
FROM AUDITORIA;

SELECT AUD_ID, AUD_EVENTO_ID, AUD_REGISTRO_ID, AUD_TABELA, AUD_COLUNA,
       AUD_VALOR_ANTIGO, AUD_VALOR_NOVO, AUD_TP_OPERACAO, AUD_BD_USER
FROM AUDITORIA
ORDER BY AUD_ID DESC
FETCH FIRST 12 ROWS ONLY;
```

**Fale:** “Cada exclusão no histórico gerou uma linha por coluna, com valor antigo, operação `D`, usuário `NUPPA` e data/hora. É o item 3E funcionando.”

---

## 4. Entrega 04 — Data Warehouse (2 min)

**Conexão:** `DW_NUPPA`

```sql
SELECT 'VW_COTACOES_UNIFICADAS' AS OBJETO, COUNT(*) AS QTD FROM VW_COTACOES_UNIFICADAS
UNION ALL SELECT 'VW_COTACOES_DETALHADAS', COUNT(*) FROM VW_COTACOES_DETALHADAS
UNION ALL SELECT 'VW_PRECOS_MENSAIS', COUNT(*) FROM VW_PRECOS_MENSAIS
UNION ALL SELECT 'VW_VARIACAO_BOLETINS', COUNT(*) FROM VW_VARIACAO_BOLETINS
UNION ALL SELECT 'VW_DISPERSAO_PRECOS', COUNT(*) FROM VW_DISPERSAO_PRECOS
UNION ALL SELECT 'MV_PRECOS_MENSAIS', COUNT(*) FROM MV_PRECOS_MENSAIS
UNION ALL SELECT 'MV_PRECOS_ANUAIS', COUNT(*) FROM MV_PRECOS_ANUAIS;
```

**Fale:** “São 5 views dinâmicas e 2 views materializadas. As MVs estão `FRESH` e são atualizadas com `DBMS_MVIEW.REFRESH`.”

Mostre uma consulta analítica:

```sql
SELECT BLT_ANO, COUNT(DISTINCT COT_BLT_ID) AS BOLETINS,
       COUNT(*) AS COTACOES,
       COUNT(COT_PRC_MED) AS COTACOES_COM_PRECO_MEDIO
FROM VW_COTACOES_DETALHADAS
GROUP BY BLT_ANO
ORDER BY BLT_ANO;
```

E a variação de preços:

```sql
SELECT BLT_DATA_LEV, PRD_NOME, PRD_VAR,
       COT_PRC_MED, PRECO_ANTERIOR, VARIACAO_PERCENTUAL
FROM VW_VARIACAO_BOLETINS
WHERE VARIACAO_PERCENTUAL IS NOT NULL
ORDER BY BLT_DATA_LEV DESC, ABS(VARIACAO_PERCENTUAL) DESC
FETCH FIRST 10 ROWS ONLY;
```

**Fale:** “Aqui aparecem as maiores altas entre boletins — por exemplo, Couve Manteiga com +58,8%.”

---

## 5. Entrega 05 — Power BI (1,5 min)

1. Abra `Entrega_05/Painel_NUPPA_Paulo.pbix` (a página **Dashboard Paulo (Views Materializadas)** já abre ativa).
2. Mostre a página **Panorama Geral**:
   - filtros de produto, grupo, categoria e forma de venda;
   - cards de boletins, maior e menor preço;
   - gráfico de evolução mensal e média por ano.
3. Navegue para as outras páginas do relatório.
4. Se quiser, mostre a lista de campos do modelo (`MV_PRECOS_MENSAIS`, `VW_COTACOES_DETALHADAS`, etc.).

**Fale:** “O painel consome as views e materializadas da Entrega 4 e permite analisar evolução, variação e dispersão de preços.”

---

## 6. Fechamento (30 s)

- **Entrega 01:** modelo relacional, sequences, triggers e carga.
- **Entrega 02:** tabelas históricas e triggers de historiamento.
- **Entrega 03:** auditoria com valores antigos/novos, operação e usuário.
- **Entrega 04:** views dinâmicas, materializadas e consultas analíticas.
- **Entrega 05:** dashboard no Power BI.

**Evidências no repositório:**
- `Entrega_03/Evidencias_3E_Paulo.md`
- `Entrega_04/Evidencias_Entrega04_Paulo.md`

---

## Plano B (se algo falhar na hora)

1. Se o Oracle não subir: abra `services.msc` e inicie `OracleServiceXE` e `OracleOraDB21Home1TNSListener`.
2. Se o SQL Developer não conectar: confirme **Nome do Serviço** `XEPDB1` (não SID `XE`).
3. Se o Power BI pedir credenciais: use `DW_NUPPA` / `dwnuppasenha` (já configurado no seu perfil). Se preferir, cancele — o modelo já tem os dados importados e o painel abre mesmo sem conexão.
4. Se uma consulta falhar: mostre os arquivos de evidência com os resultados já capturados.
