module User.Workspaces (
    workspaceKeys,
    myWorkspaces,
    myScratchpads,
    prevWorkspace,
    nextWorkspace,
    wsFilter,
    nextLayout,
    resetLayout,
    toggleFullScreen,
    toggleTrueFullScreen,
    refreshWorkspace,
    incrementWindowSpacing,
    decrementWindowSpacing,
    incrementScreenSpacing,
    decrementScreenSpacing,
    moveToNextEmptyWorkspace,
    pullWindowToWorkspace,
    pushWindowToWorkspace,
    shrinkMasterPane,
    expandMasterPane,
    incrementMasterPane,
    decrementMasterPane,
    scratchPadHtop,
    scratchPadBtop,
    scratchPadTerminal,
) where

import Control.Monad (unless)
import XMonad
import XMonad.Actions.CycleWS
import XMonad.Hooks.ManageDocks (SetStruts (..))
import XMonad.Layout.MultiToggle
import XMonad.Layout.MultiToggle.Instances
import XMonad.Layout.Spacing
import XMonad.StackSet qualified as W
import XMonad.Util.NamedScratchpad

import User.Terminal (popupName, terminalName)

-- Workspace Names
wsSystem, wsWeb, wsAi, wsOffice, wsPhone :: String
wsNews, wsRss, wsSocial, wsGraphics :: String
wsVideo, wsMusic, wsFinance, wsWork, wsMisc :: String
-- Main
wsSystem = "System"
wsWeb = "Web"
wsAi = "AI"
-- Util
wsOffice = "Office"
wsPhone = "Phone"
wsGraphics = "Graphics"

-- Read, view, listen
wsNews = "News"
wsRss = "RSS"
wsVideo = "Video"
wsMusic = "Music"
wsSocial = "Social"

-- Context
wsFinance = "Finance"
wsWork = "Work"
wsMisc = "Misc"

-- Helper to create WSType from workspace name
wsType :: String -> WSType
wsType name = WSIs (return (\ws -> W.tag ws == name))

{- | The workspaces, in the bar's order, each with the key that picks it in
the menus (Super+I, then the key; and the window menu's pull and send).
-}
workspaceKeys :: [(KeySym, WorkspaceId)]
workspaceKeys =
    [ (xK_s, wsSystem)
    , (xK_w, wsWeb)
    , (xK_a, wsAi)
    , (xK_o, wsOffice)
    , (xK_e, wsPhone)
    , (xK_g, wsGraphics)
    , (xK_n, wsNews)
    , (xK_r, wsRss)
    , (xK_v, wsVideo)
    , (xK_m, wsMusic)
    , (xK_f, wsFinance)
    , (xK_i, wsSocial)
    , (xK_k, wsWork)
    , (xK_c, wsMisc)
    ]

myWorkspaces :: [String]
myWorkspaces = map snd workspaceKeys

myScratchpads :: [NamedScratchpad]
myScratchpads =
    [ NS
        "htop"
        (terminalName ++ " -n htop -e htop")
        (appName =? "htop")
        ( customFloating $
            W.RationalRect (1 / 4) (1 / 4) (1 / 2) (1 / 2)
        )
    , NS
        "btop"
        (terminalName ++ " -n btop -e btop")
        (appName =? "btop")
        ( customFloating $
            W.RationalRect (1 / 4) (1 / 4) (1 / 2) (1 / 2)
        )
    , NS
        "terminal"
        (terminalName ++ " -n " ++ popupName)
        (appName =? popupName)
        ( customFloating $
            W.RationalRect (1 / 4) (1 / 4) (1 / 2) (1 / 2)
        )
    ]

-- Workspace Actions

prevWorkspace :: X ()
prevWorkspace = moveTo Prev wsFilter

nextWorkspace :: X ()
nextWorkspace = moveTo Next wsFilter

wsFilter :: WSType
wsFilter = ignoringWSs [scratchpadWorkspaceTag]

nextLayout :: X ()
nextLayout = sendMessage NextLayout

{- | The workspace's layout as it starts: the first layout, no full screen,
with the bar and the gaps (upstream's mod-shift-space). A restart keeps each
workspace's layout, so after a change to the layouts, this brings one up to
date.
-}
resetLayout :: X ()
resetLayout = asks (layoutHook . config) >>= setLayout

{- | Full screen comes in two steps: the workspace's (FULL, inside the bar and
the gaps), and the screen's (NBFULL, Full without borders, and no bar or
gaps). FULL and NBFULL share one MultiToggle, so turning one on turns the
other off. Each key sets every part, rather than flipping it, so the bar and
the gaps can't get out of step with the layout.
-}
toggleFullScreen :: X ()
toggleFullScreen = do
    screenFull <- isActive NBFULL
    if screenFull
        then setScreenFull False >> setToggle FULL True -- down a step
        else isActive FULL >>= setToggle FULL . not

toggleTrueFullScreen :: X ()
toggleTrueFullScreen = isActive NBFULL >>= setScreenFull . not

setScreenFull :: Bool -> X ()
setScreenFull on = do
    setToggle NBFULL on
    sendMessage $ if on then SetStruts [] [minBound ..] else SetStruts [minBound ..] []
    setScreenSpacingEnabled (not on)
    setWindowSpacingEnabled (not on)

isActive :: (Transformer t Window) => t -> X Bool
isActive t = do
    ws <- gets (W.workspace . W.current . windowset)
    (== Just True) <$> isToggleActive t ws

setToggle :: (Transformer t Window) => t -> Bool -> X ()
setToggle t on = do
    now <- isActive t
    unless (now == on) $ sendMessage (Toggle t)

refreshWorkspace :: X ()
refreshWorkspace = refresh

incrementWindowSpacing :: X ()
incrementWindowSpacing = incWindowSpacing 1

decrementWindowSpacing :: X ()
decrementWindowSpacing = decWindowSpacing 1

incrementScreenSpacing :: X ()
incrementScreenSpacing = incScreenSpacing 1

decrementScreenSpacing :: X ()
decrementScreenSpacing = decScreenSpacing 1

moveToNextEmptyWorkspace :: X ()
moveToNextEmptyWorkspace = moveTo Next emptyWS

-- | Send the focused window to a workspace and follow it
pullWindowToWorkspace :: String -> X ()
pullWindowToWorkspace ws = shiftTo Next (wsType ws) >> moveTo Next (wsType ws)

-- | Send the focused window to a workspace without following
pushWindowToWorkspace :: String -> X ()
pushWindowToWorkspace ws = shiftTo Next (wsType ws)

shrinkMasterPane :: X ()
shrinkMasterPane = sendMessage Shrink

expandMasterPane :: X ()
expandMasterPane = sendMessage Expand

incrementMasterPane :: X ()
incrementMasterPane = sendMessage (IncMasterN 1)

decrementMasterPane :: X ()
decrementMasterPane = sendMessage (IncMasterN (-1))

-- Scratchpad Actions

scratchPadHtop :: X ()
scratchPadHtop = namedScratchpadAction myScratchpads "htop"

scratchPadBtop :: X ()
scratchPadBtop = namedScratchpadAction myScratchpads "btop"

scratchPadTerminal :: X ()
scratchPadTerminal = namedScratchpadAction myScratchpads "terminal"
