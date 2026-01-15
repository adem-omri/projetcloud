import pool from '../config/db.js';

// Get all tasks
export const getAllTasks = async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [tasks] = await connection.query(
      'SELECT id, title, status, created_at, updated_at FROM tasks ORDER BY created_at DESC'
    );
    connection.release();

    res.status(200).json({
      success: true,
      data: tasks
    });
  } catch (error) {
    console.error('Error fetching tasks:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch tasks',
      error: error.message
    });
  }
};

// Create a new task
export const createTask = async (req, res) => {
  const { title, description } = req.body;

  // Validation
  if (!title || title.trim() === '') {
    return res.status(400).json({
      success: false,
      message: 'Title is required'
    });
  }

  if (title.length > 255) {
    return res.status(400).json({
      success: false,
      message: 'Title must be less than 255 characters'
    });
  }

  try {
    const connection = await pool.getConnection();
    const [result] = await connection.query(
      'INSERT INTO tasks (title, description, status) VALUES (?, ?, ?)',
      [title.trim(), description || null, 'TODO']
    );
    connection.release();

    res.status(201).json({
      success: true,
      message: 'Task created successfully',
      data: {
        id: result.insertId,
        title: title.trim(),
        description: description || null,
        status: 'TODO',
        created_at: new Date()
      }
    });
  } catch (error) {
    console.error('Error creating task:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create task',
      error: error.message
    });
  }
};

// Update task status
export const updateTaskStatus = async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  // Validation
  const validStatuses = ['TODO', 'IN_PROGRESS', 'DONE'];
  if (!status || !validStatuses.includes(status)) {
    return res.status(400).json({
      success: false,
      message: `Status must be one of: ${validStatuses.join(', ')}`
    });
  }

  if (!id || isNaN(id)) {
    return res.status(400).json({
      success: false,
      message: 'Valid task ID is required'
    });
  }

  try {
    const connection = await pool.getConnection();
    
    // Check if task exists
    const [tasks] = await connection.query(
      'SELECT id FROM tasks WHERE id = ?',
      [id]
    );

    if (tasks.length === 0) {
      connection.release();
      return res.status(404).json({
        success: false,
        message: 'Task not found'
      });
    }

    // Update task
    await connection.query(
      'UPDATE tasks SET status = ?, updated_at = NOW() WHERE id = ?',
      [status, id]
    );

    const [updatedTask] = await connection.query(
      'SELECT id, title, status, created_at, updated_at FROM tasks WHERE id = ?',
      [id]
    );
    connection.release();

    res.status(200).json({
      success: true,
      message: 'Task updated successfully',
      data: updatedTask[0]
    });
  } catch (error) {
    console.error('Error updating task:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update task',
      error: error.message
    });
  }
};

// Delete a task
export const deleteTask = async (req, res) => {
  const { id } = req.params;

  if (!id || isNaN(id)) {
    return res.status(400).json({
      success: false,
      message: 'Valid task ID is required'
    });
  }

  try {
    const connection = await pool.getConnection();
    
    // Check if task exists
    const [tasks] = await connection.query(
      'SELECT id FROM tasks WHERE id = ?',
      [id]
    );

    if (tasks.length === 0) {
      connection.release();
      return res.status(404).json({
        success: false,
        message: 'Task not found'
      });
    }

    // Delete task
    await connection.query('DELETE FROM tasks WHERE id = ?', [id]);
    connection.release();

    res.status(200).json({
      success: true,
      message: 'Task deleted successfully'
    });
  } catch (error) {
    console.error('Error deleting task:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete task',
      error: error.message
    });
  }
};
