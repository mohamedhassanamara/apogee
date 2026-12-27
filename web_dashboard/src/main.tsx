import { QueryClientProvider } from '@tanstack/react-query';
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { install, queryClient } from './api/store';
import { App } from './shell/App';
import { applyTheme } from './shell/nav';
import './theme/tokens.css';
import './theme/app.css';

applyTheme();
install();
createRoot(document.getElementById('root')!).render(<StrictMode><QueryClientProvider client={queryClient}><App /></QueryClientProvider></StrictMode>);
