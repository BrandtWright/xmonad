module User.Apps where

import XMonad

import User.Spawn (safeSpawn)
import User.Terminal

-- Launchers

dmenuRun :: X ()
dmenuRun = spawn "dmenu_run -c -bw 1 -l 10"

-- Scratch Pads

openScratchPad :: X ()
openScratchPad = launchTUI "scratch-open" (Just "Scratch Pad") (Just "90x30")

openWorkScratchPad :: X ()
openWorkScratchPad =
    launchTUI
        "nvim $HOME/data/projects/work/scratch.md"
        (Just "Scratch Pad")
        (Just "90x30")

-- Terminals

openSession :: X ()
openSession = launchTUI "session-open" Nothing Nothing

openTmux :: X ()
openTmux = launchTUI "tmux" (Just "Tmux-Deluxe") Nothing

-- Music

openNcmpcpp :: X ()
openNcmpcpp = launchTUI "ncmpcpp" (Just "Music Player") Nothing

-- File Managers

openNautilus :: X ()
openNautilus = spawn "nautilus"

openThunar :: X ()
openThunar = spawn "thunar"

openPcmanfm :: X ()
openPcmanfm = spawn "pcmanfm"

openRanger :: X ()
openRanger = launchTUI "ranger" Nothing Nothing

openVifm :: X ()
openVifm = launchTUI "vifm" Nothing Nothing

openFileRoller :: X ()
openFileRoller = spawn "file-roller"

-- Office

openLoCalc :: X ()
openLoCalc = spawn "localc"

openLoWriter :: X ()
openLoWriter = spawn "lowriter"

openLoBase :: X ()
openLoBase = spawn "lobase"

openLoImpress :: X ()
openLoImpress = spawn "loimpress"

openLoDraw :: X ()
openLoDraw = spawn "libreoffice --draw"

-- Browsers

openBrowser :: X ()
openBrowser = safeSpawn "browser-open"

openVivaldi :: X ()
openVivaldi = spawn "vivaldi-stable"

openLuakit :: X ()
openLuakit = spawn "luakit"

openArchWiki :: X ()
openArchWiki = safeSpawn "wiki-open"

-- Design

openBlender :: X ()
openBlender = spawn "blender"

openGimp :: X ()
openGimp = spawn "gimp"

-- System Monitors

openGlances :: X ()
openGlances = launchTUI "glances" Nothing Nothing

openHtop :: X ()
openHtop = launchTUI "htop" Nothing Nothing

openBtop :: X ()
openBtop = launchTUI "btop" Nothing Nothing

-- Wikis

openPersonalWiki :: X ()
openPersonalWiki =
    launchTUI
        "nvim ~/data/documents/vimwiki/index.md"
        (Just "Personal Wiki")
        Nothing

-- Misc

openZathura :: X ()
openZathura = spawn "zathura"
