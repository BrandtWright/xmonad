module User.Theme (
    fontJetBrainsMonoRegular20,
    fontJetBrainsMonoSize10,
    fontMononokiNerdFontRegular12,
    barForeground,
    barBackground,
    raisedForeground,
    raisedBackground,
    accentForeground,
    selectedItemForeground,
    selectedItemBackground,
    errorForeground,
    successForeground,
    dimForeground,
    documentBackground,
    focusForeground,
    argb,
) where

import Control.Exception (IOException, evaluate, try)
import Data.Char (isSpace)
import Data.List (find, isSuffixOf)
import Data.Word (Word64)
import Numeric (readHex)
import System.Directory (getHomeDirectory)
import System.IO.Unsafe (unsafePerformIO)

-- The theme is read from ~/.Xresources itself, not from the X server's
-- database, so it doesn't matter whether xrdb has run yet. The file is read
-- as it is: cpp directives (#define, #include) aren't expanded.

{- | The lines of ~/.Xresources, read once, when a colour is first needed; none
if it can't be read, so every colour takes its fallback.
-}
{-# NOINLINE xresources #-}
xresources :: [String]
xresources = unsafePerformIO $ either noLines lines <$> try readXresources
  where
    -- Read to the end here, so a bad character fails inside the try.
    readXresources = do
        content <- readFile . (++ "/.Xresources") =<< getHomeDirectory
        content <$ evaluate (length content)
    noLines :: IOException -> [String]
    noLines _ = []

{- | Look up a value from ~/.Xresources.
Matches lines where the resource name ends with ".<key>" or equals "<key>".
Returns the fallback if not found or if the file cannot be parsed.
-}
xColor :: String -> String -> String
xColor key fallback = maybe fallback extractValue (find matchLine xresources)
  where
    matchLine l =
        let resourceName = takeWhile (/= ':') l
         in ("." ++ key) `isSuffixOf` resourceName || key == resourceName
    -- Extract the value after the colon, trimming whitespace
    extractValue l =
        let afterColon = drop 1 $ dropWhile (/= ':') l
         in trim afterColon
    trim s = dropWhile isSpace $ reverse $ dropWhile isSpace $ reverse s

-- Fonts

fontJetBrainsMonoRegular20 :: String
fontJetBrainsMonoRegular20 = "xft:JetBrainsMono Nerd Font Mono:regular:pixelsize=20"

fontJetBrainsMonoSize10 :: String
fontJetBrainsMonoSize10 = "xft:JetBrainsMono Nerd Font Mono:size=10:antialias=true:hinting=true"

fontMononokiNerdFontRegular12 :: String
fontMononokiNerdFontRegular12 = "xft:Mononoki Nerd Font:size=12:antialias=true"

-- Theme Colors
--
-- The theme's concepts, from ~/.Xresources: spf.<concept>.fg and .bg, named
-- for what a colour is for, not what it looks like. Each falls back to the
-- colour it has in the theme today.

spf :: String -> String -> String
spf name = xColor ("spf." ++ name)

-- | Bars: xmobar, the tabs not in focus, the prompts.
barForeground :: String
barForeground = spf "bar.fg" "#ab9383"

barBackground :: String
barBackground = spf "bar.bg" "#231d18"

-- | What floats above the page: the key tree's entries.
raisedForeground :: String
raisedForeground = spf "raised.fg" "#e9dab6"

raisedBackground :: String
raisedBackground = spf "raised.bg" "#2e2621"

-- | The accent: the current workspace, the prompts' border.
accentForeground :: String
accentForeground = spf "accent.fg" "#ab9383"

-- | The chosen item: the tab in focus, the prompts' highlighted entry.
selectedItemForeground :: String
selectedItemForeground = spf "selected_item.fg" "#e9dab6"

selectedItemBackground :: String
selectedItemBackground = spf "selected_item.bg" "#443932"

-- | What wants attention: an urgent workspace or tab.
errorForeground :: String
errorForeground = spf "error.fg" "#cb8781"

-- | A workspace showing on another screen.
successForeground :: String
successForeground = spf "success.fg" "#83b384"

-- | Workspaces in the background.
dimForeground :: String
dimForeground = spf "dim.fg" "#877366"

-- | The desktop behind the windows: the border of a window not in focus.
documentBackground :: String
documentBackground = spf "document.bg" "#191410"

-- | The border of the window in focus.
focusForeground :: String
focusForeground = spf "focus.fg" "#9a8556"

-- Colours as Numbers

{- | A "#rrggbb" colour as the number TreeSelect takes, 0xAARRGGBB, with the
given opacity: 0x00 is clear, 0xff solid. Anything else is black.
-}
argb :: Word64 -> String -> Word64
argb opacity colour = opacity * 0x1000000 + rgb
  where
    rgb = case colour of
        '#' : digits | length digits == 6, [(n, "")] <- readHex digits -> n
        _ -> 0
