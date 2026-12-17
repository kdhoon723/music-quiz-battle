//20241476-김도훈-(2026-12-17)
import { createRoot } from "react-dom/client";
import { BrowserRouter, Navigate, Route, Routes } from "react-router-dom";
import { APP_ROOT } from "./api/client";
import { AccountProvider } from "./account";
import { HomePage } from "./pages/HomePage";
import { LoginPage } from "./pages/LoginPage";
import { MePage } from "./pages/MePage";
import { NewRoomPage } from "./pages/NewRoomPage";
import { RoomPage } from "./pages/RoomPage";
import { SetEditPage } from "./pages/SetEditPage";
import { SetPage } from "./pages/SetPage";
import { SetsPage } from "./pages/SetsPage";
import { SignupPage } from "./pages/SignupPage";
import { SoloPage } from "./pages/solo/SoloPage";
import "./styles/sticker.css";
import "./styles/app.css";

createRoot(document.getElementById("root") as HTMLElement).render(
  <BrowserRouter basename={APP_ROOT || "/"}>
    <AccountProvider>
      <Routes>
        <Route path="/" element={<HomePage />} />
        <Route path="/rooms/new" element={<NewRoomPage />} />
        <Route path="/r/:code" element={<RoomPage />} />
        <Route path="/login" element={<LoginPage />} />
        <Route path="/signup" element={<SignupPage />} />
        <Route path="/me" element={<MePage />} />
        <Route path="/solo/:code" element={<SoloPage />} />
        <Route path="/sets" element={<SetsPage />} />
        <Route path="/sets/:code" element={<SetPage />} />
        <Route path="/sets/:code/edit" element={<SetEditPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </AccountProvider>
  </BrowserRouter>,
);
