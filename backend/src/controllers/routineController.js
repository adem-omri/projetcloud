import db from '../config/db.js';

// GET all routines with their tasks
export const getAllRoutines = async (req, res) => {
  try {
    // Récupérer toutes les routines
    const routinesQuery = 'SELECT * FROM routines ORDER BY created_at DESC';
    const [routines] = await db.query(routinesQuery);

    // Pour chaque routine, récupérer ses tâches
    const routinesWithTasks = await Promise.all(
      routines.map(async (routine) => {
        const tasksQuery = `
          SELECT rt.id, rt.title, rt.completed, rt.routine_id
          FROM routine_tasks rt
          WHERE rt.routine_id = ?
          ORDER BY rt.order_index ASC
        `;
        const [tasks] = await db.query(tasksQuery, [routine.id]);
        return {
          ...routine,
          tasks: tasks || []
        };
      })
    );

    res.json(routinesWithTasks);
  } catch (error) {
    console.error('Erreur récupération routines:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la récupération des routines',
      error: error.message
    });
  }
};

// GET a specific routine with its tasks
export const getRoutineById = async (req, res) => {
  try {
    const { id } = req.params;

    const routineQuery = 'SELECT * FROM routines WHERE id = ?';
    const [routines] = await db.query(routineQuery, [id]);

    if (routines.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Routine non trouvée'
      });
    }

    const routine = routines[0];

    const tasksQuery = `
      SELECT rt.id, rt.title, rt.completed, rt.routine_id
      FROM routine_tasks rt
      WHERE rt.routine_id = ?
      ORDER BY rt.order_index ASC
    `;
    const [tasks] = await db.query(tasksQuery, [id]);

    res.json({
      ...routine,
      tasks: tasks || []
    });
  } catch (error) {
    console.error('Erreur récupération routine:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la récupération de la routine',
      error: error.message
    });
  }
};

// CREATE a new routine
export const createRoutine = async (req, res) => {
  try {
    const { name, description, tasks = [] } = req.body;

    // Validation
    if (!name || name.trim().length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Le nom de la routine est requis'
      });
    }

    // Créer la routine
    const insertQuery = `
      INSERT INTO routines (name, description, created_at, updated_at)
      VALUES (?, ?, NOW(), NOW())
    `;
    const [result] = await db.query(insertQuery, [
      name.trim(),
      description || null
    ]);

    const routineId = result.insertId;

    // Ajouter les tâches si fournies
    if (tasks && tasks.length > 0) {
      for (let i = 0; i < tasks.length; i++) {
        const tasksInsertQuery = `
          INSERT INTO routine_tasks (routine_id, title, completed, order_index)
          VALUES (?, ?, ?, ?)
        `;
        await db.query(tasksInsertQuery, [
          routineId,
          tasks[i].title,
          tasks[i].completed || false,
          i
        ]);
      }
    }

    res.status(201).json({
      success: true,
      message: 'Routine créée avec succès',
      id: routineId
    });
  } catch (error) {
    console.error('Erreur création routine:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la création de la routine',
      error: error.message
    });
  }
};

// UPDATE a routine
export const updateRoutine = async (req, res) => {
  try {
    const { id } = req.params;
    const { name, description, tasks = [] } = req.body;

    // Vérifier que la routine existe
    const checkQuery = 'SELECT id FROM routines WHERE id = ?';
    const [routines] = await db.query(checkQuery, [id]);

    if (routines.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Routine non trouvée'
      });
    }

    // Mettre à jour la routine
    const updateQuery = `
      UPDATE routines
      SET name = ?, description = ?, updated_at = NOW()
      WHERE id = ?
    `;
    await db.query(updateQuery, [
      name || routines[0].name,
      description !== undefined ? description : null,
      id
    ]);

    // Si des tâches sont fournies, les mettre à jour
    if (tasks && Array.isArray(tasks)) {
      // Supprimer les anciennes tâches
      const deleteQuery = 'DELETE FROM routine_tasks WHERE routine_id = ?';
      await db.query(deleteQuery, [id]);

      // Ajouter les nouvelles tâches
      for (let i = 0; i < tasks.length; i++) {
        const insertQuery = `
          INSERT INTO routine_tasks (routine_id, title, completed, order_index)
          VALUES (?, ?, ?, ?)
        `;
        await db.query(insertQuery, [
          id,
          tasks[i].title,
          tasks[i].completed || false,
          i
        ]);
      }
    }

    res.json({
      success: true,
      message: 'Routine mise à jour avec succès'
    });
  } catch (error) {
    console.error('Erreur mise à jour routine:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la mise à jour de la routine',
      error: error.message
    });
  }
};

// DELETE a routine
export const deleteRoutine = async (req, res) => {
  try {
    const { id } = req.params;

    // Vérifier que la routine existe
    const checkQuery = 'SELECT id FROM routines WHERE id = ?';
    const [routines] = await db.query(checkQuery, [id]);

    if (routines.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Routine non trouvée'
      });
    }

    // Supprimer les tâches de la routine
    const deleteTasksQuery = 'DELETE FROM routine_tasks WHERE routine_id = ?';
    await db.query(deleteTasksQuery, [id]);

    // Supprimer la routine
    const deleteQuery = 'DELETE FROM routines WHERE id = ?';
    await db.query(deleteQuery, [id]);

    res.json({
      success: true,
      message: 'Routine supprimée avec succès'
    });
  } catch (error) {
    console.error('Erreur suppression routine:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la suppression de la routine',
      error: error.message
    });
  }
};
