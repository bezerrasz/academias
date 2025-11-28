# 💪 MegaFit Control - Sistema de Gestão de Academias

Sistema completo para gerenciamento de rede de academias, incluindo controle de alunos, faturamento, manutenção de equipamentos e geração de treinos.

## 🚀 Tecnologias Utilizadas

- **Frontend:** HTML5, Tailwind CSS, JavaScript (Fetch API).
- **Backend:** Node.js, Express.
- **Banco de Dados:** MySQL.
- **Inteligência Artificial:** Integração pronta para Gemini API (Google).

## 📂 Estrutura do Projeto

- `server.js`: API Backend que conecta ao banco de dados.
- `index.html`: Painel de Dashboard (Frontend).
- `database.sql`: Script de criação do banco de dados.

## ⚙️ Como Rodar o Projeto

### Pré-requisitos
- Node.js instalado.
- MySQL instalado e rodando.

### Passo a Passo

1. **Banco de Dados:**
   - Execute o script SQL no seu MySQL para criar o banco `rede_academias`.

2. **Backend:**
   - Abra o terminal na pasta do projeto.
   - Instale as dependências:
     ```bash
     npm install
     ```
   - Inicie o servidor:
     ```bash
     node server.js
     ```

3. **Frontend:**
   - Abra o arquivo `index.html` (ou `painel_megafit.html`) no seu navegador.

---
Desenvolvido por Daniel Bezerra Freire