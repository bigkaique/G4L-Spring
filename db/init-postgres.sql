-- Script de inicialização do banco PostgreSQL para Games4Life
-- Execute este script no seu banco PostgreSQL do Render após criar o banco

-- ============================================
-- 1. CRIAÇÃO DAS TABELAS
-- ============================================

-- Tabela de Clientes
CREATE TABLE IF NOT EXISTS client (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Endereços
CREATE TABLE IF NOT EXISTS address (
    id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL,
    street VARCHAR(255) NOT NULL,
    number VARCHAR(20) NOT NULL,
    complement VARCHAR(255),
    neighborhood VARCHAR(255) NOT NULL,
    city VARCHAR(255) NOT NULL,
    state VARCHAR(2) NOT NULL,
    zip_code VARCHAR(9) NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE CASCADE
);

-- Tabela de Consoles
CREATE TABLE IF NOT EXISTS console (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    manufacturer VARCHAR(255) NOT NULL,
    release_year INTEGER,
    image_url VARCHAR(500),
    description TEXT,
    daily_rate DECIMAL(10, 2) NOT NULL,
    available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de Jogos
CREATE TABLE IF NOT EXISTS game (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    release_year INTEGER,
    developer VARCHAR(255),
    publisher VARCHAR(255),
    image_url VARCHAR(500),
    description TEXT,
    daily_rate DECIMAL(10, 2) NOT NULL,
    available BOOLEAN DEFAULT TRUE,
    console_id BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (console_id) REFERENCES console(id) ON DELETE SET NULL
);

-- Tabela de Acessórios
CREATE TABLE IF NOT EXISTS accessory (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100) NOT NULL,
    console_id BIGINT,
    image_url VARCHAR(500),
    description TEXT,
    daily_rate DECIMAL(10, 2) NOT NULL,
    available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (console_id) REFERENCES console(id) ON DELETE SET NULL
);

-- Tabela de Aluguéis
CREATE TABLE IF NOT EXISTS rental (
    id BIGSERIAL PRIMARY KEY,
    client_id BIGINT NOT NULL,
    address_id BIGINT NOT NULL,
    rental_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expected_return_date TIMESTAMP NOT NULL,
    actual_return_date TIMESTAMP,
    total_amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES client(id) ON DELETE CASCADE,
    FOREIGN KEY (address_id) REFERENCES address(id)
);

-- Tabela de Itens do Aluguel
CREATE TABLE IF NOT EXISTS rental_item (
    id BIGSERIAL PRIMARY KEY,
    rental_id BIGINT NOT NULL,
    item_type VARCHAR(50) NOT NULL, -- 'GAME', 'CONSOLE', 'ACCESSORY'
    item_id BIGINT NOT NULL,
    daily_rate DECIMAL(10, 2) NOT NULL,
    quantity INTEGER DEFAULT 1,
    FOREIGN KEY (rental_id) REFERENCES rental(id) ON DELETE CASCADE
);

-- ============================================
-- 2. ÍNDICES PARA PERFORMANCE
-- ============================================

CREATE INDEX IF NOT EXISTS idx_client_email ON client(email);
CREATE INDEX IF NOT EXISTS idx_client_cpf ON client(cpf);
CREATE INDEX IF NOT EXISTS idx_address_client ON address(client_id);
CREATE INDEX IF NOT EXISTS idx_game_console ON game(console_id);
CREATE INDEX IF NOT EXISTS idx_accessory_console ON accessory(console_id);
CREATE INDEX IF NOT EXISTS idx_rental_client ON rental(client_id);
CREATE INDEX IF NOT EXISTS idx_rental_status ON rental(status);
CREATE INDEX IF NOT EXISTS idx_rental_item_rental ON rental_item(rental_id);

-- ============================================
-- 3. DADOS INICIAIS
-- ============================================

-- Inserir Admin padrão (senha: admin123)
-- Hash BCrypt gerado para a senha 'admin123'
INSERT INTO client (name, cpf, phone, email, password, is_admin)
VALUES ('Administrador', '000.000.000-00', '(11) 99999-9999', 'admin@games4life.com', 
        '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', TRUE)
ON CONFLICT (email) DO NOTHING;

-- Inserir Cliente de teste (senha: user123)
INSERT INTO client (name, cpf, phone, email, password, is_admin)
VALUES ('João Silva', '123.456.789-00', '(11) 98765-4321', 'joao@example.com', 
        '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', FALSE)
ON CONFLICT (email) DO NOTHING;

-- Endereço para o cliente de teste
INSERT INTO address (client_id, street, number, complement, neighborhood, city, state, zip_code, is_primary)
SELECT id, 'Rua das Flores', '123', 'Apto 45', 'Centro', 'São Paulo', 'SP', '01234-567', TRUE
FROM client WHERE email = 'joao@example.com'
ON CONFLICT DO NOTHING;

-- Consoles
INSERT INTO console (name, manufacturer, release_year, image_url, description, daily_rate, available)
VALUES 
    ('PlayStation 5', 'Sony', 2020, 'https://images.example.com/ps5.jpg', 
     'Console de última geração da Sony com gráficos impressionantes', 50.00, TRUE),
    ('Xbox Series X', 'Microsoft', 2020, 'https://images.example.com/xbox-x.jpg', 
     'O console mais poderoso da Microsoft', 50.00, TRUE),
    ('Nintendo Switch', 'Nintendo', 2017, 'https://images.example.com/switch.jpg', 
     'Console híbrido portátil e para TV', 35.00, TRUE),
    ('PlayStation 4', 'Sony', 2013, 'https://images.example.com/ps4.jpg', 
     'Console popular da geração anterior', 30.00, TRUE),
    ('Xbox One', 'Microsoft', 2013, 'https://images.example.com/xbox-one.jpg', 
     'Console da Microsoft com vasta biblioteca de jogos', 30.00, TRUE)
ON CONFLICT DO NOTHING;

-- Jogos
INSERT INTO game (title, genre, release_year, developer, publisher, image_url, description, daily_rate, available, console_id)
SELECT 
    'The Last of Us Part II', 'Ação/Aventura', 2020, 'Naughty Dog', 'Sony Interactive Entertainment',
    'https://images.example.com/tlou2.jpg', 'Jogo de ação pós-apocalíptico aclamado', 15.00, TRUE, c.id
FROM console c WHERE c.name = 'PlayStation 4'
ON CONFLICT DO NOTHING;

INSERT INTO game (title, genre, release_year, developer, publisher, image_url, description, daily_rate, available, console_id)
SELECT 
    'Halo Infinite', 'FPS', 2021, '343 Industries', 'Xbox Game Studios',
    'https://images.example.com/halo.jpg', 'O retorno do Master Chief', 15.00, TRUE, c.id
FROM console c WHERE c.name = 'Xbox Series X'
ON CONFLICT DO NOTHING;

INSERT INTO game (title, genre, release_year, developer, publisher, image_url, description, daily_rate, available, console_id)
SELECT 
    'The Legend of Zelda: Breath of the Wild', 'Ação/Aventura', 2017, 'Nintendo', 'Nintendo',
    'https://images.example.com/zelda.jpg', 'Aventura épica em mundo aberto', 20.00, TRUE, c.id
FROM console c WHERE c.name = 'Nintendo Switch'
ON CONFLICT DO NOTHING;

INSERT INTO game (title, genre, release_year, developer, publisher, image_url, description, daily_rate, available, console_id)
SELECT 
    'Spider-Man: Miles Morales', 'Ação/Aventura', 2020, 'Insomniac Games', 'Sony Interactive Entertainment',
    'https://images.example.com/spiderman.jpg', 'Aventura do Homem-Aranha em Nova York', 18.00, TRUE, c.id
FROM console c WHERE c.name = 'PlayStation 5'
ON CONFLICT DO NOTHING;

-- Acessórios
INSERT INTO accessory (name, type, console_id, image_url, description, daily_rate, available)
SELECT 
    'Controle DualSense', 'Controle', c.id, 'https://images.example.com/dualsense.jpg',
    'Controle sem fio com feedback háptico', 10.00, TRUE
FROM console c WHERE c.name = 'PlayStation 5'
ON CONFLICT DO NOTHING;

INSERT INTO accessory (name, type, console_id, image_url, description, daily_rate, available)
SELECT 
    'Controle Xbox Wireless', 'Controle', c.id, 'https://images.example.com/xbox-controller.jpg',
    'Controle sem fio premium da Microsoft', 10.00, TRUE
FROM console c WHERE c.name = 'Xbox Series X'
ON CONFLICT DO NOTHING;

INSERT INTO accessory (name, type, console_id, image_url, description, daily_rate, available)
SELECT 
    'Joy-Con Pair', 'Controle', c.id, 'https://images.example.com/joycon.jpg',
    'Par de controles Joy-Con', 12.00, TRUE
FROM console c WHERE c.name = 'Nintendo Switch'
ON CONFLICT DO NOTHING;

-- ============================================
-- 4. VIEWS ÚTEIS
-- ============================================

-- View para rentals ativos
CREATE OR REPLACE VIEW active_rentals AS
SELECT 
    r.id,
    r.rental_date,
    r.expected_return_date,
    r.total_amount,
    c.name as client_name,
    c.email as client_email
FROM rental r
JOIN client c ON r.client_id = c.id
WHERE r.status = 'ACTIVE';

-- ============================================
-- 5. FUNÇÕES ÚTEIS
-- ============================================

-- Função para atualizar updated_at automaticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger para client
DROP TRIGGER IF EXISTS update_client_updated_at ON client;
CREATE TRIGGER update_client_updated_at 
    BEFORE UPDATE ON client 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Trigger para rental
DROP TRIGGER IF EXISTS update_rental_updated_at ON rental;
CREATE TRIGGER update_rental_updated_at 
    BEFORE UPDATE ON rental 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- CONFIRMAÇÃO
-- ============================================
DO $$
BEGIN
    RAISE NOTICE 'Banco de dados Games4Life inicializado com sucesso!';
    RAISE NOTICE 'Admin criado: admin@games4life.com / senha: admin123';
    RAISE NOTICE 'Usuário teste: joao@example.com / senha: user123';
END $$;
