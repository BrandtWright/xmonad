module User.Session (
    recompileXmonad,
    restartXmonad,
    recompileAndRestartXmonad,
    logOut,
    lockScreen,
    restartPicom,
) where

import Data.Map qualified as M
import Data.Maybe (fromMaybe)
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

-- As upstream's mod-q: the restart only follows a successful build, so a
-- mistake leaves the running XMonad as it is (build notifies either way).
recompileAndRestartXmonad :: X ()
recompileAndRestartXmonad = spawn "xmonad --recompile && xmonad --restart"

-- | End the session, after asking. "No" comes first, so Enter alone, or Escape,
-- changes nothing.
logOut :: X ()
logOut = menuMapArgs "dmenu" ["-i", "-p", "Log out?"] answers >>= fromMaybe doNothing
  where
    answers = M.fromList [("No", doNothing), ("Yes", io exitSuccess)]

-- Screen

lockScreen :: X ()
lockScreen = spawn "xset s activate"

-- Compositor

restartPicom :: X ()
restartPicom = spawn "pkill -x picom; while pgrep -x picom >/dev/null; do sleep 0.1; done; picom -b"
