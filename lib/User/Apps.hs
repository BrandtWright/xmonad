module User.Apps (
    dmenuRun,
    openScratchPad,
    openWorkScratchPad,
    openSession,
    openTmux,
    openNcmpcpp,
    openNautilus,
    openThunar,
    openPcmanfm,
    openRanger,
    openVifm,
    openFileRoller,
    openLoCalc,
    openLoWriter,
    openLoBase,
    openLoImpress,
    openLoDraw,
    openBrowser,
    openVivaldi,
    openLuakit,
    openArchWiki,
    openBlender,
    openGimp,
    openGlances,
    openHtop,
    openBtop,
    openPersonalWiki,
    openZathura,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal

-- Launchers

dmenuRun :: X ()
dmenuRun = spawnChecked "dmenu_run -c -bw 1 -l 10"

-- Scratch Pads

openScratchPad :: X ()
openScratchPad = launchFloatingTUI "scratch-open" "90x30"

openWorkScratchPad :: X ()
openWorkScratchPad =
    launchFloatingTUI "nvim $HOME/data/projects/work/scratch.md" "90x30"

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
openNautilus = spawnChecked "nautilus"

openThunar :: X ()
openThunar = spawnChecked "thunar"

openPcmanfm :: X ()
openPcmanfm = spawnChecked "pcmanfm"

openRanger :: X ()
openRanger = launchTUI "ranger" Nothing Nothing

openVifm :: X ()
openVifm = launchTUI "vifm" Nothing Nothing

openFileRoller :: X ()
openFileRoller = spawnChecked "file-roller"

-- Office

openLoCalc :: X ()
openLoCalc = spawnChecked "localc"

openLoWriter :: X ()
openLoWriter = spawnChecked "lowriter"

openLoBase :: X ()
openLoBase = spawnChecked "lobase"

openLoImpress :: X ()
openLoImpress = spawnChecked "loimpress"

openLoDraw :: X ()
openLoDraw = spawnChecked "libreoffice --draw"

-- Browsers

openBrowser :: X ()
openBrowser = spawnChecked "browser-open"

openVivaldi :: X ()
openVivaldi = spawnChecked "vivaldi-stable"

openLuakit :: X ()
openLuakit = spawnChecked "luakit"

openArchWiki :: X ()
openArchWiki = spawnChecked "wiki-open"

-- Design

openBlender :: X ()
openBlender = spawnChecked "blender"

openGimp :: X ()
openGimp = spawnChecked "gimp"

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
openZathura = spawnChecked "zathura"
