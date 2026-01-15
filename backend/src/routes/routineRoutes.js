import express from 'express';
import {
  getAllRoutines,
  getRoutineById,
  deleteRoutine,
  createRoutine,
  updateRoutine
} from '../controllers/routineController.js';

const router = express.Router();

// GET all routines
router.get('/', getAllRoutines);

// GET a specific routine
router.get('/:id', getRoutineById);

// POST create a new routine
router.post('/', createRoutine);

// PUT update a routine
router.put('/:id', updateRoutine);

// DELETE a routine
router.delete('/:id', deleteRoutine);

export default router;
