import express from 'express';
import {
  getAllTasks,
  createTask,
  updateTaskStatus,
  deleteTask
} from '../controllers/taskController.js';

const router = express.Router();

// GET all tasks
router.get('/', getAllTasks);

// POST create a new task
router.post('/', createTask);

// PUT update task status
router.put('/:id', updateTaskStatus);

// DELETE a task
router.delete('/:id', deleteTask);

export default router;
