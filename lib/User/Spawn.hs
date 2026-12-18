module User.Spawn (
    spawnChecked,
) where

import Control.Monad.IO.Class (liftIO)
import System.Directory (findExecutable)
import XMonad (X, spawn)

{- | Spawn a command, but check if the executable exists first.
If missing, display a notification instead of failing silently.
-}
spawnChecked :: String -> X ()
spawnChecked cmd = do
    let executable = takeWhile (/= ' ') cmd
    exists <- liftIO $ findExecutable executable
    case exists of
        Just _ -> spawn cmd
        Nothing -> spawn $ "notify-send -u critical -t 5000 'Command not found: " ++ executable ++ "'"
