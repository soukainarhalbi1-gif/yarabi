import { Home, Mic2, Dumbbell, Volume2, User } from 'lucide-react';
import { useLocation, useNavigate } from 'react-router';

export function BottomNav() {
  const location = useLocation();
  const navigate = useNavigate();

  const navItems = [
    { icon: Home, label: 'Accueil', path: '/' },
    { icon: Mic2, label: 'Conversion', path: '/conversion' },
    { icon: Dumbbell, label: 'Entraînement', path: '/training' },
    { icon: Volume2, label: 'Synthèse', path: '/synthesis' },
    { icon: User, label: 'Profil', path: '/profile' },
  ];

  return (
    <div
      className="fixed bottom-0 left-0 right-0 bg-[rgba(28,37,65,0.95)] backdrop-blur-2xl border-t border-[rgba(166,177,214,0.15)] px-2 py-3"
      style={{
        boxShadow: '0 -4px 24px 0 rgba(0, 0, 0, 0.3)'
      }}
    >
      <div className="flex items-center justify-around max-w-md mx-auto">
        {navItems.map((item) => {
          const Icon = item.icon;
          const isActive = location.pathname === item.path;

          return (
            <button
              key={item.path}
              onClick={() => navigate(item.path)}
              className="flex flex-col items-center gap-1 py-2 px-4 rounded-xl transition-all"
            >
              <div className={`p-2 rounded-xl transition-all ${
                isActive
                  ? 'bg-gradient-to-br from-[#00F0FF] to-[#00FFAA]'
                  : 'bg-transparent'
              }`}>
                <Icon
                  className={`w-5 h-5 transition-colors ${
                    isActive ? 'text-[#0B132B]' : 'text-[#A6B1D6]'
                  }`}
                />
              </div>
              <span className={`text-[10px] transition-colors ${
                isActive ? 'text-[#00F0FF]' : 'text-[#A6B1D6]'
              }`}>
                {item.label}
              </span>
            </button>
          );
        })}
      </div>
    </div>
  );
}
