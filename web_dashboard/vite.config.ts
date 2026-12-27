import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';

const phone = process.env.APOGEE_PHONE ?? 'http://localhost:8090';

export default defineConfig({
  plugins: [react()],
  base: './',
  // Everything is bundled: the phone serves these files with no internet.
  build: { outDir: '../assets/dashboard', emptyOutDir: true, target: 'es2022', chunkSizeWarningLimit: 900, assetsInlineLimit: 0 },
  server: { port: 5199, proxy: { '/api': { target: phone, ws: true, changeOrigin: true, headers: { origin: phone } } } },
});
