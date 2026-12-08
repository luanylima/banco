CREATE DATABASE IF NOT EXISTS multilinguas;
USE multilinguas;

-- Cadastro dos alunos, faixa etária e plano ativo.
CREATE TABLE IF NOT EXISTS usuarios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(190) NOT NULL,
    senha VARCHAR(255) NOT NULL COMMENT 'Armazenar somente hash seguro da senha.',
    faixa_etaria ENUM('8 a 14 anos', 'Adulto') NOT NULL,
    idioma_escolhido ENUM('Português', 'Inglês', 'Espanhol', 'Francês', 'Alemão', 'Japonês') NOT NULL DEFAULT 'Inglês',
    nivel_fluencia ENUM('Iniciante', 'Intermediário', 'Avançado') NOT NULL DEFAULT 'Iniciante',
    plano_ativo ENUM('Gratuito', 'Estudante VIP', 'Premium') NOT NULL DEFAULT 'Gratuito',
    data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_usuarios_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Resumo diário do progresso para alimentar o gráfico semanal.
CREATE TABLE IF NOT EXISTS progresso_aprendizado (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    tempo_pratica_minutos INT UNSIGNED NOT NULL DEFAULT 0,
    palavras_assimiladas INT UNSIGNED NOT NULL DEFAULT 0,
    licoes_concluidas INT UNSIGNED NOT NULL DEFAULT 0,
    dia_semana ENUM('Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira', 'Sexta-feira', 'Sábado', 'Domingo') NOT NULL,
    data_registro DATE NOT NULL,
    PRIMARY KEY (id),
    KEY idx_progresso_usuario_data (usuario_id, data_registro),
    CONSTRAINT fk_progresso_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Vocabulário que o aluno escolheu guardar.
CREATE TABLE IF NOT EXISTS dicionario_customizado (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    palavra_original VARCHAR(255) NOT NULL,
    traducao VARCHAR(255) NOT NULL,
    idioma ENUM('Português', 'Inglês', 'Espanhol', 'Francês', 'Alemão', 'Japonês') NOT NULL,
    estilo_vocabulario ENUM('Simples', 'Formal', 'Acadêmico') NOT NULL DEFAULT 'Simples',
    data_salvamento TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_dicionario_usuario (usuario_id),
    CONSTRAINT fk_dicionario_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Histórico das traduções e conversas praticadas.
CREATE TABLE IF NOT EXISTS historico_chat (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    idioma_origem ENUM('Português', 'Inglês', 'Espanhol', 'Francês', 'Alemão', 'Japonês') NOT NULL,
    idioma_destino ENUM('Português', 'Inglês', 'Espanhol', 'Francês', 'Alemão', 'Japonês') NOT NULL,
    mensagem_original TEXT NOT NULL,
    mensagem_traduzida TEXT NOT NULL,
    estilo_usado ENUM('Simples', 'Formal', 'Acadêmico') NOT NULL DEFAULT 'Simples',
    passou_filtro_seguro BOOLEAN NOT NULL DEFAULT TRUE,
    data_envio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_chat_usuario_data (usuario_id, data_envio),
    CONSTRAINT fk_chat_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Frequência de palavras para recomendações personalizadas.
CREATE TABLE IF NOT EXISTS frequencia_palavras (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    palavra VARCHAR(120) NOT NULL,
    contagem_uso INT UNSIGNED NOT NULL DEFAULT 1,
    idioma ENUM('Português', 'Inglês', 'Espanhol', 'Francês', 'Alemão', 'Japonês') NOT NULL,
    ultima_vez_usada TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_frequencia_usuario_palavra_idioma (usuario_id, palavra, idioma),
    CONSTRAINT fk_frequencia_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dicas publicadas no mural da comunidade.
CREATE TABLE IF NOT EXISTS forum_dicas (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    autor_nome VARCHAR(120) NOT NULL,
    mensagem TEXT NOT NULL,
    curtidas INT UNSIGNED NOT NULL DEFAULT 0,
    data_postagem TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_forum_data (data_postagem),
    CONSTRAINT fk_forum_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Avaliações e comentários enviados pelos alunos.
CREATE TABLE IF NOT EXISTS feedbacks (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    nota_estrelas TINYINT UNSIGNED NOT NULL,
    categoria ENUM('Sugestão', 'Elogio', 'Problema') NOT NULL,
    comentario TEXT NOT NULL,
    data_envio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_feedback_usuario (usuario_id),
    CONSTRAINT chk_feedback_nota CHECK (nota_estrelas BETWEEN 1 AND 5),
    CONSTRAINT fk_feedback_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Alunos de demonstração. A senha dos dois é "password" (hash bcrypt); troque antes de publicar.
INSERT INTO usuarios
    (nome, email, senha, faixa_etaria, idioma_escolhido, nivel_fluencia, plano_ativo)
VALUES
    ('Ana Teste', 'ana.teste@example.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', '8 a 14 anos', 'Inglês', 'Iniciante', 'Gratuito'),
    ('Lucas Teste', 'lucas.teste@example.com', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.', 'Adulto', 'Espanhol', 'Intermediário', 'Estudante VIP')
ON DUPLICATE KEY UPDATE
    nome = VALUES(nome),
    faixa_etaria = VALUES(faixa_etaria),
    idioma_escolhido = VALUES(idioma_escolhido),
    nivel_fluencia = VALUES(nivel_fluencia),
    plano_ativo = VALUES(plano_ativo);

-- Dados iniciais de progresso para os dois alunos.
INSERT INTO progresso_aprendizado
    (usuario_id, tempo_pratica_minutos, palavras_assimiladas, licoes_concluidas, dia_semana, data_registro)
SELECT id, 12, 3, 1, 'Segunda-feira', CURRENT_DATE FROM usuarios WHERE email = 'ana.teste@example.com'
UNION ALL
SELECT id, 18, 5, 2, 'Terça-feira', CURRENT_DATE FROM usuarios WHERE email = 'lucas.teste@example.com';

-- Algumas palavras iniciais nos dicionários.
INSERT INTO dicionario_customizado
    (usuario_id, palavra_original, traducao, idioma, estilo_vocabulario)
SELECT id, 'Olá', 'Hello', 'Inglês', 'Simples' FROM usuarios WHERE email = 'ana.teste@example.com'
UNION ALL
SELECT id, 'Gracias', 'Obrigado', 'Espanhol', 'Simples' FROM usuarios WHERE email = 'lucas.teste@example.com';

-- Exemplos de frequência para recomendações.
INSERT INTO frequencia_palavras (usuario_id, palavra, contagem_uso, idioma)
SELECT id, 'hello', 4, 'Inglês' FROM usuarios WHERE email = 'ana.teste@example.com'
UNION ALL
SELECT id, 'hola', 3, 'Espanhol' FROM usuarios WHERE email = 'lucas.teste@example.com';

-- Publicações iniciais no fórum.
INSERT INTO forum_dicas (usuario_id, autor_nome, mensagem, curtidas)
SELECT id, nome, 'Praticar um pouco todos os dias ajuda a memorizar palavras novas.', 2
FROM usuarios WHERE email = 'ana.teste@example.com'
UNION ALL
SELECT id, nome, 'Assistir a vídeos com legendas no idioma estudado é uma boa prática.', 4
FROM usuarios WHERE email = 'lucas.teste@example.com';

-- Feedback inicial de demonstração.
INSERT INTO feedbacks (usuario_id, nota_estrelas, categoria, comentario)
SELECT id, 5, 'Elogio', 'A prática diária está sendo muito útil.'
FROM usuarios WHERE email = 'ana.teste@example.com'
UNION ALL
SELECT id, 4, 'Sugestão', 'Seria interessante adicionar mais exercícios de conversação.'
FROM usuarios WHERE email = 'lucas.teste@example.com';
