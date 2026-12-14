import 'package:flutter/material.dart';

class League {
  const League(this.name, this.minPoints, this.color, this.icon);

  final String name;
  final int minPoints;
  final Color color;
  final IconData icon;
}

const leagues = [
  League('Bronze', 0, Color(0xFFCD7F32), Icons.shield_outlined),
  League('Argent', 100, Color(0xFFC0C8D8), Icons.shield_rounded),
  League('Or', 250, Color(0xFFFFC857), Icons.workspace_premium_rounded),
  League('Platine', 500, Color(0xFF4DE1C1), Icons.military_tech_rounded),
  League('Diamant', 800, Color(0xFF7FD3FF), Icons.diamond_rounded),
];

const pointsPerScenario = 10;
const dailyBonusPoints = 25;

League leagueFor(int points) =>
    leagues.lastWhere((league) => points >= league.minPoints);

/// Ligue suivante, ou null au sommet du classement.
League? nextLeague(int points) {
  for (final league in leagues) {
    if (league.minPoints > points) return league;
  }
  return null;
}

class DailyChallenge {
  const DailyChallenge(this.title, this.target);

  final String title;
  final int target;
}

const _dailyChallenges = [
  DailyChallenge('Parez 3 attaques sans faiblir', 3),
  DailyChallenge('Enchaînez 2 réponses tempérées', 2),
  DailyChallenge('Tenez bon : 4 bonnes parades', 4),
  DailyChallenge('Gardez votre calme : 3 réponses justes', 3),
  DailyChallenge('Un duel express : 2 parades réussies', 2),
  DailyChallenge('Défi du bouclier : 5 bonnes réponses', 5),
  DailyChallenge('Respirez et ripostez : 3 parades', 3),
];

DailyChallenge challengeFor(DateTime day) {
  final index = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2024)).inDays;
  return _dailyChallenges[index % _dailyChallenges.length];
}

String dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
