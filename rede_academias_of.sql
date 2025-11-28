-- -----------------------------------------------------
-- Schema rede_academias
-- -----------------------------------------------------
DROP DATABASE IF EXISTS `rede_academias`;
CREATE DATABASE IF NOT EXISTS `rede_academias` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `rede_academias`;

-- Tabela da Rede de Academias (Matriz)
CREATE TABLE `academias` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `nome` VARCHAR(255) NOT NULL,
  `cnpj` VARCHAR(18) NOT NULL UNIQUE,
  `telefone` VARCHAR(20)
);

-- Tabela de Filiais
CREATE TABLE `filiais` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `academia_id` INT NOT NULL,
  `nome` VARCHAR(255) NOT NULL,
  `endereco` VARCHAR(255) NOT NULL,
  `data_inauguracao` DATE,
  FOREIGN KEY (`academia_id`) REFERENCES `academias`(`id`)
);

-- Tabela de Equipamentos (Catálogo)
CREATE TABLE `equipamentos` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `nome` VARCHAR(255) NOT NULL UNIQUE,
  `tipo` VARCHAR(50) COMMENT 'Ex: Cardiovascular, Musculação, Peso Livre',
  `marca` VARCHAR(100)
);

-- Tabela Associativa para Equipamentos nas Filiais (N:N)
CREATE TABLE `filial_equipamentos` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `filial_id` INT NOT NULL,
  `equipamento_id` INT NOT NULL,
  `quantidade` INT NOT NULL CHECK (`quantidade` > 0),
  `estado` VARCHAR(50) DEFAULT 'Novo' COMMENT 'Ex: Novo, Em Manutenção, Quebrado',
  `data_aquisicao` DATE,
  FOREIGN KEY (`filial_id`) REFERENCES `filiais`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`equipamento_id`) REFERENCES `equipamentos`(`id`) ON DELETE CASCADE
);

-- Tabela de Planos
CREATE TABLE `planos` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `nome` VARCHAR(100) NOT NULL UNIQUE,
  `valor` DECIMAL(10, 2) NOT NULL CHECK (`valor` >= 0),
  `duracao_meses` INT NOT NULL CHECK (`duracao_meses` > 0),
  `descricao` TEXT
);

-- Tabela de Alunos
CREATE TABLE `alunos` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `nome` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL UNIQUE,
  `cpf` VARCHAR(14) NOT NULL UNIQUE,
  `data_nascimento` DATE NOT NULL,
  `filial_id` INT NOT NULL,
  `plano_id` INT NOT NULL,
  `data_matricula` DATE NOT NULL,
  `status_pagamento` VARCHAR(20) DEFAULT 'Em dia' COMMENT 'Ex: Em dia, Atrasado, Inativo',
  FOREIGN KEY (`filial_id`) REFERENCES `filiais`(`id`),
  FOREIGN KEY (`plano_id`) REFERENCES `planos`(`id`)
);

