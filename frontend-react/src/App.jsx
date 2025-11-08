import React, { useState, useEffect } from 'react'
import axios from 'axios'
import './App.css'

function App() {
  const [patients, setPatients] = useState([])
  const [systemStatus, setSystemStatus] = useState('Chargement...')
  const [newPatient, setNewPatient] = useState({
    nom: '', prenom: '', email: '', telephone: '', dateNaissance: '', adresse: ''
  })

  // Test de la connexion backend
  useEffect(() => {
    checkBackendStatus()
  }, [])

  const checkBackendStatus = async () => {
    try {
      const response = await axios.get('http://localhost:8091/actuator/health')
      setSystemStatus(`✅ Backend: ${response.data.status}`)
    } catch (error) {
      setSystemStatus('❌ Backend inaccessible')
    }
  }

  const loadPatients = async () => {
    try {
      const response = await axios.get('http://localhost:8091/api/patients')
      setPatients(response.data)
    } catch (error) {
      console.log('Aucun patient trouvé ou API non configurée')
    }
  }

  const createPatient = async (e) => {
    e.preventDefault()
    try {
      await axios.post('http://localhost:8091/api/patients', newPatient)
      setNewPatient({ nom: '', prenom: '', email: '', telephone: '', dateNaissance: '', adresse: '' })
      loadPatients()
      alert('Patient créé avec succès!')
    } catch (error) {
      alert('Erreur lors de la création du patient. Vérifiez que le backend est configuré.')
    }
  }

  return (
    <div style={{ padding: '20px', fontFamily: 'Arial, sans-serif' }}>
      <header style={{ textAlign: 'center', background: '#2c3e50', color: 'white', padding: '20px', borderRadius: '10px' }}>
        <h1>🏥 eSantéCmr - Système de Gestion Médicale</h1>
        <p>Plateforme de santé numérique pour le Cameroun</p>
        <div style={{ marginTop: '10px', padding: '10px', background: '#34495e', borderRadius: '5px' }}>
          {systemStatus}
        </div>
      </header>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px', marginTop: '20px' }}>
        {/* Formulaire de création */}
        <div style={{ background: '#ecf0f1', padding: '20px', borderRadius: '10px' }}>
          <h2>➕ Nouveau Patient</h2>
          <form onSubmit={createPatient}>
            <input
              type="text" placeholder="Nom" value={newPatient.nom}
              onChange={(e) => setNewPatient({...newPatient, nom: e.target.value})}
              style={{ width: '100%', padding: '10px', margin: '5px 0', border: '1px solid #bdc3c7', borderRadius: '5px' }}
              required
            />
            <input
              type="text" placeholder="Prénom" value={newPatient.prenom}
              onChange={(e) => setNewPatient({...newPatient, prenom: e.target.value})}
              style={{ width: '100%', padding: '10px', margin: '5px 0', border: '1px solid #bdc3c7', borderRadius: '5px' }}
              required
            />
            <input
              type="email" placeholder="Email" value={newPatient.email}
              onChange={(e) => setNewPatient({...newPatient, email: e.target.value})}
              style={{ width: '100%', padding: '10px', margin: '5px 0', border: '1px solid #bdc3c7', borderRadius: '5px' }}
              required
            />
            <input
              type="tel" placeholder="Téléphone" value={newPatient.telephone}
              onChange={(e) => setNewPatient({...newPatient, telephone: e.target.value})}
              style={{ width: '100%', padding: '10px', margin: '5px 0', border: '1px solid #bdc3c7', borderRadius: '5px' }}
              required
            />
            <input
              type="date" value={newPatient.dateNaissance}
              onChange={(e) => setNewPatient({...newPatient, dateNaissance: e.target.value})}
              style={{ width: '100%', padding: '10px', margin: '5px 0', border: '1px solid #bdc3c7', borderRadius: '5px' }}
              required
            />
            <input
              type="text" placeholder="Adresse" value={newPatient.adresse}
              onChange={(e) => setNewPatient({...newPatient, adresse: e.target.value})}
              style={{ width: '100%', padding: '10px', margin: '5px 0', border: '1px solid #bdc3c7', borderRadius: '5px' }}
              required
            />
            <button type="submit" style={{ width: '100%', padding: '12px', background: '#27ae60', color: 'white', border: 'none', borderRadius: '5px', cursor: 'pointer' }}>
              Enregistrer le Patient
            </button>
          </form>
        </div>

        {/* Liste des patients */}
        <div style={{ background: '#ecf0f1', padding: '20px', borderRadius: '10px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h2>📋 Liste des Patients</h2>
            <button onClick={loadPatients} style={{ padding: '10px 15px', background: '#3498db', color: 'white', border: 'none', borderRadius: '5px', cursor: 'pointer' }}>
              🔄 Actualiser
            </button>
          </div>
          <div style={{ maxHeight: '400px', overflowY: 'auto' }}>
            {patients.length > 0 ? (
              patients.map(patient => (
                <div key={patient.id} style={{ background: 'white', padding: '15px', margin: '10px 0', borderRadius: '5px', borderLeft: '4px solid #3498db' }}>
                  <h3>{patient.prenom} {patient.nom}</h3>
                  <p>📧 {patient.email}</p>
                  <p>📞 {patient.telephone}</p>
                  <p>📍 {patient.adresse}</p>
                </div>
              ))
            ) : (
              <p>Aucun patient enregistré</p>
            )}
          </div>
        </div>
      </div>

      {/* Informations système */}
      <div style={{ marginTop: '20px', background: '#34495e', color: 'white', padding: '15px', borderRadius: '10px' }}>
        <h3>🌐 Informations Système</h3>
        <p>Frontend: http://localhost:5173</p>
        <p>Backend: http://localhost:8091</p>
        <p>Base de données: PostgreSQL sur localhost:5433</p>
      </div>
    </div>
  )
}

export default App
