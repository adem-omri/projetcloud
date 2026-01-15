import React, { useState, useEffect } from 'react';

const SettingsView = ({ onClose }) => {
  const [avatar, setAvatar] = useState('👤');
  const [showAvatarPicker, setShowAvatarPicker] = useState(false);

  const avatarOptions = ['👤', '😊', '🚀', '💻', '🌟', '🎯', '⚡'];

  useEffect(() => {
    // Charger l'avatar depuis localStorage
    const savedAvatar = localStorage.getItem('userAvatar');
    if (savedAvatar) {
      setAvatar(savedAvatar);
    }
  }, []);

  const handleAvatarChange = (newAvatar) => {
    setAvatar(newAvatar);
    localStorage.setItem('userAvatar', newAvatar);
    setShowAvatarPicker(false);
  };

  return (
    <div className="settings-container">
      <div className="settings-header">
        <h2>Paramètres</h2>
        <button className="settings-close" onClick={onClose}>✕</button>
      </div>

      {/* Avatar & Utilisateur */}
      <section className="settings-section user-section">
        <div className="user-avatar-wrapper">
          <div 
            className="user-avatar clickable"
            onClick={() => setShowAvatarPicker(!showAvatarPicker)}
            title="Cliquez pour changer l'avatar"
          >
            {avatar}
          </div>
          <div className="avatar-hint">👆 Cliquez pour changer</div>
        </div>
        <div className="user-info">
          <h3>Daily Task App</h3>
          <p>Bienvenue!</p>
        </div>
      </section>

      {/* Avatar Picker */}
      {showAvatarPicker && (
        <section className="settings-section avatar-picker-section">
          <h3 className="settings-section-title">Choisissez un avatar</h3>
          <div className="avatar-picker">
            {avatarOptions.map((emoji) => (
              <button
                key={emoji}
                className={`avatar-option ${avatar === emoji ? 'selected' : ''}`}
                onClick={() => handleAvatarChange(emoji)}
              >
                {emoji}
              </button>
            ))}
          </div>
        </section>
      )}

      {/* À Propos */}
      <section className="settings-section about-section">
        <h3 className="settings-section-title">ℹ️ À Propos</h3>
        
        <div className="about-content">
          <div className="about-version">
            <span className="label">Version</span>
            <span className="value">2.0.0</span>
          </div>
          
          <div className="about-version">
            <span className="label">Créé par</span>
            <span className="value creators">Adam Aziz & Adem</span>
          </div>
          
          <div className="about-version">
            <span className="label">Date</span>
            <span className="value">15 Janvier 2026</span>
          </div>
        </div>

        <div className="about-description">
          <p>Une application moderne pour gérer vos tâches quotidiennes et vos routines.</p>
          <p>Design minimaliste • Pas de dépendances externes • 100% React + CSS</p>
        </div>
      </section>
    </div>
  );
};

export default SettingsView;
