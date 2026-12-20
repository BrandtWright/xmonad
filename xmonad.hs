--------------------------------------------------------------------------------
--
--  	  _/      _/  _/      _/    _/_/    _/      _/    _/_/    _/_/_/
--  	   _/  _/    _/_/  _/_/  _/    _/  _/_/    _/  _/    _/  _/    _/
--  	    _/      _/  _/  _/  _/    _/  _/  _/  _/  _/_/_/_/  _/    _/
--  	 _/  _/    _/      _/  _/    _/  _/    _/_/  _/    _/  _/    _/
--    _/      _/  _/      _/    _/_/    _/      _/  _/    _/  _/_/_/
--
--------------------------------------------------------------------------------
--
--  by Brandt Wright
--
--------------------------------------------------------------------------------

import Data.Map qualified as M
import Data.Monoid
import XMonad
import XMonad.Hooks.StatusBar
import XMonad.Hooks.StatusBar.PP
import XMonad.Hooks.EwmhDesktops
import XMonad.Hooks.InsertPosition
import XMonad.Hooks.ManageDocks
import XMonad.Hooks.ManageHelpers
import XMonad.Hooks.ServerMode
import XMonad.Hooks.UrgencyHook
import XMonad.StackSet qualified as W
import XMonad.Util.Loggers
import XMonad.Util.NamedScratchpad
import XMonad.Util.SpawnOnce

import User.Bindings (keyMap, reportDuplicateKeys)
import User.Layouts (layoutIcon, layouts)
import User.Session (lockScreen, logOut, recompileAndRestartXmonad, recompileXmonad, restartXmonad)
import User.Terminal
import User.Scratchpads (myScratchpads)
import User.Theme
import User.Windows (closeWindow)
import User.Workspaces

--------------------------------------------------------------------------------
-- Keys
--------------------------------------------------------------------------------

myKeys :: XConfig l -> M.Map (KeyMask, KeySym) (X ())
myKeys _ = keyMap

myBorderWidth :: Dimension
myBorderWidth = 1

-------------------------------------------------------------------------------
-- Mouse Support
-------------------------------------------------------------------------------

myFocusFollowsMouse :: Bool
myFocusFollowsMouse = False

-- | Super with a button, on any window: each also makes it the master.
myMouseBindings :: XConfig l -> M.Map (KeyMask, Button) (Window -> X ())
myMouseBindings _ =
    M.fromList
        [ ((mod4Mask, button1), \w -> focus w >> mouseMoveWindow w >> windows W.shiftMaster) -- float, and drag to move
        , ((mod4Mask, button2), \w -> focus w >> windows W.shiftMaster)
        , ((mod4Mask, button3), \w -> focus w >> mouseResizeWindow w >> windows W.shiftMaster) -- float, and drag to resize
        ]

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------
-- ServerMode allows external programs to send commands to XMonad via xmonadctl.
-- Usage: xmonadctl <command>
-- Example: xmonadctl lock-screen
--------------------------------------------------------------------------------

myServerCommands :: [(String, X ())]
myServerCommands =
    [ ("lock-screen", lockScreen)
    , ("restart", restartXmonad)
    , ("recompile", recompileXmonad)
    , ("recompile-restart", recompileAndRestartXmonad)
    , ("quit", logOut)
    , ("next-workspace", nextWorkspace)
    , ("prev-workspace", prevWorkspace)
    , ("next-layout", nextLayout)
    , ("reset-layout", resetLayout)
    , ("toggle-fullscreen", toggleFullScreen)
    , ("close-window", closeWindow)
    ]

myEventHook :: Event -> X All
myEventHook = serverModeEventHookCmd' $ return myServerCommands

--------------------------------------------------------------------------------
-- Startup
--------------------------------------------------------------------------------
-- Run each time XMonad starts, a restart too; spawnOnce's only at login.
--------------------------------------------------------------------------------

myStartupHook :: X ()
myStartupHook = do
    reportDuplicateKeys
    spawnOnce "picom -b"

