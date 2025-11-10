import axios from 'axios';

const API_URL = 'http://localhost:3001';

export const fetchLands = async () => {
  const response = await axios.get(`${API_URL}/land-requests`);
  return response.data;
};

export const fetchLandById = async (id) => {
  const response = await axios.get(`${API_URL}/land-requests/${id}`);
  return response.data;
};

export const fetchUsers = async () => {
  const response = await axios.get(`${API_URL}/users`);
  return response.data;
};

export const updateLandStatus = async (id, status) => {
  const response = await axios.patch(`${API_URL}/land-requests/${id}`, { status });
  return response.data;
};