-- Données d'exemple pour les routines
-- Exécutez ce fichier après avoir créé les tables

USE task_app;

-- Insérer les routines
INSERT INTO routines (name, description) VALUES
('🌅 Matin', 'Routine du matin - Bien commencer la journée'),
('💼 Travail', 'Routine de travail - Rester productif'),
('🌙 Soir', 'Routine du soir - Se détendre et préparer demain'),
('💪 Fitness', 'Routine d\'exercice - Rester en forme');

-- Insérer les tâches pour la routine Matin (id=1)
INSERT INTO routine_tasks (routine_id, title, completed, order_index) VALUES
(1, 'Se lever à 7h', false, 0),
(1, 'Prendre une douche', false, 1),
(1, 'Prendre le petit-déjeuner', false, 2),
(1, 'Méditation 10 minutes', true, 3),
(1, 'Lire actualités', false, 4);

-- Insérer les tâches pour la routine Travail (id=2)
INSERT INTO routine_tasks (routine_id, title, completed, order_index) VALUES
(2, 'Vérifier les emails', false, 0),
(2, 'Réunion standup 9h30', false, 1),
(2, 'Bloc de code 4 heures', true, 2),
(2, 'Déjeuner 12h30', false, 3),
(2, 'Réunion 1-on-1', false, 4),
(2, 'Documenter code', true, 5),
(2, 'Planifier demain', false, 6);

-- Insérer les tâches pour la routine Soir (id=3)
INSERT INTO routine_tasks (routine_id, title, completed, order_index) VALUES
(3, 'Préparer demain', false, 0),
(3, 'Lire 30 minutes', false, 1),
(3, 'Stretching 10 min', true, 2),
(3, 'Sans écrans 1h avant lit', false, 3),
(3, 'Dormir 8 heures', true, 4);

-- Insérer les tâches pour la routine Fitness (id=4)
INSERT INTO routine_tasks (routine_id, title, completed, order_index) VALUES
(4, 'Échauffement 5 min', false, 0),
(4, 'Cardio 20 min', true, 1),
(4, 'Muscu haut du corps', false, 2),
(4, 'Abs 10 min', false, 3),
(4, 'Étirement 5 min', true, 4),
(4, 'Hydrater', false, 5);

-- Vérifier les données insérées
SELECT 
  r.id,
  r.name,
  COUNT(rt.id) as total_tasks,
  SUM(CASE WHEN rt.completed = true THEN 1 ELSE 0 END) as completed_tasks
FROM routines r
LEFT JOIN routine_tasks rt ON r.id = rt.routine_id
GROUP BY r.id
ORDER BY r.id;
