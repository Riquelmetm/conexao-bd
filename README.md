# Sistema de Voluntariado Comunitário — FBD

Projeto desenvolvido para a disciplina de Fundamentos de Bancos de Dados (UFC), com banco de dados relacional em PostgreSQL e interface em Python utilizando **Panel**, **SQLAlchemy** e **psycopg2**.

## Integrantes e Contribuições Individuais
- **Isabeli:** Voluntários, Instituições e Candidaturas (`CRUD-voluntarios.ipynb`, `CRUD-instituicoes.ipynb`)
- **Emanoel:** Vagas e Inscrições (`CRUD-vagas.ipynb`, `CRUD-inscricoes.ipynb`)
- **Riquelme:** Categorias, Habilidades, Login e Histórico (`CRUD-categorias.ipynb`, `CRUD-habilidades.ipynb`, `CRUD-usuarios.ipynb`)
- **Aplicação Principal Unificada:** `python/app-voluntariado.ipynb`

---

## Pré-requisitos
- Python 3.10 ou superior
- PostgreSQL 14 ou superior

---

## 1. Configuração do Banco de Dados (Base Limpa)
1. Crie um banco de dados vazio no PostgreSQL chamado `voluntariado`.
2. Execute os scripts SQL na ordem abaixo (via `psql` ou pgAdmin):
   - `sql/schema.sql` *(criação das tabelas, chaves e restrições)*
   - `sql/seed.sql` *(povoamento inicial das tabelas)*

---

## 2. Configuração do Ambiente Python
No terminal, a partir da raiz do projeto:

```powershell
cd python
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install panel pandas sqlalchemy psycopg2-binary python-dotenv

Crie um arquivo .env dentro da pasta python/ com as credenciais do seu PostgreSQL:
DB_HOST=localhost
DB_PORT=5432
DB_NAME=voluntariado
DB_USER=postgres
DB_PASS=sua_senha


Com o ambiente virtual ativado e dentro da pasta python/, execute:

panel serve app-voluntariado.ipynb --show

A aplicação será aberta automaticamente no navegador.

Para executar qualquer interface individual separadamente, basta substituir app-voluntariado.ipynb pelo nome do notebook desejado (ex.: panel serve CRUD-categorias.ipynb --show).