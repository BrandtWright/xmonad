{- | The scratch pads: one window each, which its key shows on the current
workspace, and hides again. A hidden one keeps running, as it was left.
-}
module User.Scratchpads (
    myScratchpads,
    padBtop,
    padHtop,
    padMusic,
    padNotes,
    padTasks,
    padTerminal,
    padVolume,
    padWork,
) where

import XMonad
import XMonad.StackSet qualified as W
import XMonad.Util.NamedScratchpad

import User.Terminal (popupName, terminalName)

myScratchpads :: [NamedScratchpad]
myScratchpads =
    [ pad "btop" "btop"
    , pad "htop" "htop"
    , pad "music" "ncmpcpp"
    , pad "notes" "scratch-open"
    , pad "tasks" "vit"
    , pad "volume" "wiremix"
    , pad "work" "nvim $HOME/data/projects/work/scratch.md"
    , NS "terminal" (terminalName ++ " -n " ++ popupName) (appName =? popupName) centred
    ]

-- | A terminal program. Its window has the pad's name (st's -n), which is how
-- XMonad finds it again.
pad :: String -> String -> NamedScratchpad
pad name command =
    NS name (unwords [terminalName, "-n", window, "-e", command]) (appName =? window) centred
  where
    window = "pad-" ++ name

-- | Half the screen each way, in the middle.
centred :: ManageHook
centred = customFloating $ W.RationalRect (1 / 4) (1 / 4) (1 / 2) (1 / 2)

toggle :: String -> X ()
toggle = namedScratchpadAction myScratchpads

padBtop :: X ()
padBtop = toggle "btop"

padHtop :: X ()
padHtop = toggle "htop"

padMusic :: X ()
padMusic = toggle "music"

padNotes :: X ()
padNotes = toggle "notes"

padTasks :: X ()
padTasks = toggle "tasks"

padTerminal :: X ()
padTerminal = toggle "terminal"

padVolume :: X ()
padVolume = toggle "volume"

padWork :: X ()
padWork = toggle "work"
