# Dashboard Power BI — Paulo (views materializadas)

Especificação da página autoral da Entrega 05A, no mesmo formato do documento de
referência do projeto-base (`dashboard_powerbi.md`).

Arquivo: `Entrega_05/Painel_NUPPA_Paulo.pbix`
Página: **Dashboard Paulo (Views Materializadas)** — abre ativa.

## Conexão

1. **Obter dados → Banco de dados Oracle**.
2. Servidor: `localhost:1521/XEPDB1`. Modo: **Importar**.
3. Credenciais de banco de dados: usuário `DW_NUPPA`, senha `dwnuppasenha`.
4. Driver: **Oracle Client for Microsoft Tools (OCMT)** 19.32
   (`C:\Program Files\Oracle Client for Microsoft Tools`).
5. No navegador, marque as tabelas `MV_PRECOS_MENSAIS` e `MV_PRECOS_ANUAIS`
   (as cinco `VW_*` também estão no modelo, usadas pelas páginas do grupo).

As tabelas ficam independentes, sem relacionamentos: cada página filtra só a
própria tabela — mesmo critério do projeto-base.

## Modelo

| Tabela | Linhas | Papel |
|---|---:|---|
| `MV_PRECOS_MENSAIS` | 1.263 | uma linha por produto/apresentação × mês |
| `MV_PRECOS_ANUAIS` | 158 | uma linha por produto/apresentação × ano |
| `VW_COTACOES_DETALHADAS` | 4.940 | páginas do grupo |
| `VW_COTACOES_UNIFICADAS` | 4.940 | páginas do grupo |
| `VW_DISPERSAO_PRECOS` | 4.940 | páginas do grupo |
| `VW_PRECOS_MENSAIS` | 1.263 | páginas do grupo |
| `VW_VARIACAO_BOLETINS` | 4.940 | páginas do grupo |

## Página: Dashboard Paulo (Views Materializadas)

Pergunta: **como os preços médios se comportam por mês, por ano e por produto,
usando apenas as views materializadas do DW?**

### Medidas equivalentes (DAX)

```dax
Cotações = SUM(MV_PRECOS_MENSAIS[QTD_COTACOES])
Preço Médio = AVERAGE(MV_PRECOS_MENSAIS[PRECO_MEDIO_MES])
Menor Preço = MIN(MV_PRECOS_MENSAIS[MENOR_PRECO_MES])
Maior Preço = MAX(MV_PRECOS_MENSAIS[MAIOR_PRECO_MES])
```

### Visuais

| Visual | Tabela | Campos |
|---|---|---|
| Cartão — Cotações analisadas | `MV_PRECOS_MENSAIS` | `Sum(QTD_COTACOES)` |
| Cartão — Preço médio (R$) | `MV_PRECOS_MENSAIS` | `Avg(PRECO_MEDIO_MES)` |
| Cartão — Menor preço (R$) | `MV_PRECOS_MENSAIS` | `Min(MENOR_PRECO_MES)` |
| Cartão — Maior preço (R$) | `MV_PRECOS_MENSAIS` | `Max(MAIOR_PRECO_MES)` |
| Linha — Preço médio mensal | `MV_PRECOS_MENSAIS` | Eixo `MES_LEVANTAMENTO`; valor `Avg(PRECO_MEDIO_MES)` |
| Colunas — Preço médio anual | `MV_PRECOS_ANUAIS` | Eixo `ANO`; valor `Avg(PRECO_MEDIO_ANO)` |
| Barras — Produtos com maior preço médio | `MV_PRECOS_MENSAIS` | Eixo `PRD_NOME`; valor `Avg(PRECO_MEDIO_MES)`; ordem decrescente |
| Tabela — Resumo anual | `MV_PRECOS_ANUAIS` | `ANO`, `Sum(QTD_COTACOES)`, `Avg(PRECO_MEDIO_ANO)`, `Min(MENOR_PRECO_ANO)`, `Max(MAIOR_PRECO_ANO)` |

### Ajustes de modelo

- `MES_LEVANTAMENTO`: formato `mmm/yyyy`.
- `QTD_COTACOES`: formato número inteiro.
- Eixo da linha em modo escalar (datas contínuas), como no gráfico mensal do grupo.

## Atualização

As MVs são atualizadas no banco (`DBMS_MVIEW.REFRESH(..., 'C')`) e o Power BI
apenas clica em **Atualizar**. Depois de um refresh, as contagens carregadas são:

| Consulta | Linhas |
|---|---:|
| `MV_PRECOS_ANUAIS` | 158 |
| `MV_PRECOS_MENSAIS` | 1.263 |
| `VW_COTACOES_DETALHADAS` | 4.940 |
| `VW_COTACOES_UNIFICADAS` | 4.940 |
| `VW_DISPERSAO_PRECOS` | 4.940 |
| `VW_PRECOS_MENSAIS` | 1.263 |
| `VW_VARIACAO_BOLETINS` | 4.940 |

## Conferência painel × banco

| Indicador | Painel | SQL |
|---|---:|---:|
| Cotações | 4,94 mil | 4940 |
| Preço médio | 60,50 | 60,5 |
| Menor preço | 1,00 | 1 |
| Maior preço | 724,00 | 724 |

Resumo anual: 2022 = 1.326 / 53,34; 2023 = 273 / 50,05; 2024 = 1.639 / 63,67;
2025 = 1.702 / 65,52; total 4.940.

## Diferenças em relação ao projeto-base

| Item | Projeto-base | Este projeto |
|---|---|---|
| MVs | guardam somas e contagens; médias e % no BI | guardam a média já no grão produto × mês/ano |
| Páginas | 4 páginas, uma por MV | 1 página autoral sobre as 2 MVs + páginas do grupo |
| Histórico | intervalos `[DT_INICIO, DT_FIM)` com `OPERACAO` | snapshots `H_<T>` com `DT_ENTRADA` (aceito nas entregas 2 e 3) |

A média dentro da MV é a média das cotações **daquele produto naquele mês**; a
média entre linhas no BI é, portanto, uma média de médias mensais — coerente com
a pergunta do painel (preço médio por mês/ano), mas diferente do critério de
somar tudo e dividir no BI. Para o volume do NUPPA (1.263 linhas), a diferença
é desprezível.
