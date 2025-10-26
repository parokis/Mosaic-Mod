--- STEAMODDED HEADER
--- MOD_NAME: Mosaic Mod
--- MOD_ID: JOKERTESTS
--- MOD_AUTHOR: [Mosaic Team]
--- MOD_DESCRIPTION: Just a few cool jokers
--- PREFIX: mosaic
----------------------------------------------
------------MOD CODE -------------------------

SMODS.Atlas{
    key = 'jokers',
    path = 'jokers.png',
    px = 71,
    py = 95
}

assert(SMODS.load_file("items/jokers.lua"))()