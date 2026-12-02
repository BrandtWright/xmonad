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
