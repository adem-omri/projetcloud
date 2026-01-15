import React, { useState, useEffect } from 'react';

const MyRoutinesView = () => {
  const [routines, setRoutines] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [expandedId, setExpandedId] = useState(null);

  // Récupérer les routines du backend
  useEffect(() => {
    fetchRoutines();
  }, []);

  const fetchRoutines = async () => {
    try {
      setLoading(true);
      setError(null);
      const response = await fetch('/api/routines');
      
      if (!response.ok) {
        throw new Error('Erreur réseau');
      }
      
      const data = await response.json();
      setRoutines(data);
    } catch (err) {
      setError('Serveur hors ligne');
      console.error('Erreur fetch routines:', err);
    } finally {
      setLoading(false);
    }
  };

  // Calculer le pourcentage de complétion
  const getCompletionPercentage = (tasks) => {
    if (!tasks || tasks.length === 0) return 0;
    const completed = tasks.filter(t => t.completed).length;
    return Math.round((completed / tasks.length) * 100);
  };

  // Supprimer une routine
  const handleDelete = async (id, e) => {
    e.stopPropagation();
    
    if (!confirm('Êtes-vous sûr de vouloir supprimer cette routine ?')) {
      return;
    }

    try {
      const response = await fetch(`/api/routines/${id}`, {
        method: 'DELETE'
      });

      if (!response.ok) {
        throw new Error('Erreur lors de la suppression');
      }

      setRoutines(routines.filter(r => r.id !== id));
    } catch (err) {
      console.error('Erreur suppression:', err);
      alert('Impossible de supprimer la routine');
    }
  };

  // Basculer l'expansion des détails
  const toggleExpanded = (id) => {
    setExpandedId(expandedId === id ? null : id);
  };

  // Afficher le message d'erreur
  if (error) {
    return (
      <div className="routines-container">
        <div className="error-alert">
          <span className="error-icon">⚠️</span>
          <span className="error-text">{error}</span>
        </div>
        <button className="retry-btn" onClick={fetchRoutines}>
          Réessayer
        </button>
      </div>
    );
  }

  // Afficher le chargement
  if (loading) {
    return (
      <div className="routines-container">
        <div className="loading-spinner">
          <div className="spinner"></div>
          <p>Chargement des routines...</p>
        </div>
      </div>
    );
  }

  // Afficher les routines
  return (
    <div className="routines-container">
      <div className="routines-header">
        <h2>Mes Routines</h2>
        <p className="routines-count">{routines.length} routine(s)</p>
      </div>

      {routines.length === 0 ? (
        <div className="empty-state">
          <div className="empty-icon">📋</div>
          <p>Aucune routine créée</p>
          <p className="empty-subtitle">Créez votre première routine pour commencer</p>
        </div>
      ) : (
        <div className="my-routines-grid">
          {routines.map((routine) => {
            const tasks = routine.tasks || [];
            const completion = getCompletionPercentage(tasks);
            const isExpanded = expandedId === routine.id;

            return (
              <div
                key={routine.id}
                className={`routine-card ${isExpanded ? 'expanded' : ''}`}
                onClick={() => toggleExpanded(routine.id)}
              >
                {/* En-tête de la carte */}
                <div className="routine-card-header">
                  <div className="routine-info">
                    <h3 className="routine-name">{routine.name}</h3>
                    <span className="routine-task-count">{tasks.length} tâche(s)</span>
                  </div>
                  <button
                    className="delete-btn"
                    title="Supprimer cette routine"
                    onClick={(e) => handleDelete(routine.id, e)}
                  >
                    🗑️
                  </button>
                </div>

                {/* Barre de progression */}
                <div className="progress-section">
                  <div className="progress-bar">
                    <div
                      className="progress-fill"
                      style={{ width: `${completion}%` }}
                    ></div>
                  </div>
                  <span className="progress-text">{completion}%</span>
                </div>

                {/* Détails des tâches (développable) */}
                {isExpanded && tasks.length > 0 && (
                  <div className="routine-tasks">
                    <div className="tasks-divider"></div>
                    <ul className="tasks-list">
                      {tasks.map((task) => (
                        <li key={task.id} className={`task-item ${task.completed ? 'completed' : ''}`}>
                          <span className="task-checkbox">
                            {task.completed ? '✓' : '○'}
                          </span>
                          <span className="task-title">{task.title}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                )}

                {/* Indicateur d'expansion */}
                {tasks.length > 0 && (
                  <div className="expand-indicator">
                    <span className={`arrow ${isExpanded ? 'up' : 'down'}`}>▼</span>
                  </div>
                )}
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};

export default MyRoutinesView;
