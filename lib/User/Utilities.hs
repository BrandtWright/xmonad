module User.Utilities (
    dictLookup,
    thesaurusLookup,
    quickCalculator,
    openQalculate,
    takeScreenshot,
    closeNotification,
    lastNotification,
    togglePresenting,
) where

import XMonad

import User.Spawn (spawnChecked)

-- Dictionaries

dictLookup :: X ()
dictLookup = spawnChecked "word-define"

-- Thesauri

thesaurusLookup :: X ()
thesaurusLookup = spawnChecked "word-synonyms"

-- Calculators

quickCalculator :: X ()
quickCalculator = spawnChecked "calculator-open"

openQalculate :: X ()
openQalculate = spawnChecked "qalculate-gtk"

-- Screenshots

takeScreenshot :: X ()
takeScreenshot = spawnChecked "flameshot gui"

-- Notifications

closeNotification :: X ()
closeNotification = spawnChecked "dunstctl close"

-- | Show the last one that closed, then the one before it, and so on
lastNotification :: X ()
lastNotification = spawnChecked "dunstctl history-pop"

-- | For a talk or a shared screen: notifications wait and the screen stays
-- on, until it's toggled off; the bar shows it meanwhile
togglePresenting :: X ()
togglePresenting = spawnChecked "presenting toggle"
