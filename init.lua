dofile("lib_customhud.lua")
dofile("L_HookLibrary.lua")
dofile("fileio.lua")
dofile("randomizer.lua")
dofile("Setup.lua")
dofile("HUD/HUDLib.lua")
dofile("HUD/Game HUDs/Common Helpers.lua")
dofile("HUD/Game HUDs/Wario Land 4.lua")
dofile("HUD/Game HUDs/Wario Land Shake It.lua")
dofile("HUD/Game HUDs/Super Mario Sunshine.lua")
dofile("HUD/Game HUDs/Super Mario.lua")
dofile("HUD/Game HUDs/Roblox 2011.lua")
dofile("HUD/Game HUDs/Mega Man.lua")
dofile("HUD/Game HUDs/Zelda 1.lua")
dofile("HUD/Game HUDs/SRB2 Chocolate.lua")
dofile("HUD/HUDs.lua")
dofile("HUD/SA1HUD.lua")
dofile("HUD/Monitor Display.lua")
dofile("HUD/SA1 Results.lua")
dofile("HUD/Titlecard.lua")
dofile("HUD/ShaydeAbilDisplay.lua")
dofile("HUD/DrowningTimer.lua")
dofile("HUD/ROBLOXHintBar.lua")
dofile("HUD/Button Hints.lua")
dofile("HUD/SA1Text.lua")
dofile("HUD/Debug bullshit.lua")
dofile("Menus.lua")
dofile("PThinkBeforeEverything.lua")
dofile("HurryUp!!!.lua")
dofile("Xtra.lua")
dofile("Abils.lua")
dofile("WpnSetup.lua")
dofile("Megan Man Script.lua")
dofile("LightspeedDash.lua")
dofile("Wario Land Stuff.lua")
dofile("SpeedCap.lua")
dofile("PeeloutAnim.lua")
dofile("punch.lua")
dofile("ktepunch.lua")
dofile("SpinSteering.lua") -- Culprit to weird spin behavior?? wtf
dofile("SlopeLaunch.lua")
dofile("Continue.lua")
dofile("L_WallCheck-v1.1.lua")
dofile("death.lua")
dofile("credits.lua")
dofile("xmomhyper.lua")
dofile("LUA_GSGlobalHooks.lua")
dofile("AirAcceleration.lua") -- Source, so I don't forget: L_AirAcceleration-v1.2.5
dofile("GrindsMyGears.lua")
dofile("GetALoadOfThis.lua")
dofile("Addon Support.lua")
dofile("FunnChatEmot.lua")
dofile("FXShit.lua")
-- dofile("ZeldScript.lua")
/*
CREDIT:
SA1HUD (https://mb.srb2.org/threads/sonic-adventure-style-hud.27294/)
GAMMA
*/

---@class kombilsdclocks_t
---@field holdTimer integer countdown until dashable
---@field dashTimer integer pre-dash thrust duration
---@field dashable boolean whether light-speed dash is available

---@class kombizelda_t
---@field inv table<string, boolean> inventory of items
---@field keyItems table<string, boolean> key items obtained
---@field selected integer currently selected item index
---@field parryclock integer countdown timer for parry ability
---@field rafting boolean whether the player is currently rafting

---@class buttonhints
---@field spin string hint for spin button
---@field custom1 string hint for custom1 button
---@field custom2 string hint for custom2 button
---@field jump string hint for jump button

---@class hudstopwatchpos_t
---@field x integer x position
---@field y integer y position
---@field scale fixed_t scale
---@field onscreen boolean whether the stopwatch is onscreen

---@class kombisms_t
---@field waterVal fixed_t water meter for FLUDD
---@field waterObj mobj_t|nil water spout mobj
---@field rocketCharge integer|nil charge timer for rocket thrust
---@field FLUDDUnusable boolean|nil if FLUDD is currently unusable

---@class kombidrowning_t
---@field patchScale fixed_t current scale of the drowning timer patch
---@field number integer current digit to display
---@field popPending boolean|nil whether a pop animation is pending

