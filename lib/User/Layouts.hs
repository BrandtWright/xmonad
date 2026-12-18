-- The layouts' type is the whole list of them, spelt out; GHC works it out.
{-# OPTIONS_GHC -Wno-missing-signatures #-}

-- | The layouts, and their icons in the bar.
module User.Layouts (
    layouts,
    layoutIcon,
) where

import Data.Char (toLower)
import Data.Ratio ((%))
import XMonad
import XMonad.Hooks.ManageDocks (avoidStruts)
import XMonad.Layout.Gaps
import XMonad.Layout.Grid
import XMonad.Layout.MultiToggle
import XMonad.Layout.MultiToggle.Instances
import XMonad.Layout.NoBorders
import XMonad.Layout.Renamed
import XMonad.Layout.ResizableTile
import XMonad.Layout.Spacing
import XMonad.Layout.Spiral
import XMonad.Layout.Tabbed
import XMonad.Layout.ThreeColumns

import User.Theme

{- | The layouts, in the order Super+Space goes through them. Each one's name
is also its icon's: see 'layoutIcon'.

A restart keeps each workspace's layout as it was. After a change here, Super+
Shift+Space (Reset Layout) brings a workspace up to date.
-}
layouts =
    avoidStruts $
        renamed [CutWordsLeft 1] $ -- the word "Spacing", which spacingRaw adds
            spacingRaw False (squareBorder 10) True (squareBorder 10) True $
                mkToggle (NBFULL ?? FULL ?? EOT) $
                    smartBorders $
                        named "Tall" (ResizableTall 1 (3 / 100) (1 / 2) [])
                            ||| named "Mirror" (Mirror (Tall 1 (3 / 100) (3 / 5)))
                            ||| named "Spiral" (spiral (125 % 146))
                            ||| named "Grid" Grid
                            ||| named "Full" (noBorders Full)
                            ||| named "Tabbed" (gaps [(L, 10), (R, 10), (D, 5)] tabs)
                            ||| named "Col" (ThreeCol 1 (3 / 100) (3 / 7))
                            ||| named "Mid" (ThreeColMid 1 (3 / 100) (3 / 7))
  where
    squareBorder n = Border n n n n
    tabs = tabbedBottom shrinkText tabTheme

{- | A layout's icon in the bar: assets/<name>.xbm, its name in lower case
(xmobar's iconRoot is that folder). So a new layout needs only a name and an
icon to match.
-}
layoutIcon :: String -> String
layoutIcon name = "<icon=" ++ map toLower name ++ ".xbm/>"

tabTheme :: Theme
tabTheme =
    def
        { decoWidth = 200
        , decoHeight = 25
        , activeColor = selectedItemBackground
        , activeTextColor = selectedItemForeground
        , activeBorderColor = selectedItemBackground
        , inactiveColor = barBackground
        , inactiveTextColor = barForeground
        , inactiveBorderColor = barBackground
        , urgentColor = errorForeground
        , urgentTextColor = barBackground
        , urgentBorderColor = errorForeground
        , fontName = fontMononokiNerdFontRegular12
        }
