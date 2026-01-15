import React, { useState } from 'react';

const RoutinesView = () => {
  const routines = [
    {
      id: 1,
      name: 'Matin',
      icon: '🌅',
      tasks: ['Faire le lit', 'Méditation', 'Petit-déjeuner', 'Douche'],
      duration: '50 minutes',
      color: 'morning'
    },
    {
      id: 2,
      name: 'Travail',
      icon: '💼',
      tasks: ['Vérifier emails', 'Planifier le jour', 'Pause déjeuner', 'Résumé'],
      duration: '8 heures',
      color: 'work'
    },
    {
      id: 3,
      name: 'Soir',
      icon: '🌙',
      tasks: ['Rangement', 'Lecture', 'Relaxation', 'Préparation demain'],
      duration: '1 heure',
      color: 'evening'
    },
    {
      id: 4,
      name: 'Fitness',
      icon: '💪',
      tasks: ['Échauffement', 'Cardio', 'Musculation', 'Étirements'],
      duration: '45 minutes',
      color: 'fitness'
    }
  ];

  return (
    <div className="routines-container">
      <h2 className="routines-title">📚 Mes Routines</h2>
      
      <div className="routines-grid">
        {routines.map((routine) => (
          <div key={routine.id} className={`routine-card routine-${routine.color}`}>
            <div className="routine-header">
              <div className="routine-icon">{routine.icon}</div>
              <div className="routine-info">
                <h3 className="routine-name">{routine.name}</h3>
                <p className="routine-duration">⏱️ {routine.duration}</p>
              </div>
            </div>

            <div className="routine-tasks">
              {routine.tasks.map((task, idx) => (
                <div key={idx} className="routine-task-item">
                  <span className="task-dot"></span>
                  <span>{task}</span>
                </div>
              ))}
            </div>

            <button className="routine-btn">Commencer</button>
          </div>
        ))}
      </div>

      {/* Section statistiques routines */}
      <div className="stats-section">
        <h2 className="stats-title">⭐ Routines Favori</h2>
        <div className="favorite-routine">
          <div className="favorite-icon">🌅</div>
          <div className="favorite-info">
            <h4>Routine Matin</h4>
            <p>Votre routine la plus complétée cette semaine</p>
            <div className="favorite-stats">
              <span>5/7 jours</span>
              <span>•</span>
              <span>Streak: 3 jours</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default RoutinesView;
