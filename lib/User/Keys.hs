{- | The key tree: its type, and what's made from it. User.Bindings says which
keys do what; this module turns that into XMonad's keys, the TreeSelect menu,
the key search and the PDF. Each key's hint ("Super+A  S  U") is worked out from the keys themselves.
-}
module User.Keys (
    Binding (..),
    Hinted (..),
    hinted,
    toXMonadKeys,
    toTreeNodes,
    duplicateKeys,
) where

import Data.Bits ((.&.))
import Data.Char (toUpper)
import Data.List (intercalate, isPrefixOf)
import Data.Map qualified as M
import Data.Maybe (fromMaybe)
import Data.Tree (Tree (..))
import Graphics.X11.ExtraTypes.XF86
import XMonad
import XMonad.Actions.Submap (submap)
import XMonad.Actions.TreeSelect qualified as TS

--------------------------------------------------------------------------------
-- The Tree
--------------------------------------------------------------------------------

data Binding
    = -- | A key, its description, and what it does.
      Action KeyMask KeySym String (X ())
    | -- | A prefix key: after it, its children's keys.
      Group KeyMask KeySym String [Binding]
    | -- | A heading for the menu and the PDF only: its children's keys are
      -- used as they are, with no prefix.
      Section String [Binding]

-- | The tree, with each action's hint: the keys that reach it from the top.
data Hinted
    = HAction String String (X ())
    -- ^ The hint, the description, and the action.
    | HGroup String [Hinted]
    -- ^ A group or a section: its name, and its children.

hinted :: [Binding] -> [Hinted]
hinted = concatMap (go [])
  where
    go path (Action m k desc a) = [HAction (presses (path ++ [keyHint m k])) desc a]
    go path (Section name cs) = [HGroup name (concatMap (go path) cs)]
    go path (Group m k name cs) = [HGroup name (concatMap (go (path ++ [keyHint m k])) cs)]

--------------------------------------------------------------------------------
-- Hints
--------------------------------------------------------------------------------

{- | The presses that reach a key, two spaces apart: "Super+A  P  P". Each
press is one word, its modifiers joined to its key by "+", so the spaces can
only fall between presses.
-}
presses :: [String] -> String
presses = intercalate "  "

-- | One press, as it's said: "Super+F", "Super+Shift+Space", "Ctrl+=", "Mute".
keyHint :: KeyMask -> KeySym -> String
keyHint m k = intercalate "+" (mods ++ [keyName k])
  where
    mods = [s | (bit, s) <- [(mod4Mask, "Super"), (controlMask, "Ctrl"), (shiftMask, "Shift")], m .&. bit /= 0]

keyName :: KeySym -> String
keyName k = fromMaybe (plain (keysymToString k)) (lookup k names)
  where
    plain [c] = [toUpper c]
    plain s
        | "XF86" `isPrefixOf` s = drop 4 s
        | otherwise = s
    names =
        [ (xK_space, "Space")
        , (xK_Return, "Enter")
        , (xK_BackSpace, "Backspace")
        , (xK_Print, "PrtSc")
        , (xK_equal, "=")
        , (xK_minus, "-")
        , (xK_slash, "/")
        , (xK_comma, ",")
        , (xK_period, ".")
        , (xK_semicolon, ";")
        , (xF86XK_AudioRaiseVolume, "VolUp")
        , (xF86XK_AudioLowerVolume, "VolDown")
        , (xF86XK_AudioMute, "Mute")
        , (xF86XK_AudioMicMute, "MicMute")
        , (xF86XK_AudioPlay, "Play")
        , (xF86XK_AudioNext, "Next")
        , (xF86XK_AudioPrev, "Prev")
        , (xF86XK_MonBrightnessUp, "BrightUp")
        , (xF86XK_MonBrightnessDown, "BrightDown")
        ]

--------------------------------------------------------------------------------
-- XMonad's Keys
--------------------------------------------------------------------------------

{- | XMonad's keymap. A section's keys are used as they are; a group's key
waits for one of its children's keys (submap).
-}
toXMonadKeys :: [Binding] -> M.Map (KeyMask, KeySym) (X ())
toXMonadKeys = M.fromList . concatMap key
  where
    key (Action m k _ a) = [((m, k), a)]
    key (Section _ cs) = concatMap key cs
    key (Group m k _ cs) = [((m, k), submap (toXMonadKeys cs))]

{- | Keys used twice at one level, with their hints. XMonad's keymap keeps
only the last silently, so the start-up hook reports any.
-}
duplicateKeys :: [Binding] -> [String]
duplicateKeys = level []
  where
    level path bs =
        let here = concatMap flat bs
            dups = [keyHint m k | (i, (m, k)) <- zip [0 :: Int ..] here, (m, k) `elem` take i here]
         in map (\h -> presses (path ++ [h])) dups
                ++ concat [level (path ++ [keyHint m k]) cs | Group m k _ cs <- concatMap groups bs]
    flat (Section _ cs) = concatMap flat cs
    flat (Action m k _ _) = [(m, k)]
    flat (Group m k _ _) = [(m, k)]
    groups (Section _ cs) = concatMap groups cs
    groups g@Group{} = [g]
    groups _ = []

--------------------------------------------------------------------------------
-- The TreeSelect Menu
--------------------------------------------------------------------------------

toTreeNodes :: [Binding] -> [Tree (TS.TSNode (X ()))]
toTreeNodes = map node . hinted
  where
    node (HAction hint desc a) = Node (TS.TSNode desc hint a) []
    node (HGroup name cs) = Node (TS.TSNode (name ++ " >") "" (return ())) (map node cs)
