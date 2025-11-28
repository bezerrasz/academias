// 1. Importar os pacotes
const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');

// 2. Configurar o App Express
const app = express();
app.use(cors());
app.use(express.json());

// Middleware para ignorar requisições de favicon.ico
app.use((req, res, next) => {
    if (req.originalUrl && req.originalUrl.includes('favicon.ico')) {
        return res.status(204).send();
    }
    next();
});

// 3. Configurar a Conexão com o Banco de Dados MySQL
const db = mysql.createPool({
    host: 'localhost',
    user: 'root',
    password: 'root', // <-- LEMBRE-SE DE COLOCAR SUA SENHA AQUI
    database: 'rede_academias',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
}).promise();

// --- FUNÇÃO DE MIDDLEWARE PARA TRATAMENTO DE ERROS ---
const asyncHandler = fn => (req, res, next) => {
    Promise.resolve(fn(req, res, next)).catch(next);
};

// --- ROTAS DE CRUD ---

// Adicionando as novas entidades à lista de permissão
const allowedEntities = ['alunos', 'filiais', 'equipamentos', 'planos', 'filial_equipamentos', 'exercicios', 'rotinas', 'treinos', 'acessos'];

// GET (Listar todos com suporte a filtros avançados)
app.get('/api/:entity', asyncHandler(async (req, res) => {
    const { entity } = req.params;
    if (!allowedEntities.includes(entity)) {
        return res.status(400).json({ error: 'Entidade inválida' });
    }

    let query = `SELECT * FROM ${entity}`;
    const queryParams = [];
    const whereClauses = [];

    for (const key in req.query) {
        if (Object.prototype.hasOwnProperty.call(req.query, key)) {
            const value = req.query[key];
            if (value) {
                if (key.endsWith('_like')) {
                    const actualKey = key.replace('_like', '');
                    whereClauses.push(`${actualKey} LIKE ?`);
                    queryParams.push(`%${value}%`);
                } else {
                    whereClauses.push(`${key} = ?`);
                    queryParams.push(value);
                }
            }
        }
    }

    if (whereClauses.length > 0) {
        query += ` WHERE ${whereClauses.join(' AND ')}`;
    }
    
    // Adicionando ordenação padrão para algumas tabelas
    if (entity === 'acessos') {
        query += ' ORDER BY data_hora_entrada DESC';
    }


    const [rows] = await db.query(query, queryParams);
    res.status(200).json(rows);
}));


// GET (Obter um por ID)
app.get('/api/:entity/:id', asyncHandler(async (req, res) => {
    const { entity, id } = req.params;
    if (!allowedEntities.includes(entity)) { return res.status(400).json({ error: 'Entidade inválida' }); }
    const [rows] = await db.query(`SELECT * FROM ${entity} WHERE id = ?`, [id]);
    if (rows.length === 0) { return res.status(404).json({ error: 'Item não encontrado' }); }
    res.status(200).json(rows[0]);
}));

// POST (Criar novo)
app.post('/api/:entity', asyncHandler(async (req, res) => {
    const { entity } = req.params;
    if (!allowedEntities.includes(entity)) { return res.status(400).json({ error: 'Entidade inválida' }); }
    
    // Tratamento especial para data_matricula de alunos
    if (entity === 'alunos' && !req.body.data_matricula) {
        req.body.data_matricula = new Date().toISOString().split('T')[0];
    }

    const columns = Object.keys(req.body);
    const values = Object.values(req.body);
    const placeholders = columns.map(() => '?').join(', ');
    const query = `INSERT INTO ${entity} (${columns.join(', ')}) VALUES (${placeholders})`;
    const [result] = await db.query(query, values);
    res.status(201).json({ id: result.insertId, ...req.body });
}));

// PUT (Atualizar por ID)
app.put('/api/:entity/:id', asyncHandler(async (req, res) => {
    const { entity, id } = req.params;
    if (!allowedEntities.includes(entity)) { return res.status(400).json({ error: 'Entidade inválida' }); }
    const columns = Object.keys(req.body);
    const values = Object.values(req.body);
    const setClause = columns.map(col => `${col} = ?`).join(', ');
    const query = `UPDATE ${entity} SET ${setClause} WHERE id = ?`;
    await db.query(query, [...values, id]);
    res.status(200).json({ id: parseInt(id), ...req.body });
}));

// DELETE (Excluir por ID)
app.delete('/api/:entity/:id', asyncHandler(async (req, res) => {
    const { entity, id } = req.params;
    if (!allowedEntities.includes(entity)) { return res.status(400).json({ error: 'Entidade inválida' }); }
    await db.query(`DELETE FROM ${entity} WHERE id = ?`, [id]);
    res.status(204).send();
}));

// Middleware para tratamento de erros global
app.use((err, req, res, next) => {
    console.error("---------------------------------------");
    console.error("ERRO DETALHADO NO SERVIDOR:", err.stack);
    console.error("---------------------------------------");
    res.status(500).json({ error: 'Ocorreu um erro inesperado no servidor!', details: err.message });
});

// 4. Iniciar o Servidor
const PORT = 3001;
app.listen(PORT, () => {
    console.log(`🚀 Servidor com escopo completo rodando na porta ${PORT}`);
    console.log("Aguardando conexões...");
});
