CREDITS, not all code, graphics is original, much of it from sonic retro guides, other sonic games and others, credits included in "guides used sonic 1 hack.txt": 

-CD Spindash Down + A until Sonic rolls fastest. About 45 frames to charge

-CD Peelout Up + A until Sonic runs the fastest About 30 frames to charge

-Press A while paused to quit to title

-Press B while paused to lose a life and restart the act (Game Over if used at 1 life)

-Tails playable with flight and S2 spindash, press down on D-pad mid flight to cancel

-Knuckles is implemented in the game as well

-Sonic and tails can be played together, any pair of characters "works" now at this point, press the toggle to cycle characters

0=disabled, 1=Sonic, 2=Tails, 3=Knuckles

-other tweaks (roll lock and speed caps removed)

-drop dash by holding A/B/C in air

-S1 style peelout based on the continue screen animation, about 65 frames to charge (also disables cd run animation)

-Swappable partner on a whim, press C when toggled and both characters are standing still

-A few bonus options (super sonic, water everywhere) (only one at a time)

-Super sonic get all 6 emeralds, 50 rings, double tap jump

-Water everywhere covers all zones (except LZ) in water. Some zones unbeatable.

-Eggman's traps (every monitor in the game replaced with Eggman monitor which hurts you)

Options menu available by simply pressing start

note some graphics are different from usual. 

S2 nick arcade for tails signpost, the big pose on the end screen are edited Sonic graphics for the 2 characters

known issues:

drop dash is not sonic mania animations + unique sound effect

lots of lag when playing a partner Tails game

control bugs at some points having most pairs of characters together, their controls intertwined (credits/demos, LZ water tunnels, poles)

when swapping characters, their graphics don't update right until a new frame happens

climbing on wall near crusher pushes knuckles into floor, easy clipping

when sliding on floor, Knuckles animation updates before his height causing him to look like he is in the floor (visual)

No spindash dust

Sonic and Tails' modes can be intertwined (speeds are shared, both can be invincible, etc.)

Tails can't interact with some objects as the second player, and a few that are interactable have issues (some SBZ gimmicks, LZ screen wrap, etc)

Objects with partial function (Sonic & Tails share heights on bridge, some items Tails can't trigger, LZ bars are grabbed too early)

the swing is more prone to dropping Sonic if standing at the edges

ring in special stage uses a different art tile, debug doesn't know this, it uses modified location which is incorrect

may be other issues I don't know

look at current commits for changes and other stuff

try to view [old commits](https://github.com/sonicretro/s1disasm/commit/f48cbbc167091fd49d76a2de9718e0cb9bec4069#diff-0797f287edabc701a0e46b035545aab8938ab840addb20a2661f13b40ecfe52e), it still kind of works if you keep viewing parent

reformatted to use updated disassembly

original description:

s1disasm_git
============

The very latest Sonic 1 Disassembly.

See: http://info.sonicretro.org/Disassemblies

DISCLAIMER:
Any and all content presented in this repository is presented for informational and educational purposes only.
Commercial usage is expressly prohibited. Sonic Retro claims no ownership of any code in these repositories.
You assume any and all responsibility for using this content responsibly. Sonic Retro claims no responsibiliy or warranty.
