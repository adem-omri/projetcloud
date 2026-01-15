import React, { useState } from 'react';
import { updateTaskStatus, deleteTask } from '../services/api';

export default function TaskItem({ task, onStatusChanged, onTaskDeleted, onError }) {
  const [isUpdating, setIsUpdating] = useState(false);
  const [showDetails, setShowDetails] = useState(false);

  const statusMap = {
    TODO: { icon: '○', label: 'To Do' },
    IN_PROGRESS: { icon: '◐', label: 'In Progress' },
    DONE: { icon: '✓', label: 'Done' }
  };

  const handleStatusChange = async () => {
    const statusOrder = ['TODO', 'IN_PROGRESS', 'DONE'];
    const currentIndex = statusOrder.indexOf(task.status);
    const nextStatus = statusOrder[(currentIndex + 1) % statusOrder.length];
    
    setIsUpdating(true);
    try {
      const result = await updateTaskStatus(task.id, nextStatus);
      if (result.success) {
        onStatusChanged();
      } else {
        onError(result.message || 'Failed to update task');
      }
    } catch (error) {
      onError(error.message);
    } finally {
      setIsUpdating(false);
    }
  };

  const handleDelete = async () => {
    if (!confirm('Delete this task?')) return;

    setIsUpdating(true);
    try {
      const result = await deleteTask(task.id);
      if (result.success) {
        onTaskDeleted();
      } else {
        onError(result.message || 'Failed to delete task');
      }
    } catch (error) {
      onError(error.message);
    } finally {
      setIsUpdating(false);
    }
  };

  const currentStatus = statusMap[task.status] || statusMap.TODO;
  const isDone = task.status === 'DONE';

  return (
    <div className={`task-row ${isDone ? 'done' : ''}`}>
      {/* Icon */}
      <span className="task-icon">📝</span>

      {/* Title and Description */}
      <div className="task-content">
        <h3 className="task-title">{task.title}</h3>
        {task.description && (
          <p className="task-description">{task.description}</p>
        )}
      </div>

      {/* Status Circle */}
      <button
        className={`status-circle status-${task.status.toLowerCase()}`}
        onClick={handleStatusChange}
        disabled={isUpdating}
        title={`Click to mark ${currentStatus.label}`}
      >
        {currentStatus.icon}
      </button>

      {/* Delete Button (on hover) */}
      <button
        className="delete-icon"
        onClick={handleDelete}
        disabled={isUpdating}
        title="Delete task"
      >
        🗑️
      </button>
    </div>
  );
}