-- Tabela para log de auditoria de alteração de plano
CREATE TABLE `auditoria_planos_alunos` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `aluno_id` INT,
    `plano_antigo_id` INT,
    `plano_novo_id` INT,
    `data_alteracao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `usuario_modificador` VARCHAR(255)
);

-- Tabela de Avaliações Físicas (1:N com Alunos)
CREATE TABLE `avaliacoes_fisicas` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `aluno_id` INT NOT NULL,
  `peso_kg` DECIMAL(5, 2) CHECK (`peso_kg` > 0),
  `altura_cm` INT CHECK (`altura_cm` > 0),
  `percentual_gordura` DECIMAL(4, 2) CHECK (`percentual_gordura` > 0),
  `massa_muscular_kg` DECIMAL(5, 2) CHECK (`massa_muscular_kg` > 0),
  `imc` DECIMAL(4, 2), -- Será calculado por um trigger
  `data_avaliacao` DATE NOT NULL,
  FOREIGN KEY (`aluno_id`) REFERENCES `alunos`(`id`) ON DELETE CASCADE
);

-- Tabela de Controle de Acessos
CREATE TABLE `acessos` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `aluno_id` INT NOT NULL,
  `filial_id` INT NOT NULL,
  `data_hora_entrada` DATETIME NOT NULL,
  `data_hora_saida` DATETIME,
  FOREIGN KEY (`aluno_id`) REFERENCES `alunos`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`filial_id`) REFERENCES `filiais`(`id`)
);

-- Tabela de Rotinas de Treino
CREATE TABLE `rotinas` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `aluno_id` INT NOT NULL,
  `nome` VARCHAR(255) NOT NULL,
  `descricao` TEXT,
  `data_inicio` DATE NOT NULL,
  `ativa` BOOLEAN DEFAULT TRUE,
  FOREIGN KEY (`aluno_id`) REFERENCES `alunos`(`id`) ON DELETE CASCADE
);

-- Tabela de Treinos (dias da rotina, ex: Treino A, B, C)
CREATE TABLE `treinos` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `rotina_id` INT NOT NULL,
  `nome` VARCHAR(255) NOT NULL COMMENT 'Ex: A - Peito, Tríceps e Ombro',
  `tipo` VARCHAR(50) COMMENT 'Ex: Superior, Inferior, Cardio',
  FOREIGN KEY (`rotina_id`) REFERENCES `rotinas`(`id`) ON DELETE CASCADE
);

-- Tabela de Exercícios (Catálogo)
CREATE TABLE `exercicios` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `nome` VARCHAR(255) NOT NULL UNIQUE,
  `grupo_muscular` VARCHAR(100) NOT NULL
);

-- Tabela Associativa para Exercícios nos Treinos (N:N)
CREATE TABLE `exercicio_treino` (
  `id` INT PRIMARY KEY AUTO_INCREMENT,
  `exercicio_id` INT NOT NULL,
  `treino_id` INT NOT NULL,
  `series` INT CHECK (`series` > 0),
  `repeticoes` VARCHAR(20) COMMENT 'Ex: 8-12, 15, até a falha',
  `carga_kg` DECIMAL(6, 2),
  `observacao` TEXT,
  FOREIGN KEY (`exercicio_id`) REFERENCES `exercicios`(`id`),
  FOREIGN KEY (`treino_id`) REFERENCES `treinos`(`id`) ON DELETE CASCADE
);

-- -----------------------------------------------------
-- Etapa 2: Inserção de Dados (População Ampliada)
-- -----------------------------------------------------

-- Academias
INSERT INTO `academias` (`nome`, `cnpj`, `telefone`) VALUES ('MegaFit', '12.345.678/0001-99', '(49) 3566-1234');

-- Filiais 
INSERT INTO `filiais` (`academia_id`, `nome`, `endereco`, `data_inauguracao`) VALUES
(1, 'MegaFit Centro', 'Rua Principal, 123, Centro, Cidade A', '2020-01-15'),
(1, 'MegaFit Bairro Sul', 'Avenida das Flores, 456, Bairro Sul, Cidade A', '2022-03-20'),
(1, 'MegaFit Praia', 'Avenida Beira Mar, 789, Praia, Cidade B', '2023-11-01'),
(1, 'MegaFit Bairro Norte', 'Rua das Palmeiras, 321, Bairro Norte, Cidade A', '2021-06-10'),
(1, 'MegaFit Shopping Center', 'Av. Comercial, 1000, Loja 3, Centro, Cidade B', '2022-09-01'),
(1, 'MegaFit Bela Vista', 'Alameda dos Bosques, 50, Bela Vista, Cidade C', '2023-02-18'),
(1, 'MegaFit Universitário', 'Rua do Saber, 987, Campus, Cidade C', '2023-08-05'),
(1, 'MegaFit Industrial', 'Av. das Indústrias, 741, Distrito Industrial, Cidade D', '2020-10-30'),
(1, 'MegaFit Aeroporto', 'Rodovia de Acesso, Km 2, Aeroporto, Cidade D', '2024-01-20'),
(1, 'MegaFit Zona Oeste', 'Estrada Velha, 258, Zona Oeste, Cidade A', '2024-03-15');

-- Equipamentos (Catálogo com mais itens)
INSERT INTO `equipamentos` (`nome`, `tipo`, `marca`) VALUES
('Esteira RX-500', 'Cardiovascular', 'Athletic'), ('Bicicleta Ergométrica V2', 'Cardiovascular', 'Movement'),
('Supino Reto Articulado', 'Musculação', 'Technogym'), ('Leg Press 45º', 'Musculação', 'Technogym'),
('Crossover Profissional', 'Musculação', 'Life Fitness'), ('Halter Sextavado 10kg', 'Peso Livre', 'MegaFit'),
('Halter Sextavado 12kg', 'Peso Livre', 'MegaFit'), ('Halter Sextavado 14kg', 'Peso Livre', 'MegaFit'),
('Halter Sextavado 16kg', 'Peso Livre', 'MegaFit'), ('Halter Sextavado 18kg', 'Peso Livre', 'MegaFit'),
('Halter Sextavado 20kg', 'Peso Livre', 'MegaFit'), ('Barra Olímpica 20kg', 'Peso Livre', 'MegaFit'),
('Elíptico E-300', 'Cardiovascular', 'Movement'), ('Cadeira Abdutora', 'Musculação', 'Technogym'),
('Puxador Costas', 'Musculação', 'Life Fitness'), ('Anilha Emborrachada 10kg', 'Peso Livre', 'MegaFit');

-- Filial Equipamentos (distribuindo para as novas filiais)
INSERT INTO `filial_equipamentos` (`filial_id`, `equipamento_id`, `quantidade`, `estado`, `data_aquisicao`) VALUES
(1, 1, 10, 'Em Manutenção', '2020-01-10'), (1, 2, 8, 'Novo', '2020-01-10'),
(1, 3, 4, 'Em Manutenção', '2020-01-10'), (1, 4, 3, 'Novo', '2021-05-22'),
(2, 1, 12, 'Novo', '2022-03-15'), (2, 2, 10, 'Novo', '2022-03-15'),
(2, 5, 2, 'Novo', '2022-03-15'), (2, 6, 20, 'Novo', '2022-03-15'),
(3, 1, 15, 'Novo', '2023-10-20'), (3, 2, 15, 'Novo', '2023-10-20'),
(3, 3, 5, 'Novo', '2023-10-20'), (3, 4, 5, 'Novo', '2023-10-20'),
(4, 1, 8, 'Novo', '2021-06-01'), (4, 15, 2, 'Novo', '2021-06-01'),
(5, 1, 20, 'Novo', '2022-08-25'), (5, 13, 10, 'Novo', '2022-08-25'),
(6, 4, 6, 'Novo', '2023-02-10'), (6, 14, 4, 'Novo', '2023-02-10'),
(7, 1, 10, 'Em Manutenção', '2023-07-30'), (7, 2, 10, 'Novo', '2023-07-30'),
(8, 3, 8, 'Em Manutenção', '2020-10-20'), (9, 13, 15, 'Novo', '2024-01-15'),
(10, 5, 3, 'Novo', '2024-03-10'), (10, 6, 25, 'Novo', '2024-03-10');

-- Planos
INSERT INTO `planos` (`nome`, `valor`, `duracao_meses`, `descricao`) VALUES
('Plano Mensal', 129.90, 1, 'Acesso a uma filial, musculação e cardio.'),
('Plano Semestral', 109.90, 6, 'Acesso a uma filial, musculação e cardio com desconto.'),
('Plano Anual Premium', 99.90, 12, 'Acesso a todas as filiais, musculação, cardio e 1 avaliação física gratuita por semestre.'),
('Plano Família', 249.90, 12, 'Acesso para até 3 membros da família em todas as filiais.');

-- Alunos (mais de 20 alunos, distribuídos nas 10 filiais)
INSERT INTO `alunos` (`nome`, `email`, `cpf`, `data_nascimento`, `filial_id`, `plano_id`, `data_matricula`, `status_pagamento`) VALUES
('Carlos Silva', 'carlos.silva@email.com', '111.222.333-44', '1990-05-15', 1, 3, '2023-01-20', 'Em dia'),
('Ana Paula Souza', 'ana.souza@email.com', '222.333.444-55', '1995-11-22', 1, 1, '2024-02-10', 'Em dia'),
('Pedro Oliveira', 'pedro.oliveira@email.com', '333.444.555-66', '1988-07-30', 2, 2, '2023-09-01', 'Atrasado'),
('Mariana Costa', 'mariana.costa@email.com', '444.555.666-77', '2001-02-12', 2, 3, '2023-01-15', 'Em dia'),
('Lucas Martins', 'lucas.martins@email.com', '555.666.777-88', '1998-09-05', 1, 2, '2023-10-18', 'Em dia'),
('Juliana Alves', 'juliana.alves@email.com', '666.777.888-99', '1992-03-25', 2, 1, '2024-01-05', 'Em dia'),
('Fernando Pereira', 'fernando.pereira@email.com', '777.888.999-00', '1985-12-10', 1, 3, '2022-11-30', 'Em dia'),
('Beatriz Lima', 'beatriz.lima@email.com', '888.999.000-11', '2003-06-08', 2, 3, '2023-05-20', 'Em dia'),
('Rafael Gomes', 'rafael.gomes@email.com', '999.000.111-22', '1996-04-18', 3, 1, '2023-11-10', 'Em dia'),
('Sofia Ferreira', 'sofia.ferreira@email.com', '000.111.222-33', '1999-08-01', 3, 2, '2023-12-01', 'Em dia'),
('Roberto Andrade', 'roberto.a@email.com', '123.111.222-33', '1991-01-20', 4, 1, '2023-07-01', 'Em dia'),
('Larissa Mendes', 'lari.mendes@email.com', '456.222.333-44', '1997-04-14', 4, 2, '2023-07-15', 'Em dia'),
('Tiago Santos', 'tiago.santos@email.com', '789.333.444-55', '1989-09-09', 5, 3, '2022-10-01', 'Em dia'),
('Camila Ribeiro', 'camila.r@email.com', '101.444.555-66', '2000-12-30', 5, 1, '2024-02-01', 'Atrasado'),
('Gustavo Azevedo', 'gustavo.az@email.com', '212.555.666-77', '1993-06-21', 6, 2, '2023-03-01', 'Em dia'),
('Fernanda Lima', 'fe.lima@email.com', '323.666.777-88', '1994-07-19', 7, 1, '2023-08-10', 'Em dia'),
('Bruno Rocha', 'bruno.rocha@email.com', '434.777.888-99', '1998-02-28', 8, 3, '2021-01-15', 'Em dia'),
('Vanessa Dias', 'vanessa.dias@email.com', '545.888.999-00', '1999-05-18', 9, 2, '2024-02-05', 'Em dia'),
('Igor Ramos', 'igor.ramos@email.com', '656.999.000-11', '1990-11-07', 10, 1, '2024-03-20', 'Em dia'),
('Patricia Neves', 'paty.neves@email.com', '767.000.111-22', '1987-10-15', 6, 3, '2023-04-01', 'Em dia');

-- Avaliações Físicas
INSERT INTO `avaliacoes_fisicas` (`aluno_id`, `peso_kg`, `altura_cm`, `percentual_gordura`, `massa_muscular_kg`, `data_avaliacao`) VALUES
(1, 85.5, 180, 18.5, 65.0, '2023-01-25'), (1, 82.0, 180, 15.0, 67.0, '2023-07-25'),
(2, 65.0, 165, 22.0, 48.0, '2024-02-15'), (3, 95.0, 175, 25.0, 68.0, '2023-09-05'),
(4, 58.0, 170, 19.5, 45.0, '2023-01-20'), (4, 59.5, 170, 18.0, 47.0, '2023-08-20'),
(5, 78.0, 178, 16.0, 62.0, '2023-10-25'), (7, 92.5, 185, 20.0, 70.0, '2022-12-05'),
(9, 75.0, 175, 14.0, 61.0, '2023-11-15'), (10, 68.0, 168, 23.5, 50.0, '2023-12-05'),
(11, 88.0, 182, 19.0, 68.0, '2023-07-10'), (13, 102.0, 190, 22.0, 75.0, '2022-10-10'),
(15, 76.5, 177, 15.5, 61.5, '2023-03-10'), (17, 81.0, 175, 14.0, 66.0, '2021-02-01');

-- Acessos
INSERT INTO `acessos` (`aluno_id`, `filial_id`, `data_hora_entrada`, `data_hora_saida`) VALUES
(1, 1, '2024-03-10 08:00:00', '2024-03-10 09:30:00'), (2, 1, '2024-03-10 18:05:00', '2024-03-10 19:00:00'),
(3, 2, '2024-03-10 07:30:00', '2024-03-10 08:45:00'), (4, 2, '2024-03-11 19:00:00', '2024-03-11 20:30:00'),
(1, 2, '2024-03-11 12:00:00', '2024-03-11 13:00:00'), -- Aluno do plano premium em outra filial
(9, 3, '2024-03-11 20:00:00', '2024-03-11 21:15:00'), (10, 3, '2024-03-12 09:00:00', NULL),
(12, 4, '2024-03-12 10:00:00', '2024-03-12 11:00:00'), (14, 5, '2024-03-12 14:00:00', '2024-03-12 15:30:00'),
(16, 7, '2024-03-12 18:00:00', '2024-03-12 19:10:00'), (18, 8, '2024-03-13 06:30:00', '2024-03-13 07:45:00'),
(20, 6, '2024-03-13 08:15:00', '2024-03-13 09:00:00'), (13, 1, '2024-03-13 13:00:00', NULL); -- Aluno premium em outra filial

-- Exercícios
INSERT INTO `exercicios` (`nome`, `grupo_muscular`) VALUES
('Supino Reto com Barra', 'Peitoral'), ('Crucifixo com Halteres', 'Peitoral'), ('Elevação Lateral', 'Ombros'),
('Desenvolvimento com Halteres', 'Ombros'), ('Tríceps Pulley', 'Tríceps'), ('Rosca Direta', 'Bíceps'),
('Agachamento Livre', 'Pernas'), ('Leg Press 45', 'Pernas'), ('Cadeira Extensora', 'Pernas'),
('Puxada Frontal', 'Costas'), ('Remada Curvada', 'Costas'), ('Abdominal Supra', 'Abdômen'),
('Stiff com Barra', 'Posterior de Coxa'), ('Panturrilha em Pé', 'Panturrilha');

-- Rotinas
INSERT INTO `rotinas` (`aluno_id`, `nome`, `descricao`, `data_inicio`, `ativa`) VALUES
(1, 'Hipertrofia ABC', 'Foco em ganho de massa muscular', '2023-08-01', TRUE),
(2, 'Adaptação Inicial', 'Treino para iniciantes', '2024-02-10', TRUE),
(4, 'Definição Muscular', 'Treino com mais repetições e menos carga', '2023-08-22', TRUE),
(11, 'Força Total', 'Foco em aumento de carga progressiva', '2023-07-15', TRUE),
(13, 'Hipertrofia Avançada', 'Divisão ABCDE para atletas experientes', '2023-01-01', TRUE),
(14, 'Cardio e Resistência', 'Foco em condicionamento e queima de gordura', '2024-02-05', TRUE);


-- Treinos
INSERT INTO `treinos` (`rotina_id`, `nome`, `tipo`) VALUES
(1, 'A - Peito, Ombro e Tríceps', 'Superior'), (1, 'B - Costas e Bíceps', 'Superior'), (1, 'C - Pernas e Abdômen', 'Inferior'),
(2, 'Full Body', 'Geral'),
(3, 'A - Superior', 'Superior'), (3, 'B - Inferior', 'Inferior'),
(4, 'A - Peito e Tríceps', 'Superior'), (4, 'B - Costas e Bíceps', 'Superior'), (4, 'C - Pernas e Ombros', 'Misto'),
(5, 'A - Peito', 'Peitoral'), (5, 'B - Costas', 'Costas'), (5, 'C - Pernas', 'Pernas'), (5, 'D - Ombros', 'Ombros'), (5, 'E - Braços', 'Braços'),
(6, 'Cardio A', 'Cardiovascular'), (6, 'Cardio B', 'Cardiovascular');

-- Exercicio_Treino
INSERT INTO `exercicio_treino` (`exercicio_id`, `treino_id`, `series`, `repeticoes`, `carga_kg`, `observacao`) VALUES
(1, 1, 4, '8-10', 80.0, 'Descer a barra até o peito'), (3, 1, 3, '12', 12.0, NULL), (5, 1, 3, '10', 25.0, NULL),
(10, 2, 4, '8-10', 70.0, NULL), (6, 2, 3, '10', 14.0, NULL),
(7, 3, 4, '8-10', 100.0, 'Manter a postura correta'), (8, 3, 3, '12', 180.0, NULL), (12, 3, 4, '20', 0, NULL),
(1, 4, 3, '15', 40.0, 'Fase de adaptação'), (7, 4, 3, '15', 60.0, 'Fase de adaptação'),
(1, 7, 5, '6-8', 90.0, 'Foco em força'), (5, 7, 4, '8', 35.0, 'Carga máxima'),
(10, 8, 5, '6-8', 85.0, 'Pegada pronada'), (11, 8, 4, '8', 100.0, NULL);


-- -----------------------------------------------------
-- Etapa 3: Consultas (SELECTs) 
-- -----------------------------------------------------

-- 1. Listar todos os alunos, seus planos e a filial onde estão matriculados, ordenado por nome do aluno.
SELECT
    a.nome AS `Nome do Aluno`,
    a.email AS `E-mail`,
    p.nome AS `Plano Contratado`,
    f.nome AS `Filial`
FROM alunos a
JOIN planos p ON a.plano_id = p.id
JOIN filiais f ON a.filial_id = f.id
ORDER BY `Nome do Aluno`;

-- 2. Mostrar o faturamento total por plano.
SELECT
    p.nome AS `Plano`,
    COUNT(a.id) AS `Total de Alunos`,
    SUM(p.valor) AS `Faturamento Mensal Estimado`
FROM planos p
JOIN alunos a ON p.id = a.plano_id
GROUP BY p.nome
ORDER BY `Faturamento Mensal Estimado` DESC;

-- 3. Listar todos os equipamentos da "MegaFit Centro" que estão em manutenção.
SELECT
    e.nome AS `Equipamento`,
    e.tipo AS `Tipo`,
    e.marca AS `Marca`,
    fe.quantidade AS `Quantidade`,
    fe.estado AS `Estado`
FROM filial_equipamentos fe
JOIN equipamentos e ON fe.equipamento_id = e.id
JOIN filiais f ON fe.filial_id = f.id
WHERE f.nome = 'MegaFit Centro' AND fe.estado = 'Em Manutenção';

-- 4. Exibir o treino completo do aluno 'Carlos Silva'.
SELECT
    r.nome AS `Rotina`,
    t.nome AS `Treino do Dia`,
    e.nome AS `Exercício`,
    e.grupo_muscular AS `Grupo Muscular`,
    et.series AS `Séries`,
    et.repeticoes AS `Repetições`,
    et.carga_kg AS `Carga (kg)`
FROM alunos a
JOIN rotinas r ON a.id = r.aluno_id
JOIN treinos t ON r.id = t.rotina_id
JOIN exercicio_treino et ON t.id = et.treino_id
JOIN exercicios e ON et.exercicio_id = e.id
WHERE a.nome = 'Carlos Silva' AND r.ativa = TRUE;

-- -----------------------------------------------------
-- Etapa 4: Procedures
-- -----------------------------------------------------

DELIMITER $$

-- 1. Procedure para matricular um novo aluno.
CREATE PROCEDURE `MatricularNovoAluno`(
    IN p_nome VARCHAR(255),
    IN p_email VARCHAR(255),
    IN p_cpf VARCHAR(14),
    IN p_data_nascimento DATE,
    IN p_filial_id INT,
    IN p_plano_id INT
)
BEGIN
    DECLARE email_existe INT;
    SELECT COUNT(*) INTO email_existe FROM alunos WHERE email = p_email;

    IF email_existe > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erro: O e-mail informado já está cadastrado.';
    ELSE
        INSERT INTO alunos (nome, email, cpf, data_nascimento, filial_id, plano_id, data_matricula)
        VALUES (p_nome, p_email, p_cpf, p_data_nascimento, p_filial_id, p_plano_id, CURDATE());
        SELECT 'Aluno matriculado com sucesso!' AS `Resultado`;
    END IF;
END$$

-- 2. Procedure para registrar um acesso (entrada) de um aluno na catraca.
CREATE PROCEDURE `RegistrarAcesso`(
    IN p_aluno_id INT,
    IN p_filial_id INT
)
BEGIN
    DECLARE status_pagamento_aluno VARCHAR(20);
    SELECT status_pagamento INTO status_pagamento_aluno FROM alunos WHERE id = p_aluno_id;

    IF status_pagamento_aluno = 'Em dia' THEN
        INSERT INTO acessos (aluno_id, filial_id, data_hora_entrada)
        VALUES (p_aluno_id, p_filial_id, NOW());
        SELECT 'Acesso liberado!' AS `Status`;
    ELSE
        SELECT 'Acesso negado! Pagamento pendente.' AS `Status`;
    END IF;
END$$

-- 3. Procedure para atualizar o status de pagamento de todos os alunos.
CREATE PROCEDURE `AtualizarStatusPagamentos`()
BEGIN
    -- Lógica simplificada: alunos com mais de 30 dias de matrícula
    -- e plano mensal poderiam ser marcados como 'Atrasado'.
    -- Uma lógica real envolveria uma tabela de pagamentos.
    UPDATE alunos
    SET status_pagamento = 'Atrasado'
    WHERE data_matricula < CURDATE() - INTERVAL 1 MONTH
      AND plano_id = 1 -- Exemplo: afeta apenas plano mensal
      AND id NOT IN (3, 5); -- Exemplo: não afeta alunos específicos
    SELECT 'Status de pagamentos atualizado.' AS `Resultado`;
END$$

DELIMITER ;

-- Testando as Procedures
CALL MatricularNovoAluno('jorgeS', 'jorgeS@email.com', '123.756.788-00', '1999-01-01', 2, 3);
CALL RegistrarAcesso(3, 3);
CALL AtualizarStatusPagamentos(); 

-- -----------------------------------------------------
-- Etapa 5: Functions - Sem alteração
-- -----------------------------------------------------

DELIMITER $$

-- 1. Função para calcular a idade de um aluno.
CREATE FUNCTION `CalcularIdade`(
    p_data_nascimento DATE
)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, p_data_nascimento, CURDATE());
END$$

-- 2. Função para obter o nome do plano de um aluno.
CREATE FUNCTION `ObterNomePlano`(
    p_plano_id INT
)
RETURNS VARCHAR(100)
DETERMINISTIC
BEGIN
    DECLARE nome_plano VARCHAR(100);
    SELECT nome INTO nome_plano FROM planos WHERE id = p_plano_id;
    RETURN nome_plano;
END$$

DELIMITER ;

-- Usando as Funções em um SELECT
SELECT
    nome,
    CalcularIdade(data_nascimento) AS `Idade`,
    ObterNomePlano(plano_id) AS `Plano`
FROM alunos;


-- -----------------------------------------------------
-- Etapa 6: Triggers - 
-- -----------------------------------------------------

DELIMITER $$

-- 1. Trigger para calcular o IMC automaticamente ao inserir ou atualizar uma avaliação física.
CREATE TRIGGER `trg_before_insert_avaliacoes_fisicas_calcula_imc`
BEFORE INSERT ON `avaliacoes_fisicas`
FOR EACH ROW
BEGIN
    IF NEW.peso_kg > 0 AND NEW.altura_cm > 0 THEN
        SET NEW.imc = NEW.peso_kg / ((NEW.altura_cm / 100) * (NEW.altura_cm / 100));
    END IF;
END$$

CREATE TRIGGER `trg_before_update_avaliacoes_fisicas_calcula_imc`
BEFORE UPDATE ON `avaliacoes_fisicas`
FOR EACH ROW
BEGIN
    IF NEW.peso_kg > 0 AND NEW.altura_cm > 0 THEN
        SET NEW.imc = NEW.peso_kg / ((NEW.altura_cm / 100) * (NEW.altura_cm / 100));
    END IF;
END$$

-- 2. Trigger 
CREATE TRIGGER `trg_after_update_alunos_audita_plano`
AFTER UPDATE ON `alunos`
FOR EACH ROW
BEGIN
    IF OLD.plano_id <> NEW.plano_id THEN
        INSERT INTO auditoria_planos_alunos (aluno_id, plano_antigo_id, plano_novo_id, usuario_modificador)
        VALUES (NEW.id, OLD.plano_id, NEW.plano_id, USER());
    END IF;
END$$

DELIMITER ;

-- Testando os Triggers
INSERT INTO `avaliacoes_fisicas` (`aluno_id`, `peso_kg`, `altura_cm`, `percentual_gordura`, `massa_muscular_kg`, `data_avaliacao`) VALUES (2, 66.0, 165, 21.0, 49.0, '2024-03-12');
SELECT * FROM avaliacoes_fisicas WHERE aluno_id = 2;
UPDATE alunos SET plano_id = 2 WHERE id = 2;
SELECT * FROM auditoria_planos_alunos;

-- -----------------------------------------------------
-- Etapa 7: Cursor - Sem alteração
-- -----------------------------------------------------

DELIMITER $$

-- Procedure que usa um CURSOR para enviar uma "notificação" (simulada por um SELECT)
CREATE PROCEDURE `NotificarAlunosAtrasados`()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE aluno_nome VARCHAR(255);
    DECLARE aluno_email VARCHAR(255);
    DECLARE cur_alunos_atrasados CURSOR FOR
        SELECT nome, email FROM alunos WHERE status_pagamento = 'Atrasado';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur_alunos_atrasados;

    read_loop: LOOP
        FETCH cur_alunos_atrasados INTO aluno_nome, aluno_email;
        IF done THEN
            LEAVE read_loop;
        END IF;
        SELECT CONCAT('Notificação enviada para: ', aluno_nome, ' (', aluno_email, ')') AS `Ação`;
    END LOOP;

    CLOSE cur_alunos_atrasados;
END$$

DELIMITER ;

-- Testando o Cursor
CALL NotificarAlunosAtrasados();

-- -----------------------------------------------------
-- Etapa 8: Views - Sem alteração
-- -----------------------------------------------------

-- 1. View para simplificar a visualização de dados dos alunos para a recepção.
CREATE OR REPLACE VIEW `view_alunos_recepcao` AS
SELECT
    a.id AS `ID Aluno`,
    a.nome AS `Nome`,
    a.cpf AS `CPF`,
    p.nome AS `Plano`,
    a.status_pagamento AS `Status Pagamento`,
    f.nome AS `Filial Principal`
FROM alunos a
JOIN planos p ON a.plano_id = p.id
JOIN filiais f ON a.filial_id = f.id;

-- 2. View para análise gerencial de faturamento por filial.
CREATE OR REPLACE VIEW `view_faturamento_por_filial` AS
SELECT
    f.nome AS `Filial`,
    COUNT(a.id) AS `Numero de Alunos`,
    SUM(p.valor) AS `Faturamento Mensal Previsto`
FROM filiais f
LEFT JOIN alunos a ON f.id = a.filial_id
LEFT JOIN planos p ON a.plano_id = p.id
GROUP BY f.nome
ORDER BY `Faturamento Mensal Previsto` DESC;

-- Testando as Views
SELECT * FROM view_alunos_recepcao;
SELECT * FROM view_faturamento_por_filial;


-- -----------------------------------------------------
-- Etapa 9: Desempenho e Concorrência 
-- -----------------------------------------------------

CREATE INDEX `idx_alunos_nome` ON `alunos`(`nome`);
CREATE INDEX `idx_filiais_nome` ON `filiais`(`nome`);
CREATE INDEX `idx_fk_alunos_filial` ON `alunos`(`filial_id`);
CREATE INDEX `idx_fk_alunos_plano` ON `alunos`(`plano_id`);
CREATE INDEX `idx_fk_avaliacoes_aluno` ON `avaliacoes_fisicas`(`aluno_id`);

-- 2. Simulação de Transação Explícita
-- Cenário: Uma nova filial é inaugurada e, ao mesmo tempo, seus primeiros
-- equipamentos são cadastrados. Ambas as operações devem ocorrer juntas.
-- Se uma falhar, a outra deve ser desfeita (ROLLBACK).

START TRANSACTION;

-- Inserindo nova filial
INSERT INTO `filiais` (`academia_id`, `nome`, `endereco`, `data_inauguracao`)
VALUES (1, 'MegaFit Zona Rural', 'Estrada da Colina, 555, Vila Verde', CURDATE());

-- Obtendo o ID da nova filial
SET @nova_filial_id = LAST_INSERT_ID();

-- Inserindo equipamentos para a nova filial
-- Supondo que o `equipamento_id` 1 (Esteira) e 2 (Bicicleta) existem.
INSERT INTO `filial_equipamentos` (`filial_id`, `equipamento_id`, `quantidade`, `estado`, `data_aquisicao`) VALUES
(@nova_filial_id, 1, 5, 'Novo', CURDATE()),
(@nova_filial_id, 2, 5, 'Novo', CURDATE());

-- Se tudo ocorreu bem, confirmamos a transação.
COMMIT;

-- Para simular um erro, você poderia tentar inserir um equipamento com `equipamento_id`
-- inexistente e então chamar ROLLBACK.
ROLLBACK;


-- 3. Uso de Bloqueios Explícitos (LOCK TABLE)
-- Cenário: Durante um processo de reajuste de preços de todos os planos,
-- é crucial que ninguém leia os valores antigos ou insira novas matrículas
-- com os preços desatualizados. Bloqueamos a tabela de planos para escrita.

-- Inicia a transação com bloqueio
START TRANSACTION;

-- Bloqueia a tabela de planos para que apenas esta sessão possa escrever nela.
-- Outras sessões podem ler, mas não alterar, até o fim da transação.
LOCK TABLES `planos` WRITE;

-- Aplica um reajuste de 10% em todos os planos
UPDATE `planos` SET `valor` = `valor` * 1.10;

-- Libera o bloqueio e confirma a transação
UNLOCK TABLES;
COMMIT;

-- Verificando o reajuste
SELECT * FROM planos;
