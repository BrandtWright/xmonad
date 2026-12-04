module User.Terminal
    ( terminalName
    , floatingName
    , popupName
    , launchTerm
    , launchFloatingTerm
    , launchTUI
    , launchFloatingTUI
    , launchHeldTUI
    ) where

import Data.Maybe (catMaybes)
import XMonad (X, spawn)

terminalName :: String
terminalName = "st"

{- | Names for terminal windows that XMonad places itself. `st -n NAME` sets the
first part of the window's WM_CLASS, which `appName` matches. It's fixed when
the window opens, while the title is free for the shell and programs to change.
-}
floatingName :: String
floatingName = "st-float" -- centred, at the size it asks for

popupName :: String
popupName = "st-popup" -- the terminal scratchpad, one window

-- | Configuration for building terminal commands
data TermConfig = TermConfig
    { termName :: Maybe String -- -n flag (matched by the manage hook)
    , termTitle :: Maybe String -- -t flag
    , termGeom :: Maybe String -- -g flag (geometry, e.g. "120x40")
    , termExec :: Maybe String -- -e command (Nothing = no -e flag)
    }

defaultTerm :: TermConfig
defaultTerm = TermConfig Nothing Nothing Nothing Nothing

-- | Build a terminal command string from config
buildTermCmd :: TermConfig -> String
buildTermCmd cfg =
    unwords $
        catMaybes
            [ Just terminalName
            , ("-n " ++) <$> termName cfg
            , ("-t '" ++) . (++ "'") <$> termTitle cfg -- wrap title in shell quotes
            , ("-g " ++) <$> termGeom cfg
            , ("-e " ++) <$> termExec cfg
            ]

launchTerm :: X ()
launchTerm = spawn $ buildTermCmd defaultTerm

launchFloatingTerm :: X ()
launchFloatingTerm = spawn $ buildTermCmd defaultTerm{termName = Just floatingName}

launchTUI :: String -> Maybe String -> Maybe String -> X ()
launchTUI command title geometry =
    spawn $
        buildTermCmd
            defaultTerm
                { termExec = Just command
                , termTitle = title
                , termGeom = geometry
                }

launchFloatingTUI :: String -> String -> X ()
launchFloatingTUI command geometry =
    spawn $
        buildTermCmd
            defaultTerm
                { termExec = Just command
                , termName = Just floatingName
                , termGeom = Just geometry
                }

{- | A floating terminal for a command that ends by itself: key-wait keeps it
open, with the command's result, until a key is pressed.
-}
launchHeldTUI :: String -> String -> X ()
launchHeldTUI command = launchFloatingTUI ("key-wait " ++ command)
