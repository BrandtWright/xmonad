module User.Bookmarks (
    openWebBookmark,
) where

import XMonad

import User.Terminal

openWebBookmark :: X ()
openWebBookmark = launchFloatingTUI "bookmark-open" "120x30"
