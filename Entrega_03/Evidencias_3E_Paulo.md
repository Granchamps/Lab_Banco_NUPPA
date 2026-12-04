# Evidências — Entrega 03, item 3E (teste de auditoria)

**Aluno:** Paulo Gustavo Lisboa da Silva
**Data da execução:** 04/12/2026
**Ambiente:** Oracle Database 21c Express Edition — PDB `XEPDB1`

**Scripts reproduzíveis:**
- `Entrega_03/06.Teste_Auditoria_Paulo.sql` — executar como `NUPPA` / `senhanuppa`
- `Entrega_03/07.Consulta_Auditoria_Paulo.sql` — executar como `NUPPA_AUDIT` / `nuppaauditsenha`

---

## 1. Fluxo testado

1. Um `UPDATE` na tabela `BOLETIM` dispara o trigger de historiamento `TG_HBLT`, que grava o registro antigo em `H_BOLETIM`.
2. Um `DELETE` no registro histórico `H_BOLETIM` dispara o trigger de auditoria `TG_AUD_HBLT`, que grava uma linha por coluna em `NUPPA_AUDIT.AUDITORIA`.
3. O `BOLETIM` é revertido e o histórico de teste é removido, deixando os dados operacionais inalterados.

## 2. Resultado do teste

### 2.1 Registro histórico gerado pelo `UPDATE`

| HBLT_ID | HBLT_NUM | HBLT_ANO | HBLT_DATA_LEV | HBLT_DATA_CAD | HBLT_DT_ENTRADA |
|---:|---:|---:|---|---|---|
| 1 | 1 | 2022 | 23/03/2022 | 22/11/2026 | 04/12/2026 |

### 2.2 Registros de auditoria gerados pelo `DELETE` (evento 4)

| AUD_ID | Evento | Registro | Tabela | Coluna | Valor antigo | Valor novo | Operação | Usuário BD |
|---:|---:|---:|---|---|---|---|---|---|
| 19 | 4 | 1 | H_BOLETIM | HBLT_ID | 1 | — | D | NUPPA |
| 20 | 4 | 1 | H_BOLETIM | HBLT_NUM | 1 | — | D | NUPPA |
| 21 | 4 | 1 | H_BOLETIM | HBLT_ANO | 2022 | — | D | NUPPA |
| 22 | 4 | 1 | H_BOLETIM | HBLT_DATA_LEV | 2022-03-23 00:00:00 | — | D | NUPPA |
| 23 | 4 | 1 | H_BOLETIM | HBLT_DATA_CAD | 2026-11-23 00:00:00 | — | D | NUPPA |
| 24 | 4 | 1 | H_BOLETIM | HBLT_DT_ENTRADA | 2026-12-04 18:02:23 | — | D | NUPPA |

### 2.3 Totais após as execuções de teste

| Indicador | Valor |
|---|---:|
| Linhas em `AUDITORIA` | 24 |
| Eventos distintos (`AUD_EVENTO_ID`) | 4 |
| Primeiro registro | 04/12/2026 17:59:34 |
| Último registro | 04/12/2026 18:02:23 |

## 3. Conclusão

A auditoria registra corretamente:

- a tabela e a coluna alterada;
- o valor antigo e o novo valor;
- o tipo de operação (`U` = update, `D` = delete);
- o usuário de banco responsável (`NUPPA`);
- a data/hora do evento.

Nenhum erro `ORA-` ocorreu durante o teste.
