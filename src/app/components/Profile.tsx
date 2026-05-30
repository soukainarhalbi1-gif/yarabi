import { User, Settings, Award, BarChart3, Bell, HelpCircle, LogOut, ChevronRight, Trophy, Flame, Calendar } from 'lucide-react';
import { GlassCard } from './GlassCard';
import { motion } from 'motion/react';

export function Profile() {
  const stats = [
    { label: 'Jours actifs', value: '24', icon: Calendar, color: 'from-[#00F0FF] to-[#00FFAA]' },
    { label: 'Série actuelle', value: '7', icon: Flame, color: 'from-[#FFB86C] to-[#FF6B6B]' },
    { label: 'Médailles', value: '12', icon: Trophy, color: 'from-[#FFD700] to-[#FFA500]' },
  ];

  const progressData = [
    { week: 'S1', score: 58 },
    { week: 'S2', score: 62 },
    { week: 'S3', score: 67 },
    { week: 'S4', score: 72 },
  ];

  const menuItems = [
    { icon: Settings, label: 'Paramètres', badge: null },
    { icon: Bell, label: 'Notifications', badge: '3' },
    { icon: Award, label: 'Mes récompenses', badge: null },
    { icon: BarChart3, label: 'Statistiques détaillées', badge: null },
    { icon: HelpCircle, label: 'Aide & Support', badge: null },
  ];

  return (
    <div className="h-screen bg-[#0B132B] overflow-y-auto pb-24">
      {/* Header with Profile */}
      <div className="px-6 pt-12 pb-6">
        <div className="flex flex-col items-center text-center mb-6">
          <div className="relative mb-4">
            <div className="w-24 h-24 rounded-full bg-gradient-to-br from-[#00F0FF] to-[#00FFAA] flex items-center justify-center text-[#0B132B] text-[32px] font-bold">
              M
            </div>
            <motion.div
              animate={{ rotate: 360 }}
              transition={{ duration: 3, repeat: Infinity, ease: 'linear' }}
              className="absolute -top-1 -right-1 w-8 h-8 rounded-full bg-gradient-to-br from-[#FFD700] to-[#FFA500] flex items-center justify-center"
            >
              <Trophy className="w-4 h-4 text-[#0B132B]" />
            </motion.div>
          </div>
          <h1 className="text-[#FFFFFF] text-[24px] font-semibold">Marie Dupont</h1>
          <p className="text-[#A6B1D6] text-[14px] mt-1">marie.dupont@email.com</p>
          <div className="mt-3 px-4 py-1.5 bg-gradient-to-r from-[rgba(0,240,255,0.2)] to-[rgba(0,255,170,0.2)] rounded-full border border-[rgba(0,240,255,0.3)]">
            <span className="text-[#00F0FF] text-[12px] font-medium">Membre Premium</span>
          </div>
        </div>
      </div>

      {/* Stats Grid */}
      <div className="px-6 mb-6">
        <div className="grid grid-cols-3 gap-3">
          {stats.map((stat, idx) => {
            const Icon = stat.icon;
            return (
              <motion.div
                key={stat.label}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: idx * 0.1 }}
              >
                <GlassCard className="p-4 flex flex-col items-center text-center">
                  <div className={`w-10 h-10 rounded-full bg-gradient-to-br ${stat.color} bg-opacity-20 flex items-center justify-center mb-2`}>
                    <Icon className="w-5 h-5 text-[#FFFFFF]" />
                  </div>
                  <div className="text-[#FFFFFF] text-[20px] font-bold">{stat.value}</div>
                  <p className="text-[#A6B1D6] text-[10px] mt-1 leading-tight">{stat.label}</p>
                </GlassCard>
              </motion.div>
            );
          })}
        </div>
      </div>

      {/* Progress Chart */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6">
          <div className="flex items-center justify-between mb-4">
            <div>
              <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider">Progression</p>
              <h3 className="text-[#FFFFFF] text-[18px] font-semibold mt-1">Ce mois-ci</h3>
            </div>
            <div className="text-right">
              <div className="text-[#00FFAA] text-[24px] font-bold">+14%</div>
              <p className="text-[#A6B1D6] text-[11px]">Amélioration</p>
            </div>
          </div>

          {/* Simple Bar Chart */}
          <div className="flex items-end justify-between gap-3 h-32">
            {progressData.map((data, idx) => (
              <div key={data.week} className="flex-1 flex flex-col items-center gap-2">
                <motion.div
                  initial={{ height: 0 }}
                  animate={{ height: `${data.score}%` }}
                  transition={{ delay: idx * 0.1, duration: 0.5 }}
                  className="w-full rounded-t-lg bg-gradient-to-t from-[#00F0FF] to-[#00FFAA] relative"
                >
                  <div className="absolute -top-6 left-1/2 transform -translate-x-1/2 text-[#FFFFFF] text-[12px] font-semibold">
                    {data.score}
                  </div>
                </motion.div>
                <span className="text-[#A6B1D6] text-[11px]">{data.week}</span>
              </div>
            ))}
          </div>
        </GlassCard>
      </div>

      {/* Achievements */}
      <div className="px-6 mb-6">
        <h2 className="text-[#FFFFFF] text-[18px] font-semibold mb-4">Dernières récompenses</h2>
        <div className="flex gap-3 overflow-x-auto pb-2">
          {[
            { title: 'Première semaine', icon: '🎯', color: 'from-[#00F0FF] to-[#00FFAA]' },
            { title: 'Série de 7 jours', icon: '🔥', color: 'from-[#FFB86C] to-[#FF6B6B]' },
            { title: '50 exercices', icon: '💪', color: 'from-[#BD93F9] to-[#FF79C6]' },
            { title: 'Progression parfaite', icon: '⭐', color: 'from-[#FFD700] to-[#FFA500]' },
          ].map((achievement, idx) => (
            <GlassCard key={idx} className="p-4 min-w-[120px] flex-shrink-0">
              <div className={`w-12 h-12 rounded-full bg-gradient-to-br ${achievement.color} flex items-center justify-center text-[24px] mb-2`}>
                {achievement.icon}
              </div>
              <p className="text-[#FFFFFF] text-[12px] font-medium leading-tight">{achievement.title}</p>
            </GlassCard>
          ))}
        </div>
      </div>

      {/* Menu Items */}
      <div className="px-6 mb-6">
        <div className="space-y-2">
          {menuItems.map((item, idx) => {
            const Icon = item.icon;
            return (
              <GlassCard
                key={idx}
                className="p-4 flex items-center justify-between cursor-pointer hover:bg-[rgba(28,37,65,0.9)] transition-colors"
              >
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-[rgba(0,240,255,0.15)] flex items-center justify-center">
                    <Icon className="w-5 h-5 text-[#00F0FF]" />
                  </div>
                  <span className="text-[#FFFFFF] text-[14px]">{item.label}</span>
                </div>
                <div className="flex items-center gap-2">
                  {item.badge && (
                    <div className="px-2 py-0.5 rounded-full bg-[#FF6B6B] text-[#FFFFFF] text-[11px] font-semibold">
                      {item.badge}
                    </div>
                  )}
                  <ChevronRight className="w-5 h-5 text-[#A6B1D6]" />
                </div>
              </GlassCard>
            );
          })}
        </div>
      </div>

      {/* Logout Button */}
      <div className="px-6 mb-6">
        <button className="w-full flex items-center justify-center gap-2 p-4 rounded-[20px] border border-[rgba(255,107,107,0.3)] text-[#FF6B6B] hover:bg-[rgba(255,107,107,0.1)] transition-colors">
          <LogOut className="w-5 h-5" />
          <span className="text-[14px] font-medium">Déconnexion</span>
        </button>
      </div>
    </div>
  );
}
