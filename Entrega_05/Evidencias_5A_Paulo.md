# Evidências — Entrega 05A (Power BI + conexão Oracle)

**Aluno:** Paulo Gustavo Lisboa da Silva
**Data da execução:** 04/12/2026
**Ambiente:** Windows 11 · Power BI Desktop 2.159/2.160 · Oracle Database 21c XE (PDB `XEPDB1`)

---

## 1. Instalação do Oracle Client for Microsoft Tools (OCMT)

O conector Oracle do Power BI exige o **Oracle Client for Microsoft Tools (OCMT)**.
Instalado com sucesso:

| Item | Valor |
|---|---|
| Produto | Oracle Client for Microsoft Tools (64bit) |
| Versão | 19.32 |
| Pasta | `C:\Program Files\Oracle Client for Microsoft Tools` |
| Registro | `HKLM\SOFTWARE\Oracle\KEY_OracleClientForMicrosoftTools` |
| ODP.NET | `Oracle.ManagedDataAccess` presente no GAC |

> Durante a instalação, o assistente apresentou o erro `1152: Error extracting Setup.INI to the temporary location`.
> A causa era o diretório temporário do usuário; a instalação foi refeita apontando `TEMP`/`TMP` para
> `C:\Temp\ocmt` e concluída sem erros.

## 2. Configuração da fonte de dados no Power BI

Arquivo: `Entrega_05/Painel_NUPPA.pbix`

| Configuração | Valor |
|---|---|
| Fonte | `localhost:1521/xepdb1` |
| Tipo de credencial | Banco de dados (Oracle) |
| Usuário | `DW_NUPPA` |
| Nível de privacidade | Nenhum |

Caminho no Power BI: **Arquivo → Opções e configurações → Configurações da fonte de dados →
`localhost:1521/xepdb1` → Editar permissões → Banco de dados**.

> As credenciais ficam armazenadas no perfil do usuário do Windows. Em outra máquina, é preciso
> repetir esse passo (a senha não é gravada dentro do `.pbix`).

## 3. Teste de atualização (Refresh)

Após configurar as credenciais, o botão **Atualizar** foi executado e todas as consultas
concluíram com sucesso:

| Consulta | Resultado |
|---|---:|
| `MV_PRECOS_ANUAIS` | 158 linhas carregadas |
| `MV_PRECOS_MENSAIS` | 1.263 linhas carregadas |
| `VW_COTACOES_DETALHADAS` | 4.940 linhas carregadas |
| `VW_COTACOES_UNIFICADAS` | 4.940 linhas carregadas |
| `VW_DISPERSAO_PRECOS` | 4.940 linhas carregadas |
| `VW_PRECOS_MENSAIS` | 1.263 linhas carregadas |
| `VW_VARIACAO_BOLETINS` | 4.940 linhas carregadas |

As contagens coincidem exatamente com as validadas no banco (Entrega 04), confirmando que o
Power BI lê os objetos do esquema `DW_NUPPA` em `XEPDB1`.

## 4. Resultado

- OCMT instalado e reconhecido pelo Power BI.
- Conexão Oracle autenticada com `DW_NUPPA`.
- Atualização completa sem erros (`ORA-`), com os 7 objetos carregados.
- Dashboard renderizado normalmente após o refresh (Boletins = 127, maior preço R$ 250,00,
  menor preço R$ 35,00).

**Observação:** antes da configuração, a atualização falhava com
`ORA-01017: senha/nome do usuário inválido; log-on negado`, pois a fonte estava usando
credenciais do Windows. O erro foi corrigido ao selecionar **Banco de dados** e informar
`DW_NUPPA` / senha.
