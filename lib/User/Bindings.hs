module User.Bindings (
    allBindings,
    keyMap,
    reportDuplicateKeys,
) where

import Data.List (intercalate, partition)
import Data.Map qualified as M
import Graphics.X11.ExtraTypes.XF86
import Graphics.X11.Types
import XMonad
import XMonad.Actions.CycleWS (toggleOrView)
import XMonad.Util.Dmenu (menuMapArgs)
import XMonad.Util.Run qualified as Run

import User.Apps
import User.Bookmarks
import User.Dotfiles
import User.Git
import User.Hardware
import User.Keys
import User.New
import User.Scratchpads
import User.Search
import User.Session
import User.System
import User.Terminal
import User.Tree (launchKeyTree)
import User.Utilities
import User.Windows
import User.Workspaces

--------------------------------------------------------------------------------
-- Modifier Key Shortcuts
--------------------------------------------------------------------------------

super :: KeyMask
super = mod4Mask

controlSuper :: KeyMask
controlSuper = mod4Mask .|. controlMask

shiftSuper :: KeyMask
shiftSuper = mod4Mask .|. shiftMask

controlShiftSuper :: KeyMask
controlShiftSuper = mod4Mask .|. controlMask .|. shiftMask

--------------------------------------------------------------------------------
-- All Keybindings
--------------------------------------------------------------------------------

