# The House of the Dead 2

A PortMaster port by ROARPTHEGREAT. Native ARM64 port of the 2001 Windows version, for PortMaster handhelds with OpenGL ES 3.0. Made for the Anbernic
RG34XXSP (720x480; the game's 640x480 picture is shown 1:1 in the middle). It does not use Wine or an emulator.

## Installation

The port contains no game data. Copy these from your own disc or installation of the Windows version into
`ports/hotd2/gamedata`:

```
gamedata/Hod2.exe
gamedata/Hod2.ini
gamedata/Sound/BGM, Sound/SE, Sound/Voice
gamedata/cam  gamedata/coli  gamedata/evt  gamedata/mot  gamedata/pol  gamedata/tex
```

`Hod2.exe` is only read for its data tables; it is never run.

## Controls

| Button | Action |
|--|--|
| Left or right stick | Aim |
| A or R2 | Fire / select |
| B, X, R1 or L2 | Reload / back |
| Start | Start / pause |
| D-pad | Menus |
| Select + Start | Quit |

Buttons, stick sensitivity and dead zone can be changed in the game's Options, under the controller settings.

## Files

- `conf/settings.ini`, `conf/save.bin`: settings and save data. Delete `settings.ini` to get the defaults back.
- `hotd2re_*.ini`: button and stick settings, written when you change them.
- `log.txt`: output of the last run.

## Troubleshooting

- The game does not start: read `log.txt`. If other ports fail too, re-download the PortMaster patch from the modified
  stock OS's "Online Updates and App Store".
- The buttons or sticks do nothing: `log.txt` names a gamepad that has no mapping.
- Stutter, or a broken picture: create `conf/env.txt` with these lines, one setting per line. The first writes frame
  times to `log.txt`; the second draws through an intermediate image.

```
HOTD2_FRAME_STATS=1
HOTD2_DIRECT=0
```

## Online features

Update checks and downloads are removed, and no online lobby or ranking server is set. The game's Network menu is still
there but untested on handhelds; the game only contacts other machines if you use that menu.

## Thanks

- GitFist and the hotd2-re contributors, who rebuilt the game's code: https://github.com/GitFist/hotd2-re (MIT)
- Wow Entertainment and SEGA for the game
- The PortMaster team, and the SDL and Zig projects

## Compile

The source changes and the build steps are in the port's repository: https://github.com/ROARPTHEGREAT/house-of-the-dead-2-portmaster
