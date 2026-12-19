module User.Tree (launchKeyTree) where

import Data.Map qualified as M
import Data.Tree (Tree, flatten)
import XMonad
import XMonad.Actions.TreeSelect qualified as TS
import XMonad.Util.Font (initXMF, releaseXMF, textWidthXMF)

import User.Keys (Binding, toTreeNodes)
import User.Theme

--------------------------------------------------------------------------------
-- Launch Key Tree
--------------------------------------------------------------------------------

-- | The tree as a menu: pick an action to run it.
launchKeyTree :: [Binding] -> X ()
launchKeyTree bindings = do
    width <- longestName nodes
    TS.treeselectAction (keymapTreeConfig (width + 2 * margin)) nodes
  where
    nodes = toTreeNodes bindings
    margin = 8 -- what TreeSelect leaves before a name

-- | The width of the longest name, in pixels, in the menu's font.
longestName :: [Tree (TS.TSNode a)] -> X Int
longestName nodes = do
    dpy <- asks display
    font <- initXMF fontJetBrainsMonoSize10
    widths <- mapM (textWidthXMF dpy font . TS.tsn_name) (concatMap flatten nodes)
    releaseXMF font
    return (maximum (0 : widths))

--------------------------------------------------------------------------------
-- TreeSelect Config
--------------------------------------------------------------------------------

keymapTreeConfig :: Int -> TS.TSConfig (X ())
keymapTreeConfig width =
    TS.TSConfig
        { TS.ts_hidechildren = True
        , TS.ts_background = argb 0xc0 "#000000"
        , TS.ts_font = fontJetBrainsMonoSize10
        , TS.ts_node = (solid raisedForeground, solid raisedBackground)
        , TS.ts_nodealt = (solid raisedForeground, solid barBackground)
        , TS.ts_highlight = (solid selectedItemForeground, solid selectedItemBackground)
        , TS.ts_extra = solid barForeground
        , TS.ts_node_width = width
        , TS.ts_node_height = 24
        , TS.ts_originX = 0
        , TS.ts_originY = 0
        , TS.ts_indent = 80
        , TS.ts_navigate = navigation
        }
  where
    solid = argb 0xff
    navigation =
        M.fromList
            [ ((0, xK_Escape), TS.cancel)
            , ((0, xK_Return), TS.select)
            , ((0, xK_space), TS.select)
            , ((0, xK_Up), TS.movePrev)
            , ((0, xK_Down), TS.moveNext)
            , ((0, xK_Left), TS.moveParent)
            , ((0, xK_Right), TS.moveChild)
            , ((0, xK_k), TS.movePrev)
            , ((0, xK_j), TS.moveNext)
            , ((0, xK_h), TS.moveParent)
            , ((0, xK_l), TS.moveChild)
            , ((0, xK_o), TS.moveHistBack)
            , ((0, xK_i), TS.moveHistForward)
            , ((controlMask, xK_bracketleft), TS.cancel)
            ]
