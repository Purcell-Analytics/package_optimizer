import axios from 'axios';
import type { SortRequest, SortResponse } from './types';

const API_BASE_URL = import.meta.env.VITE_API_URL ||
  (import.meta.env.PROD ? '' : 'http://localhost:8000');

export const api = {
  sortPackages: async (request: SortRequest): Promise<SortResponse> => {
    const response = await axios.post<SortResponse>(
      `${API_BASE_URL}/packages/sort/`,
      request
    );
    return response.data;
  },
};
