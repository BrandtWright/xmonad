module User.Bookmarks (
    openWebBookmark,
    createWebBookmark,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal

openWebBookmark :: X ()
openWebBookmark = launchFloatingTUI "bookmark-open" "120x30"

createWebBookmark :: X ()
createWebBookmark = spawnChecked "bookmark-add"
