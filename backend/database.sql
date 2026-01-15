-- Create database
CREATE DATABASE IF NOT EXISTS task_app;
USE task_app;

-- Create tasks table
CREATE TABLE IF NOT EXISTS tasks (
  id INT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  status ENUM('TODO', 'IN_PROGRESS', 'DONE') DEFAULT 'TODO' NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_status (status),
  INDEX idx_created_at (created_at)
);

-- Create routines table
CREATE TABLE IF NOT EXISTS routines (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_created_at (created_at),
  INDEX idx_name (name)
);

-- Create routine_tasks table (tasks that belong to a routine)
CREATE TABLE IF NOT EXISTS routine_tasks (
  id INT PRIMARY KEY AUTO_INCREMENT,
  routine_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  completed BOOLEAN DEFAULT FALSE,
  order_index INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (routine_id) REFERENCES routines(id) ON DELETE CASCADE,
  INDEX idx_routine_id (routine_id),
  INDEX idx_order (order_index)
);

-- Insert sample tasks (optional)
-- INSERT INTO tasks (title, description, status) VALUES
-- ('Learn React', 'Complete React fundamentals course', 'IN_PROGRESS'),
-- ('Build API', 'Create Express.js REST API', 'TODO'),
-- ('Setup Database', 'Configure MySQL database', 'DONE');

-- Insert sample routines (optional)
-- INSERT INTO routines (name, description) VALUES
-- ('Matin', 'Routine du matin'),
-- ('Travail', 'Routine de travail'),
-- ('Soir', 'Routine du soir');

-- INSERT INTO routine_tasks (routine_id, title, completed, order_index) VALUES
-- (1, 'Se lever', false, 0),
-- (1, 'Se doucher', false, 1),
-- (1, 'Petit-déjeuner', false, 2);
