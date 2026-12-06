# Camera Game Test!

## What am I looking at?
A Work in Progress test build of my as of yet untitled Survival Horror project inspired by the likes of Outlast and Phasmophobia built in Godot 4.7!

## What's here so far?
So far, I have three main systems set up:

### Camera System
You can press tab to open the camera menu UI, from there you can select all cameras in the current scene to get a different perspective. While in this mode you can move the player with WASD using old-school survival horror tank controls.

Alternatively, you can select the HMD camera to get a first person view of the area around you. Careful though, it's on a time limit! The battery runs out while you're in first person mode and recharges over time when not in it. You are automatically kicked out of first person if the battery runs out and you can't use it until it's fully recharged.

> [!NOTE] 
> I plan to rework this system to make it work more like a custom / diegetic computer. i.e. with separate windows and an in-game mouse to use.

### Enemy System
Admittedly, this system is relatively sparse for now. The main enemy, named Untextured (it says hi!) chases the player if they are spotted by it or if the player gets close enough to it. If Untextured loses sight of the player, it stops its chase.

I want to add a patrolling system that will have Untextured actively look around for the player.

### Interaction System
There also is a very detailed interaction system in the game that supports any kind of interaction you may want. I.e. One use, multiple use, hold-down-key-type interactions, and more.

Right now in this demo it's only used for the mysterious orb in the hallway.
