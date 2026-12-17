//20241476-김도훈-(2026-12-17)
import react from "@vitejs/plugin-react";
import { defineConfig, type ProxyOptions } from "vite";

const LIVE = "https://music-quiz-battle.kdhoon.me";
// 배포한 서버에는 주소 앞에 /eumjal 이 없다
const live: ProxyOptions = { target: LIVE, changeOrigin: true, ws: true, rewrite: (path) => path.replace(/^\/eumjal/, "") };

// 빌드 결과는 JSP(app.jsp)가 app/app.js, app/app.css 라는 이름으로 부른다.
// npm run dev 는 내 컴퓨터의 Tomcat(18490)에, npm run dev:live 는 배포한 서버에 이어진다.
export default defineConfig(({ command, mode }) => ({
  plugins: [react()],
  base: command === "build" ? "./" : "/eumjal/",
  server: {
    port: 5175,
    strictPort: true,
    proxy: mode === "live"
      ? { "/eumjal/api": live, "/eumjal/ws": live }
      : { "/eumjal/api": "http://localhost:18490", "/eumjal/ws": { target: "ws://localhost:18490", ws: true } },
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
