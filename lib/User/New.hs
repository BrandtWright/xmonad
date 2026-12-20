-- | Starting something new: a note, a task, a script, ...
module User.New (
    newNote,
    newTask,
    newReminder,
    newBookmark,
    newScript,
    newDocument,
    newSpreadsheet,
) where

import XMonad

import User.Spawn (spawnChecked)
import User.Terminal

newNote :: X ()
newNote = launchFloatingTUI "sh -c 'cd ~/data/base/slipbox && slip -n'" "100x30"

-- | One line, as after @task add@
newTask :: X ()
newTask = spawnChecked "task-add"

newReminder :: X ()
newReminder = spawnChecked "reminder-set"

-- | The browser's current page
newBookmark :: X ()
newBookmark = spawnChecked "bookmark-add"

-- | It asks for a name, and opens the script in the editor. A refused name
-- stays on the screen until a key is pressed.
newScript :: X ()
newScript = launchTUI "sh -c \"script-new || key-wait\"" (Just "New Script") Nothing

newDocument :: X ()
newDocument = spawnChecked "lowriter"

newSpreadsheet :: X ()
newSpreadsheet = spawnChecked "localc"
