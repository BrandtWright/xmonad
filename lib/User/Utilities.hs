module User.Utilities where

import XMonad

import User.Spawn (safeSpawn)

-- Dictionaries

dictLookup :: X ()
dictLookup = safeSpawn "word-define"

-- Thesauri

thesaurusLookup :: X ()
thesaurusLookup = safeSpawn "word-synonyms"

-- Calculators

quickCalculator :: X ()
quickCalculator = safeSpawn "calculator-open"

openQalculate :: X ()
openQalculate = safeSpawn "qalculate-gtk"

-- Screenshots

takeScreenshot :: X ()
takeScreenshot = safeSpawn "flameshot gui"

-- Notifications

closeNotification :: X ()
closeNotification = safeSpawn "dunstctl close"

-- | Show the last one that closed, then the one before it, and so on
lastNotification :: X ()
lastNotification = safeSpawn "dunstctl history-pop"

-- | For a talk or a shared screen: notifications wait and the screen stays
-- on, until it's toggled off; the bar shows it meanwhile
togglePresenting :: X ()
togglePresenting = safeSpawn "presenting toggle"
