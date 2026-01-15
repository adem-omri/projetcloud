import React, { useState, useEffect } from 'react';
import TaskForm from './components/TaskForm';
import TaskList from './components/TaskList';
import StatsView from './components/StatsView';
import RoutinesView from './components/RoutinesView';
import MyRoutinesView from './components/MyRoutinesView';
import SettingsView from './components/SettingsView';
import { getTasks } from './services/api';
import './styles/app.css';

export default function App() {
  const [tasks, setTasks] = useState([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);
  const [showForm, setShowForm] = useState(false);
  const [showSettings, setShowSettings] = useState(false);
  const [activeNav, setActiveNav] = useState('tasks');
  const [userAvatar, setUserAvatar] = useState('👤');

  const loadTasks = async () => {
    setIsLoading(true);
    setError(null);
    try {
      const result = await getTasks();
      if (result.success) {
        setTasks(result.data);
      } else {
        setError(result.message || 'Failed to load tasks');
      }
    } catch (err) {
      setError('Unable to connect to the server. Make sure the backend is running.');
      console.error('Error loading tasks:', err);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    loadTasks();
    // Charger l'avatar depuis localStorage
    const savedAvatar = localStorage.getItem('userAvatar');
    if (savedAvatar) {
      setUserAvatar(savedAvatar);
    }
  }, []);

  const handleTaskAdded = () => {
    setShowForm(false);
    loadTasks();
  };

  const handleStatusChanged = () => {
    loadTasks();
  };

  const handleTaskDeleted = () => {
    loadTasks();
  };

  const handleError = (errorMessage) => {
    setError(errorMessage);
    setTimeout(() => setError(null), 5000);
  };

  const completedCount = tasks.filter(t => t.status === 'DONE').length;
  const totalCount = tasks.length;

  return (
    <div className="app-container">
      <div className="mobile-frame">
        {/* Header */}
        <header className="mobile-header">
          <div className="header-left">
            <button 
              className="avatar-btn" 
              title="Settings"
              onClick={() => setShowSettings(true)}
            >
              {userAvatar}
            </button>
          </div>
          <div className="header-center">
            <h1>Daily Tasks</h1>
            {totalCount > 0 && (
              <p className="progress-text">{completedCount} of {totalCount} done</p>
            )}
          </div>
          <div className="header-right">
            <button 
              className="icon-btn" 
              title="Settings"
              onClick={() => setShowSettings(true)}
            >⚙️</button>
          </div>
        </header>

        {/* Error Banner */}
        {error && <div className="error-banner">{error}</div>}

        {/* Content Area - Dynamic based on activeNav */}
        <div className="content-area">
          {activeNav === 'tasks' && (
            <div className="task-scroll-area">
              {/* Floating Add Task Button */}
              <button 
                className="fab-button"
                onClick={() => setShowForm(true)}
                title="Add Task"
              >
                <span className="fab-icon">+</span>
              </button>

              <TaskList
                tasks={tasks}
                isLoading={isLoading}
                onStatusChanged={handleStatusChanged}
                onTaskDeleted={handleTaskDeleted}
                onError={handleError}
              />
            </div>
          )}
          
          {activeNav === 'tracking' && <StatsView />}
          {activeNav === 'routines' && <MyRoutinesView />}
        </div>

        {/* Bottom Navigation Bar */}
        <nav className="bottom-nav">
          <button 
            className={`nav-item ${activeNav === 'tracking' ? 'active' : ''}`}
            onClick={() => setActiveNav('tracking')}
            title="Tracking"
          >
            <span className="nav-icon">📊</span>
            <span className="nav-label">Suivi</span>
          </button>
          
          <button 
            className={`nav-item home-btn ${activeNav === 'tasks' ? 'active' : ''}`}
            onClick={() => setActiveNav('tasks')}
            title="Home"
          >
            <span className="home-icon">🏠</span>
          </button>
          
          <button 
            className={`nav-item ${activeNav === 'routines' ? 'active' : ''}`}
            onClick={() => setActiveNav('routines')}
            title="My Routines"
          >
            <span className="nav-icon">📚</span>
            <span className="nav-label">Mes Routines</span>
          </button>
        </nav>
      </div>

      {/* Modal Form */}
      {showForm && (
        <div className="modal-overlay" onClick={() => setShowForm(false)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <div className="modal-header">
              <h2>Add New Task</h2>
              <button 
                className="close-btn"
                onClick={() => setShowForm(false)}
              >
                ✕
              </button>
            </div>
            <TaskForm 
              onTaskAdded={handleTaskAdded} 
              onError={handleError}
              onCancel={() => setShowForm(false)}
            />
          </div>
        </div>
      )}

      {/* Settings Modal */}
      {showSettings && (
        <div className="modal-overlay" onClick={() => setShowSettings(false)}>
          <div className="modal-content settings-modal" onClick={(e) => e.stopPropagation()}>
            <SettingsView onClose={() => setShowSettings(false)} />
          </div>
        </div>
      )}
    </div>
  );
}
