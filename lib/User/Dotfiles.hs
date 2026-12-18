module User.Dotfiles (
    stageDotfiles,
    editDotfiles,
    editScripts,
) where

import XMonad

import User.Terminal

stageDotfiles :: X ()
stageDotfiles = launchHeldTUI "dotfile-stage" "120x40"

editDotfiles :: X ()
editDotfiles = launchTUI "dotfile-edit" (Just "Dotfiles") Nothing

editScripts :: X ()
editScripts = launchTUI "script-edit" (Just "Scripts") Nothing
