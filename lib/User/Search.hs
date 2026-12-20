module User.Search (
    searchSite,
    searchAnySite,
    searchArchWiki,
    findTask,
    findEmoji,
    findPassword,
    findUserName,
    findManPage,
    findCommand,
    searchTldr,
    findNote,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal

-- Websites

-- | Ask what to search for, and show the results in the browser. The sites are
-- site-search's own list: @site-search -l@.
searchSite :: String -> X ()
searchSite site = spawnChecked ("site-search " ++ site)

-- | Choose the site too, from the whole list
searchAnySite :: X ()
searchAnySite = spawnChecked "site-search"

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

-- | The offline copy
searchArchWiki :: X ()
searchArchWiki = spawnChecked "wiki-open"

-- Notes

findNote :: X ()
findNote = launchFloatingTUI "sh -c 'cd ~/data/base/slipbox && slip -f'" "100x40"

-- Tasks

findTask :: X ()
findTask = launchFloatingTUI "task-find" "120x30"

-- Emojis

findEmoji :: X ()
findEmoji = spawnChecked "emoji-pick"
