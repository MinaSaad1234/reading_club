import 'package:flutter/material.dart';

const Color kTeal = Color(0xFF1A6B58);
const Color kTealLight = Color(0xFFE6F5F1);
const Color kAmber = Color(0xFFC98A0A);
const Color kPurple = Color(0xFF6E5FAD);

const List<Map<String, dynamic>> milestoneCards = [
  {
    'label': 'Java Apprentice', 'range': 'Ch 1–3', 'icon': '☕', 'earned': true, 'num': '001',
    'rarity': 'Common', 'rarityColor': kTeal,
    'bg': [Color(0xFF0B3D2E), Color(0xFF082C20)], 'accent': kTeal, 'accentGlow': kTealLight,
    'pattern': 'circuit', 'xp': 450, 'power': 3,
  },
  {
    'label': 'OOP Explorer', 'range': 'Ch 4–6', 'icon': '🔭', 'earned': true, 'num': '002',
    'rarity': 'Uncommon', 'rarityColor': Color(0xFF5B8FD4),
    'bg': [Color(0xFF1A2840), Color(0xFF0F1C30)], 'accent': Color(0xFF5B8FD4), 'accentGlow': Color(0xFF4A7EC4),
    'pattern': 'dots', 'xp': 520, 'power': 3,
  },
  {
    'label': 'Polymorphist', 'range': 'Ch 7–9', 'icon': '🧬', 'earned': true, 'num': '003',
    'rarity': 'Rare', 'rarityColor': kPurple,
    'bg': [Color(0xFF251A3A), Color(0xFF180F28)], 'accent': kPurple, 'accentGlow': Color(0xFF8B7CC8),
    'pattern': 'hex', 'xp': 610, 'power': 4,
  },
  {
    'label': 'Stream Rider', 'range': 'Ch 10–12', 'icon': '🌊', 'earned': true, 'num': '004',
    'rarity': 'Rare', 'rarityColor': Color(0xFF3A9BB5),
    'bg': [Color(0xFF0F2D38), Color(0xFF081C24)], 'accent': Color(0xFF3A9BB5), 'accentGlow': Color(0xFF2A8BA5),
    'pattern': 'wave', 'xp': 680, 'power': 4,
  },
  {
    'label': 'Exception Tamer', 'range': 'Ch 13–15', 'icon': '🛡️', 'earned': false, 'num': '005',
    'rarity': 'Epic', 'rarityColor': Color(0xFFC0673A),
    'bg': [Color(0xFF3A1A0A), Color(0xFF280F04)], 'accent': Color(0xFFC0673A), 'accentGlow': Color(0xFFE07840),
    'pattern': 'circuit', 'xp': 750, 'power': 4,
  },
  {
    'label': 'Java Master', 'range': 'Ch 16–18', 'icon': '🏆', 'earned': false, 'num': '006',
    'rarity': 'Legendary', 'rarityColor': Color(0xFFD4AF37),
    'bg': [Color(0xFF2A2210), Color(0xFF1A1508)], 'accent': Color(0xFFD4AF37), 'accentGlow': Color(0xFFFFF0B3),
    'pattern': 'star', 'xp': 900, 'power': 5,
  },
];
