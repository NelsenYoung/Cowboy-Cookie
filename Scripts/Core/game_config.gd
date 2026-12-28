class_name GameConfig
extends RefCounted
## Every tunable number in the game lives here.

const STARTING_MONEY := 100
const ATTRACTION_SLOT_COUNT := 3

# --- Visitors (seconds) ---
const TICK_SECONDS := 5.0
const MIN_STAY := 30.0 * 60.0
const MAX_STAY := 45.0 * 60.0
## A gap between updates longer than this means the player was away.
const AWAY_THRESHOLD := 60.0
## Guests who would have left while the player was away wait this long after they return.
const RETURN_LINGER := 5.0 * 60.0

# --- Gifts ---
const GIFT_BASE := 10.0
## money_rate is "per this many seconds", so longer stays pay proportionally more.
const GIFT_PERIOD := 15.0 * 60.0

# --- Trinkets ---
const TRINKET_MIN_VISITS := 5
const TRINKET_CHANCE := 0.1

# --- Ads ---
const ACTIONS_PER_AD := 15
const AD_SECONDS := 3

# --- Defaults for content created automatically from dropped-in art ---
const AUTO_HIT_RATE := 0.05
const AUTO_MONEY_RATE := 2.0
const AUTO_ATTRACTION_PRICE := 500
## Attraction and character art is authored on a square canvas of this size.
const ART_CANVAS := 256.0

const SAVE_PATH := "user://savegame.save"
