import { Mic, Zap, TrendingUp, Play } from 'lucide-react';
import { GlassCard } from './GlassCard';
import { motion } from 'motion/react';

export function Dashboard() {
  const intelligibilityScore = 72;

  const recentSessions = [
    { id: 1, duration: '2:34', date: 'Aujourd\'hui 14:30' },
    { id: 2, duration: '1:45', date: 'Aujourd\'hui 10:15' },
    { id: 3, duration: '3:12', date: 'Hier 16:20' },
  ];

  return (
    <div className="h-screen bg-[#0B132B] overflow-y-auto pb-24">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-[#FFFFFF] text-[28px] font-semibold">Bonjour, Marie</h1>
            <p className="text-[#A6B1D6] text-[14px] mt-1">Comment vous sentez-vous aujourd'hui ?</p>
          </div>
          <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#00F0FF] to-[#00FFAA] flex items-center justify-center text-[#0B132B] font-semibold">
            M
          </div>
        </div>
      </div>

      {/* Intelligibility Ring */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider mb-1">Intelligibilité vocale</p>
              <div className="text-[#FFFFFF] text-[36px] font-bold">{intelligibilityScore}%</div>
              <div className="flex items-center gap-1 mt-1">
                <TrendingUp className="w-4 h-4 text-[#00FFAA]" />
                <span className="text-[#00FFAA] text-[12px]">+8% cette semaine</span>
              </div>
            </div>
            <div className="relative w-28 h-28">
              <svg className="w-full h-full transform -rotate-90">
                <circle
                  cx="56"
                  cy="56"
                  r="48"
                  stroke="rgba(166, 177, 214, 0.2)"
                  strokeWidth="8"
                  fill="none"
                />
                <circle
                  cx="56"
                  cy="56"
                  r="48"
                  stroke="url(#gradient)"
                  strokeWidth="8"
                  fill="none"
                  strokeDasharray={`${2 * Math.PI * 48}`}
                  strokeDashoffset={`${2 * Math.PI * 48 * (1 - intelligibilityScore / 100)}`}
                  strokeLinecap="round"
                />
                <defs>
                  <linearGradient id="gradient" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" stopColor="#00F0FF" />
                    <stop offset="100%" stopColor="#00FFAA" />
                  </linearGradient>
                </defs>
              </svg>
            </div>
          </div>
        </GlassCard>
      </div>

      {/* Hero AI Button */}
      <div className="px-6 mb-6">
        <GlassCard className="p-8 bg-gradient-to-br from-[rgba(0,240,255,0.15)] to-[rgba(0,255,170,0.15)] border-[rgba(0,240,255,0.3)]">
          <div className="flex flex-col items-center text-center">
            <motion.div
              animate={{
                scale: [1, 1.05, 1],
                boxShadow: [
                  '0 0 0 0 rgba(0, 240, 255, 0.7)',
                  '0 0 0 20px rgba(0, 240, 255, 0)',
                  '0 0 0 0 rgba(0, 240, 255, 0)'
                ]
              }}
              transition={{
                duration: 2,
                repeat: Infinity,
                ease: 'easeInOut'
              }}
              className="w-24 h-24 rounded-full bg-gradient-to-br from-[#00F0FF] to-[#00FFAA] flex items-center justify-center mb-4 cursor-pointer"
            >
              <Mic className="w-12 h-12 text-[#0B132B]" />
            </motion.div>
            <h3 className="text-[#FFFFFF] text-[18px] font-semibold mb-2">Appuyez pour clarifier ma voix</h3>
            <p className="text-[#A6B1D6] text-[14px]">L'IA transformera votre voix en temps réel</p>
          </div>
        </GlassCard>
      </div>

      {/* Recent Sessions */}
      <div className="px-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-[#FFFFFF] text-[18px] font-semibold">Sessions récentes</h2>
          <button className="text-[#00F0FF] text-[14px]">Tout voir</button>
        </div>
        <div className="flex gap-3 overflow-x-auto pb-2">
          {recentSessions.map((session) => (
            <GlassCard key={session.id} className="p-4 min-w-[140px] flex-shrink-0">
              <div className="flex items-center gap-2 mb-2">
                <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#00F0FF]/20 to-[#00FFAA]/20 flex items-center justify-center">
                  <Zap className="w-5 h-5 text-[#00F0FF]" />
                </div>
                <Play className="w-4 h-4 text-[#FFFFFF] ml-auto" />
              </div>
              <p className="text-[#FFFFFF] text-[16px] font-semibold">{session.duration}</p>
              <p className="text-[#A6B1D6] text-[11px] mt-1">{session.date}</p>
              <div className="mt-2 px-2 py-1 bg-[rgba(0,255,170,0.15)] rounded-full inline-block">
                <span className="text-[#00FFAA] text-[10px] font-medium">Converti</span>
              </div>
            </GlassCard>
          ))}
        </div>
      </div>
    </div>
  );
}
