import 'package:flutter/material.dart';

class GameLevel {
  const GameLevel({
    required this.id,
    required this.title,
    required this.theme,
    required this.targetClue,
    required this.objectName,
    required this.clue,
    required this.fragmentName,
    required this.fragmentIcon,
    required this.primaryIcon,
    required this.interactionLabel,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.aiHint,
    required this.cubeColor,
    required this.taskDescription,
    required this.wizardSpeech,
  });

  final int id;
  final String title;
  final String theme;
  final String targetClue;
  final String objectName;
  final String clue;
  final String fragmentName;
  final IconData fragmentIcon;
  final IconData primaryIcon;
  final String interactionLabel;
  final String prompt;
  final List<String> options;
  final String answer;
  final String aiHint;
  final int cubeColor;
  final String taskDescription;
  final String wizardSpeech;
}

const gameLevels = [
  GameLevel(
    id: 1,
    title: 'Recycling Gate',
    theme: 'A discarded object is waiting near the beacon.',
    targetClue:
        'The target marks three waste paths. Look for the material that matches the bottle.',
    objectName: 'Floating Bottle',
    clue: 'I have been discarded, but I still have a future.',
    fragmentName: 'Recycling Eco Fragment',
    fragmentIcon: Icons.recycling,
    primaryIcon: Icons.local_drink,
    interactionLabel: 'Tap the bottle',
    prompt: 'Which bin should a clean plastic bottle go into?',
    options: ['Plastic', 'Glass', 'Food waste'],
    answer: 'Plastic',
    aiHint:
        'AI assistance: The bottle is clean and made from plastic, so choose the bin named for that material.',
    cubeColor: 0xFF42A5F5,
    taskDescription:
        'To unlock this mission you must complete a real-world challenge.\n\nSort the following items correctly:\n- Plastic Bottle\n- Paper\n- Metal Can\n\nAsk your teacher to validate your work. Once validated, you will receive the Recycling Eco Target.',
    wizardSpeech:
        'To unlock this mission you must complete a real-world challenge. Sort a plastic bottle, paper, and a metal can correctly. Ask your teacher to validate your work. Once validated, you will receive the Recycling Eco Target.',
  ),
  GameLevel(
    id: 2,
    title: 'Forest Bend',
    theme: 'A damaged forest flickers around the beacon.',
    targetClue:
        'The target hides a native leaf mark. It points toward what belongs in the forest.',
    objectName: 'Glowing Seed',
    clue: 'A forest grows strongest when it remembers what belongs here.',
    fragmentName: 'Forest Eco Fragment',
    fragmentIcon: Icons.forest,
    primaryIcon: Icons.eco,
    interactionLabel: 'Tap the seed',
    prompt: 'Which action helps restore a damaged forest fastest?',
    options: ['Plant native trees', 'Burn trash', 'Cut more roads'],
    answer: 'Plant native trees',
    aiHint:
        'AI assistance: The forest clue says it grows strongest with what belongs there. Look for the native-tree choice.',
    cubeColor: 0xFF66BB6A,
    taskDescription:
        'To unlock this mission you must complete a real-world forest challenge.\n\nFind or photograph:\n- Native tree leaves\n- Local wildflowers\n- Forest plants\n\nAsk your teacher to validate your evidence. Once validated, you will receive the Forest Eco Target.',
    wizardSpeech:
        'Welcome to Forest Bend. Explore your environment and find native plants that belong in your local forest. Photograph leaves, flowers, or plants as evidence. Ask your teacher to validate your discovery, then scan the Forest Eco Target.',
  ),
  GameLevel(
    id: 3,
    title: 'Solar Crossing',
    theme: 'The crossing is dark until a warm orb appears.',
    targetClue:
        'The target carries sunrise rays. The source appears every morning.',
    objectName: 'Sun Orb',
    clue: 'I arrive every morning and never run out.',
    fragmentName: 'Solar Eco Fragment',
    fragmentIcon: Icons.wb_sunny,
    primaryIcon: Icons.light_mode,
    interactionLabel: 'Tap the sun',
    prompt: 'Which energy source is renewable?',
    options: ['Solar power', 'Coal', 'Diesel'],
    answer: 'Solar power',
    aiHint:
        'AI assistance: The clue says it arrives every morning and does not run out. Think about energy from the sun.',
    cubeColor: 0xFFFFCA28,
    taskDescription:
        'To unlock this mission you must complete a real-world energy challenge.\n\nFind or document:\n- Solar panels\n- Direct sunlight powering life\n- Renewable energy signs or examples\n\nAsk your teacher to validate your evidence. Once validated, you will receive the Solar Eco Target.',
    wizardSpeech:
        'Onward to Solar Crossing. Search for solar panels, sunlight, or clean energy examples around you. The sun powers the future. Ask your teacher to validate your evidence, then scan the Solar Eco Target.',
  ),
  GameLevel(
    id: 4,
    title: 'Magnet Bridge',
    theme: 'A broken bridge waits between two floating magnets.',
    targetClue:
        'The target shows N and S on opposite sides. The bridge needs attraction.',
    objectName: 'Opposite Magnets',
    clue: 'Only opposites can complete the path.',
    fragmentName: 'Magnet Eco Fragment',
    fragmentIcon: Icons.explore,
    primaryIcon: Icons.commit,
    interactionLabel: 'Tap both magnets',
    prompt: 'Which magnetic poles attract?',
    options: ['North and South', 'North and North', 'South and South'],
    answer: 'North and South',
    aiHint:
        'AI assistance: Matching poles push away. The bridge repairs when opposite poles meet.',
    cubeColor: 0xFFAB47BC,
    taskDescription:
        'To unlock this mission you must complete a real-world magnetism challenge.\n\nDemonstrate:\n- Magnetic attraction\n- Magnetic repulsion\n- One object that is magnetic and one that is not\n\nAsk your teacher to validate your experiment. Once validated, you will receive the Magnet Eco Target.',
    wizardSpeech:
        'Welcome to Magnet Bridge. Find magnets and test attraction and repulsion. Show one magnetic object and one non-magnetic object. Ask your teacher to validate your experiment, then scan the Magnet Eco Target.',
  ),
  GameLevel(
    id: 5,
    title: 'Planet Core',
    theme: 'The broken planet core waits for the recovered fragments.',
    targetClue:
        'The final target contains faint outlines of the four recovered symbols.',
    objectName: 'Broken Planet',
    clue: 'Four fragments opened the core. One final habit restores it.',
    fragmentName: 'Core Eco Fragment',
    fragmentIcon: Icons.public,
    primaryIcon: Icons.public,
    interactionLabel: 'Restore the core',
    prompt: 'What is the best final mission habit?',
    options: ['Reuse and repair', 'Waste more', 'Ignore pollution'],
    answer: 'Reuse and repair',
    aiHint:
        'AI assistance: The restored planet needs a habit that keeps useful things out of the trash.',
    cubeColor: 0xFF26A69A,
    taskDescription:
        'To unlock the final mission you must complete a real-world sustainability challenge.\n\nDocument:\n- One item you can reuse\n- One item you can repair instead of replace\n- One daily habit that reduces waste\n\nAsk your teacher to validate your evidence. Once validated, you will receive the Planet Core Eco Target.',
    wizardSpeech:
        'Congratulations. You have reached Planet Core. Show a sustainable habit in the real world: reuse something, repair something, or reduce waste. Ask your teacher to validate your evidence, then scan the Planet Core Eco Target.',
  ),
];
