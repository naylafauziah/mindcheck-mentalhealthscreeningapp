CREATE DATABASE IF NOT EXISTS mental_health_db;
USE mental_health_db;

CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS symptoms (
    symptom_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    display_name VARCHAR(100) NOT NULL,
    description TEXT
);

CREATE TABLE IF NOT EXISTS questions (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    question_text TEXT NOT NULL,
    symptom_id INT NOT NULL,
    FOREIGN KEY (symptom_id) REFERENCES symptoms(symptom_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS diagnosis_results (
    diagnosis_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    total_score INT NOT NULL,
    classification VARCHAR(50) NOT NULL,
    status_message VARCHAR(255) NOT NULL,
    result_json LONGTEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS user_answers (
    user_answer_id INT AUTO_INCREMENT PRIMARY KEY,
    diagnosis_id INT NOT NULL,
    question_id INT NOT NULL,
    answer TINYINT(1) NOT NULL,
    FOREIGN KEY (diagnosis_id) REFERENCES diagnosis_results(diagnosis_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS interventions (
    intervention_id INT AUTO_INCREMENT PRIMARY KEY,
    symptom_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    tips LONGTEXT,
    education TEXT,
    priority INT DEFAULT 0,
    FOREIGN KEY (symptom_id) REFERENCES symptoms(symptom_id) ON DELETE CASCADE
);

-- Seed data for questions (20 questions as requested)
INSERT INTO questions (question_text) VALUES 
('Apakah Anda merasa sering sakit kepala?'),
('Apakah Anda kehilangan nafsu makan?'),
('Apakah tidur Anda terganggu?'),
('Apakah Anda mudah merasa takut?'),
('Apakah tangan Anda gemetar?'),
('Apakah Anda merasa tegang, cemas, atau khawatir?'),
('Apakah pencernaan Anda terganggu?'),
('Apakah Anda sulit berpikir jernih?'),
('Apakah Anda merasa tidak bahagia?'),
('Apakah Anda lebih sering menangis?'),
('Apakah Anda merasa sulit untuk menikmati aktivitas sehari-hari?'),
('Apakah Anda sulit mengambil keputusan?'),
('Apakah pekerjaan sehari-hari Anda terganggu?'),
('Apakah Anda merasa tidak mampu melakukan hal-hal yang bermanfaat dalam hidup?'),
('Apakah Anda kehilangan minat pada berbagai hal?'),
('Apakah Anda merasa tidak berharga?'),
('Apakah Anda mempunyai pikiran untuk mengakhiri hidup?'),
('Apakah Anda merasa lelah sepanjang waktu?'),
('Apakah Anda merasa tidak enak di perut?'),
('Apakah Anda mudah lelah?');

-- Seed data for education
INSERT INTO education (title, content) VALUES 
('Apa itu Kesehatan Mental?', 'Kesehatan mental mencakup kesejahteraan emosional, psikologis, dan sosial kita.'),
('Mengelola Stres', 'Stres adalah bagian normal dari kehidupan, namun penting untuk mengelolanya dengan baik.'),
('Pentingnya Tidur', 'Tidur yang cukup sangat penting untuk kesehatan mental dan fisik.');

-- Seed data for interventions
INSERT INTO interventions (symptom, description) VALUES 
('somatik', 'Lakukan relaksasi otot dan pernapasan dalam. Konsultasikan dengan dokter jika gejala fisik berlanjut.'),
('penurunan_energi', 'Mulailah dengan aktivitas ringan, jaga pola makan sehat, dan pastikan istirahat yang cukup.'),
('depresi', 'Bicaralah dengan seseorang yang Anda percayai atau profesional kesehatan mental.'),
('cemas', 'Identifikasi pemicu stres dan luangkan waktu untuk hobi atau meditasi.'),
('kognitif', 'Coba latihan fokus, kurangi multitasking, dan tuliskan hal-hal penting agar tidak lupa.');
