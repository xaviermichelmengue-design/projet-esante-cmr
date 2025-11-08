const API_BASE_URL = 'http://localhost:8090';

export const apiService = {
  async getPatients() {
    const response = await fetch(`${API_BASE_URL}/patients`);
    return await response.json();
  },

  async createPatient(patientData) {
    const response = await fetch(`${API_BASE_URL}/patients`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(patientData),
    });
    
    if (!response.ok) {
      throw new Error('Erreur création patient');
    }
    
    return await response.json();
  },

  async getConsultations() {
    const response = await fetch(`${API_BASE_URL}/consultations`);
    return await response.json();
  },

  async createConsultation(consultationData) {
    const response = await fetch(`${API_BASE_URL}/consultations`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(consultationData),
    });
    return await response.json();
  }
};

export default apiService;
