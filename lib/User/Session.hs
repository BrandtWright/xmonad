module User.Session (
    recompileXmonad,
    restartXmonad,
    recompileAndRestartXmonad,
    logOut,
    suspend,
    restartComputer,
    powerOff,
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

-- | End the session, after asking
logOut :: X ()
logOut = confirm "Log out?" (io exitSuccess)

-- Power

-- | Sleep, with everything kept in memory. The screen locks first, where
-- something such as xss-lock waits for it.
suspend :: X ()
suspend = systemctl "suspend"

restartComputer :: X ()
restartComputer = confirm "Restart the computer?" (systemctl "reboot")

powerOff :: X ()
powerOff = confirm "Power off?" (systemctl "poweroff")

-- | With a notice if it's refused, such as while an update holds it off.
systemctl :: String -> X ()
systemctl verb =
    spawn $ "out=$(systemctl " ++ verb ++ " 2>&1) || notify-send -u critical 'Could not " ++ verb ++ "' \"$out\""

-- | Ask first. "No" comes first, so Enter alone, or Escape, changes nothing.
confirm :: String -> X () -> X ()
confirm question action =
    menuMapArgs "dmenu" ["-i", "-p", question] answers >>= fromMaybe doNothing
  where
    answers = M.fromList [("No", doNothing), ("Yes", action)]

-- Screen

lockScreen :: X ()
lockScreen = spawn "xset s activate"

-- Compositor

restartPicom :: X ()
restartPicom = spawn "pkill -x picom; while pgrep -x picom >/dev/null; do sleep 0.1; done; picom -b"
