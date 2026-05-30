import 'package:flutter/material.dart';
import '../domain/history_models.dart';

const mockHistoryStats = [
  HistoryStatModel(
      value: '24', label: 'Sessions', icon: Icons.library_music_rounded),
  HistoryStatModel(
      value: '+14%', label: 'Progression', icon: Icons.trending_up_rounded),
  HistoryStatModel(
      value: '42', label: 'Score moyen', icon: Icons.analytics_rounded),
];

final mockHistorySessions = [
  HistorySessionModel(
    id: '1',
    title: 'Voix clarifiée',
    date: 'Aujourd’hui 14:30',
    score: '42 / 100',
    status: 'Traitée',
    audioOriginalUrl: 'voix_enregistree_1778648969183.wav',
    audioConvertedUrl: 'voix_clarifiee_1778648969183.wav',
    type: 'conversion',
    createdAt: DateTime(2025, 1, 2, 14, 30),
  ),
  HistorySessionModel(
    id: '2',
    title: 'Conversion régénérée',
    date: 'Aujourd’hui 10:15',
    score: '38 / 100',
    status: 'Régénérée',
    audioOriginalUrl: 'audio_importe_patient.wav',
    audioConvertedUrl: 'audio_importe_patient_regen.wav',
    type: 'conversion',
    createdAt: DateTime(2025, 1, 2, 10, 15),
  ),
  HistorySessionModel(
    id: '3',
    title: 'Voix partagée',
    date: 'Hier 16:20',
    score: '45 / 100',
    status: 'Partagée',
    audioOriginalUrl: 'phrase_test_m4a.m4a',
    audioConvertedUrl: 'phrase_test_m4a_clarifie.wav',
    type: 'conversion',
    createdAt: DateTime(2025, 1, 1, 16, 20),
  ),
  HistorySessionModel(
    id: '4',
    title: 'Session vocale',
    date: 'Lundi 09:40',
    score: '51 / 100',
    status: 'Sauvegardée',
    audioOriginalUrl: 'exercice_clarte.wav',
    audioConvertedUrl: 'exercice_clarte_clarifie.wav',
    type: 'conversion',
    createdAt: DateTime(2024, 12, 30, 9, 40),
  ),

];

