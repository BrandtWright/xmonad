module User.Git where

import XMonad

import User.Spawn (safeSpawn)
import User.Terminal (launchFloatingTUI)

findRepoAndTig :: X ()
findRepoAndTig = launchFloatingTUI "repo-tig" "120x30"

findRepoAndOpenInConsole :: X ()
findRepoAndOpenInConsole = safeSpawn "repo-shell"

dmenuTig :: X ()
dmenuTig = safeSpawn "repo-tig"
