import { Volume2, Mic, CheckCircle2, AlertCircle } from 'lucide-react';
import { GlassCard } from './GlassCard';
import { motion } from 'motion/react';

export function VocalTraining() {
  const targetPhrase = "Le chat dort sur le tapis";
  const words = [
    { text: 'Le', status: 'good' },
    { text: 'chat', status: 'good' },
    { text: 'dort', status: 'warning' },
    { text: 'sur', status: 'good' },
    { text: 'le', status: 'good' },
    { text: 'tapis', status: 'warning' },
  ];

  const exercises = [
    { id: 1, title: 'Exercice de respiration', completed: true },
    { id: 2, title: 'Voyelles prolongées', completed: true },
    { id: 3, title: 'Consonnes difficiles', completed: false },
    { id: 4, title: 'Phrases complexes', completed: false },
  ];

  return (
    <div className="h-screen bg-[#0B132B] overflow-y-auto pb-24">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <h1 className="text-[#FFFFFF] text-[24px] font-semibold">Entraînement vocal</h1>
        <p className="text-[#A6B1D6] text-[14px] mt-1">Rééducation guidée par IA</p>
      </div>

      {/* Target Phrase */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6">
          <div className="flex items-center justify-between mb-4">
            <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider">Phrase à répéter</p>
            <button className="p-2 rounded-full bg-[rgba(0,240,255,0.15)] hover:bg-[rgba(0,240,255,0.25)] transition-colors">
              <Volume2 className="w-5 h-5 text-[#00F0FF]" />
            </button>
          </div>
          <p className="text-[#FFFFFF] text-[20px] font-medium leading-relaxed">
            {targetPhrase}
          </p>
        </GlassCard>
      </div>

      {/* AI Feedback */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6">
          <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider mb-4">Retour IA - Votre prononciation</p>
          <div className="flex flex-wrap gap-2">
            {words.map((word, idx) => (
              <motion.span
                key={idx}
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: idx * 0.1 }}
                className={`px-4 py-2 rounded-full text-[16px] font-medium ${
                  word.status === 'good'
                    ? 'bg-[rgba(0,255,170,0.2)] text-[#00FFAA] border border-[rgba(0,255,170,0.3)]'
                    : 'bg-[rgba(255,107,107,0.2)] text-[#FFB86C] border border-[rgba(255,107,107,0.3)]'
                }`}
              >
                {word.text}
              </motion.span>
            ))}
          </div>
          <div className="mt-4 flex items-start gap-2">
            <AlertCircle className="w-5 h-5 text-[#FFB86C] flex-shrink-0 mt-0.5" />
            <p className="text-[#A6B1D6] text-[13px]">
              Concentrez-vous sur "dort" et "tapis". Essayez d'articuler plus lentement.
            </p>
          </div>
        </GlassCard>
      </div>

      {/* Articulation Guide */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6">
          <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider mb-4">Guide articulatoire</p>
          <div className="flex justify-center mb-4">
            <div className="relative">
              <div className="w-32 h-32 rounded-full bg-gradient-to-br from-[rgba(0,240,255,0.2)] to-[rgba(0,255,170,0.2)] flex items-center justify-center">
                <svg viewBox="0 0 100 100" className="w-24 h-24">
                  <ellipse cx="50" cy="50" rx="40" ry="25" fill="none" stroke="#00F0FF" strokeWidth="2" />
                  <path d="M 30 50 Q 50 65, 70 50" fill="none" stroke="#00FFAA" strokeWidth="3" strokeLinecap="round" />
                  <circle cx="50" cy="35" r="3" fill="#FF6B6B" />
                </svg>
              </div>
              <motion.div
                animate={{ scale: [1, 1.1, 1] }}
                transition={{ duration: 1.5, repeat: Infinity }}
                className="absolute top-0 right-0 w-4 h-4 rounded-full bg-[#00F0FF]"
              />
            </div>
          </div>
          <p className="text-center text-[#FFFFFF] text-[14px]">Position : Son "O" ouvert</p>
        </GlassCard>
      </div>

      {/* Record Button */}
      <div className="px-6 mb-6">
        <motion.button
          whileTap={{ scale: 0.95 }}
          className="w-full bg-gradient-to-r from-[#00F0FF] to-[#00FFAA] rounded-[20px] p-6 flex items-center justify-center gap-3"
        >
          <Mic className="w-6 h-6 text-[#0B132B]" />
          <span className="text-[#0B132B] text-[16px] font-semibold">Enregistrer ma prononciation</span>
        </motion.button>
      </div>

      {/* Exercise List */}
      <div className="px-6">
        <h2 className="text-[#FFFFFF] text-[18px] font-semibold mb-4">Exercices du jour</h2>
        <div className="space-y-3">
          {exercises.map((exercise) => (
            <GlassCard key={exercise.id} className="p-4 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className={`w-10 h-10 rounded-full flex items-center justify-center ${
                  exercise.completed
                    ? 'bg-[rgba(0,255,170,0.2)]'
                    : 'bg-[rgba(166,177,214,0.1)]'
                }`}>
                  {exercise.completed ? (
                    <CheckCircle2 className="w-5 h-5 text-[#00FFAA]" />
                  ) : (
                    <div className="w-2 h-2 rounded-full bg-[#A6B1D6]" />
                  )}
                </div>
                <p className={`text-[14px] ${
                  exercise.completed ? 'text-[#A6B1D6] line-through' : 'text-[#FFFFFF]'
                }`}>
                  {exercise.title}
                </p>
              </div>
            </GlassCard>
          ))}
        </div>
      </div>
    </div>
  );
}
