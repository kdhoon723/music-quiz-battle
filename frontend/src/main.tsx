//20241476-김도훈-(2026-12-17)
import { createRoot } from "react-dom/client";
import { BrowserRouter, Navigate, Route, Routes } from "react-router-dom";
import { APP_ROOT } from "./api/client";
import { HomePage } from "./pages/HomePage";
import { NewRoomPage } from "./pages/NewRoomPage";
import { RoomPage } from "./pages/RoomPage";
import "./styles/sticker.css";
import "./styles/app.css";

createRoot(document.getElementById("root") as HTMLElement).render(
  <BrowserRouter basename={APP_ROOT || "/"}>
    <Routes>
      <Route path="/" element={<HomePage />} />
      <Route path="/rooms/new" element={<NewRoomPage />} />
      <Route path="/r/:code" element={<RoomPage />} />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  </BrowserRouter>,
);
