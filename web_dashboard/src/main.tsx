import { QueryClientProvider } from '@tanstack/react-query';
import { StrictMode, type ReactNode } from 'react';
import { createRoot } from 'react-dom/client';
import { install, queryClient } from './api/store';
import { practiceId } from './learn/tutorials';
import { App } from './shell/App';
import { applyTheme } from './shell/nav';
import './theme/tokens.css';
import './theme/app.css';

applyTheme();
const show = (page: ReactNode) => createRoot(document.getElementById('root')!).render(<StrictMode><QueryClientProvider client={queryClient}>{page}</QueryClientProvider></StrictMode>);
if (practiceId) {
  // The sample data only loads when somebody practises.
  void import('./learn/Coach').then(async (m) => {
    await m.startPractice();
    show(<m.Practice id={practiceId!} />);
  });
} else {
  install();
  show(<App />);
}
