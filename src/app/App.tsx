import { BrowserRouter, Routes, Route } from 'react-router';
import { Dashboard } from './components/Dashboard';
import { VoiceConversion } from './components/VoiceConversion';
import { VocalTraining } from './components/VocalTraining';
import { TTSSynthesis } from './components/TTSSynthesis';
import { Profile } from './components/Profile';
import { BottomNav } from './components/BottomNav';

export default function App() {
  return (
    <BrowserRouter>
      <div className="size-full max-w-md mx-auto relative bg-[#0B132B]">
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/conversion" element={<VoiceConversion />} />
          <Route path="/training" element={<VocalTraining />} />
          <Route path="/synthesis" element={<TTSSynthesis />} />
          <Route path="/profile" element={<Profile />} />
        </Routes>
        <BottomNav />
      </div>
    </BrowserRouter>
  );
}