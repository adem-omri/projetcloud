import React from 'react';
import TaskItem from './TaskItem';

export default function TaskList({
  tasks,
  isLoading,
  onStatusChanged,
  onTaskDeleted,
  onError
}) {
  if (isLoading) {
    return (
      <div className="empty-state">
        <p>Loading tasks...</p>
      </div>
    );
  }

  if (!tasks || tasks.length === 0) {
    return (
      <div className="empty-state">
        <p style={{ fontSize: '3rem', marginBottom: '1rem' }}>📋</p>
        <p>No tasks yet. Create your first task!</p>
      </div>
    );
  }

  // Sort tasks: DONE last, others by created_at
  const sortedTasks = [...tasks].sort((a, b) => {
    if (a.status === 'DONE' && b.status !== 'DONE') return 1;
    if (a.status !== 'DONE' && b.status === 'DONE') return -1;
    return new Date(b.created_at) - new Date(a.created_at);
  });

  return (
    <div className="task-list">
      {sortedTasks.map((task) => (
        <TaskItem
          key={task.id}
          task={task}
          onStatusChanged={onStatusChanged}
          onTaskDeleted={onTaskDeleted}
          onError={onError}
        />
      ))}
    </div>
  );
}
