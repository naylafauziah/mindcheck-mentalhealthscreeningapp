-- ============================================================
-- MIGRATION: Rename primary key columns to table-specific names
-- Sesuai ERD: id → user_id, symptom_id, question_id, dst.
--
-- ⚠️  JALANKAN SCRIPT INI SEBELUM MERESTART BACKEND FLASK
-- ============================================================

USE mental_health_db;

-- ------------------------------------------------------------
-- 1. USER_ANSWERS — harus dihapus FK dulu sebelum rename PK induk
-- ------------------------------------------------------------
-- Drop FK di user_answers yang merujuk ke diagnosis_results.id dan questions.id
ALTER TABLE user_answers
    DROP FOREIGN KEY IF EXISTS user_answers_ibfk_1,
    DROP FOREIGN KEY IF EXISTS user_answers_ibfk_2;

-- Drop FK di questions yang merujuk ke symptoms.id
ALTER TABLE questions
    DROP FOREIGN KEY IF EXISTS questions_ibfk_1;

-- Drop FK di interventions yang merujuk ke symptoms.id
ALTER TABLE interventions
    DROP FOREIGN KEY IF EXISTS interventions_ibfk_1;

-- Drop FK di diagnosis_results yang merujuk ke users.id
ALTER TABLE diagnosis_results
    DROP FOREIGN KEY IF EXISTS diagnosis_results_ibfk_1;

-- ------------------------------------------------------------
-- 2. Rename PK di setiap tabel
-- ------------------------------------------------------------

-- users: id → user_id
ALTER TABLE users
    CHANGE COLUMN `id` `user_id` INT(11) NOT NULL AUTO_INCREMENT;

-- symptoms: id → symptom_id
ALTER TABLE symptoms
    CHANGE COLUMN `id` `symptom_id` INT(11) NOT NULL AUTO_INCREMENT;

-- questions: id → question_id
ALTER TABLE questions
    CHANGE COLUMN `id` `question_id` INT(11) NOT NULL AUTO_INCREMENT;

-- diagnosis_results: id → diagnosis_id
ALTER TABLE diagnosis_results
    CHANGE COLUMN `id` `diagnosis_id` INT(11) NOT NULL AUTO_INCREMENT;

-- user_answers: id → user_answer_id
ALTER TABLE user_answers
    CHANGE COLUMN `id` `user_answer_id` INT(11) NOT NULL AUTO_INCREMENT;

-- interventions: id → intervention_id
ALTER TABLE interventions
    CHANGE COLUMN `id` `intervention_id` INT(11) NOT NULL AUTO_INCREMENT;

-- ------------------------------------------------------------
-- 3. Tambahkan kembali FK Constraints
-- ------------------------------------------------------------

-- diagnosis_results.user_id → users.user_id
ALTER TABLE diagnosis_results
    ADD CONSTRAINT fk_dr_user
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE;

-- questions.symptom_id → symptoms.symptom_id
ALTER TABLE questions
    ADD CONSTRAINT fk_q_symptom
    FOREIGN KEY (symptom_id) REFERENCES symptoms(symptom_id) ON DELETE CASCADE;

-- user_answers.diagnosis_id → diagnosis_results.diagnosis_id
ALTER TABLE user_answers
    ADD CONSTRAINT fk_ua_diagnosis
    FOREIGN KEY (diagnosis_id) REFERENCES diagnosis_results(diagnosis_id) ON DELETE CASCADE;

-- user_answers.question_id → questions.question_id
ALTER TABLE user_answers
    ADD CONSTRAINT fk_ua_question
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE;

-- interventions.symptom_id → symptoms.symptom_id
ALTER TABLE interventions
    ADD CONSTRAINT fk_int_symptom
    FOREIGN KEY (symptom_id) REFERENCES symptoms(symptom_id) ON DELETE CASCADE;

-- ------------------------------------------------------------
-- ✅ Migration selesai. Sekarang restart backend Flask.
-- ------------------------------------------------------------
