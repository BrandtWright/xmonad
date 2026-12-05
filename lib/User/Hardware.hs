module User.Hardware where

import XMonad

import User.Spawn (safeSpawn)
import User.Terminal

-- Keyboard

-- Have to use keyup so that any key binds that require a modifier
-- key to be depressed when xdotool executes do not cause it to send, e.g.,
-- Super-Shift-Menu instead of just Menu.
openAppMenu :: X ()
openAppMenu =
    spawn $
        "xdotool keyup super shift control alt; "
            ++ "sleep 0.05; "
            ++ "xdotool key Menu"

-- Mouse

toggleTouchPad :: X ()
toggleTouchPad = safeSpawn "touchpad toggle"

-- Network

-- A small terminal, so the sudo password prompt has somewhere to appear.
toggleVpn :: X ()
toggleVpn = launchHeldTUI "vpn toggle" "60x8"

-- Lists the networks in reach, and remembers the one chosen.
joinWifi :: X ()
joinWifi = launchHeldTUI "sudo wifi-menu" "100x30"

-- Sound

increaseVolume :: X ()
increaseVolume = safeSpawn "volume up"

decreaseVolume :: X ()
decreaseVolume = safeSpawn "volume down"

toggleVolume :: X ()
toggleVolume = safeSpawn "volume toggle"

-- Microphone

increaseMicrophone :: X ()
increaseMicrophone = safeSpawn "volume -m up"

decreaseMicrophone :: X ()
decreaseMicrophone = safeSpawn "volume -m down"

toggleMicrophone :: X ()
toggleMicrophone = safeSpawn "volume -m toggle"

selectMicrophone :: X ()
selectMicrophone = safeSpawn "volume -m select"

-- The mixer's recording view: the microphones' levels.
openAlsaCaptureMixer :: X ()
openAlsaCaptureMixer = launchFloatingTUI "alsamixer -V capture" "120x30"

-- Players: whichever one played last, a browser's too

playPause :: X ()
playPause = safeSpawn "playerctl play-pause"

nextTrack :: X ()
nextTrack = safeSpawn "playerctl next"

previousTrack :: X ()
previousTrack = safeSpawn "playerctl previous"

selectPulseAudioSink :: X ()
selectPulseAudioSink = safeSpawn "volume select"

openAlsaMixer :: X ()
openAlsaMixer = launchFloatingTUI "alsamixer" "120x30"

-- Display

increaseBrightness :: X ()
increaseBrightness = safeSpawn "brightness up"

decreaseBrightness :: X ()
decreaseBrightness = safeSpawn "brightness down"
