STYLIZED ANIMATED - FREE SAMPLER - 6 rigged low poly models, 28 animations
==========================================================================

Free animated models from three paid packs, the same quality as the full packs:
a knight and a villager, a dog and a chicken, a skeleton warrior and a slime.

CONTENTS
  FBX/        6 rigged models for Unity / Unreal (animations as takes) + palette textures
  GLB/        6 rigged models for Godot, Three.js, web and Blender (animations and textures included)
  Textures/   CharacterPalette.png, AnimalPalette.png, MonsterPalette.png + MonsterPalette_Emission.png
  Unity/      Editor/StylizedAnimatedFreeImporter.cs - sets looping and the monsters' glow on import
  Previews~/  a picture of every model
  catalog.json  size, triangles, bones, animation names and which paid pack each model comes from

MODELS AND ANIMATIONS
  Knight              1872 tris   idle, walk, run, attack
  Villager woman      1602 tris   woman_idle, woman_walk, woman_run, woman_wave
  Dog                 1312 tris   idle, walk, run
  Chicken              816 tris   idle, walk, peck
  Skeleton warrior    2136 tris   idle_loop, walk_loop, run_loop, attack, hit, death, taunt
  Slime               1710 tris   idle_loop, walk_loop, run_loop, attack, hit, death, taunt

  The knight, villager, dog and chicken: every animation loops.
  The skeleton and slime: idle, walk and run loop; attack, hit, death and taunt play once.
  All animations are in place (no root motion): move the models with your own code.
  Real-world scale in metres, pivot on the ground, facing forward (Blender -Y = Unity +Z = Godot forward).
  9,448 triangles for all 6 models.

UNITY (Unity 6, URP or Built-in): copy the folder "StylizedAnimated_FreeSampler" into Assets (keep the name). Rig type: Generic.
GODOT 4: drag the GLB files in, or the whole folder. Each model imports with an AnimationPlayer;
  clips ending in _loop already loop.
UNREAL: import the FBX as a Skeletal Mesh with "Import Animations" on. Not tested yet.

FOLDERS ENDING IN ~
  Unity skips Previews~ (that is what the ~ means), and Godot skips it too (it holds a .gdignore file).

WANT THE FULL SETS? (same style, they work together)
  Stylized Characters - 12 rigged villagers, knights and heroes, 48 animations
     https://soresa-assets.itch.io/stylized-characters
  Stylized Animated Animals - 13 rigged farm and wild animals, 39 animations
     https://soresa-assets.itch.io/stylized-animated-animals
  Stylized Monsters - 12 rigged enemies, 84 combat animations
     https://soresa-assets.itch.io/stylized-monsters

License: see LICENSE.txt

VERSION HISTORY
  1.2  Skeleton warrior and slime: smoother motion with follow-through and weight.
  1.1  Skeleton warrior: the death now falls onto its side instead of ending in a crouch.
  1.0  First release.
