{-# LANGUAGE BangPatterns #-}

module User.Theme where

import Control.Exception (SomeException, try)
import Data.Char (isSpace)
import Data.List (find, isSuffixOf)
import System.Directory (getHomeDirectory)
import System.IO (hClose, hGetContents)
import System.IO.Unsafe (unsafePerformIO)
import System.Process (
    CreateProcess (..),
    StdStream (..),
    createProcess,
    proc,
    waitForProcess,
 )

-- Xresources Integration
--
-- We parse ~/.Xresources directly rather than querying the X resource database
-- via xrdb. This avoids a dependency on DISPLAY being set, which is important
-- because GHC may evaluate these expressions at compile time (when no X server
-- is available).
--
-- We run the file through cpp (the C preprocessor) before parsing. This is the
-- same preprocessing that xrdb performs, so #include, #define, and #ifdef
-- directives are handled correctly.

{- | Cached Xresources, parsed once at first access.
Runs ~/.Xresources through cpp to expand preprocessor directives (#include,
#define, etc.). Falls back to reading the file directly if cpp fails.
-}
{-# NOINLINE xresourcesCache #-}
xresourcesCache :: [String]
xresourcesCache = unsafePerformIO $ do
    home <- getHomeDirectory
    let xresourcesPath = home ++ "/.Xresources"
    -- Try running through cpp first for preprocessor support.
    -- We use createProcess instead of readProcess because xmonad's SIGCHLD
    -- handling can interfere with the simpler readProcess API.
    cppResult <- try (runCpp xresourcesPath) :: IO (Either SomeException String)
    case cppResult of
        Right output -> return (lines output)
        Left _ -> do
            -- Fall back to reading file directly if cpp fails
            fileResult <- try (readFile xresourcesPath) :: IO (Either SomeException String)
            case fileResult of
                Right content -> return (lines content)
                Left _ -> return []

{- | Run cpp on a file and return the processed output.
Uses createProcess with explicit handle management to work around
process handling issues in xmonad's environment.
-}
runCpp :: FilePath -> IO String
runCpp path = do
    let cpProcess =
            (proc "cpp" ["-P", path])
                { std_in = NoStream
                , std_out = CreatePipe
                , std_err = NoStream
                , -- Don't create a new process group; inherit xmonad's
                  create_group = False
                , -- Delegate Ctrl-C handling to the child
                  delegate_ctlc = True
                }
    (_, Just hout, _, ph) <- createProcess cpProcess
    output <- hGetContents hout
    -- Force evaluation of output before closing handle
    let !result = length output `seq` output
    hClose hout
    _ <- waitForProcess ph
    return result

{- | Look up a value from ~/.Xresources.
Matches lines where the resource name ends with ".<key>" or equals "<key>".
Returns the fallback if not found or if the file cannot be parsed.
-}
xColor :: String -> String -> String
xColor key fallback = maybe fallback extractValue (find matchLine xresourcesCache)
  where
    matchLine l =
        let resourceName = takeWhile (/= ':') l
         in ("." ++ key) `isSuffixOf` resourceName || key == resourceName
    -- Extract the value after the colon, trimming whitespace
    extractValue l =
        let afterColon = drop 1 $ dropWhile (/= ':') l
         in trim afterColon
    trim s = dropWhile isSpace $ reverse $ dropWhile isSpace $ reverse s

-- Font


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
barForeground = spf "bar.fg" "#a8948a"

barBackground :: String
barBackground = spf "bar.bg" "#221c19"

-- | The accent: the current workspace, the prompts' border.
accentForeground :: String
accentForeground = spf "accent.fg" "#a8948a"

-- | The chosen item: the tab in focus, the prompts' highlighted entry.
selectedItemForeground :: String
selectedItemForeground = spf "selected_item.fg" "#221c19"

selectedItemBackground :: String
selectedItemBackground = spf "selected_item.bg" "#a8948a"

-- | What wants attention: an urgent workspace or tab.
errorForeground :: String
errorForeground = spf "error.fg" "#c88484"

-- | A workspace showing on another screen.
successForeground :: String
successForeground = spf "success.fg" "#7b9d80"

-- | Workspaces in the background.
dimForeground :: String
dimForeground = spf "dim.fg" "#756157"

-- | The desktop behind the windows: the border of a window not in focus.
documentBackground :: String
documentBackground = spf "document.bg" "#1a1614"

-- | The border of the window in focus.
focusForeground :: String
focusForeground = spf "focus.fg" "#a38e5c"
