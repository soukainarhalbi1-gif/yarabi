class DetectionStaticData {
  static const screenTitle = 'Détection de la Dysarthrie';
  static const screenSubtitle =
      'Analyse clinique assistée par IA pour évaluer la clarté et l\'intelligibilité de la parole.';

  static const audioInputTitle = 'ENTRÉE AUDIO';
  static const audioInputDescription =
      'Enregistrez un échantillon de voix (phrase de test standard)';

  static const readTextTitle = 'TEXTE À LIRE';
  static const readText =
      '"Le petit chat boit son lait dans la cuisine ensoleillée pendant que le vieux chien dort paisiblement sur le tapis bleu."';
  static const readTextTip =
      'Utilisez un micro externe pour plus de précision.';

  static const launchAnalysisLabel = 'Lancer l\'analyse';
  static const analysisCompleteLabel = 'ANALYSE TERMINÉE';
  static const confidenceLabel = 'SCORE DE CONFIANCE';
  static const probabilityLabel = 'DÉTAIL PAR CLASSE';
  static const saveSessionLabel = 'Sauvegarder la session';
  static const savedSessionLabel = 'Sauvegardée';
  static const reanalyzeLabel = 'Réanalyser';
  static const shareLabel = 'Partager';

  static const result = DetectionResultStaticData(
    detectedLevel: 'Modéré',
    description:
        'Compréhension partielle de la parole avec altération perceptible de l\'articulation et du rythme vocal.',
    confidencePercent: 65,
    modelLabel: 'Modèle ClearVoice Dysarthria v1.0',
    classDetails: [
      DetectionClassStaticData(label: 'Léger', percent: 20),
      DetectionClassStaticData(label: 'Modéré', percent: 60),
      DetectionClassStaticData(label: 'Sévère', percent: 20),
    ],
    chips: [
      DetectionInfoChipStaticData(
        iconKey: 'waves',
        label: 'Analyse spectrale OK',
      ),
      DetectionInfoChipStaticData(
        iconKey: 'ai',
        label: 'Validé par IA clinique',
      ),
    ],
  );
}

class DetectionResultStaticData {
  final String detectedLevel;
  final String description;
  final int confidencePercent;
  final String modelLabel;
  final List<DetectionClassStaticData> classDetails;
  final List<DetectionInfoChipStaticData> chips;

  const DetectionResultStaticData({
    required this.detectedLevel,
    required this.description,
    required this.confidencePercent,
    required this.modelLabel,
    required this.classDetails,
    required this.chips,
  });
}

class DetectionClassStaticData {
  final String label;
  final int percent;

  const DetectionClassStaticData({
    required this.label,
    required this.percent,
  });
}

class DetectionInfoChipStaticData {
  final String iconKey;
  final String label;

  const DetectionInfoChipStaticData({
    required this.iconKey,
    required this.label,
  });
}
