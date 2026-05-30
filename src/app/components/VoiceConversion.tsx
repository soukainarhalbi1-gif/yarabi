import { Play, Volume2, VolumeX, Sparkles } from 'lucide-react';
import { GlassCard } from './GlassCard';
import { useState } from 'react';
import { motion } from 'motion/react';

export function VoiceConversion() {
  const [isPlayingOriginal, setIsPlayingOriginal] = useState(false);
  const [isPlayingClarified, setIsPlayingClarified] = useState(false);

  return (
    <div className="h-screen bg-[#0B132B] overflow-y-auto pb-24">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <h1 className="text-[#FFFFFF] text-[24px] font-semibold">Conversion vocale</h1>
        <p className="text-[#A6B1D6] text-[14px] mt-1">Comparez votre voix originale et clarifiée</p>
      </div>

      {/* Spectrogram Visualization */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6 bg-gradient-to-r from-[rgba(0,240,255,0.1)] to-[rgba(0,255,170,0.1)]">
          <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider mb-3">Spectrogramme en temps réel</p>
          <div className="h-32 flex items-end gap-1 justify-center">
            {Array.from({ length: 40 }).map((_, i) => (
              <motion.div
                key={i}
                className="flex-1 rounded-full bg-gradient-to-t from-[#00F0FF] to-[#00FFAA]"
                initial={{ height: '20%' }}
                animate={{
                  height: `${Math.random() * 80 + 20}%`,
                }}
                transition={{
                  duration: 0.5,
                  repeat: Infinity,
                  repeatType: 'reverse',
                  delay: i * 0.05,
                }}
              />
            ))}
          </div>
        </GlassCard>
      </div>

      {/* Comparison Cards */}
      <div className="px-6 mb-6">
        <div className="grid grid-cols-2 gap-3">
          {/* Original Voice */}
          <GlassCard className="p-5 border-[rgba(255,107,107,0.3)]">
            <div className="flex flex-col items-center text-center">
              <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#FF6B6B]/20 to-[#FF6B6B]/10 flex items-center justify-center mb-3">
                <VolumeX className="w-6 h-6 text-[#FF6B6B]" />
              </div>
              <h3 className="text-[#FFFFFF] text-[14px] font-semibold mb-1">Voix originale</h3>
              <p className="text-[#A6B1D6] text-[11px] mb-4">Enregistrement brut</p>
              <button
                onClick={() => setIsPlayingOriginal(!isPlayingOriginal)}
                className="w-10 h-10 rounded-full bg-[#FF6B6B] flex items-center justify-center"
              >
                <Play className="w-5 h-5 text-[#FFFFFF]" fill={isPlayingOriginal ? '#FFFFFF' : 'none'} />
              </button>
            </div>
          </GlassCard>

          {/* Clarified Voice */}
          <GlassCard className="p-5 border-[rgba(0,255,170,0.3)]">
            <div className="flex flex-col items-center text-center">
              <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#00FFAA]/20 to-[#00FFAA]/10 flex items-center justify-center mb-3">
                <div className="relative">
                  <Volume2 className="w-6 h-6 text-[#00FFAA]" />
                  <Sparkles className="w-3 h-3 text-[#00F0FF] absolute -top-1 -right-1" />
                </div>
              </div>
              <h3 className="text-[#FFFFFF] text-[14px] font-semibold mb-1">Voix clarifiée par IA</h3>
              <p className="text-[#A6B1D6] text-[11px] mb-4">Améliorée</p>
              <button
                onClick={() => setIsPlayingClarified(!isPlayingClarified)}
                className="w-10 h-10 rounded-full bg-[#00FFAA] flex items-center justify-center"
              >
                <Play className="w-5 h-5 text-[#0B132B]" fill={isPlayingClarified ? '#0B132B' : 'none'} />
              </button>
            </div>
          </GlassCard>
        </div>
      </div>

      {/* Dysarthria Score Badge */}
      <div className="px-6">
        <GlassCard className="p-4 flex items-center justify-between">
          <div>
            <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider">Score de dysarthrie</p>
            <p className="text-[#FFFFFF] text-[20px] font-bold mt-1">Modéré</p>
          </div>
          <div className="text-right">
            <div className="text-[#00F0FF] text-[32px] font-bold">42</div>
            <p className="text-[#A6B1D6] text-[12px]">/ 100</p>
          </div>
        </GlassCard>
      </div>
    </div>
  );
}
