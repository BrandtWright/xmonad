module User.Git (
    findRepoAndTig,
    findRepoAndOpenInConsole,
    dmenuTig,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal (launchFloatingTUI)

findRepoAndTig :: X ()
findRepoAndTig = launchFloatingTUI "repo-tig" "120x30"

findRepoAndOpenInConsole :: X ()
findRepoAndOpenInConsole = spawnChecked "repo-shell"

dmenuTig :: X ()
dmenuTig = spawnChecked "repo-tig"
