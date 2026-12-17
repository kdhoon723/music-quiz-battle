//20241476-김도훈-(2026-12-17)
import react from "@vitejs/plugin-react";
import { defineConfig } from "vite";

// 빌드 결과는 JSP(app.jsp)가 app/app.js, app/app.css 라는 이름으로 부른다.
export default defineConfig(({ command }) => ({
  plugins: [react()],
  base: command === "build" ? "./" : "/eumjal/",
  server: {
    port: 5175,
    strictPort: true,
    proxy: {
      "/eumjal/api": "http://localhost:18490",
      "/eumjal/ws": { target: "ws://localhost:18490", ws: true },
    },
  },
  build: {
    outDir: "../src/main/webapp/app",
    emptyOutDir: true,
    rollupOptions: {
      input: "src/main.tsx",
      output: { entryFileNames: "app.js", assetFileNames: (asset) => (asset.names[0]?.endsWith(".css") ? "app.css" : "[name]-[hash][extname]") },
    },
  },
}));
