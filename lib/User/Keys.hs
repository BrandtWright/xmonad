{- | The key tree: its type, and what's made from it. User.Bindings says which
keys do what; this module turns that into XMonad's keys (with a pop-up of
the next keys after a prefix), the TreeSelect menu, the key search and the
PDF. Each key's hint ("M-A, S, U") is worked out from the keys themselves.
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
import Control.Monad (join)
import Data.Char (toUpper)
import Data.IORef (newIORef, readIORef, writeIORef)
import Data.List (intercalate, isPrefixOf)
import Data.Map qualified as M
import Data.Maybe (fromMaybe)
import Data.Tree (Tree (..))
import Graphics.X11.ExtraTypes.XF86
import XMonad
import XMonad.Actions.Submap (submap)
import XMonad.Actions.TreeSelect qualified as TS
import XMonad.Util.XUtils (WindowConfig, withSimpleWindow)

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
    go path (Action m k desc a) = [HAction (intercalate ", " (path ++ [keyHint m k])) desc a]
    go path (Section name cs) = [HGroup name (concatMap (go path) cs)]
    go path (Group m k name cs) = [HGroup name (concatMap (go (path ++ [keyHint m k])) cs)]

--------------------------------------------------------------------------------
-- Hints
--------------------------------------------------------------------------------

-- | A key as the hints write it: "M-F", "MS-Space", "C-=", "AudioMute".
keyHint :: KeyMask -> KeySym -> String
keyHint m k = prefix ++ keyName k
  where
    mods = concat [s | (bit, s) <- [(mod4Mask, "M"), (controlMask, "C"), (shiftMask, "S")], m .&. bit /= 0]
    prefix = if null mods then "" else mods ++ "-"

keyName :: KeySym -> String
keyName k = fromMaybe (plain (keysymToString k)) (lookup k names)
  where
    plain [c] = [toUpper c]
    plain s
        | "XF86" `isPrefixOf` s = drop 4 s
        | otherwise = s
    names =
        [ (xK_space, "Space")
        , (xK_BackSpace, "Backspace")
        , (xK_equal, "=")
        , (xK_minus, "-")
        , (xK_slash, "/")
        , (xK_comma, ",")
        , (xK_period, ".")
        , (xK_semicolon, ";")
        , (xF86XK_AudioRaiseVolume, "AudioRaise")
        , (xF86XK_AudioLowerVolume, "AudioLower")
        , (xF86XK_MonBrightnessUp, "BrightUp")
        , (xF86XK_MonBrightnessDown, "BrightDown")
        ]

--------------------------------------------------------------------------------
-- XMonad's Keys
--------------------------------------------------------------------------------

{- | XMonad's keymap. A section's keys are used as they are; a group's key
opens a pop-up of its children's keys and descriptions, in the tree's order,
with "…" after those that lead to more, and waits for the next key, as
visualSubmap does, but with the hints' names for the keys.
-}
toXMonadKeys :: WindowConfig -> [Binding] -> M.Map (KeyMask, KeySym) (X ())
toXMonadKeys wc = M.fromList . concatMap key
  where
    key (Action m k _ a) = [((m, k), a)]
    key (Section _ cs) = concatMap key cs
    key (Group m k _ cs) = [((m, k), menu cs)]

    -- After a prefix: one line per key, then, once the pop-up is gone (so a
    -- group's pop-up replaces it), the chosen key's action.
    menu cs = do
        let es = entries cs
            width = maximum [length h | (h, _, _, _) <- es]
            line (h, desc, _, _) = h ++ replicate (width - length h + 2) ' ' ++ desc
        chosen <- io (newIORef (return ()))
        withSimpleWindow wc (map line es) $
            submap (M.fromList [(mk, io (writeIORef chosen a)) | (_, _, mk, a) <- es])
        join (io (readIORef chosen))

    -- The keys after a prefix, as (hint, description, key, action).
    entries = concatMap entry
    entry (Action m k desc a) = [(keyHint m k, desc, (m, k), a)]
    entry (Section _ cs) = entries cs
    entry (Group m k name cs) = [(keyHint m k, name ++ " …", (m, k), menu cs)]

{- | Keys used twice at one level, with their hints. XMonad's keymap keeps
only the last silently, so the start-up hook reports any.
-}
duplicateKeys :: [Binding] -> [String]
duplicateKeys = level []
  where
    level path bs =
        let here = concatMap flat bs
            dups = [keyHint m k | (i, (m, k)) <- zip [0 :: Int ..] here, (m, k) `elem` take i here]
         in map (\h -> intercalate ", " (path ++ [h])) dups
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
