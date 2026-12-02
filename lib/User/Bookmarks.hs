module User.Bookmarks where

import XMonad

import User.Spawn (safeSpawn)
import User.Terminal

openWebBookmark :: X ()
openWebBookmark = launchFloatingTUI "bookmark-open" "120x30"

createWebBookmark :: X ()
createWebBookmark = safeSpawn "bookmark-add"
