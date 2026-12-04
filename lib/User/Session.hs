module User.Session where

import Data.Map qualified as M
import System.Exit (exitSuccess)
import XMonad
import XMonad.Util.Dmenu (menuMapArgs)

-- Utility

doNothing :: X ()
doNothing = return ()

-- XMonad Control

recompileXmonad :: X ()
recompileXmonad = spawn "xmonad --recompile"

restartXmonad :: X ()
restartXmonad = spawn "xmonad --restart"

-- | End the session, after asking. "No" comes first, so Enter alone, or Escape,
-- changes nothing.
logOut :: X ()
logOut = menuMapArgs "dmenu" ["-i", "-p", "Log out?"] answers >>= maybe doNothing id
  where
    answers = M.fromList [("No", doNothing), ("Yes", io exitSuccess)]

-- Screen

lockScreen :: X ()
lockScreen = spawn "xset s activate"

-- Compositor

restartPicom :: X ()
restartPicom = spawn "killall picom;sleep 0.1;picom -b"
