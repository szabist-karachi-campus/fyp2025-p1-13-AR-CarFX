import { defineConfig } from 'vite'

export default defineConfig({
  server: {
    host: true,
    port: 5173,
    allowedHosts: ['.ngrok-free.app', 'localhost', '127.0.0.1'], // allow ngrok domains and localhost
  },
})
