module User.Hardware (
    openAppMenu,
    toggleTouchPad,
    toggleVpn,
    joinWifi,
    increaseVolume,
    decreaseVolume,
    toggleVolume,
    increaseMicrophone,
    decreaseMicrophone,
    toggleMicrophone,
    selectMicrophone,
    openMicrophoneMixer,
    playPause,
    nextTrack,
    previousTrack,
    selectPulseAudioSink,
    openPavucontrol,
    openBluetooth,
    openPrinters,
    openScanner,
    openWebcam,
    increaseBrightness,
    decreaseBrightness,
) where

import XMonad

import User.Spawn (spawnChecked)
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
toggleTouchPad = spawnChecked "touchpad toggle"

-- Network

-- A small terminal, so the sudo password prompt has somewhere to appear.
toggleVpn :: X ()
toggleVpn = launchHeldTUI "vpn toggle" "60x8"

-- Lists the networks in reach, and remembers the one chosen.
joinWifi :: X ()
joinWifi = launchHeldTUI "sudo wifi-menu" "100x30"

-- Sound

increaseVolume :: X ()
increaseVolume = spawnChecked "volume up"

decreaseVolume :: X ()
decreaseVolume = spawnChecked "volume down"

toggleVolume :: X ()
toggleVolume = spawnChecked "volume toggle"

-- Microphone

increaseMicrophone :: X ()
increaseMicrophone = spawnChecked "volume -m up"

decreaseMicrophone :: X ()
decreaseMicrophone = spawnChecked "volume -m down"

toggleMicrophone :: X ()
toggleMicrophone = spawnChecked "volume -m toggle"

selectMicrophone :: X ()
selectMicrophone = spawnChecked "volume -m select"

-- | The mixer, at the microphones and their levels
openMicrophoneMixer :: X ()
openMicrophoneMixer = launchFloatingTUI "wiremix -v input" "120x30"

-- Players: whichever one played last, a browser's too

playPause :: X ()
playPause = spawnChecked "playerctl play-pause"

nextTrack :: X ()
nextTrack = spawnChecked "playerctl next"

previousTrack :: X ()
previousTrack = spawnChecked "playerctl previous"

selectPulseAudioSink :: X ()
selectPulseAudioSink = spawnChecked "volume select"

-- | Every program's volume, and each device's settings
openPavucontrol :: X ()
openPavucontrol = spawnChecked "pavucontrol"

-- Display

increaseBrightness :: X ()
increaseBrightness = spawnChecked "brightness up"

decreaseBrightness :: X ()
decreaseBrightness = spawnChecked "brightness down"

-- Devices

openBluetooth :: X ()
openBluetooth = spawnChecked "blueman-manager"

openPrinters :: X ()
openPrinters = spawnChecked "system-config-printer"

openScanner :: X ()
openScanner = spawnChecked "gscan2pdf"

openWebcam :: X ()
openWebcam = spawnChecked "guvcview"
