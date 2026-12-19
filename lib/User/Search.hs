module User.Search (
    searchSite,
    findPassword,
    findUserName,
    findManPage,
    findCommand,
    searchTldr,
    findNote,
    createNote,
    fzfEmojis,
    dmenuEmojis,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal

-- Websites

-- | Ask what to search for, and show the results in the browser. The sites are
-- site-search's own list: @site-search -l@.
searchSite :: String -> X ()
searchSite site = spawnChecked ("site-search " ++ site)

-- Password

findPassword :: X ()
findPassword = spawnChecked "pass-pick -t"

findUserName :: X ()
findUserName = spawnChecked "pass-pick -t -u"

-- Documentation

findManPage :: X ()
findManPage = spawnChecked "man-open"

findCommand :: X ()
findCommand = launchHeldTUI "navi" "120x30"

searchTldr :: X ()
searchTldr = spawnChecked "tldr-open"

-- Notes

findNote :: X ()
findNote = launchFloatingTUI "sh -c 'cd ~/data/base/slipbox && slip -f'" "100x40"

createNote :: X ()
createNote = launchFloatingTUI "sh -c 'cd ~/data/base/slipbox && slip -n'" "100x30"

-- Emojis

fzfEmojis :: X ()
fzfEmojis = launchFloatingTUI "emoji-pick" "100x30"

dmenuEmojis :: X ()
dmenuEmojis = spawnChecked "emoji-pick"