--------------------------------------------------------------------------------
-- Windows
--------------------------------------------------------------------------------
-- Where a new window goes: which ones float, and where. To find a window's
-- className and appName (the second and the first of its WM_CLASS), run this
-- and click on the window: xprop WM_CLASS
--------------------------------------------------------------------------------

myManageHook :: ManageHook
myManageHook =
    insertPosition Above Newer
        <+> composeAll
            [ className =? "Gimp" --> doFloat
            , className =? "Tk" --> doFloat
            , className =? "mpv" --> doCenterFloat
            , className =? "feh" --> doCenterFloat
            , className =? "Thunar" --> doCenterFloat
            , className =? "Nautilus" --> doCenterFloat
            , className =? "Plugin-container" --> doCenterFloat
            , className =? "Screenkey" --> doRectFloat (W.RationalRect 0.7 0.9 0.3 0.1)
            , className =? "XClock" --> doSideFloat NE
            , className =? "zenity" --> doCenterFloat
            , className =? "Gcr-prompter" --> doCenterFloat
            , resource =? "desktop_window" --> doIgnore
            , appName =? floatingName --> doCenterFloat
            , title =? "vCoolor" --> doCenterFloat
            , title =? "Bluetooth" --> doCenterFloat
            , title =? "Figure 1" --> doCenterFloat
            , isDialog --> doCenterFloat
            , isFullscreen --> doFullFloat
            ]

--------------------------------------------------------------------------------
-- Xmobar
--------------------------------------------------------------------------------
{- | xmobar, started and stopped with XMonad (stopped on a restart too, so
copies don't pile up), reading the workspaces, the layout and the title from
the _XMONAD_LOG property (xmobar's XMonadLog), not from a pipe: so xmobar can
be restarted on its own, after its settings change.
-}
myStatusBar :: StatusBarConfig
myStatusBar =
    statusBarProp
        "xmobar $HOME/.config/xmobar/xmobarrc"
        (pure (filterOutWsPP [scratchpadWorkspaceTag] myPP))

myPP :: PP
myPP =
    xmobarPP
        { ppOrder = order
        , ppCurrent = xmobarColor accentForeground barBackground . const "●"
        , ppUrgent = xmobarColor errorForeground barBackground . const "●"
        , ppVisible = xmobarColor successForeground barBackground . const "⦿"
        , ppHidden = xmobarColor dimForeground barBackground . const "●"
        , ppHiddenNoWindows = xmobarColor dimForeground barBackground . const "○"
        , ppTitle = xmobarColor barForeground barBackground . pad . shorten 50
        , ppWsSep = " "
        , ppSep = "   "
        , ppLayout = xmobarColor barForeground barBackground . (" " ++) . layoutIcon
        , ppExtras = [lWorkspaceName]
        }
  where
    -- The layout, the workspaces, the workspace's name, then the title.
    order (ws : l : t : extras) = [l, ws] ++ extras ++ [t]
    order other = other
    lWorkspaceName = xmobarColorL barForeground barBackground . padL . padL $ logCurrent

{- | Without 'ewmhFullscreen', on purpose: it would let a program's own full
screen cover the whole screen at once. Instead, full screen comes in layers:

1. the program's own (a browser's F11): it fills its tile;
2. Super+F: the tile fills the screen, inside the bar and the gaps;
3. Super+Shift+F, or Super+W U: it covers everything.

See 'toggleFullScreen' for the last two.
-}
main :: IO ()
main =
    xmonad $
        withSB myStatusBar . ewmh . docks $
            withUrgencyHook NoUrgencyHook $
                def
                    { terminal = terminalName
                    , focusFollowsMouse = myFocusFollowsMouse
                    , borderWidth = myBorderWidth
                    , modMask = mod4Mask
                    , workspaces = myWorkspaces
                    , normalBorderColor = documentBackground
                    , focusedBorderColor = focusForeground
                    , keys = myKeys
                    , mouseBindings = myMouseBindings
                    , layoutHook = layouts
                    , manageHook = myManageHook <+> namedScratchpadManageHook myScratchpads
                    , handleEventHook = myEventHook
                    , startupHook = myStartupHook
                    }