---Per-player state for the Kombi character.
---Contains flags, timers and small sub-structures used by various Kombi mechanics and HUD elements.
---@class kombiplayer_t
---@field walljump boolean Whether the player is currently performing or eligible for a wall jump
---@field wallkicks integer Number of wall-kicks performed (or remaining/count used by the mechanic)
---@field collidewall tic_t Tics remaining for wall-collision cooldown (used to debounce wall collisions)
---@field wallkicking integer Tics left while performing a wall-kick action
---@field mmxdashangle angle_t Angle used for MMX-style dash direction
---@field hoverframes tic_t Remaining tics of hover ability
---@field hasresultsopen boolean Whether the results screen / UI is currently open for this player
---@field dontholdusup boolean Prevents holding Up from advancing certain menus / interactions when true
---@field portalexiting boolean Whether the player is in the process of exiting a portal
---@field modsupport table Misc storage for mod compatibility/support data
---@field lsdclocks kombilsdclocks_t Light-speed dash clock struct (see `kombilsdclocks_t`)
---@field sms kombisms_t FLUDD / Super Mario Sunshine related state (see `kombisms_t`)
---@field zelda kombizelda_t Zelda-related inventory/state (see `kombizelda_t`)
---@field buttonHints buttonhints Button hint strings for HUD display
---@field hudstopwatchpos hudstopwatchpos_t Position/scale/onscreen info for the stopwatch HUD
---@field drowning kombidrowning_t Drowning timer/animation state
---@field SA1Dialogue string[]|nil Array of dialogue lines (strings)
---@field SA1DialogueIndex integer|nil 1-based index of the currently displayed dialogue line
---@field DialogueNeedsJUMP boolean If true, the dialogue will only advance when the Jump button is pressed
---@field SA1DialogueTimer integer|nil Timer (in tics) driving dialogue fade-in, hold, and regress behavior
---@field SA1Regressing boolean If true, the dialogue is regressing / fading out instead of advancing
---@field SA1DialogueHold integer How many tics the dialogue stays fully visible before regressing
---@field SA1DialogueCooldown integer|nil Cooldown (tics) preventing immediate re-trigger of dialogue after it finishes
---@field SA1TextAlpha fixed_t|nil Current computed alpha for the dialogue text (for HUD rendering)
---@field SA1CurrentText string|nil Currently displayed dialogue line text
---@field speedcap boolean Whether a speed cap is currently applied to this player
---@field speedinc integer Current speed increment / buff applied (used by speed system)
---@field health integer Current health / HP value
---@field minihearts integer Sub-hearts, only available to WL4 gametypes (doesn't count to total hits)
---@field maxhealth integer Maximum health value for the player
---@field didVoice boolean? Whether a voice line has been played for the current dialogue/event
---@field spinabil string? Name of the current spin ability (if any)
---@field homingtrick boolean? Whether the homing-trick is available/enabled
---@field bouncedelay integer? Tics remaining before the next bounce is allowed
---@field dtbounces integer? Counter for how many times the player Downthokked before touching the ground
---@field hovertime tic_t? Remaining tics of hover (if any)
---@field overheated boolean? Whether an ability is currently overheated (prevents use)
---@field unslide boolean? Prevents sliding while true
---@field antiglideclock integer? Tics remaining until Stryke can glide again
---@field wallhitvel number? Velocity applied from a recent wall hit
---@field thoktrailclock integer? Tics remaining for thok trail effect
---@field forcespring integer? Scheduled/forced spring index or timer used by spring interactions
---@field letsgogolfing table? State storage used by Sol Sestancia's golf club object
---@field silverhornsprung boolean? Whether Silver Horn ability has been triggered
---@field kombisquashclock integer? Tics for squash/pancake animation/state
---@field usedShield boolean? Whether a shield has been used in current air state


---@class player_t
---@field kombi kombiplayer_t The Kombi struct.
---@field kombimm megaman_t?
---@field kmbiinstaclock tic_t How many tics are left for the Insta-Shield invulnerability
---@field kombimode integer (Unused) What moveset Kombi would have used.
---@field hyper table X-Momentum's hyper table.
---@field mrce table Mystic Realm: Community Edition's table.
---@field slamstate integer?
---@field spinangle angle_t?
---@field instad boolean?
---@field spinjumping boolean?
---@field kombigrounded boolean?
---@field nospindash boolean?
---@field superbouncespeed number?
---@field zvel number?
---@field springangle angle_t?
---@field kmbiwasreminded boolean?
---@field lastWaterState integer?
---@field storemom number?
---@field superbouncewindow integer?
---@field kmbistoredvars table?
---@field kombicustomshieldabil number?
---@field kombishouldroll boolean?
---@field kombisquashclock integer?
---@field kombispringtwirl boolean?
---@field wl2slopeangle angle_t?
---@field kombismwpowerupstate string?
---@field kombirollsfxtimer integer?
---@field lastvertmom number?
---@field kombislopepowersdisabled boolean?
---@field kombislopespeed number?
---@field kombidontusefludd boolean?


---@class kombimobj_t
---@field notarget boolean If Kombi shouldn't be able to target this object.

---@class megaman_t
---@field curpips number
---@field maxpips number
---@field weapon string
---@field inv table<string, boolean>
---@field ammo table<string, number>
---@field weapondelay number
---@field weaponaltdelay number?
---@field switchdelay number?
---@field target mobj_t?
---@field sliding boolean

---@class mobj_t
---@field kombi kombimobj_t
---@field chargestate boolean?
---@field pushing integer?
---@field pause integer?
---@field kombislopetimer integer?
---@field punchtime integer?
---@field kombislopespeed number?


---@class wepstat_t
---@field shotcost number
---@field damage number
---@field firesound number
---@field firedelay number
---@field fuse? function
---@field firefunc? function
---@field releasefunc? function
---@field chargedelay? number
---@field chargetime? number
---@field partchargedamage? number
---@field chargedamage? number
---@field chargefiremobj? number
---@field shootmobj? number
---@field chargable? boolean

---@class weapon_t
---@field energy number
---@field shotcost number
---@field weaponcolor number
---@field primary table
---@field nocharge? table
---@field megamanid? number
---@field shootmobj mobjtype_t
---@field realname? string

---@class cacheShit
---@field colormaps table
---@field patches table
---@field fonts table
---@field lastwarned table<string, table<string, boolean>>