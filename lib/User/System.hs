-- | Looking after the system. Each opens a small terminal, which stays until
-- a key is pressed.
module User.System (
    installPackage,
    endProcess,
    backupStatus,
    provisionStatus,
) where

import XMonad

import User.Terminal

installPackage :: X ()
installPackage = launchHeldTUI "package-install" "120x30"

endProcess :: X ()
endProcess = launchHeldTUI "process-kill" "120x30"

backupStatus :: X ()
backupStatus = launchHeldTUI "backup-status" "80x8"

provisionStatus :: X ()
provisionStatus = launchHeldTUI "sudo provision status" "100x20"
