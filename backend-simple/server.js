import express from 'express';
import cors from 'cors';
import { v4 as uuidv4 } from 'uuid';

const app = express();
const PORT = 8090;

app.use(cors());
app.use(express.json());

// Stockage en mémoire
let patients = [
  {
    id: "1",
    nom: "Dupont",
    prenom: "Marie",
    email: "marie.dupont@email.com",
    telephone: "0123456789",
    dateNaissance: "1985-05-15",
    adresse: "123 Rue de Paris, 75001 Paris"
  }
];

let consultations = [];
let factures = [];
let examens = [];

// Middleware de logging
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// === ROUTES PATIENTS ===
app.get('/patients', (req, res) => {
  res.json(patients);
});

app.post('/patients', (req, res) => {
  try {
    const patient = {
      id: uuidv4(),
      ...req.body,
      dateCreation: new Date().toISOString()
    };
    
    patients.push(patient);
    console.log('✅ Patient créé:', patient.nom, patient.prenom);
    res.status(201).json(patient);
  } catch (error) {
    console.error('❌ Erreur création patient:', error);
    res.status(500).json({ error: 'Erreur lors de la création du patient' });
  }
});

app.get('/patients/:id', (req, res) => {
  const patient = patients.find(p => p.id === req.params.id);
  if (!patient) return res.status(404).json({ error: 'Patient non trouvé' });
  res.json(patient);
});

// === ROUTES CONSULTATIONS ===
app.get('/consultations', (req, res) => {
  res.json(consultations);
});

app.post('/consultations', (req, res) => {
  const consultation = {
    id: uuidv4(),
    ...req.body,
    dateCreation: new Date().toISOString()
  };
  consultations.push(consultation);
  console.log('✅ Consultation créée pour patient:', consultation.patientId);
  res.status(201).json(consultation);
});

// === ROUTES FACTURATION ===
app.get('/factures', (req, res) => {
  res.json(factures);
});

app.post('/factures', (req, res) => {
  const facture = {
    id: uuidv4(),
    ...req.body,
    dateCreation: new Date().toISOString(),
    statut: 'EN_ATTENTE'
  };
  factures.push(facture);
  res.status(201).json(facture);
});

// === ROUTES LABORATOIRE ===
app.get('/examens', (req, res) => {
  res.json(examens);
});

app.post('/examens', (req, res) => {
  const examen = {
    id: uuidv4(),
    ...req.body,
    dateCreation: new Date().toISOString(),
    statut: 'EN_ATTENTE'
  };
  examens.push(examen);
  res.status(201).json(examen);
});

// === ROUTES AUTH (simulées) ===
app.post('/auth/login', (req, res) => {
  res.json({ 
    token: 'fake-jwt-token',
    user: {
      id: 1,
      nom: 'Admin',
      prenom: 'System',
      email: 'admin@esante-cmr.com',
      role: 'MEDECIN'
    }
  });
});

app.post('/auth/register', (req, res) => {
  res.json({ 
    message: 'Utilisateur créé avec succès',
    userId: uuidv4()
  });
});

// === ROUTES STATISTIQUES ===
app.get('/statistiques', (req, res) => {
  res.json({
    totalPatients: patients.length,
    totalConsultations: consultations.length,
    totalFactures: factures.length,
    consultationsMois: consultations.filter(c => {
      const date = new Date(c.dateCreation);
      const now = new Date();
      return date.getMonth() === now.getMonth() && date.getFullYear() === now.getFullYear();
    }).length
  });
});

// === HEALTH CHECK ===
app.get('/actuator/health', (req, res) => {
  res.json({ 
    status: 'UP',
    timestamp: new Date().toISOString(),
    services: {
      patients: 'UP',
      consultations: 'UP',
      facturation: 'UP',
      laboratoire: 'UP',
      auth: 'UP'
    }
  });
});

// === ROUTE RACINE ===
app.get('/', (req, res) => {
  res.json({ 
    message: '🚀 Backend eSanté CMR - Service unifié',
    version: '1.0.0',
    endpoints: {
      patients: 'GET/POST /patients',
      consultations: 'GET/POST /consultations',
      factures: 'GET/POST /factures',
      examens: 'GET/POST /examens',
      auth: 'POST /auth/login, POST /auth/register',
      statistiques: 'GET /statistiques',
      health: 'GET /actuator/health'
    }
  });
});

app.listen(PORT, () => {
  console.log(`\n🚀 BACKEND E-SANTÉ CMR DÉMARRÉ`);
  console.log(`📍 URL: http://localhost:${PORT}`);
  console.log(`📋 Patients: ${patients.length} patients chargés`);
  console.log(`🩺 Consultations: ${consultations.length} consultations`);
  console.log(`💳 Factures: ${factures.length} factures`);
  console.log(`🔬 Examens: ${examens.length} examens`);
  console.log(`\n📊 Interface admin: http://localhost:${PORT}`);
  console.log(`🎯 Frontend: http://localhost:5173`);
  console.log(`\n=== PRÊT À RECEVOIR DES REQUÊTES ===\n`);
});
