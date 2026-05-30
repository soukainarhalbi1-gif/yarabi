import { Send, Volume2, Share2, Mail } from 'lucide-react';
import { GlassCard } from './GlassCard';
import { useState } from 'react';
import { motion } from 'motion/react';

export function TTSSynthesis() {
  const [message, setMessage] = useState('');

  return (
    <div className="h-screen bg-[#0B132B] overflow-y-auto pb-24">
      {/* Header */}
      <div className="px-6 pt-12 pb-6">
        <h1 className="text-[#FFFFFF] text-[24px] font-semibold">Synthèse vocale</h1>
        <p className="text-[#A6B1D6] text-[14px] mt-1">Votre voix personnalisée par IA</p>
      </div>

      {/* Voice Avatar */}
      <div className="px-6 mb-6">
        <GlassCard className="p-6">
          <div className="flex items-center gap-4">
            <div className="w-16 h-16 rounded-full bg-gradient-to-br from-[#00F0FF] to-[#00FFAA] flex items-center justify-center">
              <Volume2 className="w-8 h-8 text-[#0B132B]" />
            </div>
            <div className="flex-1">
              <h3 className="text-[#FFFFFF] text-[16px] font-semibold">Ma voix clonée</h3>
              <p className="text-[#A6B1D6] text-[13px] mt-0.5">Modèle entraîné sur 45 minutes d'audio</p>
            </div>
            <button className="p-3 rounded-full bg-[rgba(0,240,255,0.15)] hover:bg-[rgba(0,240,255,0.25)] transition-colors">
              <Volume2 className="w-5 h-5 text-[#00F0FF]" />
            </button>
          </div>
        </GlassCard>
      </div>

      {/* Text Input */}
      <div className="px-6 mb-6">
        <GlassCard className="p-1">
          <textarea
            value={message}
            onChange={(e) => setMessage(e.target.value)}
            placeholder="Tapez votre message..."
            className="w-full bg-transparent text-[#FFFFFF] placeholder:text-[#A6B1D6] p-5 outline-none resize-none min-h-[200px] text-[16px] leading-relaxed"
            rows={8}
          />
        </GlassCard>
      </div>

      {/* Quick Phrases */}
      <div className="px-6 mb-6">
        <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider mb-3">Phrases rapides</p>
        <div className="flex gap-2 overflow-x-auto pb-2">
          {['Bonjour', 'Merci', 'Oui', 'Non', 'Au revoir', 'Comment allez-vous ?'].map((phrase) => (
            <button
              key={phrase}
              onClick={() => setMessage(phrase)}
              className="px-4 py-2 rounded-full bg-[rgba(28,37,65,0.6)] border border-[rgba(166,177,214,0.15)] text-[#FFFFFF] text-[13px] whitespace-nowrap hover:bg-[rgba(28,37,65,0.8)] transition-colors"
            >
              {phrase}
            </button>
          ))}
        </div>
      </div>

      {/* Generate Button */}
      <div className="px-6 mb-6">
        <motion.button
          whileTap={{ scale: 0.95 }}
          disabled={!message.trim()}
          className="w-full bg-gradient-to-r from-[#00F0FF] to-[#00FFAA] rounded-[20px] p-5 flex items-center justify-center gap-3 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          <Volume2 className="w-6 h-6 text-[#0B132B]" />
          <span className="text-[#0B132B] text-[16px] font-semibold">Générer la voix</span>
        </motion.button>
      </div>

      {/* Share Options */}
      <div className="px-6">
        <p className="text-[#A6B1D6] text-[12px] uppercase tracking-wider mb-4">Partager via</p>
        <div className="grid grid-cols-3 gap-3">
          <GlassCard className="p-4 flex flex-col items-center gap-2 cursor-pointer hover:bg-[rgba(28,37,65,0.9)] transition-colors">
            <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#25D366]/20 to-[#25D366]/10 flex items-center justify-center">
              <Send className="w-6 h-6 text-[#25D366]" />
            </div>
            <span className="text-[#FFFFFF] text-[12px]">WhatsApp</span>
          </GlassCard>

          <GlassCard className="p-4 flex flex-col items-center gap-2 cursor-pointer hover:bg-[rgba(28,37,65,0.9)] transition-colors">
            <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#EA4335]/20 to-[#EA4335]/10 flex items-center justify-center">
              <Mail className="w-6 h-6 text-[#EA4335]" />
            </div>
            <span className="text-[#FFFFFF] text-[12px]">Email</span>
          </GlassCard>

          <GlassCard className="p-4 flex flex-col items-center gap-2 cursor-pointer hover:bg-[rgba(28,37,65,0.9)] transition-colors">
            <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[#00F0FF]/20 to-[#00FFAA]/10 flex items-center justify-center">
              <Share2 className="w-6 h-6 text-[#00F0FF]" />
            </div>
            <span className="text-[#FFFFFF] text-[12px]">Autre</span>
          </GlassCard>
        </div>
      </div>
    </div>
  );
}
