USE my_event;

-- Créer les tables dans le bon ordre
CREATE TABLE IF NOT EXISTS users (
                                     id INT AUTO_INCREMENT PRIMARY KEY,
                                     pseudo VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    avatar VARCHAR(255),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

CREATE TABLE IF NOT EXISTS sorties (
                                       id INT AUTO_INCREMENT PRIMARY KEY,
                                       title VARCHAR(255) NOT NULL,
    id_event VARCHAR(255),
    description TEXT,
    location VARCHAR(255),
    date DATETIME,
    createur_id INT,
    image VARCHAR(255),
    visibility ENUM('public', 'private') DEFAULT 'public',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    FOREIGN KEY (createur_id) REFERENCES users(id) ON DELETE SET NULL
    );

CREATE TABLE IF NOT EXISTS sortie_participants (
                                                   id INT AUTO_INCREMENT PRIMARY KEY,
                                                   sortie_id INT NOT NULL,
                                                   user_id INT NOT NULL,
                                                   joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                                   UNIQUE KEY unique_participant (sortie_id, user_id),
    FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

CREATE TABLE IF NOT EXISTS messages (
                                        id INT AUTO_INCREMENT PRIMARY KEY,
                                        sortie_id INT NOT NULL,
                                        user_id INT NOT NULL,
                                        content TEXT NOT NULL,
                                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                                        deleted_at TIMESTAMP NULL,
                                        FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    );

CREATE TABLE IF NOT EXISTS point_of_interests (
                                                  id INT AUTO_INCREMENT PRIMARY KEY,
                                                  name VARCHAR(255) NOT NULL,
    description TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
    );

CREATE TABLE IF NOT EXISTS sortie_points_of_interest (
                                                         id INT AUTO_INCREMENT PRIMARY KEY,
                                                         sortie_id INT NOT NULL,
                                                         point_of_interest_id INT NOT NULL,
                                                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                                         updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                                                         deleted_at TIMESTAMP NULL,
                                                         FOREIGN KEY (sortie_id) REFERENCES sorties(id) ON DELETE CASCADE,
    FOREIGN KEY (point_of_interest_id) REFERENCES point_of_interests(id) ON DELETE CASCADE,
    UNIQUE KEY unique_sortie_poi (sortie_id, point_of_interest_id)
    );

-- Insérer des utilisateurs par défaut
INSERT INTO users (pseudo, email, password, description) VALUES
                                                             ('Admin', 'admin@events.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrateur de la plateforme'),
                                                             ('TestUser', 'test@events.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Utilisateur de test'),
                                                             ('Demo', 'demo@events.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Compte de démonstration');

-- Insérer quelques sorties de test
INSERT INTO sorties (title, id_event, description, location, date, createur_id, visibility) VALUES
                                                                                                ('Concert Jazz Paris', 'event_001', 'Concert de jazz dans le 11ème arrondissement', 'Paris, France', '2025-10-15 20:00:00', 1, 'public'),
                                                                                                ('Exposition Art Moderne', 'event_002', 'Exposition d art moderne contemporain', 'Lyon, France', '2025-10-20 14:00:00', 2, 'public'),
                                                                                                ('Randonnée Mont Blanc', 'event_003', 'Randonnée dans les Alpes', 'Chamonix, France', '2025-11-05 09:00:00', 1, 'private');

-- Ajouter quelques participants de test
INSERT INTO sortie_participants (sortie_id, user_id) VALUES
                                                         (1, 1),  -- Admin participe au concert
                                                         (1, 2),  -- TestUser participe au concert
                                                         (2, 2),  -- TestUser participe à l'exposition
                                                         (3, 1);  -- Admin participe à la randonnée

-- Ajouter quelques messages de test
INSERT INTO messages (sortie_id, user_id, content) VALUES
                                                       (1, 1, 'Salut tout le monde ! Hâte de vous voir au concert !'),
                                                       (1, 2, 'Moi aussi ! Ça va être génial 🎵'),
                                                       (2, 2, 'Quelqu''un connaît les horaires exacts de l''exposition ?'),
                                                       (3, 1, 'N''oubliez pas vos chaussures de randonnée pour demain !');

-- Ajouter quelques points d'intérêt de test
INSERT INTO point_of_interests (name, description, latitude, longitude) VALUES
                                                                            ('Salle de concert Jazz', 'Lieu principal du concert de jazz', 48.8566, 2.3522),
                                                                            ('Entrée musée', 'Entrée principale du musée d art moderne', 45.7640, 4.8357),
                                                                            ('Point de départ randonnée', 'Début de la randonnée Mont Blanc', 45.9237, 6.8694),
                                                                            ('Refuge montagne', 'Refuge pour pause déjeuner', 45.9337, 6.8794);

-- Associer les points d'intérêt aux sorties
INSERT INTO sortie_points_of_interest (sortie_id, point_of_interest_id) VALUES
                                                                            (1, 1),  -- Concert Jazz -> Salle de concert
                                                                            (2, 2),  -- Exposition -> Entrée musée
                                                                            (3, 3),  -- Randonnée -> Point de départ
                                                                            (3, 4);  -- Randonnée -> Refuge