module User.Tree (launchKeyTree) where

import Data.Map qualified as M
import XMonad
import XMonad.Actions.TreeSelect qualified as TS

import User.Keys (Binding, toTreeNodes)
import User.Theme

--------------------------------------------------------------------------------
-- Launch Key Tree
--------------------------------------------------------------------------------

-- | The tree as a menu: pick an action to run it.
launchKeyTree :: [Binding] -> X ()
launchKeyTree = TS.treeselectAction keymapTreeConfig . toTreeNodes

--------------------------------------------------------------------------------
-- TreeSelect Config
--------------------------------------------------------------------------------

keymapTreeConfig :: TS.TSConfig (X ())
keymapTreeConfig =
    TS.TSConfig
        { TS.ts_hidechildren = True
        , TS.ts_background = argb 0xc0 documentBackground
        , TS.ts_font = fontJetBrainsMonoSize10
        , TS.ts_node = (solid barForeground, solid barBackground)
        , TS.ts_nodealt = (solid barForeground, solid documentBackground)
        , TS.ts_highlight = (solid selectedItemForeground, solid selectedItemBackground)
        , TS.ts_extra = solid barForeground
        , TS.ts_node_width = 260
        , TS.ts_node_height = 24
        , TS.ts_originX = 0
        , TS.ts_originY = 0
        , TS.ts_indent = 80
        , TS.ts_navigate = keymapTreeNavigation
        }
  where
    solid = argb 0xff

--------------------------------------------------------------------------------
-- TreeSelect Navigation
--------------------------------------------------------------------------------

keymapTreeNavigation =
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
