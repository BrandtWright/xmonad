module User.Apps (
    dmenuRun,
    openSession,
    openMail,
    openNews,
    openChat,
    openAlacritty,
    openVsCode,
    openVirtManager,
    openK9s,
    openLibreOffice,
    openNautilus,
    openThunar,
    openPcmanfm,
    openRanger,
    openVifm,
    openFileRoller,
    openBrowser,
    openVivaldi,
    openLuakit,
    openBlender,
    openGimp,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal

-- Launchers

dmenuRun :: X ()
dmenuRun = spawnChecked "dmenu_run -c -bw 1 -l 10"

-- Terminals

openSession :: X ()
openSession = launchTUI "session-open" Nothing Nothing

openAlacritty :: X ()
openAlacritty = spawnChecked "alacritty"

-- Communication: each in its own tmux session, started if it isn't running

openMail :: X ()
openMail = launchTUI "session-open gmail" Nothing Nothing

openNews :: X ()
openNews = launchTUI "session-open rss" Nothing Nothing

openChat :: X ()
openChat = launchTUI "session-open irc" Nothing Nothing

-- Development

openVsCode :: X ()
openVsCode = spawnChecked "code"

openVirtManager :: X ()
openVirtManager = spawnChecked "virt-manager"

openK9s :: X ()
openK9s = launchTUI "key-wait k9s" (Just "Kubernetes") Nothing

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

-- | The start screen: recent files, and every part of LibreOffice
openLibreOffice :: X ()
openLibreOffice = spawnChecked "libreoffice"

-- Browsers

openBrowser :: X ()
openBrowser = spawnChecked "browser-open"

openVivaldi :: X ()
openVivaldi = spawnChecked "vivaldi-stable"

openLuakit :: X ()
openLuakit = spawnChecked "luakit"

-- Design

openBlender :: X ()
openBlender = spawnChecked "blender"

openGimp :: X ()
openGimp = spawnChecked "gimp"
