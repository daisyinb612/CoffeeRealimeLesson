import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vite';

export default defineConfig({
  build: {
    rollupOptions: {
      input: {
        review: fileURLToPath(new URL('./index.html', import.meta.url)),
        watch: fileURLToPath(new URL('./watch.html', import.meta.url)),
      },
    },
  },
});