{- | All keybindings in a single inline structure.
This structure defines BOTH the XMonad keybindings AND the TreeSelect menu.
-}
allBindings :: [Binding]
allBindings =
    -- Convenience Keys (top-level, no submap prefix)
    [ Section
        "Convenience Keys"
        [ Section
            "Mod"
            [ Action super xK_h "Previous Workspace" prevWorkspace
            , Action super xK_l "Next Workspace" nextWorkspace
            , Action super xK_j "Focus Next Window" focusNextWindow
            , Action super xK_k "Focus Previous Window" focusPrevWindow
            , Action super xK_c "Close Window" closeWindow
            , Action super xK_f "Toggle Full Screen" toggleFullScreen
            , Action super xK_space "Next Layout" nextLayout
            , Action super xK_v "Refresh Workspace" refreshWorkspace
            , Action super xK_equal "Increase Window Spacing" incrementWindowSpacing
            , Action super xK_minus "Decrease Window Spacing" decrementWindowSpacing
            , Action super xK_Return "Open Terminal" launchTerm
            , Action super xK_d "Notes Scratch Pad" padNotes
            , Action super xK_p "Dmenu Run" dmenuRun
            , Action super xK_t "Task List" padTasks
            , Action super xK_slash "Scratch Pad Terminal" padTerminal
            , Action super xK_g "Go to Urgent Window" focusUrgentWindow
            , Action super xK_BackSpace "Close Notification" closeNotification
            , Action super xK_F1 "Restart Picom" restartPicom
            , Action super xK_semicolon "Key Tree" (launchKeyTree allBindings)
            , Group
                super
                xK_i
                "Go to Workspace"
                ( workspaceActions toggleOrView
                    ++ [Action 0 xK_y "Next Empty" moveToNextEmptyWorkspace]
                    )
            ]
        , Section
            "Mod+Ctrl"
            [ Action controlSuper xK_h "Window to Prev Workspace" windowToPrevWorkspace
            , Action controlSuper xK_j "Swap Window Down" swapWindowDown
            , Action controlSuper xK_k "Swap Window Up" swapWindowUp
            , Action controlSuper xK_l "Window to Next Workspace" windowToNextWorkspace
            , Action controlSuper xK_p "Rotate Windows Down" rotateWindowsDown
            , Action controlSuper xK_n "Rotate Windows Up" rotateWindowsUp
            , Action controlSuper xK_comma "Increase Master Panes" incrementMasterPane
            , Action controlSuper xK_period "Decrease Master Panes" decrementMasterPane
            , Action controlSuper xK_a "Copy Window to All" copyWindowToAllWorkspaces
            , Action controlSuper xK_c "Kill Other Copies" killOtherWindowCopies
            , Action controlSuper xK_t "Push to Tiling" pushWindowToTilingMode
            , Action controlSuper xK_d "Work Scratch Pad" padWork
            , Action controlSuper xK_semicolon "View Keybinds" viewKeyBinds
            ]
        , Section
            "Mod+Shift"
            [ Action shiftSuper xK_j "Shrink Window" shrinkWindow
            , Action shiftSuper xK_k "Expand Window" expandWindow
            , Action shiftSuper xK_h "Shrink Master Pane" shrinkMasterPane
            , Action shiftSuper xK_l "Expand Master Pane" expandMasterPane
            , Action shiftSuper xK_f "True Full Screen" toggleTrueFullScreen
            , Action shiftSuper xK_space "Reset Layout" resetLayout
            , Action shiftSuper xK_m "Open App Menu" openAppMenu
            , Action shiftSuper xK_Return "Open Tmux Session" openSession
            , Action shiftSuper xK_slash "Open Floating Terminal" launchFloatingTerm
            , Action shiftSuper xK_BackSpace "Last Notification" lastNotification
            , Action shiftSuper xK_semicolon "Search Keybinds" searchKeyBinds
            ]
        , Section
            "Mod+Ctrl+Shift"
            [ Action controlShiftSuper xK_equal "Increase Screen Spacing" incrementScreenSpacing
            , Action controlShiftSuper xK_minus "Decrease Screen Spacing" decrementScreenSpacing
            ]
        , Section
            "Media Keys"
            [ Action 0 xF86XK_AudioRaiseVolume "Increase Volume" increaseVolume
            , Action 0 xF86XK_AudioLowerVolume "Decrease Volume" decreaseVolume
            , Action 0 xF86XK_AudioMute "Toggle Mute" toggleVolume
            , Action 0 xF86XK_MonBrightnessUp "Increase Brightness" increaseBrightness
            , Action 0 xF86XK_MonBrightnessDown "Decrease Brightness" decreaseBrightness
            , Action 0 xF86XK_AudioMicMute "Toggle Microphone" toggleMicrophone
            , Action 0 xF86XK_AudioPlay "Play or Pause" playPause
            , Action 0 xF86XK_AudioNext "Next Track" nextTrack
            , Action 0 xF86XK_AudioPrev "Previous Track" previousTrack
            , Action 0 xK_Print "Screenshot" takeScreenshot
            ]
        ]
    , -- Session (M-q prefix)
      Group
        super
        xK_q
        "Session"
        [ Action 0 xK_r "Recompile and Restart XMonad" recompileAndRestartXmonad
        , Action 0 xK_k "Lock Screen" lockScreen
        , Action 0 xK_n "Toggle Presenting" togglePresenting
        , Action 0 xK_p "Restart Picom" restartPicom
        , Action 0 xK_s "Suspend" suspend
        , Action shiftMask xK_r "Restart the Computer" restartComputer
        , Action shiftMask xK_p "Power Off" powerOff
        , Action shiftMask xK_q "Log Out" logOut
        , Group
            0
            xK_b
            "Key Binds"
            [ Action 0 xK_v "View Key Binds" viewKeyBinds
            , Action 0 xK_s "Search Key Binds" searchKeyBinds
            ]
        ]
    , -- Workspace Commands (M-w prefix)
      Group
        super
        xK_w
        "Workspace"
        [ Action 0 xK_h "Previous Workspace" prevWorkspace
        , Action 0 xK_l "Next Workspace" nextWorkspace
        , Action 0 xK_space "Next Layout" nextLayout
        , Action shiftMask xK_space "Reset Layout" resetLayout
        , Action 0 xK_f "Toggle Full Screen" toggleFullScreen
        , Action 0 xK_u "True Full Screen" toggleTrueFullScreen
        , Action 0 xK_v "Refresh Workspace" refreshWorkspace
        , Action 0 xK_equal "Increase Window Spacing" incrementWindowSpacing
        , Action 0 xK_minus "Decrease Window Spacing" decrementWindowSpacing
        , Action controlMask xK_equal "Increase Screen Spacing" incrementScreenSpacing
        , Action controlMask xK_minus "Decrease Screen Spacing" decrementScreenSpacing
        , Group
            super
            xK_i
            "Go to Workspace"
            ( workspaceActions toggleOrView
                ++ [Action 0 xK_y "Next Empty" moveToNextEmptyWorkspace]
                )
        ]
    , -- Window Commands (M-S-w prefix)
      Group
        shiftSuper
        xK_w
        "Window"
        [ Action 0 xK_g "Goto Window" gotoWindow
        , Action 0 xK_b "Find Window and Bring to Workspace" bringWindow
        , Action 0 xK_s "Find Window and Send to Workspace" sendWindow
        , Action 0 xK_j "Focus Next" focusNextWindow
        , Action 0 xK_k "Focus Previous" focusPrevWindow
        , Action 0 xK_c "Close" closeWindow
        , Action 0 xK_comma "Increase Master Panes" incrementMasterPane
        , Action 0 xK_period "Decrease Master Panes" decrementMasterPane
        , Action 0 xK_a "Copy to All Workspaces" copyWindowToAllWorkspaces
        , Action 0 xK_t "Push to Tiling" pushWindowToTilingMode
        , Action 0 xK_m "Move to Master" windowToMasterPane
        , Action controlSuper xK_k "Swap Up" swapWindowUp
        , Action controlSuper xK_j "Swap Down" swapWindowDown
        , Action controlSuper xK_l "To Next Workspace" windowToNextWorkspace
        , Action controlSuper xK_h "To Prev Workspace" windowToPrevWorkspace
        , Action shiftSuper xK_j "Shrink" shrinkWindow
        , Action shiftSuper xK_k "Expand" expandWindow
        , Action shiftSuper xK_h "Shrink Master" shrinkMasterPane
        , Action shiftSuper xK_l "Expand Master" expandMasterPane
        , Action controlSuper xK_p "Rotate Down" rotateWindowsDown
        , Action controlSuper xK_n "Rotate Up" rotateWindowsUp
        , Action shiftMask xK_a "Kill Other Copies" killOtherWindowCopies
        , Group
            0
            xK_u
            "Pull to Workspace"
            (workspaceActions pullWindowToWorkspace)
        , Group
            0
            xK_p
            "Send to Workspace"
            (workspaceActions pushWindowToWorkspace)
        ]
    , -- Open (M-o prefix): each named for the thing it puts on the screen
      Group
        super
        xK_o
        "Open"
        [ Action 0 xK_m "Mark (Web Bookmark)" openWebBookmark
        , Action 0 xK_o "LibreOffice" openLibreOffice
        , Group
            0
            xK_b
            "Browser"
            [ Action 0 xK_b "Brave" openBrowser
            , Action 0 xK_v "Vivaldi" openVivaldi
            , Action 0 xK_l "Luakit" openLuakit
            ]
        , Group
            0
            xK_c
            "Communication"
            [ Action 0 xK_m "Mail" openMail
            , Action 0 xK_r "News" openNews
            , Action 0 xK_i "Chat" openChat
            ]
        , Group
            0
            xK_d
            "Design"
            [ Action 0 xK_g "Gimp" openGimp
            , Action 0 xK_b "Blender" openBlender
            ]
        , Group
            0
            xK_f
            "Files"
            [ Action 0 xK_n "Nautilus" openNautilus
            , Action 0 xK_t "Thunar" openThunar
            , Action 0 xK_p "Pcmanfm" openPcmanfm
            , Action 0 xK_r "Ranger" openRanger
            , Action 0 xK_f "Vifm" openVifm
            , Action 0 xK_a "File Roller" openFileRoller
            ]
        , Group
            0
            xK_t
            "Terminal"
            [ Action 0 xK_t "Terminal" launchTerm
            , Action 0 xK_f "Floating" launchFloatingTerm
            , Action 0 xK_s "Tmux Session" openSession
            , Action 0 xK_a "Alacritty" openAlacritty
            ]
        , Group
            0
            xK_v
            "Development"
            [ Action 0 xK_c "VS Code" openVsCode
            , Action 0 xK_v "Virtual Machines" openVirtManager
            , Action 0 xK_k "Kubernetes" openK9s
            ]
        ]
    , -- New (M-n prefix)
      Group
        super
        xK_n
        "New"
        [ Action 0 xK_n "Note" newNote
        , Action 0 xK_t "Task" newTask
        , Action 0 xK_r "Reminder" newReminder
        , Action 0 xK_m "Mark (Web Bookmark)" newBookmark
        , Action 0 xK_s "Script" newScript
        , Action 0 xK_d "Document" newDocument
        , Action 0 xK_c "Spreadsheet" newSpreadsheet
        ]
    , -- Search (M-s prefix)
      Group
        super
        xK_s
        "Search"
        [ Group
            0
            xK_p
            "Password Store"
            [ Action 0 xK_u "Username" findUserName
            , Action 0 xK_p "Password" findPassword
            ]
        , Action 0 xK_e "Emojis" findEmoji
        , Group
            0
            xK_w
            "Web"
            [ Action 0 xK_w "DuckDuckGo" (searchSite "web")
            , Action 0 xK_k "Wikipedia" (searchSite "wikipedia")
            , Action 0 xK_y "YouTube" (searchSite "youtube")
            , Action 0 xK_m "Google Maps" (searchSite "maps")
            , Action 0 xK_a "ArchWiki" (searchSite "archwiki")
            , Action 0 xK_p "Arch Packages" (searchSite "arch-packages")
            , Action 0 xK_u "AUR" (searchSite "aur")
            , Action 0 xK_g "GitHub" (searchSite "github")
            , Action 0 xK_c "GitHub Code" (searchSite "github-code")
            ]
        , Group
            0
            xK_d
            "Documentation"
            [ Action 0 xK_d "DevDocs" (searchSite "devdocs")
            , Action 0 xK_a "Ansible" (searchSite "ansible")
            , Action 0 xK_h "Hoogle" (searchSite "hoogle")
            , Action 0 xK_n "Microsoft Learn" (searchSite "microsoft")
            , Action 0 xK_k "Kubernetes" (searchSite "kubernetes")
            , Action 0 xK_o "Docker" (searchSite "docker")
            , Action 0 xK_w "AWS" (searchSite "aws")
            , Action 0 xK_m "Arch Manual Pages" (searchSite "arch-man")
            , Action 0 xK_s "Stack Overflow" (searchSite "stackoverflow")
            , Action 0 xK_e "explainshell" (searchSite "explainshell")
            ]
        , Group
            0
            xK_r
            "Package Registries"
            [ Action 0 xK_d "Docker Hub" (searchSite "dockerhub")
            , Action 0 xK_p "PyPI" (searchSite "pypi")
            , Action 0 xK_n "npm" (searchSite "npm")
            , Action 0 xK_g "NuGet" (searchSite "nuget")
            ]
        , Action 0 xK_s "Any Site" searchAnySite
        , Action 0 xK_t "Tasks" findTask
        , Action 0 xK_a "Arch Wiki, Offline" searchArchWiki
        , Action 0 xK_m "Man Pages" findManPage
        , Action 0 xK_n "Notes" findNote
        , Action 0 xK_c "Commands" findCommand
        , Action 0 xK_l "TLDR" searchTldr
        ]
    , -- Utilities (M-u prefix)
      Group
        super
        xK_u
        "Utilities"
        [ Action 0 xK_c "Quick Calc" quickCalculator
        , Action 0 xK_q "Qalculate" openQalculate
        , Action 0 xK_Print "Screenshot" takeScreenshot
        , Action 0 xK_d "Dictionary" dictLookup
        , Action 0 xK_t "Thesaurus" thesaurusLookup
        , Group
            0
            xK_n
            "Notifications"
            [ Action 0 xK_c "Close" closeNotification
            , Action 0 xK_l "Show the Last One" lastNotification
            ]
        ]
    , -- Git (M-, prefix)
      Group
        super
        xK_comma
        "Git"
        [ Action 0 xK_t "Tig" findRepoAndTig
        , Action 0 xK_o "Open Repo" findRepoAndOpenInConsole
        ]
    , -- Dotfiles (M-. prefix)
      Group
        super
        xK_period
        "Dotfiles"
        [ Action 0 xK_b "Stage Dotfiles" stageDotfiles
        , Action 0 xK_c "Edit Dotfiles" editDotfiles
        , Action 0 xK_s "Edit Scripts" editScripts
        ]
    , -- Scratch Pads (M-r prefix)
      Group
        super
        xK_r
        "Scratch Pads"
        [ Action 0 xK_b "Btop" padBtop
        , Action 0 xK_h "Htop" padHtop
        , Action 0 xK_t "Terminal" padTerminal
        , Action 0 xK_n "Notes" padNotes
        , Action 0 xK_w "Work Notes" padWork
        , Action 0 xK_l "Task List" padTasks
        , Action 0 xK_m "Music" padMusic
        , Action 0 xK_v "Volume" padVolume
        ]
    , -- System (M-x prefix)
      Group
        super
        xK_x
        "System"
        [ Action 0 xK_i "Install a Package" installPackage
        , Action 0 xK_k "End a Process" endProcess
        , Action 0 xK_b "Last Backup" backupStatus
        , Action 0 xK_p "Last Provisioning Run" provisionStatus
        ]
    , -- Hardware (M-a prefix)
      Group
        super
        xK_a
        "Hardware"
        [ Action 0 xK_b "Bluetooth" openBluetooth
        , Action 0 xK_c "Scanner" openScanner
        , Action 0 xK_r "Printers" openPrinters
        , Action 0 xK_w "Webcam" openWebcam
        , Group
            0
            xK_k
            "Keyboard"
            [ Action 0 xK_m "App Menu" openAppMenu
            ]
        , Group
            0
            xK_t
            "Touchpad"
            [ Action 0 xK_t "Toggle Touchpad" toggleTouchPad
            ]
        , Group
            0
            xK_n
            "Network"
            [ Action 0 xK_v "Toggle VPN" toggleVpn
            , Action 0 xK_w "Join Wi-Fi" joinWifi
            ]
        , Group
            0
            xK_s
            "Speakers"
            [ Action 0 xK_u "Increase Volume" increaseVolume
            , Action 0 xK_d "Decrease Volume" decreaseVolume
            , Action 0 xK_t "Toggle Mute" toggleVolume
            , Action 0 xK_s "Select Output" selectPulseAudioSink
            , Action 0 xK_p "Pavucontrol" openPavucontrol
            , Action 0 xK_o "Mixer" padVolume
            ]
        , Group
            0
            xK_m
            "Microphone"
            [ Action 0 xK_u "Increase Volume" increaseMicrophone
            , Action 0 xK_d "Decrease Volume" decreaseMicrophone
            , Action 0 xK_t "Toggle Mute" toggleMicrophone
            , Action 0 xK_s "Select Microphone" selectMicrophone
            , Action 0 xK_o "Mixer" openMicrophoneMixer
            ]
        , Group
            0
            xK_p
            "Player"
            [ Action 0 xK_p "Play or Pause" playPause
            , Action 0 xK_n "Next Track" nextTrack
            , Action 0 xK_b "Previous Track" previousTrack
            ]
        , Group
            0
            xK_d
            "Display"
            [ Action 0 xK_u "Increase Brightness" increaseBrightness
            , Action 0 xK_d "Decrease Brightness" decreaseBrightness
            ]
        ]
    ]

