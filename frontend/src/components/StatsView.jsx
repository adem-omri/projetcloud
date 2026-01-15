import React, { useState, useEffect } from 'react';
import { getTasks } from '../services/api';

const StatsView = () => {
  const [tasks, setTasks] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedDay, setSelectedDay] = useState(null);

  useEffect(() => {
    const loadTasks = async () => {
      try {
        const data = await getTasks();
        setTasks(data);
      } catch (error) {
        console.error('Error loading tasks:', error);
      } finally {
        setLoading(false);
      }
    };
    loadTasks();
  }, []);

  // Calculer les statistiques
  const totalTasks = tasks.length;
  const completedTasks = tasks.filter(t => t.status === 'DONE').length;
  const inProgressTasks = tasks.filter(t => t.status === 'IN_PROGRESS').length;
  const todoTasks = tasks.filter(t => t.status === 'TODO').length;
  const completionRate = totalTasks > 0 ? Math.round((completedTasks / totalTasks) * 100) : 0;

  // Générer la semaine (aujourd'hui en premier, puis les 6 jours précédents)
  const getWeekDays = () => {
    const days = [];
    const today = new Date();
    
    // Ajouter d'abord aujourd'hui
    days.push({
      date: today,
      dayName: today.toLocaleDateString('fr-FR', { weekday: 'short' }),
      dayNum: today.getDate(),
      isToday: true
    });
    
    // Puis les 6 jours précédents
    for (let i = 1; i <= 6; i++) {
      const date = new Date(today);
      date.setDate(date.getDate() - i);
      days.push({
        date: date,
        dayName: date.toLocaleDateString('fr-FR', { weekday: 'short' }),
        dayNum: date.getDate(),
        isToday: false
      });
    }
    return days;
  };

  const weekDays = getWeekDays();

  return (
    <div className="stats-container">
      {/* Mini-calendrier hebdomadaire */}
      <div className="stats-section">
        <h2 className="stats-title">📅 Votre Semaine</h2>
        <div className="week-calendar">
          {weekDays.map((day, idx) => (
            <div 
              key={idx} 
              className={`week-day ${day.isToday && selectedDay === null ? 'today' : ''} ${selectedDay === idx ? 'selected' : ''}`}
              onClick={() => setSelectedDay(idx)}
            >
              <div className="day-name">{day.dayName}</div>
              <div className="day-num">{day.dayNum}</div>
              <div className="day-indicator"></div>
            </div>
          ))}
        </div>
      </div>

      {/* Statistiques principales */}
      <div className="stats-section">
        <h2 className="stats-title">📊 Votre Progression</h2>
        
        {/* Barre de progression circulaire */}
        <div className="stats-grid">
          <div className="stat-card progress-card">
            <div className="circular-progress">
              <svg viewBox="0 0 100 100">
                <circle cx="50" cy="50" r="45" className="progress-bg"></circle>
                <circle
                  cx="50"
                  cy="50"
                  r="45"
                  className="progress-fill"
                  style={{
                    strokeDasharray: `${2 * Math.PI * 45}`,
                    strokeDashoffset: `${2 * Math.PI * 45 * (1 - completionRate / 100)}`
                  }}
                ></circle>
              </svg>
              <div className="progress-text">
                <div className="progress-percent">{completionRate}%</div>
                <div className="progress-label">Complété</div>
              </div>
            </div>
          </div>

          {/* Cartes de statistiques */}
          <div className="stat-card stat-blue">
            <div className="stat-icon">✅</div>
            <div className="stat-value">{completedTasks}</div>
            <div className="stat-label">Complétées</div>
          </div>

          <div className="stat-card stat-orange">
            <div className="stat-icon">⏳</div>
            <div className="stat-value">{inProgressTasks}</div>
            <div className="stat-label">En cours</div>
          </div>

          <div className="stat-card stat-gray">
            <div className="stat-icon">📝</div>
            <div className="stat-value">{todoTasks}</div>
            <div className="stat-label">À faire</div>
          </div>
        </div>
      </div>

      {/* Résumé hebdomadaire */}
      <div className="stats-section">
        <h2 className="stats-title">📈 Résumé</h2>
        <div className="summary-card">
          <div className="summary-item">
            <span className="summary-label">Tâches totales</span>
            <span className="summary-value">{totalTasks}</span>
          </div>
        </div>
      </div>

      {loading && <div className="loading-message">Chargement des statistiques...</div>}
    </div>
  );
};

export default StatsView;
