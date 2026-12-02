module User.Search where

import XMonad

import User.Spawn (safeSpawn)
import User.Terminal

-- Password

findPassword :: X ()
findPassword = safeSpawn "pass-pick -t"

findUserName :: X ()
findUserName = safeSpawn "pass-pick -t -u"

-- Documentation

findManPage :: X ()
findManPage = safeSpawn "man-open"

findCommand :: X ()
findCommand = launchHeldTUI "navi" "120x30"

searchTldr :: X ()
searchTldr = safeSpawn "tldr-open"

-- Notes

findNote :: X ()
-- findNote = launchFloatingTUI "slip -f" "100x40"
findNote = launchFloatingTUI "sh -c 'cd ~/data/base/slipbox && slip -f'" "100x40"

createNote :: X ()
createNote = launchFloatingTUI "sh -c 'cd ~/data/base/slipbox && slip -n'" "100x30"

-- Emojis

fzfEmojis :: X ()
fzfEmojis = launchFloatingTUI "emoji-pick" "100x30"

dmenuEmojis :: X ()
dmenuEmojis = safeSpawn "emoji-pick"