--------------------------------------------------------------------------------
-- XMonad's Keys
--------------------------------------------------------------------------------

keyMap :: M.Map (KeyMask, KeySym) (X ())
keyMap = toXMonadKeys allBindings

-- | A notice for keys used twice at one level, of which XMonad keeps one.
reportDuplicateKeys :: X ()
reportDuplicateKeys =
    case duplicateKeys allBindings of
        [] -> return ()
        dups -> Run.safeSpawn "notify-send" ["-u", "critical", "XMonad: keys used twice", intercalate "; " dups]

-- | The four workspace menus' keys, from Workspaces' one list.
workspaceActions :: (WorkspaceId -> X ()) -> [Binding]
workspaceActions f = [Action 0 k ws (f ws) | (k, ws) <- workspaceKeys]

--------------------------------------------------------------------------------
-- Help Text Generation
--------------------------------------------------------------------------------

-- | Display all keybindings in dmenu and execute selected action
searchKeyBinds :: X ()
searchKeyBinds = do
    result <- menuMapArgs "pick" ["Keybindings"] actionMap
    case result of
        Just action -> action
        Nothing -> return ()
  where
    actionMap :: M.Map String (X ())
    actionMap = M.fromList $ concatMap (collect "") (hinted allBindings)

    -- The hints' column, as wide as the longest.
    width :: Int
    width = maximum (map length (concatMap hints (hinted allBindings)))
    hints (HAction hint _ _) = [hint]
    hints (HGroup _ children) = concatMap hints children

    collect :: String -> Hinted -> [(String, X ())]
    collect prefix (HAction hint desc action) =
        [(padHint hint ++ " " ++ (if null prefix then desc else prefix ++ " > " ++ desc), action)]
    collect prefix (HGroup name children) =
        concatMap (collect (if null prefix then name else prefix ++ " > " ++ name)) children

    padHint :: String -> String
    padHint h = h ++ replicate (width - length h + 2) ' '

-- | Generate PDF of all keybindings and display in zathura
viewKeyBinds :: X ()
viewKeyBinds =
    spawn $
        "echo "
            ++ shellQuote markdown
            ++ " | pandoc -f markdown -t pdf --pdf-engine=typst | zathura -c ~/.config/zathura/zathura-dark - &"
  where
    markdown = unlines $ ["# XMonad Keybindings", ""] ++ generateMarkdown 2 (hinted allBindings)

    -- Actions first, then nested groups, so an action can't appear to be
    -- under the last group.
    generateMarkdown :: Int -> [Hinted] -> [String]
    generateMarkdown depth bindings =
        let (actions, groups) = partition isAction bindings
         in concatMap (toMarkdown depth) actions
                ++ concatMap (toMarkdown depth) groups

    isAction :: Hinted -> Bool
    isAction HAction{} = True
    isAction _ = False

    -- Headings by depth, ## at the top, capped at Markdown's ######.
    toMarkdown :: Int -> Hinted -> [String]
    -- The keys as code, which keeps the two spaces between presses.
    toMarkdown _ (HAction hint desc _) = ["- `" ++ hint ++ "` — " ++ desc]
    toMarkdown depth (HGroup name children) =
        ["", replicate (min depth 6) '#' ++ " " ++ name, ""]
            ++ generateMarkdown (depth + 1) children

    shellQuote :: String -> String
    shellQuote str = "'" ++ concatMap escapeChar str ++ "'"
      where
        escapeChar '\'' = "'\\''"
        escapeChar c = [c]
