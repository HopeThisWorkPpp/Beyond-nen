getfenv().LPH_NO_VIRTUALIZE = function(f) return f end;
if not game:IsLoaded() then game.Loaded:Wait() end
local Zentynal = LPH_NO_VIRTUALIZE(function()
local Icons = (function()
local Icons = {}
local ALIAS: { [string]: string } = {
reset = "rotate-ccw",
save = "save",
warning = "triangle-exclamation-point",
power = "power",
trash = "trash",
folder = "folder-open",
pin = "pin",
mapPin = "map-pin",
info = "info",
success = "circle-check",
error = "circle-x",
keyboard = "keyboard",
resize = "move-diagonal-2",
crosshair = "crosshair",
reticle = "target",
arrow = "arrow-right",
person = "user",
search = "search",
chevron = "chevron-down",
chevronRight = "chevron-right",
moon = "moon",
sun = "sun",
sliders = "sliders-horizontal",
settings = "settings",
kebab = "ellipsis-vertical",
espBox = "scan",
globe = "globe",
monitor = "monitor",
layers = "layers",
shuffle = "shuffle",
dice = "dices",
reroll = "refresh-cw",
palette = "palette",
eye = "eye",
shield = "shield",
zap = "zap",
check = "check",
close = "x",
plus = "plus",
minus = "minus",
lock = "lock",
unlock = "lock-open",
gamepad = "gamepad-2",
move = "move",
wind = "wind",
box = "box",
cursor = "mouse-pointer-2",
sparkles = "sparkles",
dot = "circle-dot",
grip = "grip-vertical",
pickaxe = "pickaxe",
gem = "gem",
clock = "clock",
star = "star",
coins = "coins",
heart = "heart",
flag = "flag",
anchor = "anchor",
bell = "bell",
compass = "compass",
play = "play",
stop = "square",
crate = "package",
lantern = "lamp",
fish = "fish",
swords = "swords",
timer = "timer",
activity = "activity",
flame = "flame",
droplet = "droplet",
users = "users",
wifi = "wifi",
coffee = "coffee",
rocket = "rocket",
gauge = "gauge",
imageOff = "image-off",
feather = "feather",
rejoin = "rotate-cw",
arrowUp = "arrow-up",
arrowDown = "arrow-down",
server = "server",
cloud = "cloud",
footprints = "footprints",
eyeOff = "eye-off",
webhook = "webhook",
chat = "message-square",
send = "send",
camera = "camera",
bellRing = "bell-ring",
volume = "volume-2",
radar = "radar",
waypoints = "waypoints",
copy = "clipboard-copy",
navigate = "navigation",
locate = "locate",
orbit = "orbit",
ghost = "ghost",
home = "house",
grid = "layout-grid",
dashboard = "layout-dashboard",
key = "key-round",
}
export type Glyph = string
local SHEET_TILE = 64
local SHEET_COLS = 16
local SHEET_PER  = 256
local SHEET_COUNT = 9
local INDEX = {
['a-arrow-down'] = 0,
['a-arrow-up'] = 1,
['a-large-small'] = 2,
['activity'] = 3,
['ad'] = 4,
['air-vent'] = 5,
['airplay'] = 6,
['alarm-clock'] = 7,
['alarm-clock-check'] = 8,
['alarm-clock-minus'] = 9,
['alarm-clock-off'] = 10,
['alarm-clock-plus'] = 11,
['alarm-smoke'] = 12,
['align-center-horizontal'] = 13,
['align-center-vertical'] = 14,
['align-end-horizontal'] = 15,
['align-end-vertical'] = 16,
['align-horizontal-distribute-center'] = 17,
['align-horizontal-distribute-end'] = 18,
['align-horizontal-distribute-start'] = 19,
['align-horizontal-justify-center'] = 20,
['align-horizontal-justify-end'] = 21,
['align-horizontal-justify-start'] = 22,
['align-horizontal-space-around'] = 23,
['align-horizontal-space-between'] = 24,
['align-start-horizontal'] = 25,
['align-start-vertical'] = 26,
['align-vertical-distribute-center'] = 27,
['align-vertical-distribute-end'] = 28,
['align-vertical-distribute-start'] = 29,
['align-vertical-justify-center'] = 30,
['align-vertical-justify-end'] = 31,
['align-vertical-justify-start'] = 32,
['align-vertical-space-around'] = 33,
['align-vertical-space-between'] = 34,
['ambulance'] = 35,
['ampersand'] = 36,
['ampersands'] = 37,
['amphora'] = 38,
['anchor'] = 39,
['angle'] = 40,
['antenna'] = 41,
['anvil'] = 42,
['aperture'] = 43,
['app-window'] = 44,
['app-window-mac'] = 45,
['app-window-mac-minus'] = 46,
['app-window-mac-plus'] = 47,
['app-window-mac-x'] = 48,
['app-window-minus'] = 49,
['app-window-plus'] = 50,
['app-window-x'] = 51,
['apple'] = 52,
['archive'] = 53,
['archive-arrow-down'] = 54,
['archive-arrow-up'] = 55,
['archive-x'] = 56,
['armchair'] = 57,
['armenian-dram'] = 58,
['arrow-big-down'] = 59,
['arrow-big-down-dash'] = 60,
['arrow-big-left'] = 61,
['arrow-big-left-dash'] = 62,
['arrow-big-right'] = 63,
['arrow-big-right-dash'] = 64,
['arrow-big-up'] = 65,
['arrow-big-up-dash'] = 66,
['arrow-down'] = 67,
['arrow-down-0-1'] = 68,
['arrow-down-1-0'] = 69,
['arrow-down-a-z'] = 70,
['arrow-down-from-line'] = 71,
['arrow-down-left'] = 72,
['arrow-down-narrow-wide'] = 73,
['arrow-down-right'] = 74,
['arrow-down-to-dot'] = 75,
['arrow-down-to-line'] = 76,
['arrow-down-up'] = 77,
['arrow-down-wide-narrow'] = 78,
['arrow-down-z-a'] = 79,
['arrow-left'] = 80,
['arrow-left-from-line'] = 81,
['arrow-left-right'] = 82,
['arrow-left-to-line'] = 83,
['arrow-right'] = 84,
['arrow-right-from-line'] = 85,
['arrow-right-left'] = 86,
['arrow-right-to-line'] = 87,
['arrow-up'] = 88,
['arrow-up-0-1'] = 89,
['arrow-up-1-0'] = 90,
['arrow-up-a-z'] = 91,
['arrow-up-down'] = 92,
['arrow-up-from-dot'] = 93,
['arrow-up-from-line'] = 94,
['arrow-up-left'] = 95,
['arrow-up-narrow-wide'] = 96,
['arrow-up-right'] = 97,
['arrow-up-to-line'] = 98,
['arrow-up-wide-narrow'] = 99,
['arrow-up-z-a'] = 100,
['arrows-from-axis-dashed-horizontal'] = 101,
['arrows-from-axis-dashed-vertical'] = 102,
['arrows-from-axis-horizontal'] = 103,
['arrows-from-axis-vertical'] = 104,
['arrows-to-axis-dashed-horizontal'] = 105,
['arrows-to-axis-dashed-vertical'] = 106,
['arrows-to-axis-horizontal'] = 107,
['arrows-to-axis-vertical'] = 108,
['arrows-up-from-line'] = 109,
['asterisk'] = 110,
['asterism'] = 111,
['astroid'] = 112,
['at-sign'] = 113,
['atom'] = 114,
['audio-lines'] = 115,
['audio-lines-off'] = 116,
['audio-lines-x'] = 117,
['audio-waveform'] = 118,
['avocado'] = 119,
['award'] = 120,
['axe'] = 121,
['axis-3d'] = 122,
['azerbaijani-manat'] = 123,
['baby'] = 124,
['backpack'] = 125,
['bacon'] = 126,
['badge'] = 127,
['badge-cent'] = 128,
['badge-check'] = 129,
['badge-dollar-sign'] = 130,
['badge-euro'] = 131,
['badge-exclamation-point'] = 132,
['badge-indian-rupee'] = 133,
['badge-info'] = 134,
['badge-japanese-yen'] = 135,
['badge-minus'] = 136,
['badge-off'] = 137,
['badge-percent'] = 138,
['badge-plus'] = 139,
['badge-pound-sterling'] = 140,
['badge-question-mark'] = 141,
['badge-russian-ruble'] = 142,
['badge-swiss-franc'] = 143,
['badge-turkish-lira'] = 144,
['badge-x'] = 145,
['baggage-claim'] = 146,
['balcony'] = 147,
['ball-wave'] = 148,
['balloon'] = 149,
['ban'] = 150,
['banana'] = 151,
['bandage'] = 152,
['bangladeshi-taka'] = 153,
['banknote'] = 154,
['banknote-arrow-down'] = 155,
['banknote-arrow-up'] = 156,
['banknote-check'] = 157,
['banknote-x'] = 158,
['barcode'] = 159,
['barrel'] = 160,
['baseball'] = 161,
['baseline'] = 162,
['basketball'] = 163,
['bath'] = 164,
['battery'] = 165,
['battery-charging'] = 166,
['battery-exclamation-point'] = 167,
['battery-full'] = 168,
['battery-low'] = 169,
['battery-medium'] = 170,
['battery-plus'] = 171,
['beach-ball'] = 172,
['beaker'] = 173,
['bean'] = 174,
['bean-off'] = 175,
['bed'] = 176,
['bed-double'] = 177,
['bed-single'] = 178,
['beef'] = 179,
['beef-off'] = 180,
['beer'] = 181,
['beer-off'] = 182,
['belarusian-ruble'] = 183,
['bell'] = 184,
['bell-check'] = 185,
['bell-dot'] = 186,
['bell-electric'] = 187,
['bell-minus'] = 188,
['bell-off'] = 189,
['bell-plus'] = 190,
['bell-ring'] = 191,
['between-horizontal-end'] = 192,
['between-horizontal-start'] = 193,
['between-vertical-end'] = 194,
['between-vertical-start'] = 195,
['biceps-flexed'] = 196,
['big-wave'] = 197,
['binary'] = 198,
['binoculars'] = 199,
['biohazard'] = 200,
['bird'] = 201,
['birdhouse'] = 202,
['bitcoin'] = 203,
['blend'] = 204,
['blender'] = 205,
['blinds'] = 206,
['blocks'] = 207,
['bluetooth'] = 208,
['bluetooth-connected'] = 209,
['bluetooth-off'] = 210,
['bluetooth-searching'] = 211,
['bolt'] = 212,
['bomb'] = 213,
['bone'] = 214,
['bone-fracture'] = 215,
['book'] = 216,
['book-a'] = 217,
['book-audio'] = 218,
['book-bookmark'] = 219,
['book-check'] = 220,
['book-copy'] = 221,
['book-dashed'] = 222,
['book-down'] = 223,
['book-exclamation-point'] = 224,
['book-headphones'] = 225,
['book-heart'] = 226,
['book-image'] = 227,
['book-key'] = 228,
['book-lock'] = 229,
['book-minus'] = 230,
['book-open'] = 231,
['book-open-check'] = 232,
['book-open-text'] = 233,
['book-plus'] = 234,
['book-search'] = 235,
['book-text'] = 236,
['book-type'] = 237,
['book-up'] = 238,
['book-up-2'] = 239,
['book-user'] = 240,
['book-x'] = 241,
['bookmark'] = 242,
['bookmark-check'] = 243,
['bookmark-minus'] = 244,
['bookmark-off'] = 245,
['bookmark-plus'] = 246,
['bookmark-x'] = 247,
['boom-box'] = 248,
['bot'] = 249,
['bot-check'] = 250,
['bot-message-square'] = 251,
['bot-minus'] = 252,
['bot-off'] = 253,
['bot-plus'] = 254,
['bot-x'] = 255,
['bottle-wine'] = 256,
['bow-arrow'] = 257,
['bowl-chopsticks'] = 258,
['bowling'] = 259,
['box'] = 260,
['box-dashed'] = 261,
['boxes'] = 262,
['boxes-linked'] = 263,
['boxing-glove'] = 264,
['braces'] = 265,
['braces-sigma'] = 266,
['brackets'] = 267,
['brain'] = 268,
['brain-circuit'] = 269,
['brain-cog'] = 270,
['brain-off'] = 271,
['brick-wall'] = 272,
['brick-wall-fire'] = 273,
['brick-wall-shield'] = 274,
['bridge'] = 275,
['briefcase'] = 276,
['briefcase-business'] = 277,
['briefcase-conveyor-belt'] = 278,
['briefcase-medical'] = 279,
['briefcase-plus'] = 280,
['bring-to-front'] = 281,
['broccoli'] = 282,
['broom'] = 283,
['broom-sparkles'] = 284,
['brush'] = 285,
['brush-cleaning'] = 286,
['bubbles'] = 287,
['bug'] = 288,
['bug-off'] = 289,
['bug-play'] = 290,
['bug-stop'] = 291,
['bug-x'] = 292,
['building'] = 293,
['building-complex'] = 294,
['building-complex-plus'] = 295,
['bus'] = 296,
['bus-front'] = 297,
['cable'] = 298,
['cable-car'] = 299,
['cake'] = 300,
['cake-slice'] = 301,
['calculator'] = 302,
['calendar'] = 303,
['calendar-1'] = 304,
['calendar-arrow-down'] = 305,
['calendar-arrow-left'] = 306,
['calendar-arrow-right'] = 307,
['calendar-arrow-up'] = 308,
['calendar-check'] = 309,
['calendar-check-2'] = 310,
['calendar-chevrons-left'] = 311,
['calendar-chevrons-right'] = 312,
['calendar-clock'] = 313,
['calendar-cog'] = 314,
['calendar-day-first'] = 315,
['calendar-day-last'] = 316,
['calendar-days'] = 317,
['calendar-dot'] = 318,
['calendar-fold'] = 319,
['calendar-heart'] = 320,
['calendar-minus'] = 321,
['calendar-minus-2'] = 322,
['calendar-off'] = 323,
['calendar-plus'] = 324,
['calendar-plus-2'] = 325,
['calendar-range'] = 326,
['calendar-rss'] = 327,
['calendar-search'] = 328,
['calendar-sync'] = 329,
['calendar-x'] = 330,
['calendar-x-2'] = 331,
['calendars'] = 332,
['camcorder'] = 333,
['camcorder-off'] = 334,
['camera'] = 335,
['camera-off'] = 336,
['can'] = 337,
['can-soda'] = 338,
['candy'] = 339,
['candy-cane'] = 340,
['candy-off'] = 341,
['cannabis'] = 342,
['cannabis-off'] = 343,
['cap'] = 344,
['captions'] = 345,
['captions-off'] = 346,
['car'] = 347,
['car-battery'] = 348,
['car-front'] = 349,
['car-plug'] = 350,
['car-taxi-front'] = 351,
['car-zap'] = 352,
['caravan'] = 353,
['card-sim'] = 354,
['carets-from-axis-dashed-horizontal'] = 355,
['carets-from-axis-dashed-vertical'] = 356,
['carets-from-axis-horizontal'] = 357,
['carets-from-axis-vertical'] = 358,
['carets-to-axis-dashed-horizontal'] = 359,
['carets-to-axis-dashed-vertical'] = 360,
['carets-to-axis-horizontal'] = 361,
['carets-to-axis-vertical'] = 362,
['carrot'] = 363,
['carton'] = 364,
['carton-off'] = 365,
['case-lower'] = 366,
['case-sensitive'] = 367,
['case-upper'] = 368,
['cassette-tape'] = 369,
['cast'] = 370,
['castle'] = 371,
['cat'] = 372,
['cctv'] = 373,
['cctv-off'] = 374,
['certificate'] = 375,
['chart-area'] = 376,
['chart-bar'] = 377,
['chart-bar-big'] = 378,
['chart-bar-decreasing'] = 379,
['chart-bar-increasing'] = 380,
['chart-bar-stacked'] = 381,
['chart-bell-curve'] = 382,
['chart-candlestick'] = 383,
['chart-column'] = 384,
['chart-column-big'] = 385,
['chart-column-decreasing'] = 386,
['chart-column-increasing'] = 387,
['chart-column-stacked'] = 388,
['chart-gantt'] = 389,
['chart-line'] = 390,
['chart-network'] = 391,
['chart-no-axes-column'] = 392,
['chart-no-axes-column-decreasing'] = 393,
['chart-no-axes-column-increasing'] = 394,
['chart-no-axes-combined'] = 395,
['chart-no-axes-gantt'] = 396,
['chart-pie'] = 397,
['chart-quadrant'] = 398,
['chart-radar'] = 399,
['chart-scatter'] = 400,
['chart-spline'] = 401,
['check'] = 402,
['check-check'] = 403,
['check-line'] = 404,
['cheese'] = 405,
['chef-hat'] = 406,
['cherry'] = 407,
['chess-bishop'] = 408,
['chess-king'] = 409,
['chess-knight'] = 410,
['chess-pawn'] = 411,
['chess-queen'] = 412,
['chess-rook'] = 413,
['chevron-down'] = 414,
['chevron-first'] = 415,
['chevron-last'] = 416,
['chevron-left'] = 417,
['chevron-right'] = 418,
['chevron-up'] = 419,
['chevrons-down'] = 420,
['chevrons-down-up'] = 421,
['chevrons-down-up-offset'] = 422,
['chevrons-from-axis-dashed-horizontal'] = 423,
['chevrons-from-axis-dashed-vertical'] = 424,
['chevrons-from-axis-horizontal'] = 425,
['chevrons-from-axis-vertical'] = 426,
['chevrons-left'] = 427,
['chevrons-left-right'] = 428,
['chevrons-left-right-ellipsis'] = 429,
['chevrons-right'] = 430,
['chevrons-right-left'] = 431,
['chevrons-right-left-offset'] = 432,
['chevrons-to-axis-dashed-horizontal'] = 433,
['chevrons-to-axis-dashed-vertical'] = 434,
['chevrons-to-axis-horizontal'] = 435,
['chevrons-to-axis-vertical'] = 436,
['chevrons-up'] = 437,
['chevrons-up-down'] = 438,
['chocolate-bar'] = 439,
['church'] = 440,
['cigarette'] = 441,
['cigarette-off'] = 442,
['cinema'] = 443,
['circle'] = 444,
['circle-arrow-down'] = 445,
['circle-arrow-down-left-exit'] = 446,
['circle-arrow-down-right-exit'] = 447,
['circle-arrow-left'] = 448,
['circle-arrow-right'] = 449,
['circle-arrow-up'] = 450,
['circle-arrow-up-left-exit'] = 451,
['circle-arrow-up-right-exit'] = 452,
['circle-bounce'] = 453,
['circle-check'] = 454,
['circle-check-big'] = 455,
['circle-chevron-down'] = 456,
['circle-chevron-left'] = 457,
['circle-chevron-right'] = 458,
['circle-chevron-up'] = 459,
['circle-chevrons-down'] = 460,
['circle-chevrons-left'] = 461,
['circle-chevrons-right'] = 462,
['circle-chevrons-up'] = 463,
['circle-dashed'] = 464,
['circle-dashed-check'] = 465,
['circle-divide'] = 466,
['circle-dollar-sign'] = 467,
['circle-dollar-sign-off'] = 468,
['circle-dot'] = 469,
['circle-dot-dashed'] = 470,
['circle-ellipsis'] = 471,
['circle-equal'] = 472,
['circle-euro'] = 473,
['circle-exclamation-point'] = 474,
['circle-fading-arrow-up'] = 475,
['circle-fading-check'] = 476,
['circle-fading-play'] = 477,
['circle-fading-plus'] = 478,
['circle-gauge'] = 479,
['circle-letter-a'] = 480,
['circle-letter-b'] = 481,
['circle-letter-c'] = 482,
['circle-letter-d'] = 483,
['circle-letter-e'] = 484,
['circle-letter-f'] = 485,
['circle-letter-g'] = 486,
['circle-letter-h'] = 487,
['circle-letter-i'] = 488,
['circle-letter-j'] = 489,
['circle-letter-k'] = 490,
['circle-letter-l'] = 491,
['circle-letter-m'] = 492,
['circle-letter-n'] = 493,
['circle-letter-o'] = 494,
['circle-letter-p'] = 495,
['circle-letter-p-off'] = 496,
['circle-letter-q'] = 497,
['circle-letter-r'] = 498,
['circle-letter-s'] = 499,
['circle-letter-t'] = 500,
['circle-letter-u'] = 501,
['circle-letter-v'] = 502,
['circle-letter-w'] = 503,
['circle-letter-x'] = 504,
['circle-letter-y'] = 505,
['circle-letter-z'] = 506,
['circle-list'] = 507,
['circle-minus'] = 508,
['circle-off'] = 509,
['circle-pause'] = 510,
['circle-percent'] = 511,
['circle-person-arms-spread'] = 512,
['circle-pile'] = 513,
['circle-play'] = 514,
['circle-plus'] = 515,
['circle-pound-sterling'] = 516,
['circle-power'] = 517,
['circle-question-mark'] = 518,
['circle-slash'] = 519,
['circle-slash-2'] = 520,
['circle-small'] = 521,
['circle-small-off'] = 522,
['circle-speed-lines'] = 523,
['circle-star'] = 524,
['circle-stop'] = 525,
['circle-user'] = 526,
['circle-user-round'] = 527,
['circle-x'] = 528,
['circles-small'] = 529,
['circuit-board'] = 530,
['citrus'] = 531,
['clapperboard'] = 532,
['clef-alto'] = 533,
['clef-bass'] = 534,
['clef-treble'] = 535,
['clipboard'] = 536,
['clipboard-check'] = 537,
['clipboard-clock'] = 538,
['clipboard-copy'] = 539,
['clipboard-list'] = 540,
['clipboard-minus'] = 541,
['clipboard-paste'] = 542,
['clipboard-pen'] = 543,
['clipboard-pen-line'] = 544,
['clipboard-plus'] = 545,
['clipboard-type'] = 546,
['clipboard-x'] = 547,
['clock'] = 548,
['clock-1'] = 549,
['clock-10'] = 550,
['clock-11'] = 551,
['clock-12'] = 552,
['clock-2'] = 553,
['clock-3'] = 554,
['clock-4'] = 555,
['clock-5'] = 556,
['clock-6'] = 557,
['clock-7'] = 558,
['clock-8'] = 559,
['clock-9'] = 560,
['clock-arrow-down'] = 561,
['clock-arrow-left'] = 562,
['clock-arrow-right'] = 563,
['clock-arrow-up'] = 564,
['clock-check'] = 565,
['clock-exclamation-point'] = 566,
['clock-fading'] = 567,
['clock-plus'] = 568,
['clock-x'] = 569,
['closed-caption'] = 570,
['cloud'] = 571,
['cloud-backup'] = 572,
['cloud-check'] = 573,
['cloud-cog'] = 574,
['cloud-download'] = 575,
['cloud-drizzle'] = 576,
['cloud-exclamation-point'] = 577,
['cloud-fog'] = 578,
['cloud-hail'] = 579,
['cloud-lightning'] = 580,
['cloud-moon'] = 581,
['cloud-moon-rain'] = 582,
['cloud-off'] = 583,
['cloud-rain'] = 584,
['cloud-rain-wind'] = 585,
['cloud-snow'] = 586,
['cloud-sun'] = 587,
['cloud-sun-rain'] = 588,
['cloud-sync'] = 589,
['cloud-upload'] = 590,
['cloudy'] = 591,
['clover'] = 592,
['club'] = 593,
['code'] = 594,
['code-xml'] = 595,
['coffee'] = 596,
['cog'] = 597,
['coins'] = 598,
['columns-2'] = 599,
['columns-2-plus-left'] = 600,
['columns-2-plus-right'] = 601,
['columns-3'] = 602,
['columns-3-cog'] = 603,
['columns-4'] = 604,
['combine'] = 605,
['command'] = 606,
['compass'] = 607,
['component'] = 608,
['computer'] = 609,
['concierge-bell'] = 610,
['cone'] = 611,
['construction'] = 612,
['contact'] = 613,
['contact-round'] = 614,
['container'] = 615,
['contrast'] = 616,
['cookie'] = 617,
['cooking-pot'] = 618,
['copy'] = 619,
['copy-check'] = 620,
['copy-minus'] = 621,
['copy-plus'] = 622,
['copy-slash'] = 623,
['copy-x'] = 624,
['copyleft'] = 625,
['corner-down-left'] = 626,
['corner-down-right'] = 627,
['corner-left-down'] = 628,
['corner-left-up'] = 629,
['corner-right-down'] = 630,
['corner-right-up'] = 631,
['corner-up-left'] = 632,
['corner-up-right'] = 633,
['cpu'] = 634,
['cpu-ai'] = 635,
['creative-commons'] = 636,
['credit-card'] = 637,
['credit-card-check'] = 638,
['credit-card-minus'] = 639,
['credit-card-plus'] = 640,
['credit-card-reader'] = 641,
['credit-card-x'] = 642,
['croissant'] = 643,
['crop'] = 644,
['cross'] = 645,
['crosshair'] = 646,
['crown'] = 647,
['cuboid'] = 648,
['cup-soda'] = 649,
['cupcake'] = 650,
['currency'] = 651,
['cylinder'] = 652,
['dam'] = 653,
['database'] = 654,
['database-arrow-down'] = 655,
['database-arrow-up'] = 656,
['database-backup'] = 657,
['database-check'] = 658,
['database-cog'] = 659,
['database-minus'] = 660,
['database-plus'] = 661,
['database-search'] = 662,
['database-x'] = 663,
['database-zap'] = 664,
['decimals-arrow-left'] = 665,
['decimals-arrow-right'] = 666,
['delete'] = 667,
['dessert'] = 668,
['diagram-flow-horizontal'] = 669,
['diagram-flow-vertical'] = 670,
['diagram-sankey'] = 671,
['diameter'] = 672,
['diamond'] = 673,
['diamond-minus'] = 674,
['diamond-percent'] = 675,
['diamond-plus'] = 676,
['dice-1'] = 677,
['dice-2'] = 678,
['dice-3'] = 679,
['dice-4'] = 680,
['dice-5'] = 681,
['dice-6'] = 682,
['dices'] = 683,
['diff'] = 684,
['disc'] = 685,
['disc-2'] = 686,
['disc-3'] = 687,
['disc-album'] = 688,
['display-port'] = 689,
['divide'] = 690,
['dna'] = 691,
['dna-off'] = 692,
['dock'] = 693,
['dog'] = 694,
['doghouse'] = 695,
['dollar-sign'] = 696,
['dome'] = 697,
['donut'] = 698,
['door-closed'] = 699,
['door-closed-cog'] = 700,
['door-closed-locked'] = 701,
['door-closed-package'] = 702,
['door-open'] = 703,
['door-stairwell'] = 704,
['dot'] = 705,
['download'] = 706,
['drafting-compass'] = 707,
['drama'] = 708,
['drill'] = 709,
['drone'] = 710,
['droplet'] = 711,
['droplet-off'] = 712,
['droplets'] = 713,
['drum'] = 714,
['drumstick'] = 715,
['duck'] = 716,
['dumbbell'] = 717,
['ear'] = 718,
['ear-off'] = 719,
['earbuds'] = 720,
['earbuds-off'] = 721,
['earth'] = 722,
['earth-lock'] = 723,
['eclipse'] = 724,
['egg'] = 725,
['egg-crack'] = 726,
['egg-fried'] = 727,
['egg-off'] = 728,
['eighth-note'] = 729,
['eighth-notes'] = 730,
['eject'] = 731,
['elevator'] = 732,
['ellipse'] = 733,
['ellipsis'] = 734,
['ellipsis-vertical'] = 735,
['emirati-dirham'] = 736,
['engine'] = 737,
['equal'] = 738,
['equal-approximately'] = 739,
['equal-approximately-not'] = 740,
['equal-not'] = 741,
['eraser'] = 742,
['ethernet-port'] = 743,
['euro'] = 744,
['ev-charger'] = 745,
['exclamation-mark'] = 746,
['expand'] = 747,
['external-link'] = 748,
['eye'] = 749,
['eye-closed'] = 750,
['eye-dashed'] = 751,
['eye-off'] = 752,
['face-angry'] = 753,
['face-expressionless'] = 754,
['face-grinning'] = 755,
['face-neutral'] = 756,
['face-slightly-frowning'] = 757,
['face-slightly-smiling'] = 758,
['face-slightly-smiling-plus'] = 759,
['factory'] = 760,
['fan'] = 761,
['fast-forward'] = 762,
['faucet'] = 763,
['feather'] = 764,
['fence'] = 765,
['ferris-wheel'] = 766,
['file'] = 767,
['file-archive'] = 768,
['file-axis-3d'] = 769,
['file-badge'] = 770,
['file-box'] = 771,
['file-braces'] = 772,
['file-braces-corner'] = 773,
['file-chart-column'] = 774,
['file-chart-column-increasing'] = 775,
['file-chart-line'] = 776,
['file-chart-pie'] = 777,
['file-check'] = 778,
['file-check-corner'] = 779,
['file-clock'] = 780,
['file-code'] = 781,
['file-code-corner'] = 782,
['file-cog'] = 783,
['file-database'] = 784,
['file-diff'] = 785,
['file-digit'] = 786,
['file-down'] = 787,
['file-exclamation-point'] = 788,
['file-headphone'] = 789,
['file-heart'] = 790,
['file-image'] = 791,
['file-input'] = 792,
['file-key'] = 793,
['file-lock'] = 794,
['file-minus'] = 795,
['file-minus-corner'] = 796,
['file-music'] = 797,
['file-output'] = 798,
['file-pen'] = 799,
['file-pen-line'] = 800,
['file-play'] = 801,
['file-plus'] = 802,
['file-plus-corner'] = 803,
['file-question-mark'] = 804,
['file-scan'] = 805,
['file-search'] = 806,
['file-search-corner'] = 807,
['file-signal'] = 808,
['file-sliders'] = 809,
['file-spreadsheet'] = 810,
['file-stack'] = 811,
['file-symlink'] = 812,
['file-terminal'] = 813,
['file-text'] = 814,
['file-text-sparkles'] = 815,
['file-type'] = 816,
['file-type-corner'] = 817,
['file-up'] = 818,
['file-user'] = 819,
['file-video-camera'] = 820,
['file-volume'] = 821,
['file-x'] = 822,
['file-x-corner'] = 823,
['files'] = 824,
['film'] = 825,
['fingerprint-pattern'] = 826,
['fire-extinguisher'] = 827,
['fish'] = 828,
['fish-off'] = 829,
['fish-symbol'] = 830,
['fishing-hook'] = 831,
['fishing-rod'] = 832,
['flag'] = 833,
['flag-off'] = 834,
['flag-triangle-left'] = 835,
['flag-triangle-right'] = 836,
['flame'] = 837,
['flame-kindling'] = 838,
['flashlight'] = 839,
['flashlight-off'] = 840,
['flask-conical'] = 841,
['flask-conical-off'] = 842,
['flask-round'] = 843,
['flower'] = 844,
['flower-2'] = 845,
['focus'] = 846,
['folder'] = 847,
['folder-archive'] = 848,
['folder-bookmark'] = 849,
['folder-box'] = 850,
['folder-check'] = 851,
['folder-clock'] = 852,
['folder-closed'] = 853,
['folder-code'] = 854,
['folder-cog'] = 855,
['folder-dot'] = 856,
['folder-down'] = 857,
['folder-git'] = 858,
['folder-git-2'] = 859,
['folder-heart'] = 860,
['folder-input'] = 861,
['folder-kanban'] = 862,
['folder-key'] = 863,
['folder-lock'] = 864,
['folder-minus'] = 865,
['folder-network'] = 866,
['folder-open'] = 867,
['folder-open-dot'] = 868,
['folder-output'] = 869,
['folder-pen'] = 870,
['folder-plus'] = 871,
['folder-plus-corner'] = 872,
['folder-root'] = 873,
['folder-search'] = 874,
['folder-search-2'] = 875,
['folder-symlink'] = 876,
['folder-sync'] = 877,
['folder-tree'] = 878,
['folder-up'] = 879,
['folder-user'] = 880,
['folder-users'] = 881,
['folder-x'] = 882,
['folders'] = 883,
['football'] = 884,
['football-helmet'] = 885,
['footprints'] = 886,
['forklift'] = 887,
['form'] = 888,
['forward'] = 889,
['frame'] = 890,
['fuel'] = 891,
['fullscreen'] = 892,
['funnel'] = 893,
['funnel-plus'] = 894,
['funnel-x'] = 895,
['galaxy'] = 896,
['gallery-horizontal'] = 897,
['gallery-horizontal-end'] = 898,
['gallery-thumbnails'] = 899,
['gallery-vertical'] = 900,
['gallery-vertical-end'] = 901,
['gamepad'] = 902,
['gamepad-2'] = 903,
['gamepad-directional'] = 904,
['gap-horizontal'] = 905,
['gap-vertical'] = 906,
['gauge'] = 907,
['gavel'] = 908,
['gem'] = 909,
['georgian-lari'] = 910,
['germ'] = 911,
['germ-off'] = 912,
['ghost'] = 913,
['gift'] = 914,
['git-branch'] = 915,
['git-branch-minus'] = 916,
['git-branch-plus'] = 917,
['git-commit-horizontal'] = 918,
['git-commit-vertical'] = 919,
['git-compare'] = 920,
['git-compare-arrows'] = 921,
['git-fork'] = 922,
['git-graph'] = 923,
['git-merge'] = 924,
['git-merge-conflict'] = 925,
['git-pull-request'] = 926,
['git-pull-request-arrow'] = 927,
['git-pull-request-closed'] = 928,
['git-pull-request-create'] = 929,
['git-pull-request-create-arrow'] = 930,
['git-pull-request-draft'] = 931,
['glass-water'] = 932,
['glasses'] = 933,
['globe'] = 934,
['globe-ban'] = 935,
['globe-check'] = 936,
['globe-clock'] = 937,
['globe-code'] = 938,
['globe-lock'] = 939,
['globe-off'] = 940,
['globe-plus'] = 941,
['globe-x'] = 942,
['goal'] = 943,
['golf-ball'] = 944,
['gpu'] = 945,
['graduation-cap'] = 946,
['grape'] = 947,
['graph-hub'] = 948,
['graph-path'] = 949,
['graph-ring'] = 950,
['graph-star'] = 951,
['grid-2x2'] = 952,
['grid-2x2-check'] = 953,
['grid-2x2-plus'] = 954,
['grid-2x2-x'] = 955,
['grid-3x2'] = 956,
['grid-3x3'] = 957,
['grid-3x3-off'] = 958,
['grid-lines'] = 959,
['grid-lines-horizontal'] = 960,
['grid-lines-vertical'] = 961,
['grip'] = 962,
['grip-horizontal'] = 963,
['grip-vertical'] = 964,
['groceries'] = 965,
['group'] = 966,
['guitar'] = 967,
['guitar-electric'] = 968,
['half-note'] = 969,
['ham'] = 970,
['hamburger'] = 971,
['hammer'] = 972,
['hammer-ball-peen'] = 973,
['hand'] = 974,
['hand-coins'] = 975,
['hand-fist'] = 976,
['hand-grab'] = 977,
['hand-heart'] = 978,
['hand-helping'] = 979,
['hand-metal'] = 980,
['hand-platter'] = 981,
['hand-truck'] = 982,
['handbag'] = 983,
['handle-bottom-right'] = 984,
['hands-folded'] = 985,
['handshake'] = 986,
['hard-drive'] = 987,
['hard-drive-download'] = 988,
['hard-drive-upload'] = 989,
['hard-hat'] = 990,
['hash'] = 991,
['hat-glasses'] = 992,
['haze'] = 993,
['hd'] = 994,
['hdmi-port'] = 995,
['heading-1'] = 996,
['heading-2'] = 997,
['heading-3'] = 998,
['heading-4'] = 999,
['heading-5'] = 1000,
['heading-6'] = 1001,
['headphone-off'] = 1002,
['headphones'] = 1003,
['headset'] = 1004,
['heart'] = 1005,
['heart-crack'] = 1006,
['heart-handshake'] = 1007,
['heart-minus'] = 1008,
['heart-off'] = 1009,
['heart-plus'] = 1010,
['heart-pulse'] = 1011,
['heart-x'] = 1012,
['heater'] = 1013,
['helicopter'] = 1014,
['hexagon'] = 1015,
['highlighter'] = 1016,
['hiking-stick'] = 1017,
['hockey-stick'] = 1018,
['hole'] = 1019,
['hop'] = 1020,
['hop-off'] = 1021,
['hospital'] = 1022,
['hot-air-balloon'] = 1023,
['hotel'] = 1024,
['hourglass'] = 1025,
['hourglass-cog'] = 1026,
['house'] = 1027,
['house-arrow-left'] = 1028,
['house-arrow-right'] = 1029,
['house-cog'] = 1030,
['house-crack-ground'] = 1031,
['house-heart'] = 1032,
['house-plug'] = 1033,
['house-plus'] = 1034,
['house-plus-center'] = 1035,
['house-wifi'] = 1036,
['houses'] = 1037,
['ice-cream-bowl'] = 1038,
['ice-cream-cone'] = 1039,
['ice-skate'] = 1040,
['id-card'] = 1041,
['id-card-lanyard'] = 1042,
['image'] = 1043,
['image-down'] = 1044,
['image-exclamation-point'] = 1045,
['image-minus'] = 1046,
['image-off'] = 1047,
['image-play'] = 1048,
['image-plus'] = 1049,
['image-sparkles'] = 1050,
['image-up'] = 1051,
['image-upscale'] = 1052,
['images'] = 1053,
['import'] = 1054,
['inbox'] = 1055,
['indian-rupee'] = 1056,
['infinity'] = 1057,
['info'] = 1058,
['inspection-panel'] = 1059,
['italic'] = 1060,
['iteration-ccw'] = 1061,
['iteration-cw'] = 1062,
['iv-bag'] = 1063,
['jacket'] = 1064,
['japanese-yen'] = 1065,
['joystick'] = 1066,
['kanban'] = 1067,
['kayak'] = 1068,
['kazakh-tenge'] = 1069,
['key'] = 1070,
['key-round'] = 1071,
['key-square'] = 1072,
['keyboard'] = 1073,
['keyboard-music'] = 1074,
['keyboard-off'] = 1075,
['lambda'] = 1076,
['lamp'] = 1077,
['lamp-ceiling'] = 1078,
['lamp-desk'] = 1079,
['lamp-floor'] = 1080,
['lamp-wall-down'] = 1081,
['lamp-wall-up'] = 1082,
['land-plot'] = 1083,
['landmark'] = 1084,
['languages'] = 1085,
['laptop'] = 1086,
['laptop-minimal'] = 1087,
['laptop-minimal-check'] = 1088,
['laptop-minimal-off'] = 1089,
['laptop-minimal-x'] = 1090,
['laser'] = 1091,
['lasso'] = 1092,
['lasso-select'] = 1093,
['layer-arrow-down'] = 1094,
['layer-arrow-up'] = 1095,
['layers'] = 1096,
['layers-2'] = 1097,
['layers-arrow-down'] = 1098,
['layers-arrow-up'] = 1099,
['layers-minus'] = 1100,
['layers-plus'] = 1101,
['layout-arrow-down'] = 1102,
['layout-arrow-right'] = 1103,
['layout-dashboard'] = 1104,
['layout-freeform'] = 1105,
['layout-grid'] = 1106,
['layout-grid-circles'] = 1107,
['layout-grid-plus'] = 1108,
['layout-list'] = 1109,
['layout-panel-left'] = 1110,
['layout-panel-top'] = 1111,
['layout-template'] = 1112,
['leaf'] = 1113,
['leafy-green'] = 1114,
['leather'] = 1115,
['leather-off'] = 1116,
['lectern'] = 1117,
['lens'] = 1118,
['lens-concave'] = 1119,
['lens-convex'] = 1120,
['letter-a'] = 1121,
['letter-b'] = 1122,
['letter-c'] = 1123,
['letter-d'] = 1124,
['letter-e'] = 1125,
['letter-f'] = 1126,
['letter-g'] = 1127,
['letter-h'] = 1128,
['letter-i'] = 1129,
['letter-j'] = 1130,
['letter-k'] = 1131,
['letter-l'] = 1132,
['letter-m'] = 1133,
['letter-n'] = 1134,
['letter-o'] = 1135,
['letter-p'] = 1136,
['letter-q'] = 1137,
['letter-r'] = 1138,
['letter-s'] = 1139,
['letter-spacing'] = 1140,
['letter-t'] = 1141,
['letter-u'] = 1142,
['letter-v'] = 1143,
['letter-w'] = 1144,
['letter-x'] = 1145,
['letter-y'] = 1146,
['letter-z'] = 1147,
['letters'] = 1148,
['library'] = 1149,
['library-big'] = 1150,
['life-buoy'] = 1151,
['ligature'] = 1152,
['lightbulb'] = 1153,
['lightbulb-off'] = 1154,
['lighthouse'] = 1155,
['line-dot-bottom-vertical'] = 1156,
['line-dot-left-horizontal'] = 1157,
['line-dot-right-horizontal'] = 1158,
['line-dot-top-vertical'] = 1159,
['line-height'] = 1160,
['line-squiggle'] = 1161,
['line-style'] = 1162,
['link'] = 1163,
['link-broken'] = 1164,
['link-horizontal'] = 1165,
['link-horizontal-broken'] = 1166,
['link-horizontal-off'] = 1167,
['link-interlocked'] = 1168,
['link-off'] = 1169,
['list'] = 1170,
['list-check'] = 1171,
['list-checks'] = 1172,
['list-chevrons-down-up'] = 1173,
['list-chevrons-up-down'] = 1174,
['list-clock'] = 1175,
['list-collapse'] = 1176,
['list-end'] = 1177,
['list-filter'] = 1178,
['list-filter-plus'] = 1179,
['list-indent-decrease'] = 1180,
['list-indent-increase'] = 1181,
['list-minus'] = 1182,
['list-music'] = 1183,
['list-ordered'] = 1184,
['list-plus'] = 1185,
['list-restart'] = 1186,
['list-sort-ascending'] = 1187,
['list-sort-descending'] = 1188,
['list-start'] = 1189,
['list-todo'] = 1190,
['list-tree'] = 1191,
['list-video'] = 1192,
['list-x'] = 1193,
['list-x-corner'] = 1194,
['loader'] = 1195,
['loader-circle'] = 1196,
['loader-pinwheel'] = 1197,
['locate'] = 1198,
['locate-fixed'] = 1199,
['locate-off'] = 1200,
['lock'] = 1201,
['lock-keyhole'] = 1202,
['lock-keyhole-open'] = 1203,
['lock-open'] = 1204,
['log-in'] = 1205,
['log-out'] = 1206,
['logs'] = 1207,
['lollipop'] = 1208,
['luggage'] = 1209,
['magnet'] = 1210,
['mail'] = 1211,
['mail-badge'] = 1212,
['mail-check'] = 1213,
['mail-clock'] = 1214,
['mail-dot'] = 1215,
['mail-exclamation-point'] = 1216,
['mail-minus'] = 1217,
['mail-open'] = 1218,
['mail-pen'] = 1219,
['mail-plus'] = 1220,
['mail-question-mark'] = 1221,
['mail-search'] = 1222,
['mail-send'] = 1223,
['mail-x'] = 1224,
['mailbox'] = 1225,
['mails'] = 1226,
['mango'] = 1227,
['map'] = 1228,
['map-minus'] = 1229,
['map-pin'] = 1230,
['map-pin-check'] = 1231,
['map-pin-check-inside'] = 1232,
['map-pin-house'] = 1233,
['map-pin-minus'] = 1234,
['map-pin-minus-inside'] = 1235,
['map-pin-off'] = 1236,
['map-pin-pen'] = 1237,
['map-pin-plus'] = 1238,
['map-pin-plus-inside'] = 1239,
['map-pin-search'] = 1240,
['map-pin-x'] = 1241,
['map-pin-x-inside'] = 1242,
['map-pinned'] = 1243,
['map-plus'] = 1244,
['margin'] = 1245,
['margin-bottom'] = 1246,
['margin-horizontal'] = 1247,
['margin-left'] = 1248,
['margin-right'] = 1249,
['margin-top'] = 1250,
['margin-vertical'] = 1251,
['mars'] = 1252,
['mars-stroke'] = 1253,
['martini'] = 1254,
['maximize'] = 1255,
['maximize-2'] = 1256,
['medal'] = 1257,
['megaphone'] = 1258,
['megaphone-off'] = 1259,
['memory-stick'] = 1260,
['menu'] = 1261,
['merge'] = 1262,
['message-circle'] = 1263,
['message-circle-check'] = 1264,
['message-circle-code'] = 1265,
['message-circle-dashed'] = 1266,
['message-circle-dashed-check'] = 1267,
['message-circle-exclamation-point'] = 1268,
['message-circle-heart'] = 1269,
['message-circle-more'] = 1270,
['message-circle-off'] = 1271,
['message-circle-plus'] = 1272,
['message-circle-question-mark'] = 1273,
['message-circle-reply'] = 1274,
['message-circle-text'] = 1275,
['message-circle-x'] = 1276,
['message-square'] = 1277,
['message-square-check'] = 1278,
['message-square-code'] = 1279,
['message-square-dashed'] = 1280,
['message-square-diff'] = 1281,
['message-square-dot'] = 1282,
['message-square-exclamation-point'] = 1283,
['message-square-heart'] = 1284,
['message-square-lock'] = 1285,
['message-square-more'] = 1286,
['message-square-off'] = 1287,
['message-square-plus'] = 1288,
['message-square-quote'] = 1289,
['message-square-reply'] = 1290,
['message-square-share'] = 1291,
['message-square-text'] = 1292,
['message-square-x'] = 1293,
['messages-circle'] = 1294,
['messages-square'] = 1295,
['metronome'] = 1296,
['mic'] = 1297,
['mic-audio-lines'] = 1298,
['mic-off'] = 1299,
['mic-signal'] = 1300,
['mic-vocal'] = 1301,
['microchip'] = 1302,
['microscope'] = 1303,
['microwave'] = 1304,
['midi-port'] = 1305,
['milestone'] = 1306,
['milk'] = 1307,
['milk-off'] = 1308,
['minimize'] = 1309,
['minimize-2'] = 1310,
['minus'] = 1311,
['mirror-rectangular'] = 1312,
['mirror-round'] = 1313,
['monitor'] = 1314,
['monitor-activity'] = 1315,
['monitor-check'] = 1316,
['monitor-cloud'] = 1317,
['monitor-cog'] = 1318,
['monitor-dot'] = 1319,
['monitor-down'] = 1320,
['monitor-off'] = 1321,
['monitor-pause'] = 1322,
['monitor-pc'] = 1323,
['monitor-play'] = 1324,
['monitor-smartphone'] = 1325,
['monitor-speaker'] = 1326,
['monitor-stop'] = 1327,
['monitor-up'] = 1328,
['monitor-x'] = 1329,
['moon'] = 1330,
['moon-star'] = 1331,
['mop'] = 1332,
['mop-sparkles'] = 1333,
['moped'] = 1334,
['mosque'] = 1335,
['motorbike'] = 1336,
['mound-shovel'] = 1337,
['mountain'] = 1338,
['mountain-snow'] = 1339,
['mouse'] = 1340,
['mouse-left'] = 1341,
['mouse-off'] = 1342,
['mouse-pointer'] = 1343,
['mouse-pointer-2'] = 1344,
['mouse-pointer-2-off'] = 1345,
['mouse-pointer-ban'] = 1346,
['mouse-pointer-click'] = 1347,
['mouse-right'] = 1348,
['mouth'] = 1349,
['mouth-off'] = 1350,
['move'] = 1351,
['move-3d'] = 1352,
['move-diagonal'] = 1353,
['move-diagonal-2'] = 1354,
['move-down'] = 1355,
['move-down-left'] = 1356,
['move-down-right'] = 1357,
['move-horizontal'] = 1358,
['move-left'] = 1359,
['move-right'] = 1360,
['move-up'] = 1361,
['move-up-left'] = 1362,
['move-up-right'] = 1363,
['move-vertical'] = 1364,
['navigation'] = 1365,
['navigation-off'] = 1366,
['navigation-vertical'] = 1367,
['navigation-vertical-off'] = 1368,
['nepali-rupee'] = 1369,
['network'] = 1370,
['newspaper'] = 1371,
['nfc'] = 1372,
['nigerian-naira'] = 1373,
['non-binary'] = 1374,
['notebook'] = 1375,
['notebook-dot'] = 1376,
['notebook-pen'] = 1377,
['notebook-tabs'] = 1378,
['notebook-text'] = 1379,
['notepad-text'] = 1380,
['notepad-text-dashed'] = 1381,
['numbers'] = 1382,
['nut'] = 1383,
['nut-off'] = 1384,
['octagon'] = 1385,
['octagon-exclamation-point'] = 1386,
['octagon-minus'] = 1387,
['octagon-pause'] = 1388,
['octagon-x'] = 1389,
['omega'] = 1390,
['opacity'] = 1391,
['option'] = 1392,
['orbit'] = 1393,
['origami'] = 1394,
['package'] = 1395,
['package-2'] = 1396,
['package-arrow-bend-up-left'] = 1397,
['package-check'] = 1398,
['package-minus'] = 1399,
['package-open'] = 1400,
['package-pen'] = 1401,
['package-plus'] = 1402,
['package-question-mark'] = 1403,
['package-search'] = 1404,
['package-x'] = 1405,
['paint-bucket'] = 1406,
['paint-gun'] = 1407,
['paint-roller'] = 1408,
['paintbrush'] = 1409,
['paintbrush-vertical'] = 1410,
['palette'] = 1411,
['panda'] = 1412,
['panel-bottom'] = 1413,
['panel-bottom-close'] = 1414,
['panel-bottom-dashed'] = 1415,
['panel-bottom-open'] = 1416,
['panel-left'] = 1417,
['panel-left-close'] = 1418,
['panel-left-dashed'] = 1419,
['panel-left-open'] = 1420,
['panel-left-right-dashed'] = 1421,
['panel-right'] = 1422,
['panel-right-close'] = 1423,
['panel-right-dashed'] = 1424,
['panel-right-open'] = 1425,
['panel-top'] = 1426,
['panel-top-bottom-dashed'] = 1427,
['panel-top-close'] = 1428,
['panel-top-dashed'] = 1429,
['panel-top-open'] = 1430,
['panels-left-bottom'] = 1431,
['panels-right-bottom'] = 1432,
['panels-top-left'] = 1433,
['paper-bag'] = 1434,
['paperclip'] = 1435,
['parallelogram'] = 1436,
['parasol'] = 1437,
['parentheses'] = 1438,
['park'] = 1439,
['parking-meter'] = 1440,
['party-popper'] = 1441,
['pause'] = 1442,
['paw-print'] = 1443,
['pc-case'] = 1444,
['pen'] = 1445,
['pen-line'] = 1446,
['pen-off'] = 1447,
['pen-tool'] = 1448,
['pencil'] = 1449,
['pencil-line'] = 1450,
['pencil-off'] = 1451,
['pencil-ruler'] = 1452,
['pencil-sparkles'] = 1453,
['pentagon'] = 1454,
['percent'] = 1455,
['perfume-bottle'] = 1456,
['person'] = 1457,
['person-arms-spread'] = 1458,
['person-cycling'] = 1459,
['person-ellipse'] = 1460,
['person-height'] = 1461,
['person-running'] = 1462,
['person-sitting'] = 1463,
['person-swimming'] = 1464,
['person-walking'] = 1465,
['person-walking-cane'] = 1466,
['person-walking-stick'] = 1467,
['person-wheelchair'] = 1468,
['person-wheelchair-mobility'] = 1469,
['persons-holding-hands'] = 1470,
['phi'] = 1471,
['philippine-peso'] = 1472,
['phone'] = 1473,
['phone-call'] = 1474,
['phone-forwarded'] = 1475,
['phone-incoming'] = 1476,
['phone-log'] = 1477,
['phone-missed'] = 1478,
['phone-off'] = 1479,
['phone-outgoing'] = 1480,
['pi'] = 1481,
['piano'] = 1482,
['pickaxe'] = 1483,
['picture-in-picture'] = 1484,
['picture-in-picture-2'] = 1485,
['piggy-bank'] = 1486,
['pilcrow'] = 1487,
['pilcrow-left'] = 1488,
['pilcrow-right'] = 1489,
['pill'] = 1490,
['pill-bottle'] = 1491,
['pin'] = 1492,
['pin-off'] = 1493,
['pipette'] = 1494,
['pizza'] = 1495,
['plane'] = 1496,
['plane-landing'] = 1497,
['plane-off'] = 1498,
['plane-takeoff'] = 1499,
['plant-pot'] = 1500,
['play'] = 1501,
['play-off'] = 1502,
['playing-card'] = 1503,
['playing-cards'] = 1504,
['playing-cards-fan'] = 1505,
['plug'] = 1506,
['plug-2'] = 1507,
['plug-zap'] = 1508,
['plus'] = 1509,
['pocket-knife'] = 1510,
['podium'] = 1511,
['pointer'] = 1512,
['pointer-off'] = 1513,
['popcorn'] = 1514,
['popsicle'] = 1515,
['pound-sterling'] = 1516,
['power'] = 1517,
['power-off'] = 1518,
['presentation'] = 1519,
['printer'] = 1520,
['printer-3d'] = 1521,
['printer-check'] = 1522,
['printer-x'] = 1523,
['projector'] = 1524,
['proportions'] = 1525,
['puzzle'] = 1526,
['pyramid'] = 1527,
['qr-code'] = 1528,
['question-mark'] = 1529,
['quote'] = 1530,
['rabbit'] = 1531,
['radar'] = 1532,
['radiation'] = 1533,
['radical'] = 1534,
['radio'] = 1535,
['radio-off'] = 1536,
['radio-receiver'] = 1537,
['radio-tower'] = 1538,
['radius'] = 1539,
['rainbow'] = 1540,
['rat'] = 1541,
['ratio'] = 1542,
['receipt'] = 1543,
['receipt-cent'] = 1544,
['receipt-euro'] = 1545,
['receipt-indian-rupee'] = 1546,
['receipt-japanese-yen'] = 1547,
['receipt-pound-sterling'] = 1548,
['receipt-russian-ruble'] = 1549,
['receipt-swiss-franc'] = 1550,
['receipt-text'] = 1551,
['receipt-turkish-lira'] = 1552,
['rectangle-circle'] = 1553,
['rectangle-ellipsis'] = 1554,
['rectangle-goggles'] = 1555,
['rectangle-horizontal'] = 1556,
['rectangle-horizontal-play'] = 1557,
['rectangle-horizontal-plus'] = 1558,
['rectangle-vertical'] = 1559,
['rectangle-vertical-arrow-down'] = 1560,
['recycle'] = 1561,
['redo'] = 1562,
['redo-2'] = 1563,
['redo-dot'] = 1564,
['refresh-ccw'] = 1565,
['refresh-ccw-dot'] = 1566,
['refresh-cw'] = 1567,
['refresh-cw-off'] = 1568,
['refrigerator'] = 1569,
['regex'] = 1570,
['remove-formatting'] = 1571,
['repeat'] = 1572,
['repeat-1'] = 1573,
['repeat-2'] = 1574,
['repeat-off'] = 1575,
['replace'] = 1576,
['replace-all'] = 1577,
['reply'] = 1578,
['reply-all'] = 1579,
['rewind'] = 1580,
['ribbon'] = 1581,
['road'] = 1582,
['robot-arm'] = 1583,
['robot-vacuum'] = 1584,
['rocket'] = 1585,
['rocking-chair'] = 1586,
['roller-coaster'] = 1587,
['rose'] = 1588,
['rotate-3d'] = 1589,
['rotate-ccw'] = 1590,
['rotate-ccw-clock'] = 1591,
['rotate-ccw-key'] = 1592,
['rotate-ccw-square'] = 1593,
['rotate-cw'] = 1594,
['rotate-cw-clock'] = 1595,
['rotate-cw-fading-clock'] = 1596,
['rotate-cw-square'] = 1597,
['route'] = 1598,
['route-arrow-right'] = 1599,
['route-off'] = 1600,
['router'] = 1601,
['rows-2'] = 1602,
['rows-2-plus-bottom'] = 1603,
['rows-2-plus-top'] = 1604,
['rows-3'] = 1605,
['rows-4'] = 1606,
['rss'] = 1607,
['rugby-ball'] = 1608,
['ruler'] = 1609,
['ruler-dimension-line'] = 1610,
['russian-ruble'] = 1611,
['sailboat'] = 1612,
['salad'] = 1613,
['sandwich'] = 1614,
['satellite'] = 1615,
['satellite-dish'] = 1616,
['saudi-riyal'] = 1617,
['save'] = 1618,
['save-all'] = 1619,
['save-check'] = 1620,
['save-off'] = 1621,
['save-pen'] = 1622,
['save-plus'] = 1623,
['scale'] = 1624,
['scale-3d'] = 1625,
['scaling'] = 1626,
['scan'] = 1627,
['scan-barcode'] = 1628,
['scan-box'] = 1629,
['scan-eye'] = 1630,
['scan-face'] = 1631,
['scan-heart'] = 1632,
['scan-line'] = 1633,
['scan-qr-code'] = 1634,
['scan-search'] = 1635,
['scan-square'] = 1636,
['scan-text'] = 1637,
['school'] = 1638,
['scissors'] = 1639,
['scissors-line-dashed'] = 1640,
['scooter'] = 1641,
['scratch-blocks'] = 1642,
['screen-share'] = 1643,
['screen-share-off'] = 1644,
['screw'] = 1645,
['screwdriver'] = 1646,
['scroll'] = 1647,
['scroll-text'] = 1648,
['search'] = 1649,
['search-check'] = 1650,
['search-code'] = 1651,
['search-exclamation-point'] = 1652,
['search-plus'] = 1653,
['search-slash'] = 1654,
['search-sparkles'] = 1655,
['search-x'] = 1656,
['section'] = 1657,
['send'] = 1658,
['send-horizontal'] = 1659,
['send-to-back'] = 1660,
['separator-horizontal'] = 1661,
['separator-vertical'] = 1662,
['server'] = 1663,
['server-cog'] = 1664,
['server-crash'] = 1665,
['server-nas'] = 1666,
['server-off'] = 1667,
['server-plus'] = 1668,
['settings'] = 1669,
['settings-2'] = 1670,
['shapes'] = 1671,
['share'] = 1672,
['share-2'] = 1673,
['sheet'] = 1674,
['shell'] = 1675,
['shelving-unit'] = 1676,
['shield'] = 1677,
['shield-arrow-right-enter'] = 1678,
['shield-ban'] = 1679,
['shield-check'] = 1680,
['shield-cog'] = 1681,
['shield-cog-corner'] = 1682,
['shield-ellipsis'] = 1683,
['shield-exclamation-point'] = 1684,
['shield-half'] = 1685,
['shield-house'] = 1686,
['shield-keyhole'] = 1687,
['shield-lock'] = 1688,
['shield-minus'] = 1689,
['shield-off'] = 1690,
['shield-plus'] = 1691,
['shield-question-mark'] = 1692,
['shield-user'] = 1693,
['shield-x'] = 1694,
['ship'] = 1695,
['ship-cargo'] = 1696,
['ship-wheel'] = 1697,
['shirt'] = 1698,
['shopping-bag'] = 1699,
['shopping-basket'] = 1700,
['shopping-cart'] = 1701,
['shopping-cart-minus'] = 1702,
['shopping-cart-plus'] = 1703,
['shovel'] = 1704,
['shower-head'] = 1705,
['shredder'] = 1706,
['shrimp'] = 1707,
['shrimp-off'] = 1708,
['shrink'] = 1709,
['shrub'] = 1710,
['shuffle'] = 1711,
['shuttlecock'] = 1712,
['sigma'] = 1713,
['signal'] = 1714,
['signal-high'] = 1715,
['signal-low'] = 1716,
['signal-medium'] = 1717,
['signal-zero'] = 1718,
['signature'] = 1719,
['signpost'] = 1720,
['signpost-big'] = 1721,
['siren'] = 1722,
['siren-off'] = 1723,
['sixteenth-notes'] = 1724,
['skip-back'] = 1725,
['skip-forward'] = 1726,
['skull'] = 1727,
['slash'] = 1728,
['slice'] = 1729,
['sliders-horizontal'] = 1730,
['sliders-vertical'] = 1731,
['smartphone'] = 1732,
['smartphone-charging'] = 1733,
['smartphone-nfc'] = 1734,
['smartphone-user-round'] = 1735,
['snail'] = 1736,
['snowflake'] = 1737,
['soap-dispenser-droplet'] = 1738,
['sofa'] = 1739,
['solar-panel'] = 1740,
['soup'] = 1741,
['space'] = 1742,
['spade'] = 1743,
['sparkle'] = 1744,
['sparkles'] = 1745,
['speaker'] = 1746,
['speech'] = 1747,
['spell-check'] = 1748,
['spell-check-2'] = 1749,
['spline'] = 1750,
['spline-pointer'] = 1751,
['split'] = 1752,
['spool'] = 1753,
['sport-shoe'] = 1754,
['spotlight'] = 1755,
['spray-can'] = 1756,
['sprout'] = 1757,
['square'] = 1758,
['square-activity'] = 1759,
['square-arrow-down'] = 1760,
['square-arrow-down-enter'] = 1761,
['square-arrow-down-exit'] = 1762,
['square-arrow-down-left'] = 1763,
['square-arrow-down-left-enter'] = 1764,
['square-arrow-down-left-exit'] = 1765,
['square-arrow-down-right'] = 1766,
['square-arrow-down-right-enter'] = 1767,
['square-arrow-down-right-exit'] = 1768,
['square-arrow-left'] = 1769,
['square-arrow-left-enter'] = 1770,
['square-arrow-left-exit'] = 1771,
['square-arrow-right'] = 1772,
['square-arrow-right-enter'] = 1773,
['square-arrow-right-exit'] = 1774,
['square-arrow-up'] = 1775,
['square-arrow-up-enter'] = 1776,
['square-arrow-up-exit'] = 1777,
['square-arrow-up-left'] = 1778,
['square-arrow-up-left-enter'] = 1779,
['square-arrow-up-left-exit'] = 1780,
['square-arrow-up-right'] = 1781,
['square-arrow-up-right-enter'] = 1782,
['square-arrow-up-right-exit'] = 1783,
['square-asterisk'] = 1784,
['square-axis-dashed-horizontal'] = 1785,
['square-axis-dashed-vertical'] = 1786,
['square-axis-horizontal'] = 1787,
['square-axis-vertical'] = 1788,
['square-bookmark'] = 1789,
['square-bottom-dashed-scissors'] = 1790,
['square-chart-gantt'] = 1791,
['square-check'] = 1792,
['square-check-big'] = 1793,
['square-chevron-down'] = 1794,
['square-chevron-left'] = 1795,
['square-chevron-right'] = 1796,
['square-chevron-up'] = 1797,
['square-chevrons-down'] = 1798,
['square-chevrons-left'] = 1799,
['square-chevrons-right'] = 1800,
['square-chevrons-up'] = 1801,
['square-code'] = 1802,
['square-dashed'] = 1803,
['square-dashed-bottom'] = 1804,
['square-dashed-bottom-code'] = 1805,
['square-dashed-kanban'] = 1806,
['square-dashed-mouse-pointer'] = 1807,
['square-dashed-plus'] = 1808,
['square-dashed-search'] = 1809,
['square-dashed-text'] = 1810,
['square-dashed-top-solid'] = 1811,
['square-dashed-x'] = 1812,
['square-dashed-x-corner'] = 1813,
['square-dimensions'] = 1814,
['square-divide'] = 1815,
['square-dot'] = 1816,
['square-equal'] = 1817,
['square-exclamation-point'] = 1818,
['square-function'] = 1819,
['square-kanban'] = 1820,
['square-kanban-plus'] = 1821,
['square-letter-a'] = 1822,
['square-letter-b'] = 1823,
['square-letter-c'] = 1824,
['square-letter-d'] = 1825,
['square-letter-e'] = 1826,
['square-letter-f'] = 1827,
['square-letter-g'] = 1828,
['square-letter-h'] = 1829,
['square-letter-i'] = 1830,
['square-letter-j'] = 1831,
['square-letter-k'] = 1832,
['square-letter-l'] = 1833,
['square-letter-m'] = 1834,
['square-letter-n'] = 1835,
['square-letter-o'] = 1836,
['square-letter-p'] = 1837,
['square-letter-p-off'] = 1838,
['square-letter-q'] = 1839,
['square-letter-r'] = 1840,
['square-letter-s'] = 1841,
['square-letter-t'] = 1842,
['square-letter-u'] = 1843,
['square-letter-v'] = 1844,
['square-letter-w'] = 1845,
['square-letter-x'] = 1846,
['square-letter-y'] = 1847,
['square-letter-z'] = 1848,
['square-library'] = 1849,
['square-list'] = 1850,
['square-menu'] = 1851,
['square-minus'] = 1852,
['square-mouse-pointer'] = 1853,
['square-off'] = 1854,
['square-padding'] = 1855,
['square-padding-bottom'] = 1856,
['square-padding-horizontal'] = 1857,
['square-padding-left'] = 1858,
['square-padding-right'] = 1859,
['square-padding-top'] = 1860,
['square-padding-vertical'] = 1861,
['square-pause'] = 1862,
['square-pen'] = 1863,
['square-percent'] = 1864,
['square-pi'] = 1865,
['square-pilcrow'] = 1866,
['square-play'] = 1867,
['square-plus'] = 1868,
['square-plus-corner'] = 1869,
['square-power'] = 1870,
['square-radical'] = 1871,
['square-round-corner'] = 1872,
['square-scissors'] = 1873,
['square-sigma'] = 1874,
['square-slash'] = 1875,
['square-sparkles'] = 1876,
['square-square'] = 1877,
['square-stack'] = 1878,
['square-star'] = 1879,
['square-stop'] = 1880,
['square-terminal'] = 1881,
['square-text'] = 1882,
['square-text-align-bottom-center'] = 1883,
['square-text-align-bottom-left'] = 1884,
['square-text-align-bottom-right'] = 1885,
['square-text-align-middle-center'] = 1886,
['square-text-align-middle-left'] = 1887,
['square-text-align-middle-right'] = 1888,
['square-text-align-top-center'] = 1889,
['square-text-align-top-left'] = 1890,
['square-text-align-top-right'] = 1891,
['square-user'] = 1892,
['square-user-round'] = 1893,
['square-x'] = 1894,
['squares-exclude'] = 1895,
['squares-intersect'] = 1896,
['squares-subtract'] = 1897,
['squares-unite'] = 1898,
['squircle'] = 1899,
['squircle-dashed'] = 1900,
['squirrel'] = 1901,
['stairs-arrow-down-left'] = 1902,
['stairs-arrow-up-right'] = 1903,
['stamp'] = 1904,
['star'] = 1905,
['star-check'] = 1906,
['star-half'] = 1907,
['star-minus'] = 1908,
['star-off'] = 1909,
['star-plus'] = 1910,
['star-x'] = 1911,
['steering-wheel'] = 1912,
['step-back'] = 1913,
['step-forward'] = 1914,
['stethoscope'] = 1915,
['sticker'] = 1916,
['sticky-note'] = 1917,
['sticky-note-check'] = 1918,
['sticky-note-minus'] = 1919,
['sticky-note-off'] = 1920,
['sticky-note-plus'] = 1921,
['sticky-note-x'] = 1922,
['sticky-notes'] = 1923,
['stone'] = 1924,
['store'] = 1925,
['stretch-horizontal'] = 1926,
['stretch-vertical'] = 1927,
['strikethrough'] = 1928,
['stroke-line-cap-butt'] = 1929,
['stroke-line-cap-round'] = 1930,
['stroke-line-cap-square'] = 1931,
['stroke-line-join-bevel'] = 1932,
['stroke-line-join-miter'] = 1933,
['stroke-line-join-round'] = 1934,
['stroke-width'] = 1935,
['subscript'] = 1936,
['summary'] = 1937,
['sun'] = 1938,
['sun-dim'] = 1939,
['sun-medium'] = 1940,
['sun-moon'] = 1941,
['sun-snow'] = 1942,
['sunrise'] = 1943,
['sunset'] = 1944,
['superscript'] = 1945,
['zentynal-mark'] = 1946,
['swatch-book'] = 1947,
['swiss-franc'] = 1948,
['switch-camera'] = 1949,
['sword'] = 1950,
['swords'] = 1951,
['syringe'] = 1952,
['table'] = 1953,
['table-2'] = 1954,
['table-cells-merge'] = 1955,
['table-cells-split'] = 1956,
['table-columns-split'] = 1957,
['table-dictionary'] = 1958,
['table-of-contents'] = 1959,
['table-properties'] = 1960,
['table-rows-split'] = 1961,
['table-tennis'] = 1962,
['tablet'] = 1963,
['tablet-smartphone'] = 1964,
['tablets'] = 1965,
['tag'] = 1966,
['tag-cog'] = 1967,
['tag-plus'] = 1968,
['tag-x'] = 1969,
['tags'] = 1970,
['tally-1'] = 1971,
['tally-2'] = 1972,
['tally-3'] = 1973,
['tally-4'] = 1974,
['tally-5'] = 1975,
['tangent'] = 1976,
['target'] = 1977,
['telescope'] = 1978,
['tennis-ball'] = 1979,
['tent'] = 1980,
['tent-tree'] = 1981,
['terminal'] = 1982,
['test-tube'] = 1983,
['test-tube-diagonal'] = 1984,
['test-tubes'] = 1985,
['text-align-center'] = 1986,
['text-align-end'] = 1987,
['text-align-justify'] = 1988,
['text-align-justify-center'] = 1989,
['text-align-justify-end'] = 1990,
['text-align-justify-start'] = 1991,
['text-align-start'] = 1992,
['text-cursor'] = 1993,
['text-cursor-input'] = 1994,
['text-initial'] = 1995,
['text-pen'] = 1996,
['text-quote'] = 1997,
['text-search'] = 1998,
['text-wrap'] = 1999,
['theater'] = 2000,
['thermometer'] = 2001,
['thermometer-snowflake'] = 2002,
['thermometer-sun'] = 2003,
['thumbs-down'] = 2004,
['thumbs-up'] = 2005,
['tic-tac-toe'] = 2006,
['ticket'] = 2007,
['ticket-check'] = 2008,
['ticket-minus'] = 2009,
['ticket-percent'] = 2010,
['ticket-plus'] = 2011,
['ticket-slash'] = 2012,
['ticket-x'] = 2013,
['tickets'] = 2014,
['tickets-plane'] = 2015,
['timeline'] = 2016,
['timer'] = 2017,
['timer-off'] = 2018,
['timer-reset'] = 2019,
['toggle-left'] = 2020,
['toggle-right'] = 2021,
['toilet'] = 2022,
['tombstone'] = 2023,
['tool-case'] = 2024,
['toolbox'] = 2025,
['toothbrush'] = 2026,
['toothbrush-sparkles'] = 2027,
['tornado'] = 2028,
['torus'] = 2029,
['touchpad'] = 2030,
['touchpad-off'] = 2031,
['towel-rack'] = 2032,
['tower-control'] = 2033,
['toy-brick'] = 2034,
['tractor'] = 2035,
['traffic-cone'] = 2036,
['trailer'] = 2037,
['train-front'] = 2038,
['train-front-tunnel'] = 2039,
['train-high-speed'] = 2040,
['train-track'] = 2041,
['tram-front'] = 2042,
['transgender'] = 2043,
['trash'] = 2044,
['trash-leaf'] = 2045,
['trash-off'] = 2046,
['tree-deciduous'] = 2047,
['tree-palm'] = 2048,
['tree-pine'] = 2049,
['trees'] = 2050,
['trending-down'] = 2051,
['trending-up'] = 2052,
['trending-up-down'] = 2053,
['triangle'] = 2054,
['triangle-dashed'] = 2055,
['triangle-exclamation-point'] = 2056,
['triangle-right'] = 2057,
['trophy'] = 2058,
['trowel'] = 2059,
['truck'] = 2060,
['truck-electric'] = 2061,
['tube-lotion'] = 2062,
['turkish-lira'] = 2063,
['turntable'] = 2064,
['turtle'] = 2065,
['tv'] = 2066,
['tv-minimal'] = 2067,
['tv-minimal-play'] = 2068,
['type'] = 2069,
['type-outline'] = 2070,
['umbrella'] = 2071,
['umbrella-off'] = 2072,
['underline'] = 2073,
['undo'] = 2074,
['undo-2'] = 2075,
['undo-dot'] = 2076,
['ungroup'] = 2077,
['university'] = 2078,
['unplug'] = 2079,
['upload'] = 2080,
['usb'] = 2081,
['usb-c-port'] = 2082,
['user'] = 2083,
['user-check'] = 2084,
['user-clock'] = 2085,
['user-cog'] = 2086,
['user-exclamation-point'] = 2087,
['user-group'] = 2088,
['user-key'] = 2089,
['user-lock'] = 2090,
['user-minus'] = 2091,
['user-pen'] = 2092,
['user-plus'] = 2093,
['user-question-mark'] = 2094,
['user-round'] = 2095,
['user-round-arrow-left'] = 2096,
['user-round-check'] = 2097,
['user-round-clock'] = 2098,
['user-round-cog'] = 2099,
['user-round-exclamation-point'] = 2100,
['user-round-group'] = 2101,
['user-round-key'] = 2102,
['user-round-minus'] = 2103,
['user-round-pen'] = 2104,
['user-round-plus'] = 2105,
['user-round-question-mark'] = 2106,
['user-round-search'] = 2107,
['user-round-shield'] = 2108,
['user-round-star'] = 2109,
['user-round-stethoscope'] = 2110,
['user-round-x'] = 2111,
['user-search'] = 2112,
['user-shield'] = 2113,
['user-star'] = 2114,
['user-x'] = 2115,
['users'] = 2116,
['users-collaboration'] = 2117,
['users-round'] = 2118,
['users-round-collaboration'] = 2119,
['utensils'] = 2120,
['utensils-crossed'] = 2121,
['utility-pole'] = 2122,
['van'] = 2123,
['variable'] = 2124,
['vault'] = 2125,
['vector-polygon'] = 2126,
['vector-square'] = 2127,
['vegan'] = 2128,
['venetian-mask'] = 2129,
['venus'] = 2130,
['venus-and-mars'] = 2131,
['vibrate'] = 2132,
['vibrate-off'] = 2133,
['video'] = 2134,
['video-off'] = 2135,
['videotape'] = 2136,
['view'] = 2137,
['virus'] = 2138,
['virus-off'] = 2139,
['voicemail'] = 2140,
['volcano'] = 2141,
['volleyball'] = 2142,
['volume'] = 2143,
['volume-1'] = 2144,
['volume-2'] = 2145,
['volume-off'] = 2146,
['volume-x'] = 2147,
['vote'] = 2148,
['wallet'] = 2149,
['wallet-cards'] = 2150,
['wallet-minimal'] = 2151,
['wallpaper'] = 2152,
['wand'] = 2153,
['wand-sparkles'] = 2154,
['wardrobe'] = 2155,
['warehouse'] = 2156,
['warehouse-waves'] = 2157,
['washing-machine'] = 2158,
['watch'] = 2159,
['waves-arrow-down'] = 2160,
['waves-arrow-up'] = 2161,
['waves-horizontal'] = 2162,
['waves-ladder'] = 2163,
['waves-vertical'] = 2164,
['waypoints'] = 2165,
['webcam'] = 2166,
['webcam-off'] = 2167,
['webhook'] = 2168,
['webhook-off'] = 2169,
['weight'] = 2170,
['weight-tilde'] = 2171,
['wheat'] = 2172,
['wheat-off'] = 2173,
['whistle'] = 2174,
['whole-word'] = 2175,
['wifi'] = 2176,
['wifi-cog'] = 2177,
['wifi-high'] = 2178,
['wifi-lock'] = 2179,
['wifi-low'] = 2180,
['wifi-off'] = 2181,
['wifi-pen'] = 2182,
['wifi-sync'] = 2183,
['wifi-zero'] = 2184,
['wind'] = 2185,
['wind-arrow-down'] = 2186,
['wind-arrow-up'] = 2187,
['wine'] = 2188,
['wine-off'] = 2189,
['workflow'] = 2190,
['worm'] = 2191,
['wrench'] = 2192,
['wrench-off'] = 2193,
['x'] = 2194,
['x-line-top'] = 2195,
['zap'] = 2196,
['zap-off'] = 2197,
['zodiac-aquarius'] = 2198,
['zodiac-aries'] = 2199,
['zodiac-cancer'] = 2200,
['zodiac-capricorn'] = 2201,
['zodiac-gemini'] = 2202,
['zodiac-leo'] = 2203,
['zodiac-libra'] = 2204,
['zodiac-ophiuchus'] = 2205,
['zodiac-pisces'] = 2206,
['zodiac-sagittarius'] = 2207,
['zodiac-scorpio'] = 2208,
['zodiac-taurus'] = 2209,
['zodiac-virgo'] = 2210,
['zoom-in'] = 2211,
['zoom-out'] = 2212,
}
local SHEET_ASSETS = {
"rbxassetid://136000757636939",
"rbxassetid://88135602951690",
"rbxassetid://106950713951533",
"rbxassetid://78107900657229",
"rbxassetid://109450341496733",
"rbxassetid://95646930966381",
"rbxassetid://120094072256266",
"rbxassetid://101471994027012",
"rbxassetid://124012916552516",
}
function Icons.draw(parent: GuiObject, glyph: Glyph, colour: Color3, _bg: Color3?,
x: number, y: number, z: number, size: number?, weight: number?): ImageLabel
local box = size or 16
local idx = INDEX[ALIAS[glyph] or glyph]
assert(idx, `Icons.draw: unknown glyph "{glyph}"`)
local page = idx // SHEET_PER
local cell = idx % SHEET_PER
local l = Instance.new("ImageLabel")
l.Name = "Icon"
l.BackgroundTransparency = 1
l.BorderSizePixel = 0
l.Size = UDim2.fromOffset(box, box)
l.Position = UDim2.fromOffset(x, y)
l.ZIndex = z
l.ImageColor3 = colour
l.Image = SHEET_ASSETS[page + 1]
l.ImageRectOffset = Vector2.new((cell % SHEET_COLS) * SHEET_TILE, (cell // SHEET_COLS) * SHEET_TILE)
l.ImageRectSize = Vector2.new(SHEET_TILE, SHEET_TILE)
l.ScaleType = Enum.ScaleType.Stretch
l:SetAttribute("Glyph", glyph)
l.Parent = parent
return l
end
function Icons.setDensity(_d: number, _under: Instance) end
function Icons.recolour(l: Instance, colour: Color3)
if l:IsA("ImageLabel") then
l.ImageColor3 = colour
end
end
function Icons.exists(glyph: string): boolean
return INDEX[ALIAS[glyph] or glyph] ~= nil
end
function Icons.names(): { string }
local out = {}
for k in pairs(ALIAS) do
table.insert(out, k)
end
table.sort(out)
return out
end
function Icons.cacheSize(): number
return 0
end
return Icons
end)()
local Fonts = (function()
local Fonts = {}
local DIR = "zentynal_fonts"
local OLD_DIR = "exterium_fonts"
local SOURCES = {
Geist = {
base = "https://raw.githubusercontent.com/vercel/geist-font/main/fonts/Geist/ttf/",
files = {
{ 400, "Regular", "Geist-Regular.ttf" },
{ 500, "Medium", "Geist-Medium.ttf" },
{ 600, "SemiBold", "Geist-SemiBold.ttf" },
{ 700, "Bold", "Geist-Bold.ttf" },
{ 800, "ExtraBold", "Geist-ExtraBold.ttf" },
{ 900, "Black", "Geist-Black.ttf" },
},
},
}
local FALLBACK = "rbxasset://fonts/families/BuilderSans.json"
local HttpService = game:GetService("HttpService")
local function canLoadCustom(): boolean
return typeof(writefile) == "function"
and typeof(isfile) == "function"
and typeof(getcustomasset) == "function"
and typeof(request) == "function"
end
local function isFontFile(body: string?): boolean
if not body or #body < 5 then
return false
end
local magic = string.sub(body, 1, 4)
return magic == "\0\1\0\0" or magic == "OTTO" or magic == "true"
end
local resolved: { [string]: string } = {}
function Fonts.install(family: string): string?
if resolved[family] then
return resolved[family]
end
local spec = SOURCES[family]
if not spec or not canLoadCustom() then
return nil
end
if typeof(isfolder) == "function" and not isfolder(DIR) then
makefolder(DIR)
if isfolder(OLD_DIR) and typeof(listfiles) == "function" then
pcall(function()
for _, path in ipairs(listfiles(OLD_DIR)) do
local name = string.match(path, "[^/\\]+$")
if name and not isfile(DIR .. "/" .. name) then
writefile(DIR .. "/" .. name, readfile(path))
end
end
end)
end
end
local ok, id = pcall(function()
local faces = {}
for _, face in ipairs(spec.files) do
local weight, name, file = face[1], face[2], face[3]
local path = string.format("%s/%s", DIR, file)
if not isfile(path) then
local okReq, res = pcall(request, { Url = spec.base .. file, Method = "GET" })
local body = (okReq and res.StatusCode == 200) and res.Body or nil
if not isFontFile(body) then
return nil
end
writefile(path, body)
end
table.insert(faces, {
name = name,
weight = weight,
style = "normal",
assetId = getcustomasset(path),
})
end
local jsonPath = string.format("%s/%s.json", DIR, family)
writefile(jsonPath, HttpService:JSONEncode({ name = family, faces = faces }))
return getcustomasset(jsonPath)
end)
if not ok or not id then
return nil
end
resolved[family] = id
return id
end
function Fonts.id(font: string): string
if string.find(font, "://", 1, true) then
return font
end
return Fonts.install(font) or ("rbxasset://fonts/families/%s.json"):format(font)
end
function Fonts.loads(id: string): boolean
return (pcall(function()
local params = Instance.new("GetTextBoundsParams")
params.Text, params.Font, params.Size, params.Width = "Ag", Font.new(id), 14, 1e4
game:GetService("TextService"):GetTextBoundsAsync(params)
end))
end
function Fonts.resolve(family: string): (string, boolean)
local id = Fonts.install(family)
if id then
return id, true
end
return FALLBACK, false
end
return Fonts
end)()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TH: any = {
families = {
{
name = "Carbon", twin = "Porcelain", accentName = "Aurora", accent = { "12C9AC", "2F7BF0" },
dark = {
well = "0B0C0E", panel = "111316", card = "16181C", band = "1E2127", bandHi = "262A32", bandLo = "1B1E24",
ctrl = "1C1F24", chip = "252930", hover = "20242B", line = "2C313A", ink = "F4F6F9", dim = "A3AAB6",
faint = "6E7683", track = "101216", scroll = "F7F8FA",
},
light = {
well = "EEF0F3", panel = "F9FAFB", card = "FDFDFE", band = "EDEFF2", bandHi = "F4F6F8", bandLo = "E8EBEF",
ctrl = "F1F3F6", chip = "E6E9EE", hover = "ECEFF3", line = "D6DAE1", ink = "12151A", dim = "545C69",
faint = "7F8794", track = "DDE1E7", scroll = "3B414B",
},
},
{
name = "Abyss", twin = "Daybreak", accentName = "Glacier", accent = { "22BFEA", "5A7DF5" },
dark = {
well = "060A12", panel = "0A101B", card = "0E1624", band = "152236", bandHi = "1B2C45", bandLo = "111C2E",
ctrl = "132036", chip = "1A2A43", hover = "17273F", line = "223553", ink = "EDF3FF", dim = "97ABC9",
faint = "64799A", track = "0B1524", scroll = "F2F6FF",
},
light = {
well = "EDF1F7", panel = "F7FAFD", card = "FCFDFF", band = "EAF0F8", bandHi = "F1F5FB", bandLo = "E2EAF4",
ctrl = "EEF3FA", chip = "E1E9F3", hover = "E7EEF7", line = "D1DCEA", ink = "0F1726", dim = "4C5D78",
faint = "7788A2", track = "D9E3F0", scroll = "34455F",
},
},
{
name = "Ember", twin = "Parchment", accentName = "Flare", accent = { "F09E16", "F24A26" },
dark = {
well = "0D0907", panel = "15100C", card = "1C1612", band = "291F18", bandHi = "33261D", bandLo = "221914",
ctrl = "241B15", chip = "2E231B", hover = "2A2019", line = "3A2C22", ink = "FBF4EC", dim = "B8A797",
faint = "82705F", track = "170F0B", scroll = "FBF6F0",
},
light = {
well = "F2ECE3", panel = "FAF6EF", card = "FFFDF8", band = "F2EAE0", bandHi = "F8F2E9", bandLo = "EBE2D5",
ctrl = "F1EAE0", chip = "E8DDCF", hover = "EFE6DA", line = "DDD0BE", ink = "211811", dim = "6B5948",
faint = "8D7A66", track = "E3D7C7", scroll = "4A3A2C",
},
},
{
name = "Pine", twin = "Sage", accentName = "Citrus", accent = { "66CC1A", "12C286" },
dark = {
well = "07100C", panel = "0C1712", card = "111F18", band = "192C21", bandHi = "21382A", bandLo = "15251C",
ctrl = "15261D", chip = "1D3025", hover = "1B2D23", line = "273D30", ink = "F1F8F3", dim = "9DB4A6",
faint = "6C8375", track = "0D1A14", scroll = "F4FAF6",
},
light = {
well = "ECF1EC", panel = "F7FAF6", card = "FCFEFB", band = "EAF1EA", bandHi = "F0F6EF", bandLo = "E2ECE2",
ctrl = "EEF3EC", chip = "E2EBE0", hover = "E8EFE6", line = "D2DED2", ink = "101C15", dim = "4E6355",
faint = "788C7E", track = "DAE5D9", scroll = "36483C",
},
},
{
name = "Garnet", twin = "Blush", accentName = "Solstice", accent = { "F0B92E", "F0654A" },
dark = {
well = "0D0708", panel = "150C0D", card = "1C1112", band = "2A191A", bandHi = "362021", bandLo = "231415",
ctrl = "241618", chip = "2E1C1E", hover = "2B1A1C", line = "3B2427", ink = "FCF3F2", dim = "BD9FA0",
faint = "876A6C", track = "170C0E", scroll = "FCF5F4",
},
light = {
well = "F3ECEB", panel = "FAF6F5", card = "FFFCFB", band = "F3EAE9", bandHi = "F8F1F0", bandLo = "ECE1E0",
ctrl = "F3EBEA", chip = "EADFDE", hover = "F0E6E5", line = "DFD0CF", ink = "211414", dim = "6C5454",
faint = "8F7777", track = "E5D8D7", scroll = "4C3838",
},
},
{
name = "Onyx", twin = "Chalk", accentName = "Volt", accent = { "8EE022", "17E074" },
dark = {
well = "050506", panel = "0A0A0C", card = "0F0F12", band = "17171B", bandHi = "1F1F25", bandLo = "131317",
ctrl = "141418", chip = "1D1D22", hover = "19191E", line = "26262D", ink = "FAFAFB", dim = "A6A6B0",
faint = "6F6F7B", track = "0B0B0E", scroll = "F5F5F7",
},
light = {
well = "F0F0F0", panel = "F8F8F8", card = "FCFCFC", band = "EFEFEF", bandHi = "F5F5F5", bandLo = "E7E7E7",
ctrl = "F2F2F2", chip = "E8E8E8", hover = "ECECEC", line = "D9D9D9", ink = "111112", dim = "58585C",
faint = "828287", track = "E0E0E0", scroll = "3A3A3D",
},
},
{
name = "Lagoon", twin = "Seafoam", accentName = "Papaya", accent = { "FF9A5C", "FF5F8F" },
dark = {
well = "06100F", panel = "0A1817", card = "0F201E", band = "162E2B", bandHi = "1D3A36", bandLo = "122724",
ctrl = "132826", chip = "1B3431", hover = "18302D", line = "234340", ink = "EEF8F6", dim = "98B8B3",
faint = "668985", track = "0C1B1A", scroll = "F0FAF8",
},
light = {
well = "EAF2F0", panel = "F6FAF9", card = "FBFEFD", band = "E8F1EE", bandHi = "EEF6F4", bandLo = "E0ECE8",
ctrl = "EBF3F1", chip = "DFEBE7", hover = "E5EFEC", line = "CFDFDA", ink = "0D1C1A", dim = "47625E",
faint = "728C87", track = "D7E5E1", scroll = "324B47",
},
},
{
name = "Moss", twin = "Matcha", accentName = "Cherry", accent = { "F5486B", "FF8F4D" },
dark = {
well = "0B0D07", panel = "12150C", card = "181C12", band = "23291A", bandHi = "2D3421", bandLo = "1E2316",
ctrl = "20261A", chip = "2A3120", hover = "262C1C", line = "363F2A", ink = "F5F7EC", dim = "AEB598",
faint = "787F64", track = "13170E", scroll = "F6F8EE",
},
light = {
well = "EEF0E4", panel = "F8F9F0", card = "FDFEF8", band = "ECEFE0", bandHi = "F2F4E8", bandLo = "E4E8D7",
ctrl = "EFF1E4", chip = "E4E8D6", hover = "EAEDDD", line = "D5DBC3", ink = "161A0F", dim = "555C43",
faint = "80876B", track = "DDE2CD", scroll = "3A402E",
},
},
{
name = "Boreal", twin = "Frost", accentName = "Cobalt", accent = { "4C8DFF", "22D3EE" },
dark = {
well = "0C1017", panel = "121822", card = "18202C", band = "222D3C", bandHi = "2B3849", bandLo = "1D2736",
ctrl = "1E2938", chip = "263343", hover = "222E3E", line = "2F3E52", ink = "EEF3FA", dim = "9AABC0",
faint = "66788F", track = "101722", scroll = "F2F6FC",
},
light = {
well = "E9EEF4", panel = "F5F8FB", card = "FBFDFF", band = "E8EEF5", bandHi = "EFF3F8", bandLo = "DEE7F0",
ctrl = "ECF1F6", chip = "DFE7EF", hover = "E6ECF3", line = "CEDAE6", ink = "0E1722", dim = "4A5A6F",
faint = "73859C", track = "D6E0EA", scroll = "2F3F53",
},
},
{
name = "Dune", twin = "Sand", accentName = "Sirocco", accent = { "FF6A4D", "FFB84A" },
dark = {
well = "100E09", panel = "17150E", card = "1E1B13", band = "2B261B", bandHi = "352F22", bandLo = "241F16",
ctrl = "252017", chip = "2F281D", hover = "2B251B", line = "3B3325", ink = "FAF5EB", dim = "B8AB95",
faint = "827661", track = "18150E", scroll = "FAF5EC",
},
light = {
well = "F1ECE2", panel = "FAF6EE", card = "FFFDF7", band = "F2EBDD", bandHi = "F7F1E5", bandLo = "EAE1D1",
ctrl = "F1EADC", chip = "E7DECE", hover = "EFE6D7", line = "DCD1BE", ink = "1F1810", dim = "655642",
faint = "8B7B63", track = "E4DAC7", scroll = "46392A",
},
},
},
}
TH.variants, TH.byName, TH.names = {}, {}, {}
for _, f in ipairs(TH.families) do
TH.byName[f.name] = f
TH.names[#TH.names + 1] = f.name
for _, v in ipairs({ { f.name, f.dark }, { f.name .. " Light", f.light } }) do
local roles = {}
for k in pairs(v[2]) do
roles[k] = Color3.fromHex(v[2][k])
end
TH.variants[v[1]] = roles
end
end
TH.default = TH.names[1]
local theme = TH.default
function TH.isLight(name: string?): boolean
return string.sub(name or theme, -6) == " Light"
end
function TH.family(name: string?): any
return TH.byName[string.gsub(name or theme, " Light$", "")]
end
function TH.accent(f): (Color3, Color3)
return Color3.fromHex(f.accent[1]), Color3.fromHex(f.accent[2])
end
TH.defaultAccent = { TH.accent(TH.families[1]) }
TH.scriptAccent = nil
function TH.resetAccent(): (Color3, Color3)
if TH.scriptAccent then
return TH.scriptAccent[1], TH.scriptAccent[2]
end
return TH.accent(TH.family())
end
local T: { [string]: Color3 } = {}
for k, c in pairs(TH.variants[theme]) do
T[k] = c
end
T.a1, T.a2 = TH.accent(TH.families[1])
T.white = Color3.new(1, 1, 1)
T.black = Color3.new(0, 0, 0)
T.onAccent = T.white
local R = 8
local W, H = 1000, 596
local SIDE_W = 206
local Hoisted = {}
Hoisted.FONT_FAMILY = "Geist"
local FONT_ID, FONT_IS_CUSTOM = Fonts.resolve(Hoisted.FONT_FAMILY)
TH.baseFont = FONT_ID
local FS = {
brand = 19,
nav = 15,
section = 12,
tab = 14,
card = 15,
row = 14,
desc = 13,
chip = 13,
hex = 13,
}
local IC = {
nav = 19,
card = 19,
bar = 19,
chev = 17,
row = 17,
}
local function PF(weight: Enum.FontWeight?)
return Font.new(FONT_ID, weight or Enum.FontWeight.Regular)
end
local QUICK = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local MOTION: any = {
enter = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
exit = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
spring = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
down = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}
local function new(class: string, props: { [string]: any }): any
local i = Instance.new(class)
local parent = props.Parent
props.Parent = nil
for k, v in pairs(props) do
i[k] = v
end
i.Parent = parent
return i
end
local function corner(o: Instance, r: number?)
new("UICorner", { Parent = o, CornerRadius = r == -1 and UDim.new(1, 0) or UDim.new(0, r or R) })
end
local function stroke(o: Instance, colour: Color3?, thickness: number?, transparency: number?)
return new("UIStroke", {
Parent = o,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = colour or T.line,
Thickness = thickness or 1,
Transparency = transparency or 0,
})
end
local GLASS: any = { t = 0, list = {}, solid = {}, halo = nil }
function GLASS.solidOnly(o: GuiObject): any
GLASS.solid[o] = true
o.Visible = GLASS.t <= 0
return o
end
function GLASS.add(o: GuiObject): any
GLASS.list[o] = true
o.Destroying:Once(function()
GLASS.list[o] = nil
end)
o.BackgroundTransparency = GLASS.t
return o
end
function GLASS.drop(o: GuiObject)
GLASS.list[o] = nil
o.BackgroundTransparency = 0
end
function GLASS.set(t: number)
GLASS.t = t
for o in pairs(GLASS.list) do
o.BackgroundTransparency = t
end
for o in pairs(GLASS.solid) do
o.Visible = t <= 0
end
if GLASS.halo then
GLASS.halo.Position = UDim2.fromOffset(0, if t > 0 then 0 else 5)
end
end
local ACCENT_FNS: { (Color3, Color3) -> () } = {}
local function onAccent(fn: (Color3, Color3) -> ())
table.insert(ACCENT_FNS, fn)
fn(T.a1, T.a2)
end
local function accentFill(o: GuiObject, rotation: number?)
o.BackgroundColor3 = T.white
local g = new("UIGradient", { Parent = o, Rotation = rotation or 0 })
onAccent(function(a1, a2)
g.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, a1),
ColorSequenceKeypoint.new(1, a2),
})
end)
return g
end
local function setAccent(a1: Color3, a2: Color3)
T.a1, T.a2 = a1, a2
local function lum(c: Color3): number
local function ch(v: number): number
return if v <= 0.03928 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
end
return 0.2126 * ch(c.R) + 0.7152 * ch(c.G) + 0.0722 * ch(c.B)
end
T.onAccent = if 1.05 / (math.max(lum(a1), lum(a2)) + 0.05) < 1.5 then Color3.fromRGB(20, 20, 20) else T.white
for _, fn in ipairs(ACCENT_FNS) do
fn(a1, a2)
end
if Hoisted.SKIN then
Hoisted.SKIN.accent(a1, a2)
end
end
local function accentInk(): Color3
if not TH.isLight() then
return T.a1
end
local h, s = Color3.toHSV(T.a1)
return Color3.fromHSV(h, s, 0.6)
end
Hoisted.SKIN = {}
do
local SKIN = Hoisted.SKIN
SKIN.regs = {}
SKIN.accentFns = {}
SKIN.skin = nil
function SKIN.attach(kind: string, obj: Instance?, opts: any)
if not obj then
return
end
local rec = { kind = kind, obj = obj, opts = opts or {} }
SKIN.regs[#SKIN.regs + 1] = rec
obj.Destroying:Once(function()
rec.dead = true
end)
if SKIN.skin then
SKIN.build(rec)
end
end
function SKIN.onAccent(fn: (Color3, Color3) -> ())
SKIN.accentFns[#SKIN.accentFns + 1] = fn
pcall(fn, T.a1, T.a2)
end
function SKIN.accent(a1: Color3, a2: Color3)
for i = #SKIN.accentFns, 1, -1 do
local fn = SKIN.accentFns[i]
if not pcall(fn, a1, a2) then
table.remove(SKIN.accentFns, i)
end
end
end
local function dropGlass(o: Instance)
GLASS.list[o] = nil
GLASS.solid[o] = nil
end
function SKIN.build(rec: any)
local skin = SKIN.skin
if not skin or rec.dead or rec.deco then
return
end
rec.deco, rec.undo = {}, {}
local env = {
T = T,
radius = R,
state = skin.state or {},
accent = SKIN.onAccent,
add = function(class: string, props: any): any
local o = new(class, props)
rec.deco[#rec.deco + 1] = o
return o
end,
keep = function(o: any): any
rec.deco[#rec.deco + 1] = o
return o
end,
revert = function(fn: () -> ())
rec.undo[#rec.undo + 1] = fn
end,
glassSolid = function(o: GuiObject): any
return GLASS.solidOnly(o)
end,
destroy = function(o: Instance)
dropGlass(o)
if o.Parent then
o:Destroy()
end
end,
}
local ok, err = pcall(skin.build, rec, env)
if not ok then
warn(("Zentynal: skin build %q failed: %s"):format(tostring(rec.kind), tostring(err)))
end
end
function SKIN.clear()
SKIN.accentFns = {}
for i = #SKIN.regs, 1, -1 do
local rec = SKIN.regs[i]
if rec.deco then
for _, d in ipairs(rec.deco) do
if typeof(d) == "Instance" then
dropGlass(d)
if d.Parent then
d:Destroy()
end
end
end
rec.deco = nil
end
if rec.undo then
for j = #rec.undo, 1, -1 do
pcall(rec.undo[j])
end
rec.undo = nil
end
if rec.dead then
table.remove(SKIN.regs, i)
end
end
end
function SKIN.refresh()
local fam = TH.family()
local want = if fam then fam.skin else nil
if TH.isLight() then
want = nil
end
if want == SKIN.skin then
if want then
SKIN.accent(T.a1, T.a2)
end
return
end
SKIN.clear()
SKIN.skin = want
if want then
for i = #SKIN.regs, 1, -1 do
if SKIN.regs[i].dead then
table.remove(SKIN.regs, i)
end
end
for i = 1, #SKIN.regs do
SKIN.build(SKIN.regs[i])
end
end
end
end
Hoisted.SOUND = { enabled = true, volume = 100 }
do
local SOUND = Hoisted.SOUND
local SoundService = game:GetService("SoundService")
local EVENTS = { windowopen = true, windowclose = true, toggleon = true, toggleoff = true, notifywarning = true, notifyerror = true }
function SOUND.resolve(spec: any): any
if spec == nil then
return nil
end
assert(type(spec) == "table" and type(spec.Sounds) == "table", "Zentynal: Sfx needs a Sounds table")
local sounds, pack = {}, {}
for key, item in pairs(spec.Sounds) do
key = string.lower(tostring(key))
local id = type(item) == "table" and item.id
assert(
type(id) == "string" and (id:match("^rbxassetid://%d+$") or id:sub(1, 12) == "rbxasset://"),
("Zentynal: Sfx.Sounds.%s needs an audio id"):format(key)
)
sounds[key] = item
end
for ev, d in pairs(spec.Defaults or {}) do
local k = string.lower(tostring(ev))
assert(EVENTS[k], ("Zentynal: Sfx.Defaults has unknown event %q"):format(k))
local snd = sounds[string.lower(tostring(d.sound))]
assert(snd, ("Zentynal: Sfx.Defaults.%s names unknown sound %q"):format(k, tostring(d.sound)))
pack[k] = {
id = snd.id,
volume = math.clamp(tonumber(snd.volume) or 0.5, 0, 10) * math.clamp(tonumber(d.volume) or 100, 0, 100) / 100,
speed = math.clamp(tonumber(snd.speed) or 1, 0.2, 5) * math.clamp(tonumber(d.speed) or 1, 0.2, 5),
}
end
return pack
end
local UNIVERSAL = SOUND.resolve({
Sounds = {
select2 = { id = "rbxassetid://10066968815", volume = 0.45 },
swipe = { id = "rbxassetid://10128766965", volume = 0.35 },
back = { id = "rbxassetid://10066914500", volume = 0.4 },
bright = { id = "rbxassetid://15675059323", volume = 0.4 },
delete = { id = "rbxassetid://10066926605", volume = 0.4 },
},
Defaults = {
toggleon = { sound = "select2", volume = 90 },
toggleoff = { sound = "select2", volume = 80, speed = 0.85 },
windowopen = { sound = "swipe" },
windowclose = { sound = "back" },
notifywarning = { sound = "bright", volume = 90, speed = 0.8 },
notifyerror = { sound = "delete" },
},
})
local last = {}
function SOUND.play(ev: string)
local fam = TH.family()
local snd = fam and fam.sfx and fam.sfx[ev] or UNIVERSAL[ev]
local gain = if snd then snd.volume * SOUND.volume / 100 else 0
local now = os.clock()
if not SOUND.enabled or gain <= 0 or now - (last[ev] or -1) < 0.03 then
return
end
last[ev] = now
local s = Instance.new("Sound")
s.SoundId = snd.id
s.Volume = gain
s.PlaybackSpeed = snd.speed
s.Parent = SoundService
s:Play()
s.Ended:Once(function()
s:Destroy()
end)
task.delay(8, function()
if s.Parent then
s:Destroy()
end
end)
end
function SOUND.save(): any
if SOUND.enabled and math.abs(SOUND.volume - 100) < 0.5 then
return nil
end
return { enabled = SOUND.enabled, volume = math.floor(SOUND.volume + 0.5) }
end
function SOUND.load(data: any)
SOUND.enabled = data.enabled ~= false
SOUND.volume = math.clamp(tonumber(data.volume) or 100, 0, 100)
end
end
function Hoisted.randomAccent(): (Color3, Color3)
local h = math.random()
local spread = (0.05 + math.random() * 0.11) * (math.random(0, 1) == 0 and 1 or -1)
return Color3.fromHSV(h, 0.78 + math.random() * 0.17, 0.95),
Color3.fromHSV((h + spread) % 1, 0.80 + math.random() * 0.15, 0.95)
end
local function label(parent: Instance, text: string, size: number, colour: Color3, weight: Enum.FontWeight, z: number)
return new("TextLabel", {
Parent = parent,
BackgroundTransparency = 1,
FontFace = PF(weight),
TextSize = size,
TextColor3 = colour,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Text = text,
ZIndex = z,
})
end
local function hit(parent: GuiObject, z: number, name: string?): TextButton
return new("TextButton", {
Parent = parent,
Name = name or "Hit",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
Text = "",
AutoButtonColor = false,
ZIndex = z,
})
end
local function hoverTint(target: GuiObject, button: GuiButton, restTransparency: number)
button.MouseEnter:Connect(function()
TweenService:Create(target, QUICK, { BackgroundTransparency = restTransparency - 0.5 }):Play()
end)
button.MouseLeave:Connect(function()
TweenService:Create(target, QUICK, { BackgroundTransparency = restTransparency }):Play()
end)
end
local function inside(o: GuiObject, p: Vector3): boolean
local ap, as = o.AbsolutePosition, o.AbsoluteSize
return p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
end
local function halo(parent: GuiObject, colour: Color3, radius: number, peak: number, sigma: number, count: number, z: number, dropY: number?)
local holder = new("Frame", {
Parent = parent,
Name = "Halo",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(0, dropY or 0),
ZIndex = z,
})
local function A(d: number)
return peak * math.exp(-d / sigma)
end
for k = 1, count do
local ring = new("Frame", {
Parent = holder,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = z,
})
corner(ring, radius)
stroke(ring, colour, k, 1 - (A(k) - A(k + 1)))
end
return holder
end
local function haloColour(holder: GuiObject, colour: Color3)
for _, ring in ipairs(holder:GetChildren()) do
local s = ring:FindFirstChildOfClass("UIStroke")
if s then
s.Color = colour
end
end
end
do
local PROPS: { [string]: { string } } = {
Frame = { "BackgroundTransparency" },
ScrollingFrame = { "BackgroundTransparency", "ScrollBarImageTransparency" },
TextLabel = { "BackgroundTransparency", "TextTransparency" },
TextBox = { "BackgroundTransparency", "TextTransparency" },
TextButton = { "BackgroundTransparency" },
ImageLabel = { "BackgroundTransparency", "ImageTransparency" },
UIStroke = { "Transparency" },
}
local running: { [Instance]: { a: number, finish: () -> () } } = {}
function MOTION.fade(tree: GuiObject, from: number, to: number, info: TweenInfo, done: (() -> ())?)
for other, r in pairs(running) do
if other == tree then
from = r.a
end
if other == tree or other:IsAncestorOf(tree) or tree:IsAncestorOf(other) then
r.finish()
end
end
local list = {}
local function walk(o: Instance)
local props = PROPS[o.ClassName]
if props then
for _, p in ipairs(props) do
local v = (o :: any)[p]
if v < 1 then
table.insert(list, { o, p, v, v })
end
end
end
for _, c in ipairs(o:GetChildren()) do
if not c:IsA("GuiObject") or c.Visible then
walk(c)
end
end
end
walk(tree)
local function set(a: number)
a = math.clamp(a, 0, 1)
for _, e in ipairs(list) do
local o = e[1]
if o then
if math.abs(o[e[2]] - e[4]) > 1e-3 then
e[1] = nil
else
e[4] = e[3] + (1 - e[3]) * a
o[e[2]] = e[4]
end
end
end
end
local r = { a = from, finish = function() end }
local conn: RBXScriptConnection
r.finish = function()
conn:Disconnect()
running[tree] = nil
if done then
done()
end
for _, e in ipairs(list) do
local o = e[1]
if o and math.abs(o[e[2]] - e[4]) <= 1e-3 then
o[e[2]] = e[3]
end
end
end
running[tree] = r
set(from)
local t0 = os.clock()
conn = RunService.Heartbeat:Connect(function()
local p = math.clamp((os.clock() - t0 - info.DelayTime) / info.Time, 0, 1)
r.a = from + (to - from) * TweenService:GetValue(p, info.EasingStyle, info.EasingDirection)
if p < 1 then
set(r.a)
else
r.finish()
end
end)
end
function MOTION.pop(tree: GuiObject, u: UIScale, open: boolean, done: (() -> ())?)
local info = if open then MOTION.enter else MOTION.exit
if open and not tree.Visible then
u.Scale = 0.96
tree.Visible = true
end
TweenService:Create(u, info, { Scale = if open then 1 else 0.97 }):Play()
MOTION.fade(tree, if open then 1 else 0, if open then 0 else 1, info, if open then nil else done)
end
local showing: { [Instance]: GuiObject } = setmetatable({}, { __mode = "k" }) :: any
local home: { [GuiObject]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any
local PAGE_OUT = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PAGE_IN = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.05)
function MOTION.swap(holder: Instance, new: GuiObject?, dx: number, dy: number)
local old = showing[holder]
if old == new then
return
end
showing[holder] = new :: any
if old then
MOTION.fade(old, 0, 1, PAGE_OUT, function()
if showing[holder] ~= old then
old.Visible = false
end
end)
end
if new then
local at = home[new] or new.Position
home[new] = at
if not new.Visible then
new.Position = at + UDim2.fromOffset(12 * dx, 12 * dy)
new.Visible = true
end
TweenService:Create(new, PAGE_IN, { Position = at }):Play()
MOTION.fade(new, 1, 0, PAGE_IN)
end
end
function MOTION.cascade(rows: { any }, max: number)
for i, row in ipairs(rows) do
if i > max then
break
end
local info = TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.03 + (i - 1) * 0.025)
for _, o in ipairs(if typeof(row) == "Instance" then { row } else row) do
MOTION.fade(o, 1, 0, info)
end
end
end
local popups: { [GuiObject]: { open: boolean, up: boolean, token: number } } = setmetatable({}, { __mode = "k" }) :: any
function MOTION.unfold(f: GuiObject, x: number, y: number, w: number, h: number, up: boolean?)
local s = popups[f] or { open = false, up = false, token = 0 }
popups[f] = s
s.token += 1
s.open, s.up = true, up == true
if not f.Visible then
f.Size = UDim2.fromOffset(w, 0)
f.Position = UDim2.fromOffset(x, if up then y + h else y)
f.Visible = true
end
TweenService:Create(f, MOTION.enter, { Size = UDim2.fromOffset(w, h) }):Play()
TweenService:Create(f, MOTION.enter, { Position = UDim2.fromOffset(x, y) }):Play()
end
function MOTION.fold(f: GuiObject)
local s = popups[f]
if not (s and s.open) then
return
end
s.open = false
s.token += 1
local mine = s.token
local p, size = f.Position, f.Size
TweenService:Create(f, MOTION.exit, { Size = UDim2.fromOffset(size.X.Offset, 0) }):Play()
local tw = TweenService:Create(f, MOTION.exit, {
Position = if s.up then p + UDim2.fromOffset(0, size.Y.Offset) else p,
})
tw.Completed:Once(function()
if s.token == mine then
f.Visible = false
end
end)
tw:Play()
end
function MOTION.isOpen(f: GuiObject): boolean
local s = popups[f]
return s ~= nil and s.open
end
function MOTION.press(target: GuiObject, button: GuiButton): UIScale
local u = new("UIScale", { Parent = target })
local rest: UDim2? = nil
local held, token = false, 0
local function go(s: number, info: TweenInfo): Tween
local parent = target.Parent :: GuiObject
local room = Vector2.new(math.max(1, parent.AbsoluteSize.X), math.max(1, parent.AbsoluteSize.Y))
local d = (Vector2.new(0.5, 0.5) - target.AnchorPoint) * (target.AbsoluteSize / u.Scale) * (1 - s) / room
TweenService:Create(u, info, { Scale = s }):Play()
local tw = TweenService:Create(target, info, { Position = (rest :: UDim2) + UDim2.fromScale(d.X, d.Y) })
tw:Play()
return tw
end
local function down()
if held then
return
end
held = true
token += 1
rest = rest or target.Position
go(0.95, MOTION.down)
end
button.MouseButton1Down:Connect(down)
button.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.Touch then
down()
end
end)
local function release()
if not held then
return
end
held = false
token += 1
local mine = token
go(1, MOTION.spring).Completed:Once(function()
if token == mine then
rest = nil
end
end)
end
button.MouseButton1Up:Connect(release)
button.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.Touch then
release()
end
end)
button.MouseLeave:Connect(release)
return u
end
function MOTION.rest(o: GuiObject): (Vector2, Vector2)
local u = o:FindFirstChildOfClass("UIScale")
local size = o.AbsoluteSize / (if u then u.Scale else 1)
return o.AbsolutePosition + (o.AbsoluteSize - size) / 2, size
end
function MOTION.glide(under: GuiObject, origin: GuiObject, z: number, radius: number, rotation: number, quiet: boolean?)
local g = new("Frame", { Parent = under, Name = "Glide", Visible = false, BorderSizePixel = 0, ZIndex = z })
corner(g, radius)
if quiet then
g.BackgroundColor3 = T.ctrl
Hoisted.navMark(g).Visible = true
else
accentFill(g, rotation)
end
local token = 0
local function rect(o: GuiObject): (UDim2?, UDim2?)
local k = o.AbsoluteSize.Y / math.max(1, o.Size.Y.Offset)
if k <= 0 then
return nil, nil
end
local p = (o.AbsolutePosition - origin.AbsolutePosition) / k
local s = o.AbsoluteSize / k
return UDim2.fromOffset(math.floor(p.X + 0.5), math.floor(p.Y + 0.5)),
UDim2.fromOffset(math.floor(s.X + 0.5), math.floor(s.Y + 0.5))
end
return function(from: GuiObject?, to: GuiObject, land: () -> ())
token += 1
local mine = token
local p, s = rect(to)
if not g.Visible then
local fp, fs
if from then
fp, fs = rect(from)
end
if not (p and fp) then
land()
return
end
g.Position, g.Size = fp :: UDim2, fs :: UDim2
g.Visible = true
end
if not p then
g.Visible = false
land()
return
end
local tw = TweenService:Create(g, MOTION.enter, { Position = p, Size = s })
tw.Completed:Once(function()
if token == mine then
g.Visible = false
land()
end
end)
tw:Play()
end
end
end
function Hoisted.guiParent(): Instance
local ok, h = pcall(function()
return gethui()
end)
local function usable(c: any): boolean
if typeof(c) ~= "Instance" or c:IsA("LayerCollector") then
return false
end
local cur = c
while cur and cur ~= game do
if cur.Name == "CoreGui" or cur.Name == "PlayerGui" then
return true
end
if cur:IsA("LayerCollector") then
return false
end
cur = cur.Parent
end
return cur == game
end
if ok and usable(h) then
return h
end
local ok2, cg = pcall(function()
return game:GetService("CoreGui")
end)
if ok2 and cg then
return cg
end
return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local previous = _G.__Zentynal
if previous then
if previous.Unload then
pcall(previous.Unload, previous)
else
local old = previous._internal or previous
pcall(function()
old.gui:Destroy()
end)
for _, c in ipairs(old.conns or {}) do
pcall(function()
c:Disconnect()
end)
end
end
end
local APP = { conns = {} }
local Library = { Flags = {}, _internal = APP }
_G.__Zentynal = Library
do
local mobile = false
local ok, platform = pcall(function()
return UserInputService:GetPlatform()
end)
if RunService:IsStudio() then
mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
else
mobile = (ok and (platform == Enum.Platform.Android or platform == Enum.Platform.IOS))
or (UserInputService.TouchEnabled and not (UserInputService.MouseEnabled or UserInputService.KeyboardEnabled))
end
APP.mobile = mobile
end
do
local MB1 = Enum.UserInputType.MouseButton1
local MOVE = Enum.UserInputType.MouseMovement
local TOUCH = Enum.UserInputType.Touch
function APP.pointerMove(origin: InputObject?, input: InputObject): boolean
if not origin then
return false
end
if origin.UserInputType == TOUCH then
return input == origin
end
return input.UserInputType == MOVE
end
function APP.pointerEnd(origin: InputObject?, input: InputObject): boolean
if not origin then
return false
end
if origin.UserInputType == TOUCH then
return input == origin
end
return input.UserInputType == MB1
end
end
local screen = new("ScreenGui", {
Name = "ZentynalUI",
Enabled = false,
ResetOnSpawn = false,
IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
DisplayOrder = 999,
Parent = Hoisted.guiParent(),
})
APP.gui = screen
local root = new("Frame", {
Parent = screen,
Name = "Root",
BackgroundTransparency = 1,
Size = UDim2.fromOffset(W, H),
Position = UDim2.fromOffset(360, 170),
ZIndex = 1,
})
local rootScale = new("UIScale", { Parent = root })
function Hoisted.followScale(o: GuiObject)
local u = new("UIScale", { Parent = o, Scale = rootScale.Scale })
table.insert(
APP.conns,
rootScale:GetPropertyChangedSignal("Scale"):Connect(function()
u.Scale = rootScale.Scale
end)
)
end
Hoisted.CURSOR = { enabled = true, visible = false }
do
local CURSOR = Hoisted.CURSOR
local icon = new("ImageLabel", {
Parent = screen,
Name = "ZentynalCursor",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.fromOffset(96, 96),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromOffset(-200, -200),
ZIndex = 1000,
Visible = false,
Image = "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
})
local cursorScale = new("UIScale", { Parent = icon })
local tint = new("UIGradient", { Parent = icon, Rotation = 60 })
onAccent(function(a1: Color3, a2: Color3)
tint.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.52, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.72, a1),
ColorSequenceKeypoint.new(1, a2),
})
end)
local conn: RBXScriptConnection? = nil
local hidden = false
local function setHidden(hide: boolean)
if hide == hidden then
return
end
hidden = hide
UserInputService.MouseIconEnabled = not hide
end
local function step()
local p = UserInputService:GetMouseLocation()
icon.Position = UDim2.fromOffset(math.floor(p.X + 0.5), math.floor(p.Y + 0.5))
setHidden(icon.IsLoaded)
end
local function refresh()
local on = CURSOR.enabled and not APP.mobile and screen.Enabled and root.Visible and APP.shown == true
if on then
if not CURSOR.visible then
CURSOR.visible = true
icon.Visible = true
step()
conn = RunService.RenderStepped:Connect(step)
end
elseif CURSOR.visible then
CURSOR.visible = false
icon.Visible = false
if conn then
conn:Disconnect()
conn = nil
end
setHidden(false)
end
end
function CURSOR.refresh()
refresh()
end
function CURSOR.setOn(on: boolean)
CURSOR.enabled = on == true
refresh()
end
function CURSOR.release()
CURSOR.enabled = false
refresh()
setHidden(false)
end
root:GetPropertyChangedSignal("Visible"):Connect(refresh)
screen:GetPropertyChangedSignal("Enabled"):Connect(refresh)
table.insert(APP.conns, UserInputService.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 and CURSOR.visible then
TweenService:Create(cursorScale, MOTION.down, { Scale = 0.86 }):Play()
end
end))
table.insert(APP.conns, UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 and CURSOR.visible then
TweenService:Create(cursorScale, MOTION.spring, { Scale = 1 }):Play()
end
end))
end
local popScale: UIScale
local win: Frame
do
local body = new("Frame", {
Parent = root,
Name = "Body",
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
ZIndex = 2,
})
popScale = new("UIScale", { Parent = body })
GLASS.halo = halo(body, T.black, R, 0.5, 5.5, 14, 1, 5)
win = GLASS.add(new("Frame", {
Parent = body,
Name = "Win",
BackgroundColor3 = T.well,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 2,
}))
Hoisted.SKIN.attach("win", win, { body = body })
end
corner(win, R)
do
APP.lines = { stroke(win, T.line, 1, 0) }
table.insert(
APP.conns,
RunService.Heartbeat:Connect(function()
if root.Visible then
local c = T.line:Lerp(T.a2, 0.24 - 0.16 * math.cos(os.clock() * math.pi / 2))
for _, line in ipairs(APP.lines) do
line.Color = c
end
end
end)
)
end
hit(win, 0, "Sink")
do
local unlock = new("TextButton", {
Parent = screen,
Name = "MouseUnlock",
BackgroundTransparency = 1,
Size = UDim2.fromOffset(0, 0),
Text = "",
Modal = root.Visible,
})
table.insert(
APP.conns,
root:GetPropertyChangedSignal("Visible"):Connect(function()
unlock.Modal = root.Visible
end)
)
end
local ON_SCREEN: { GuiObject } = { root }
local EDGE_X, EDGE_Y = 140, 44
local SPOT = { want = {} :: { [GuiObject]: Vector2 }, set = {} :: { [GuiObject]: UDim2 } }
function Hoisted.offBounds(sizeX: number, sizeY: number, s: Vector2): (number, number, number, number)
local minX, maxX
if sizeX > EDGE_X then
minX = -(sizeX - EDGE_X)
maxX = math.max(minX, math.floor(s.X - EDGE_X))
else
minX, maxX = 0, math.max(0, math.floor(s.X - sizeX))
end
local minY, maxY
if sizeY > EDGE_Y then
minY, maxY = 0, math.max(0, math.floor(s.Y - EDGE_Y))
else
minY, maxY = 0, math.max(0, math.floor(s.Y - sizeY))
end
return minX, maxX, minY, maxY
end
local function keepOnScreen()
local s = screen.AbsoluteSize
for _, f in ipairs(ON_SCREEN) do
local inRoot = f.Parent == root
local k = if inRoot then rootScale.Scale else 1
local base = if inRoot then Vector2.new(root.Position.X.Offset, root.Position.Y.Offset) else Vector2.zero
local now = f.Position
if now ~= SPOT.set[f] then
SPOT.want[f] = Vector2.new(now.X.Offset, now.Y.Offset)
end
local want = SPOT.want[f]
local size = Vector2.new(f.Size.X.Offset, f.Size.Y.Offset) * rootScale.Scale
local x = base.X + want.X * k
local y = base.Y + want.Y * k
local minX, maxX, minY, maxY = Hoisted.offBounds(size.X, size.Y, s)
local cx = math.clamp(x, minX, maxX)
local cy = math.clamp(y, minY, maxY)
local p = UDim2.fromOffset(
if cx == x then want.X else math.floor((cx - base.X) / k),
if cy == y then want.Y else math.floor((cy - base.Y) / k)
)
SPOT.set[f] = p
if now ~= p then
f.Position = p
end
end
end
table.insert(APP.conns, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreen))
table.insert(APP.conns, root:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreen))
local function makeDraggable(handle: GuiButton, target: GuiObject?, dropped: (() -> ())?)
local frame = target or root
local active: InputObject? = nil
local startMouse, startPos, startWant
table.insert(
APP.conns,
handle.InputBegan:Connect(function(input)
if active then
return
end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
active = input
startMouse = input.Position
startPos = frame.Position
startWant = if frame.Position ~= SPOT.set[frame]
then Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
else SPOT.want[frame]
end
end)
)
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
if not active or not APP.pointerMove(active, input) then
return
end
local k = if frame.Parent == root then rootScale.Scale else 1
local d = (input.Position - startMouse) / k
frame.Position = UDim2.fromOffset(startPos.X.Offset + math.floor(d.X + 0.5), startPos.Y.Offset + math.floor(d.Y + 0.5))
keepOnScreen()
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
if not active or not APP.pointerEnd(active, input) then
return
end
active = nil
local p = frame.Position
SPOT.want[frame] = Vector2.new(
if p.X.Offset ~= startPos.X.Offset then p.X.Offset else startWant.X,
if p.Y.Offset ~= startPos.Y.Offset then p.Y.Offset else startWant.Y
)
if dropped then
dropped()
end
end)
)
end
local side = new("Frame", {
Parent = win,
Name = "Sidebar",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.new(0, SIDE_W, 1, 0),
ZIndex = 4,
})
corner(side, R)
do
local edgeClip = new("Frame", {
Parent = side,
Name = "EdgeClip",
BackgroundTransparency = 1,
ClipsDescendants = true,
Size = UDim2.fromScale(1, 1),
ZIndex = 3,
})
local fill = GLASS.add(new("Frame", {
Parent = edgeClip,
Name = "Fill",
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
Size = UDim2.new(1, R, 1, 0),
ZIndex = 3,
}))
corner(fill, R)
Hoisted.SKIN.attach("side", fill, { clip = edgeClip })
local low = new("Frame", { Parent = edgeClip, Name = "Light", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4 })
corner(low, R)
local lg = accentFill(low, 90)
lg.Type = Enum.GradientType.Radial
lg.Offset = Vector2.new(-0.5, 0.45)
lg.Transparency = NumberSequence.new(0.84, 1)
end
local brand = new("Frame", {
Parent = side,
BackgroundTransparency = 1,
Size = UDim2.new(1, -24, 0, 34),
Position = UDim2.fromOffset(12, 14),
ZIndex = 4,
})
function Hoisted.brandLogo(tile: Frame, z: number, size: number?, x: number?, y: number?): ImageLabel?
local sz = size or 18
local ok, mark = pcall(Icons.draw, tile, "zentynal-mark", T.ink, nil, x or 0, y or 0, z, sz)
if not ok or not mark then
return nil
end
onAccent(function()
Icons.recolour(mark, T.ink)
end)
return mark
end
Hoisted.tile = new("Frame", {
Parent = brand,
Size = UDim2.fromOffset(28, 28),
Position = UDim2.fromOffset(0, 3),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 4,
})
Hoisted.tileLetter = new("TextLabel", {
Parent = Hoisted.tile,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
FontFace = PF(Enum.FontWeight.Bold),
TextSize = 19,
TextColor3 = T.ink,
Text = "S",
Visible = false,
ZIndex = 6,
})
Hoisted.tileMark = Hoisted.brandLogo(Hoisted.tile, 7, 24, 2, 2)
Hoisted.tileLetter.Visible = Hoisted.tileMark == nil
local brandText = label(brand, "Zentynal", 15, T.ink, Enum.FontWeight.SemiBold, 5)
brandText.Position = UDim2.fromOffset(38, 0)
brandText.Size = UDim2.new(1, -38, 1, 0)
makeDraggable(hit(brand, 7))
local search = new("Frame", {
Parent = side,
Name = "Search",
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
Size = UDim2.new(1, -24, 0, 30),
Position = UDim2.fromOffset(12, 58),
ZIndex = 4,
})
corner(search, R)
stroke(search, T.line, 1, 0)
Icons.draw(search, "search", T.faint, T.ctrl, 9, 7, 5)
Hoisted.SKIN.attach("search", search, { radius = R, z = 4 })
local navHolder = new("ScrollingFrame", {
Parent = side,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.new(1, -24, 1, -170),
Position = UDim2.fromOffset(12, 100),
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = T.scroll,
ScrollBarImageTransparency = 0.55,
ZIndex = 5,
})
function Hoisted.navMark(f: GuiObject): Frame
local m = new("Frame", { Parent = f, Name = "Mark", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 1 })
local spill = new("Frame", { Parent = m, BorderSizePixel = 0, Size = UDim2.fromScale(0.75, 1), ZIndex = 1 })
corner(spill, R)
accentFill(spill, 0).Transparency = NumberSequence.new(0.7, 1)
local bar = new("Frame", { Parent = m, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 8), Size = UDim2.new(0, 3, 1, -16), ZIndex = 2 })
corner(bar, 2)
accentFill(bar, 90)
return m
end
Hoisted.GLIDE = { nav = MOTION.glide(side, side, 4, R, 8, true) }
new("UIListLayout", {
Parent = navHolder,
Padding = UDim.new(0, 2),
SortOrder = Enum.SortOrder.LayoutOrder,
})
local footer = new("Frame", {
Parent = side,
Name = "PlayerCard",
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, 0),
Size = UDim2.new(1, 0, 0, 58),
ZIndex = 5,
})
new("Frame", {
Parent = footer,
Name = "Rule",
BackgroundColor3 = T.line,
BackgroundTransparency = 0.4,
BorderSizePixel = 0,
Size = UDim2.new(1, -24, 0, 1),
Position = UDim2.fromOffset(12, 0),
ZIndex = 6,
})
local avatar = new("ImageLabel", {
Parent = footer,
Size = UDim2.fromOffset(30, 30),
Position = UDim2.fromOffset(13, 13),
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
Image = "",
ZIndex = 6,
})
corner(avatar, -1)
stroke(avatar, T.line, 1, 0)
local nameLbl = label(footer, Players.LocalPlayer.DisplayName, FS.row, T.ink, Enum.FontWeight.SemiBold, 6)
nameLbl.Position = UDim2.fromOffset(51, 15)
nameLbl.Size = UDim2.new(1, -62, 0, 15)
local userLbl = label(footer, "@" .. Players.LocalPlayer.Name, 10, T.faint, Enum.FontWeight.Regular, 6)
userLbl.Position = UDim2.fromOffset(51, 30)
userLbl.Size = UDim2.new(1, -62, 0, 13)
task.spawn(function()
local ok, url = pcall(
Players.GetUserThumbnailAsync,
Players,
Players.LocalPlayer.UserId,
Enum.ThumbnailType.HeadShot,
Enum.ThumbnailSize.Size100x100
)
if ok and url and avatar.Parent then
avatar.Image = url
end
end)
local content = new("Frame", {
Parent = win,
Name = "Content",
BackgroundTransparency = 1,
Position = UDim2.fromOffset(SIDE_W, 0),
Size = UDim2.new(1, -SIDE_W, 1, 0),
ZIndex = 3,
})
local topbar = new("Frame", {
Parent = content,
Name = "TopBar",
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 98),
ZIndex = 4,
})
makeDraggable(hit(topbar, 4))
do
local art = new("Frame", { Parent = topbar, Name = "Art", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = 1 })
local light = new("Frame", { Parent = art, Name = "Light", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1 })
corner(light, R)
local lg = accentFill(light, 0)
lg.Type = Enum.GradientType.Radial
lg.Offset = Vector2.new(0.22, -0.1)
lg.Transparency = NumberSequence.new(0.72, 1)
local LONG, LEAN = 190, math.rad(24)
local function brush(b, v: number)
local h = LONG * v
b.f.Visible = v > 0
b.f.Size = UDim2.new(0, b.f.Size.X.Offset, 0, h)
b.f.Position = UDim2.new(1, b.x + (LONG - h) / 2 * math.sin(LEAN), 0.5, (h - LONG) / 2 * math.cos(LEAN))
local k = NumberSequenceKeypoint.new
b.grad.Transparency = if v <= 0.3
then NumberSequence.new(b.a)
elseif v <= 0.75 then NumberSequence.new({ k(0, b.a), k(0.3 / v, b.a), k(1, b.a + (1 - b.a) * math.min(1, (v - 0.3) / 0.44)) })
else NumberSequence.new({ k(0, b.a), k(0.3 / v, b.a), k(0.74 / v, 1), k(1, 1) })
end
local bars = {}
for i, b in ipairs({ { -214, 58, 0.12 }, { -166, 20, 0.3 }, { -146, 8, 0.4 }, { -134, 3, 0.45 } }) do
local f = new("Frame", {
Parent = art,
Name = "Stripe",
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(1, b[1], 0.5, 0),
Size = UDim2.new(0, b[2], 0, LONG),
Rotation = math.deg(LEAN),
ZIndex = 2,
})
local bar = { f = f, x = b[1], a = b[3], grad = accentFill(f, 90), at = new("NumberValue", { Parent = f, Value = 1 }) }
bar.at.Changed:Connect(function(v)
brush(bar, v)
end)
brush(bar, 1)
bars[i] = bar
end
local badge = new("ImageLabel", {
Parent = art,
Name = "Badge",
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(1, -224, 0.5, 0),
Size = UDim2.new(0, 62, 0.64, 0),
ScaleType = Enum.ScaleType.Fit,
ImageColor3 = T.white,
ZIndex = 3,
})
onAccent(function()
badge.ImageColor3 = if TH.isLight() then T.ink else T.white
end)
local BADGE, turn = badge.Size, 0
local OFF = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local function show(item)
badge.Visible = item.icon ~= nil
if item.icon then
badge.Image = item.icon.Image
badge.ImageRectOffset = item.icon.ImageRectOffset
badge.ImageRectSize = item.icon.ImageRectSize
end
end
function Hoisted.headArt(item, animate: boolean)
turn += 1
local mine = turn
if not animate then
show(item)
return
end
for _, b in ipairs(bars) do
TweenService:Create(b.f, OFF, { BackgroundTransparency = 1 }):Play()
end
TweenService:Create(badge, OFF, { ImageTransparency = 1 }):Play()
task.delay(OFF.Time, function()
if turn ~= mine then
return
end
show(item)
for i, b in ipairs(bars) do
b.at.Value = 0
TweenService:Create(b.f, TweenInfo.new(0), { BackgroundTransparency = 0 }):Play()
TweenService:Create(b.at, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.07 * (i - 1)), { Value = 1 }):Play()
end
badge.ImageTransparency = 1
badge.Size = UDim2.new(0, BADGE.X.Offset * 1.6, BADGE.Y.Scale * 1.6, 0)
TweenService:Create(badge, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.19), { Size = BADGE, ImageTransparency = 0 }):Play()
end)
end
end
local segment: Frame
do
local tray = GLASS.add(new("Frame", {
Parent = topbar,
Name = "Tabs",
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
Position = UDim2.fromOffset(14, 10),
Size = UDim2.fromOffset(10, 32),
ZIndex = 5,
}))
corner(tray, R)
new("UIPadding", {
Parent = tray,
PaddingLeft = UDim.new(0, 3),
PaddingRight = UDim.new(0, 3),
PaddingTop = UDim.new(0, 3),
PaddingBottom = UDim.new(0, 3),
})
segment = new("Frame", {
Parent = tray,
Name = "Row",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ZIndex = 6,
})
new("UIListLayout", {
Parent = segment,
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 2),
SortOrder = Enum.SortOrder.LayoutOrder,
})
Hoisted.GLIDE.tab = MOTION.glide(tray, segment, 5, 6, 0)
Hoisted.SKIN.attach("tray", tray)
end
Hoisted.cluster = new("Frame", {
Parent = topbar,
Name = "Cluster",
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -14, 0, 26),
Size = UDim2.fromOffset(130, 26),
ZIndex = 5,
})
local swatch = new("Frame", {
Parent = Hoisted.cluster,
Size = UDim2.fromOffset(18, 18),
Position = UDim2.fromOffset(22, 4),
BorderSizePixel = 0,
ZIndex = 6,
})
accentFill(swatch, 45)
corner(swatch, -1)
local swatchHit = hit(swatch, 8)
if APP.mobile then
swatchHit.Position = UDim2.fromOffset(-7, -9)
swatchHit.Size = UDim2.new(1, 14, 0, 36)
end
MOTION.press(swatch, swatchHit)
function Hoisted.iconButton(x: number, glyph: string, z: number, onClick: (() -> ())?)
local b = new("Frame", {
Parent = Hoisted.cluster,
Name = "Icon_" .. glyph,
Size = UDim2.fromOffset(26, 26),
Position = UDim2.fromOffset(x, 0),
BackgroundColor3 = T.ctrl,
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = z,
})
corner(b, 6)
Icons.draw(b, glyph, T.dim, T.well, 4, 4, z + 1, IC.bar)
local btn = hit(b, z + 3)
if APP.mobile then
btn.Position = UDim2.fromOffset(0, -6)
btn.Size = UDim2.new(1, 0, 0, 38)
end
MOTION.press(b, btn)
btn.MouseEnter:Connect(function()
TweenService:Create(b, QUICK, { BackgroundTransparency = 0 }):Play()
end)
btn.MouseLeave:Connect(function()
TweenService:Create(b, QUICK, { BackgroundTransparency = 1 }):Play()
end)
if onClick then
btn.Activated:Connect(onClick)
end
return b
end
local moonBtn = Hoisted.iconButton(48, "moon", 6)
Icons.draw(moonBtn, "sun", T.dim, T.well, 4, 4, 7, IC.bar).Name = "Sun"
moonBtn.Sun.Visible = false
Hoisted.gearBtn = Hoisted.iconButton(104, "settings", 6)
local crumb = new("Frame", {
Parent = topbar,
Name = "Breadcrumb",
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.fromOffset(16, 29),
Size = UDim2.fromOffset(0, 20),
AutomaticSize = Enum.AutomaticSize.X,
ZIndex = 5,
})
new("UIListLayout", {
Parent = crumb,
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, 7),
SortOrder = Enum.SortOrder.LayoutOrder,
})
local function crumbLabel(parent: GuiObject, size: number, weight: Enum.FontWeight): TextLabel
return new("TextLabel", {
Parent = parent,
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, 20),
FontFace = PF(weight),
TextSize = size,
TextColor3 = T.ink,
Text = "",
ZIndex = 6,
})
end
Hoisted.crumbPage = crumbLabel(crumb, 24, Enum.FontWeight.Bold)
Hoisted.onPill = new("Frame", {
Parent = crumb,
Name = "OnCount",
LayoutOrder = 1,
BackgroundColor3 = T.chip,
BorderSizePixel = 0,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, 20),
Visible = false,
ZIndex = 6,
})
corner(Hoisted.onPill, -1)
Hoisted.onText = crumbLabel(Hoisted.onPill, 12, Enum.FontWeight.SemiBold)
new("UIPadding", { Parent = Hoisted.onText, PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 9) })
do
local dot = new("Frame", { Parent = Hoisted.onPill, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(6, 6), ZIndex = 7 })
corner(dot, -1)
accentFill(dot, 0)
end
local function dragArea(area: GuiObject, z: number, onMove: (number, number) -> ())
local button = hit(area, z)
local active: InputObject? = nil
local function apply(pos: Vector3)
local a, s = area.AbsolutePosition, area.AbsoluteSize
onMove(
math.clamp((pos.X - a.X) / math.max(1, s.X), 0, 1),
math.clamp((pos.Y - a.Y) / math.max(1, s.Y), 0, 1)
)
end
button.InputBegan:Connect(function(input)
if active then
return
end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
active = input
apply(input.Position)
end
end)
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
if active and APP.pointerMove(active, input) then
apply(input.Position)
end
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
if active and APP.pointerEnd(active, input) then
active = nil
end
end)
)
return button
end
Hoisted.HUE_STOPS = ColorSequence.new({
ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
})
local function hex(c: Color3): string
return ("#%02X%02X%02X"):format(
math.floor(c.R * 255 + 0.5),
math.floor(c.G * 255 + 0.5),
math.floor(c.B * 255 + 0.5)
)
end
local picker = new("Frame", {
Parent = root,
Name = "Picker",
Visible = false,
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
ZIndex = 40,
})
corner(picker, R)
stroke(picker, T.line, 1, 0)
halo(picker, Color3.new(0, 0, 0), R, 0.45, 5, 10, 39)
hit(picker, 40, "Sink")
local pickBody: Frame
do
local clip = new("Frame", {
Parent = picker,
Name = "Clip",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ClipsDescendants = true,
ZIndex = 41,
})
pickBody = new("Frame", {
Parent = clip,
Name = "Body",
BackgroundTransparency = 1,
Size = UDim2.fromOffset(212, 219),
ZIndex = 41,
})
end
local slot = 1
local hsv = { { 0, 0, 0 }, { 0, 0, 0 } }
local svCursor, hueCursor, swatchA, swatchB, hexBox
local slotStrokes: { UIStroke } = {}
local sv, hueBar, svGrad
local function colourOf(i: number): Color3
local c = hsv[i]
return Color3.fromHSV(c[1], c[2], c[3])
end
local pickOwner: GuiObject? = nil
local pickApply: ((Color3, Color3) -> ())? = nil
local pickCount = 2
local ALPHA: any = { on = false, value = 0 }
local function pushPicked()
if pickApply then
pickApply(colourOf(1), colourOf(2), ALPHA.value)
end
end
local function refreshPicker()
local h, sat, val = hsv[slot][1], hsv[slot][2], hsv[slot][3]
svGrad.Color = ColorSequence.new(T.white, Color3.fromHSV(h, 1, 1))
svCursor.Position = UDim2.new(sat, 0, 1 - val, 0)
hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
if not hexBox:IsFocused() then
hexBox.Text = hex(colourOf(slot))
end
swatchA.BackgroundColor3 = colourOf(1)
swatchB.BackgroundColor3 = colourOf(2)
for i, st in ipairs(slotStrokes) do
local on = i == slot and pickCount == 2
st.Color = on and T.ink or T.line
st.Thickness = on and 2 or 1
end
swatchA.BackgroundTransparency = if ALPHA.on then ALPHA.value elseif slot == 1 then 0 else 0.45
swatchB.BackgroundTransparency = slot == 2 and 0 or 0.45
if ALPHA.on then
ALPHA.bar.BackgroundColor3 = colourOf(1)
ALPHA.cursor.Position = UDim2.new(ALPHA.value, 0, 0.5, 0)
end
end
function Hoisted.slotButton(x: number, index: number): Frame
local f = new("Frame", {
Parent = pickBody,
Name = "Slot" .. index,
Position = UDim2.fromOffset(x, 12),
Size = UDim2.fromOffset(88, 22),
BorderSizePixel = 0,
ZIndex = 41,
})
corner(f, 6)
slotStrokes[index] = stroke(f, T.line, 1, 0)
hit(f, 43).Activated:Connect(function()
slot = index
refreshPicker()
end)
return f
end
swatchA = Hoisted.slotButton(12, 1)
swatchB = Hoisted.slotButton(112, 2)
sv = new("Frame", {
Parent = pickBody,
Name = "SV",
Position = UDim2.fromOffset(12, 44),
Size = UDim2.fromOffset(188, 112),
BackgroundColor3 = T.white,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(sv, 6)
svGrad = new("UIGradient", { Parent = sv, Color = ColorSequence.new(T.white, Color3.fromRGB(255, 0, 0)) })
Hoisted.shade = new("Frame", {
Parent = sv,
Name = "Shade",
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BorderSizePixel = 0,
ZIndex = 42,
})
corner(Hoisted.shade, 6)
new("UIGradient", {
Parent = Hoisted.shade,
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(1, 0),
}),
})
svCursor = new("Frame", {
Parent = sv,
Name = "SVCursor",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(10, 10),
BackgroundTransparency = 1,
ZIndex = 44,
})
corner(svCursor, -1)
stroke(svCursor, T.white, 2, 0)
hueBar = new("Frame", {
Parent = pickBody,
Name = "Hue",
Position = UDim2.fromOffset(12, 164),
Size = UDim2.fromOffset(188, 12),
BackgroundColor3 = T.white,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(hueBar, -1)
new("UIGradient", { Parent = hueBar, Color = Hoisted.HUE_STOPS })
hueCursor = new("Frame", {
Parent = hueBar,
Name = "HueCursor",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(6, 18),
BackgroundColor3 = T.white,
BorderSizePixel = 0,
ZIndex = 44,
})
corner(hueCursor, -1)
stroke(hueCursor, T.black, 1, 0)
do
local bar = new("Frame", {
Parent = pickBody,
Name = "Alpha",
Visible = false,
Position = UDim2.fromOffset(12, 184),
Size = UDim2.fromOffset(188, 12),
BackgroundColor3 = T.white,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(bar, -1)
bar:SetAttribute("KeepColour", true)
new("UIGradient", { Parent = bar, Transparency = NumberSequence.new(0, 1) })
local cursor = new("Frame", {
Parent = bar,
Name = "AlphaCursor",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(6, 18),
BackgroundColor3 = T.white,
BorderSizePixel = 0,
ZIndex = 44,
})
corner(cursor, -1)
stroke(cursor, T.black, 1, 0)
ALPHA.bar, ALPHA.cursor = bar, cursor
end
function Hoisted.parseHex(str: string): Color3?
local body = string.match(str, "^%s*#?(%x+)%s*$")
if not body then
return nil
end
if #body == 3 then
body = string.rep(string.sub(body, 1, 1), 2)
.. string.rep(string.sub(body, 2, 2), 2)
.. string.rep(string.sub(body, 3, 3), 2)
end
if #body ~= 6 then
return nil
end
return Color3.fromRGB(
tonumber(string.sub(body, 1, 2), 16),
tonumber(string.sub(body, 3, 4), 16),
tonumber(string.sub(body, 5, 6), 16)
)
end
local hexField = new("Frame", {
Parent = pickBody,
Name = "HexField",
Position = UDim2.fromOffset(12, 183),
Size = UDim2.fromOffset(80, 24),
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(hexField, 6)
stroke(hexField, T.line, 1, 0)
hexBox = new("TextBox", {
Parent = hexField,
Name = "Hex",
BackgroundTransparency = 1,
Position = UDim2.fromOffset(8, 0),
Size = UDim2.new(1, -12, 1, 0),
TextXAlignment = Enum.TextXAlignment.Left,
FontFace = PF(Enum.FontWeight.Medium),
TextSize = FS.hex,
TextColor3 = T.ink,
PlaceholderText = "#RRGGBB",
PlaceholderColor3 = T.faint,
ClearTextOnFocus = false,
Text = "#000000",
ZIndex = 42,
})
local randomBtn = new("Frame", {
Parent = pickBody,
Name = "Randomise",
Position = UDim2.fromOffset(100, 183),
Size = UDim2.fromOffset(100, 24),
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(randomBtn, 6)
stroke(randomBtn, T.line, 1, 0)
Icons.draw(randomBtn, "reroll", T.dim, T.ctrl, 8, 4, 42, IC.row)
Hoisted.randomLbl = label(randomBtn, "Randomise", FS.hex, T.ink, Enum.FontWeight.Medium, 42)
Hoisted.randomLbl.Position = UDim2.fromOffset(28, 0)
Hoisted.randomLbl.Size = UDim2.new(1, -34, 1, 0)
local randomHit = hit(randomBtn, 44)
randomHit.MouseEnter:Connect(function()
TweenService:Create(randomBtn, QUICK, { BackgroundColor3 = T.hover }):Play()
end)
randomHit.MouseLeave:Connect(function()
TweenService:Create(randomBtn, QUICK, { BackgroundColor3 = T.ctrl }):Play()
end)
dragArea(sv, 43, function(x, y)
hsv[slot][2], hsv[slot][3] = x, 1 - y
refreshPicker()
pushPicked()
end)
dragArea(hueBar, 43, function(x)
hsv[slot][1] = math.min(x, 0.9999)
refreshPicker()
pushPicked()
end)
dragArea(ALPHA.bar, 43, function(x)
ALPHA.value = math.floor(x * 100 + 0.5) / 100
refreshPicker()
pushPicked()
end)
function Hoisted.commitHex()
local c = Hoisted.parseHex(hexBox.Text)
if not c then
refreshPicker()
return
end
local h, sat, val = Color3.toHSV(c)
local cur = hsv[slot]
if val <= 0 then
h, sat = cur[1], cur[2]
elseif sat <= 0 then
h = cur[1]
end
hsv[slot] = { h, sat, val }
refreshPicker()
pushPicked()
end
hexBox.FocusLost:Connect(Hoisted.commitHex)
randomHit.Activated:Connect(function()
local a1, a2 = Hoisted.randomAccent()
hsv[1] = { Color3.toHSV(a1) }
hsv[2] = { Color3.toHSV(a2) }
refreshPicker()
pushPicked()
end)
local function closePicker()
if hexBox:IsFocused() then
Hoisted.commitHex()
hexBox:ReleaseFocus()
end
MOTION.fold(picker)
pickOwner, pickApply = nil, nil
end
function Hoisted.openPicker(anchor: GuiObject, colours: { Color3 }, apply: (Color3, Color3, number) -> (), alpha: number?)
local same = picker.Visible and pickOwner == anchor
closePicker()
if same then
return
end
picker.Visible = false
pickCount = #colours
if pickCount == 1 then
slot = 1
end
hsv[1] = { Color3.toHSV(colours[1]) }
hsv[2] = { Color3.toHSV(colours[2] or colours[1]) }
swatchA.Size = UDim2.fromOffset(if pickCount == 2 then 88 else 188, 22)
swatchB.Visible = pickCount == 2
ALPHA.on, ALPHA.value = alpha ~= nil, alpha or 0
ALPHA.bar.Visible = ALPHA.on
local drop = if ALPHA.on then 20 else 0
hexField.Position = UDim2.fromOffset(12, 183 + drop)
randomBtn.Position = UDim2.fromOffset(100, 183 + drop)
pickBody.Size = UDim2.fromOffset(212, 219 + drop)
pickOwner, pickApply = anchor, apply
refreshPicker()
local k = rootScale.Scale
local ap, as = MOTION.rest(anchor)
local a, s = (ap - root.AbsolutePosition) / k, as / k
local rs, ps = root.AbsoluteSize / k, Vector2.new(pickBody.Size.X.Offset, pickBody.Size.Y.Offset)
local y = a.Y + s.Y + 8
local up = y + ps.Y > rs.Y - 8
if up then
y = a.Y - 8 - ps.Y
end
MOTION.unfold(picker, math.floor(a.X + s.X - ps.X), math.floor(y), ps.X, ps.Y, up)
local parts = { { swatchA, swatchB }, sv, hueBar, { hexField, randomBtn } }
if ALPHA.on then
table.insert(parts, 4, ALPHA.bar)
end
MOTION.cascade(parts, #parts)
end
table.insert(
APP.conns,
UserInputService.InputBegan:Connect(function(input)
if
not picker.Visible
or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch)
then
return
end
if not inside(picker, input.Position) and not (pickOwner and inside(pickOwner, input.Position)) then
closePicker()
end
end)
)
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
if picker.Visible and input.UserInputType == Enum.UserInputType.MouseWheel and not inside(picker, input.Position) then
closePicker()
end
end)
)
swatchHit.Activated:Connect(function()
Hoisted.openPicker(swatch, { T.a1, T.a2 }, setAccent)
end)
function Hoisted.dropdownText(options: { string }, multi: boolean, value: any, empty: string?): string
if not multi then
return value or empty or "None"
end
local picked = {}
for _, option in ipairs(options) do
if table.find(value, option) then
table.insert(picked, option)
end
end
return #picked > 0 and table.concat(picked, ", ") or empty or "None"
end
function Hoisted.toggleOption(selected: { string }, option: string, allowNone: boolean): boolean
local i = table.find(selected, option)
if not i then
table.insert(selected, option)
return true
end
if #selected == 1 and not allowNone then
return false
end
table.remove(selected, i)
return true
end
local function fitDropdown(options: { string }, multi: boolean, allowNone: boolean, v: any): any
if multi then
if type(v) ~= "table" then
return nil
end
local out = {}
for _, option in ipairs(options) do
if table.find(v, option) then
table.insert(out, option)
end
end
if #out == 0 and not allowNone and options[1] then
out = { options[1] }
end
return out
end
if v == false then
return if allowNone or #options == 0 then false else nil
end
return if table.find(options, v) then v else nil
end
local function fuzzyScore(text: string, query: string): number?
if query == "" then
return 0
end
local at = string.find(text, query, 1, true)
if at then
local boundary = at == 1 or string.find(string.sub(text, at - 1, at - 1), "[%s%p_]") ~= nil
return 1e5 - at + (boundary and 500 or 0) + #query * 5
end
local t, q = {}, {}
for c in string.gmatch(text, utf8.charpattern) do
table.insert(t, c)
end
for c in string.gmatch(query, utf8.charpattern) do
if c ~= " " then
table.insert(q, c)
end
end
if #q > #t then
return nil
end
local qi, score, run, last = 1, 0, 0, 0
for ti = 1, #t do
if qi > #q then
break
end
if t[ti] == q[qi] then
local boundary = ti == 1 or string.find(t[ti - 1], "[%s%p_]") ~= nil
run = if last == ti - 1 then run + 1 else 1
score += 1 + (boundary and 6 or 0) + math.min(run - 1, 5) * 3
last = ti
qi += 1
end
end
if qi <= #q then
return nil
end
return score - (last - #q) * 0.05
end
local function normaliseQuery(text: string): string
return string.lower((string.gsub(string.match(text, "^%s*(.-)%s*$"), "%s+", " ")))
end
local MENU_W, ITEM_H, ITEM_GAP, MENU_PAD, SEARCH_H = 168, 30, 2, 4, 30
local MENU_ROWS = 8
function Hoisted.menuHeight(n: number, searchable: boolean): number
local rows = math.clamp(n, 1, MENU_ROWS)
local top = if searchable then SEARCH_H + MENU_PAD else 0
return MENU_PAD * 2 + top + rows * ITEM_H + (rows - 1) * ITEM_GAP
end
local ddMenu = new("Frame", {
Parent = root,
Name = "DropdownMenu",
Visible = false,
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
Size = UDim2.fromOffset(MENU_W, 0),
ZIndex = 40,
})
corner(ddMenu, R)
stroke(ddMenu, T.line, 1, 0)
halo(ddMenu, Color3.new(0, 0, 0), R, 0.45, 5, 10, 39)
hit(ddMenu, 39, "Sink")
Hoisted.SKIN.attach("popup", ddMenu, { frameZ = 39, radius = R, pieceName = "panel", imageTr = 0.1 })
Hoisted.ddClip = new("Frame", {
Parent = ddMenu,
Name = "Clip",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ClipsDescendants = true,
ZIndex = 40,
})
local ddList = new("ScrollingFrame", {
Parent = Hoisted.ddClip,
Name = "Items",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, MENU_PAD),
Size = UDim2.new(1, 0, 1, -MENU_PAD * 2),
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = T.scroll,
ScrollBarImageTransparency = 0.55,
ZIndex = 40,
})
new("UIListLayout", {
Parent = ddList,
SortOrder = Enum.SortOrder.LayoutOrder,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, ITEM_GAP),
})
local ddSearch = new("Frame", {
Parent = Hoisted.ddClip,
Name = "Search",
Visible = false,
Position = UDim2.fromOffset(MENU_PAD, MENU_PAD),
Size = UDim2.new(1, -MENU_PAD * 2, 0, SEARCH_H),
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(ddSearch, 6)
stroke(ddSearch, T.line, 1, 0)
Hoisted.SKIN.attach("search", ddSearch, { radius = 6, z = 41 })
Icons.draw(ddSearch, "search", T.faint, T.ctrl, 9, 7, 42)
local ddQuery = new("TextBox", {
Parent = ddSearch,
Name = "Query",
BackgroundTransparency = 1,
Position = UDim2.fromOffset(32, 0),
Size = UDim2.new(1, -40, 1, 0),
TextXAlignment = Enum.TextXAlignment.Left,
FontFace = PF(Enum.FontWeight.Regular),
TextSize = FS.desc,
TextColor3 = T.ink,
PlaceholderText = "Search",
PlaceholderColor3 = T.faint,
ClearTextOnFocus = false,
Text = "",
ZIndex = 42,
})
type Dropdown = {
box: GuiObject,
chev: GuiObject,
options: { string },
multi: boolean,
allowNone: boolean,
value: any,
refresh: () -> (),
changed: () -> (),
}
local ddCurrent: Dropdown? = nil
type MenuItem = { frame: Frame, option: string, index: number, pick: () -> () }
local ddItems: { MenuItem } = {}
local ddEmpty: TextLabel? = nil
local ddTop: MenuItem? = nil
local function closeDropdown()
if ddQuery:IsFocused() then
ddQuery:ReleaseFocus()
end
if ddCurrent then
TweenService:Create(ddCurrent.chev, MOTION.exit, { Rotation = 0 }):Play()
ddCurrent = nil
end
MOTION.fold(ddMenu)
end
function Hoisted.applyFilter(): number
local q = normaliseQuery(ddQuery.Text)
local ranked = {}
for _, it in ipairs(ddItems) do
local score = fuzzyScore(string.lower(it.option), q)
it.frame.Visible = score ~= nil
if score then
table.insert(ranked, { it = it, score = score })
end
end
table.sort(ranked, function(a, b)
if a.score ~= b.score then
return a.score > b.score
end
return a.it.index < b.it.index
end)
for rank, r in ipairs(ranked) do
r.it.frame.LayoutOrder = rank
end
ddTop = if ranked[1] then ranked[1].it else nil
if ddEmpty then
ddEmpty.Visible = #ranked == 0
end
ddList.CanvasPosition = Vector2.zero
return Hoisted.menuHeight(#ranked, ddSearch.Visible)
end
ddQuery:GetPropertyChangedSignal("Text"):Connect(function()
if ddCurrent then
TweenService:Create(ddMenu, MOTION.enter, { Size = UDim2.fromOffset(MENU_W, Hoisted.applyFilter()) }):Play()
end
end)
ddQuery.FocusLost:Connect(function(enter)
if not (enter and ddCurrent and ddTop) then
return
end
local multi = ddCurrent.multi
ddTop.pick()
if multi and ddCurrent then
task.defer(function()
if ddCurrent and ddSearch.Visible then
ddQuery:CaptureFocus()
end
end)
end
end)
function Hoisted.openDropdown(dd: Dropdown, keep: boolean?)
if not keep then
local same = ddCurrent == dd
closeDropdown()
if same then
return
end
ddMenu.Visible = false
end
local scroll = ddList.CanvasPosition
for _, c in ipairs(ddList:GetChildren()) do
if c:IsA("GuiObject") then
c:Destroy()
end
end
table.clear(ddItems)
ddEmpty = label(ddList, "No matches", FS.desc, T.faint, Enum.FontWeight.Regular, 41)
ddEmpty.Size = UDim2.new(1, -MENU_PAD * 2, 0, ITEM_H)
ddEmpty.TextXAlignment = Enum.TextXAlignment.Center
ddEmpty.Visible = false
for i, option in ipairs(dd.options) do
local on = if dd.multi then table.find(dd.value, option) ~= nil else dd.value == option
local item = new("Frame", {
Parent = ddList,
LayoutOrder = i,
Size = UDim2.new(1, -MENU_PAD * 2, 0, ITEM_H),
BackgroundColor3 = T.hover,
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(item, 6)
local t = label(item, option, FS.desc, if on then accentInk() else T.ink, Enum.FontWeight.Medium, 42)
t.Position = UDim2.fromOffset(10, 0)
t.Size = UDim2.new(1, -(IC.row + 26), 1, 0)
local check = Icons.draw(item, "check", accentInk(), T.panel, 0, 0, 42, IC.row)
check.Position = UDim2.new(1, -(IC.row + 8), 0.5, -math.floor(IC.row / 2))
check.Visible = on
local function pick()
if ddCurrent ~= dd then
return
end
if not dd.multi then
local new = if dd.value ~= option then option elseif dd.allowNone then false else option
closeDropdown()
if new ~= dd.value then
dd.value = new
dd.refresh()
dd.changed()
end
return
end
if Hoisted.toggleOption(dd.value, option, dd.allowNone) then
dd.value = fitDropdown(dd.options, true, true, dd.value)
local now = table.find(dd.value, option) ~= nil
t.TextColor3 = if now then accentInk() else T.ink
check.Visible = now
dd.refresh()
dd.changed()
end
end
local b = hit(item, 43)
hoverTint(item, b, 1)
b.MouseButton1Click:Connect(pick)
table.insert(ddItems, { frame = item, option = option, index = i, pick = pick })
end
local searchable = #dd.options > MENU_ROWS
ddSearch.Visible = searchable
local listTop = MENU_PAD + (if searchable then SEARCH_H + MENU_PAD else 0)
ddList.Position = UDim2.fromOffset(0, listTop)
ddList.Size = UDim2.new(1, 0, 1, -(listTop + MENU_PAD))
if not (keep and searchable) then
ddQuery.Text = ""
end
if keep and not searchable and ddQuery:IsFocused() then
ddQuery:ReleaseFocus()
end
local menuH = Hoisted.applyFilter()
if keep and not searchable then
ddTop = nil
end
local h = Hoisted.menuHeight(#dd.options, searchable)
local k = rootScale.Scale
local bp, bs = MOTION.rest(dd.box)
local a, s = (bp - root.AbsolutePosition) / k, bs / k
local rs = root.AbsoluteSize / k
local y = a.Y + s.Y + 6
local up = y + h > rs.Y - 8
if up then
y = a.Y - 6 - h
end
local x = math.floor(a.X + s.X - MENU_W)
if APP.mobile then
x = math.clamp(math.floor(a.X + (s.X - MENU_W) / 2), 8, math.max(8, math.floor(rs.X - MENU_W - 8)))
y = math.clamp(math.floor(y), 8, math.max(8, math.floor(rs.Y - h - 8)))
end
TweenService:Create(dd.chev, MOTION.enter, { Rotation = 180 }):Play()
ddCurrent = dd
MOTION.unfold(ddMenu, x, math.floor(y), MENU_W, menuH, up)
if not keep then
local rows = {}
for _, it in ipairs(ddItems) do
table.insert(rows, it.frame)
end
MOTION.cascade(rows, MENU_ROWS)
end
if keep then
ddList.CanvasPosition = scroll
elseif searchable and not APP.mobile then
ddQuery:CaptureFocus()
end
end
table.insert(
APP.conns,
UserInputService.InputBegan:Connect(function(input)
if
not ddCurrent
or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch)
then
return
end
if not inside(ddMenu, input.Position) and not inside(ddCurrent.box, input.Position) then
closeDropdown()
end
end)
)
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
if
ddCurrent
and input.UserInputType == Enum.UserInputType.MouseWheel
and not inside(ddMenu, input.Position)
then
closeDropdown()
end
end)
)
local pageHolder = new("Frame", {
Parent = content,
Name = "Pages",
BackgroundTransparency = 1,
Position = UDim2.fromOffset(0, 98),
Size = UDim2.new(1, 0, 1, -110),
ZIndex = 4,
})
function Hoisted.makeToggle(parent: GuiObject, state: boolean, onChange: (boolean) -> ())
local holder = new("Frame", {
Parent = parent,
Name = "Toggle",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -14, 0.5, 0),
Size = UDim2.fromOffset(38, 22),
BackgroundTransparency = 1,
ZIndex = 8,
})
local glow = halo(holder, T.a2, 11, 0.5, 3.5, 10, 7)
onAccent(function(_, a2)
haloColour(glow, a2)
end)
local pill = new("Frame", {
Parent = holder,
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
ZIndex = 8,
})
corner(pill, -1)
local pillStroke = stroke(pill, T.line, 1, 0)
local fill = new("Frame", {
Parent = pill,
Size = UDim2.fromScale(1, 1),
BorderSizePixel = 0,
ZIndex = 8,
})
corner(fill, -1)
accentFill(fill, 8)
local knob = new("Frame", {
Parent = pill,
Size = UDim2.fromOffset(16, 16),
BackgroundColor3 = T.faint,
BorderSizePixel = 0,
ZIndex = 9,
})
corner(knob, -1)
Hoisted.SKIN.attach("toggle", holder, { pill = pill, knob = knob })
local lo, hi = new("NumberValue", { Parent = knob }), new("NumberValue", { Parent = knob })
local function place()
knob.Position = UDim2.fromOffset(math.floor(lo.Value + 0.5), 3)
knob.Size = UDim2.fromOffset(math.floor(hi.Value - lo.Value + 0.5), 16)
end
lo.Changed:Connect(place)
hi.Changed:Connect(place)
local function paint(on: boolean, animate: boolean)
local x = if on then 19 else 3
local col = if on then T.white else T.faint
if not animate then
lo.Value, hi.Value = x, x + 16
place()
knob.BackgroundColor3 = col
fill.BackgroundTransparency = if on then 0 else 1
pillStroke.Transparency = if on then 1 else 0
glow.Visible = on
return
end
local d = MOTION.spring.Time
local lead = TweenInfo.new(0.7 * d, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local trail = TweenInfo.new(0.7 * d, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.3 * d)
TweenService:Create(if on then hi else lo, lead, { Value = if on then x + 16 else x }):Play()
TweenService:Create(if on then lo else hi, trail, { Value = if on then x else x + 16 }):Play()
local look = TweenInfo.new(0.7 * d, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
TweenService:Create(knob, look, { BackgroundColor3 = col }):Play()
TweenService:Create(fill, look, { BackgroundTransparency = if on then 0 else 1 }):Play()
TweenService:Create(pillStroke, look, { Transparency = if on then 1 else 0 }):Play()
MOTION.fade(glow, if on then 1 else 0, if on then 0 else 1, look, function()
glow.Visible = state
end)
glow.Visible = true
end
paint(state, false)
local function set(on: boolean)
if on == state then
return
end
state = on
onChange(on)
paint(on, true)
Hoisted.SOUND.play(if on then "toggleon" else "toggleoff")
end
local toggleHit = if APP.mobile then
new("TextButton", {
Parent = holder,
Name = "Hit",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(50, 44),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
ZIndex = 10,
})
else
hit(holder, 10, "Hit")
toggleHit.MouseButton1Click:Connect(function()
set(not state)
end)
return holder, set, function(): boolean
return state
end
end
local MOUSE_BIND = {
[Enum.UserInputType.MouseButton1] = "MB1",
[Enum.UserInputType.MouseButton2] = "MB2",
[Enum.UserInputType.MouseButton3] = "MB3",
}
function Hoisted.bindName(input: InputObject): string?
local mouse = MOUSE_BIND[input.UserInputType]
if mouse then
return mouse
end
if input.KeyCode == Enum.KeyCode.MouseBackButton then
return "MB4"
end
if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
return input.KeyCode.Name
end
return nil
end
Hoisted.SHORT_KEY = {
LeftShift = "LShift",
RightShift = "RShift",
LeftControl = "LCtrl",
RightControl = "RCtrl",
LeftAlt = "LAlt",
RightAlt = "RAlt",
CapsLock = "Caps",
Return = "Enter",
Backquote = "`",
Zero = "0",
One = "1",
Two = "2",
Three = "3",
Four = "4",
Five = "5",
Six = "6",
Seven = "7",
Eight = "8",
Nine = "9",
}
local function keyLabel(name: string?): string
if not name then
return "None"
end
return Hoisted.SHORT_KEY[name] or name
end
type Bind = {
key: string?,
held: boolean,
down: () -> (),
up: (() -> ())?,
rs: { disabled: boolean, locked: boolean? }?,
}
local BINDS: { Bind } = {}
local function release(b: Bind)
if b.held then
b.held = false
b.up()
end
end
local capture: { bind: Bind, pending: string?, finish: (string?) -> () }? = nil
table.insert(
APP.conns,
UserInputService.InputBegan:Connect(function(input, gpe)
local name = Hoisted.bindName(input)
if capture then
if
not name
or capture.pending
or (gpe and MOUSE_BIND[input.UserInputType])
or UserInputService:GetFocusedTextBox()
then
return
end
if name == "Escape" then
capture.finish(capture.bind.key)
elseif name == "Backspace" or name == "Delete" then
capture.finish(nil)
else
capture.pending = name
end
return
end
if not name or UserInputService:GetFocusedTextBox() then
return
end
if gpe and MOUSE_BIND[input.UserInputType] then
return
end
for _, b in ipairs(BINDS) do
if b.key == name and not (b.rs and (b.rs.disabled or b.rs.locked)) then
b.held = b.up ~= nil
b.down()
end
end
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
local name = Hoisted.bindName(input)
if not name then
return
end
if capture then
if capture.pending == name then
capture.finish(name)
end
return
end
for _, b in ipairs(BINDS) do
if b.key == name then
release(b)
end
end
end)
)
table.insert(
APP.conns,
UserInputService.WindowFocusReleased:Connect(function()
if capture then
capture.finish(capture.bind.key)
end
for _, b in ipairs(BINDS) do
release(b)
end
end)
)
function Hoisted.makeBindChip(row: GuiObject, bind: Bind, right: number, onChange: (string?) -> ())
local chip = new("Frame", {
Parent = row,
Name = "Bind",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -right, 0.5, 0),
Size = UDim2.fromOffset(26, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = T.chip,
BorderSizePixel = 0,
ZIndex = 8,
})
corner(chip, 6)
local chipStroke = stroke(chip, T.line, 1, 0)
local t = new("TextLabel", {
Parent = chip,
BackgroundTransparency = 1,
Size = UDim2.fromOffset(26, 22),
AutomaticSize = Enum.AutomaticSize.X,
FontFace = PF(Enum.FontWeight.SemiBold),
TextSize = FS.chip,
TextColor3 = bind.key and T.dim or T.faint,
Text = keyLabel(bind.key),
ZIndex = 9,
})
new("UIPadding", { Parent = t, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
local function apply(key: string?)
if capture and capture.bind == bind then
capture = nil
end
chipStroke.Color = T.line
t.Text = keyLabel(key)
t.TextColor3 = key and T.dim or T.faint
if key ~= bind.key then
release(bind)
bind.key = key
onChange(key)
end
end
local b
if APP.mobile then
b = new("TextButton", {
Parent = chip,
Name = "Hit",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, 8, 0, 40),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
ZIndex = 10,
})
else
b = hit(chip, 10)
end
hoverTint(chip, b, 0)
MOTION.press(chip, b)
b.MouseButton1Click:Connect(function()
if APP.mobile then
return
end
if capture then
local own = capture.bind == bind
capture.finish(capture.bind.key)
if own then
return
end
end
chipStroke.Color = accentInk()
t.Text = "..."
t.TextColor3 = T.ink
capture = { bind = bind, pending = nil, finish = apply }
end)
return apply, chip
end
function Hoisted.stepDecimals(step: number): number
local frac = string.match(string.format("%.10g", step), "%.(%d+)$")
return if frac then #frac else 0
end
function Hoisted.snapValue(v: number, min: number, max: number, step: number): number
local n = math.floor((math.clamp(v, min, max) - min) / step + 0.5)
n = math.min(n, math.floor((max - min) / step + 1e-9))
local r = tonumber(string.format("%." .. Hoisted.stepDecimals(step) .. "f", min + n * step)) :: number
return if r == 0 then 0 else r
end
function Hoisted.sliderText(v: number, step: number, unit: string): string
local s = string.format("%." .. Hoisted.stepDecimals(step) .. "f", v)
return if unit ~= "" then s .. " " .. unit else s
end
function Hoisted.makeSlider(parent: GuiObject, value: number, min: number, max: number, step: number, onChange: (number) -> ())
local track = new("Frame", {
Parent = parent,
BackgroundColor3 = T.track,
BorderSizePixel = 0,
Position = UDim2.fromOffset(15, 36),
Size = UDim2.new(1, -30, 0, 6),
ZIndex = 8,
})
corner(track, 3)
local fill = new("Frame", {
Parent = track,
BorderSizePixel = 0,
Size = UDim2.fromScale((value - min) / (max - min), 1),
ZIndex = 8,
})
accentFill(fill, 0)
corner(fill, 3)
local knob = new("Frame", {
Parent = track,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
Size = UDim2.fromOffset(14, 14),
BackgroundColor3 = T.white,
BorderSizePixel = 0,
ZIndex = 9,
})
corner(knob, -1)
local knobRing = stroke(knob, T.a2, 3, 0.55)
onAccent(function(_, a2)
knobRing.Color = a2
knobRing.Transparency = if TH.isLight() then 0.15 else 0.55
end)
Hoisted.SKIN.attach("slider", track, { knob = knob })
local function set(v: number)
v = Hoisted.snapValue(v, min, max, step)
if v == value then
return
end
value = v
local a = (v - min) / (max - min)
fill.Size = UDim2.fromScale(a, 1)
knob.Position = UDim2.new(a, 0, 0.5, 0)
onChange(v)
end
local function setFromX(x: number)
local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
set(min + (max - min) * alpha)
end
local active: InputObject? = nil
local button
if APP.mobile then
button = new("TextButton", {
Parent = track,
Name = "Hit",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, -1),
Size = UDim2.new(1, 16, 0, 28),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
ZIndex = 10,
})
else
button = hit(track, 10)
end
button.InputBegan:Connect(function(input)
if active then
return
end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
active = input
APP.sliderDragX = input.Position.X
setFromX(input.Position.X)
end
end)
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
if active and APP.pointerMove(active, input) then
APP.sliderDragX = input.Position.X
setFromX(input.Position.X)
end
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
if active and APP.pointerEnd(active, input) then
active = nil
APP.sliderDragX = nil
end
end)
)
return set
end
function Hoisted.valueChip(parent: GuiObject, text: string, width: number, z: number)
local chip = new("Frame", {
Parent = parent,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -14, 0, 7),
Size = UDim2.fromOffset(width, 20),
BackgroundColor3 = T.chip,
BorderSizePixel = 0,
ZIndex = z,
})
corner(chip, 6)
Hoisted.SKIN.attach("chip", chip)
local t = label(chip, text, FS.chip, T.a1, Enum.FontWeight.Medium, z + 1)
onAccent(function()
t.TextColor3 = accentInk()
end)
t.Size = UDim2.fromScale(1, 1)
t.TextXAlignment = Enum.TextXAlignment.Center
return chip, t
end
local KEYLIST = {} :: {
add: (name: string, el: any) -> (),
setOn: (on: boolean) -> (),
panel: Frame,
home: UDim2,
dropped: (() -> ())?,
}
do
local WIDTH, HEAD, ROW, PAD = 220, 40, 26, 6
local home = UDim2.fromOffset(16, 380)
local panel = GLASS.add(new("Frame", {
Parent = screen,
Name = "Keybinds",
Visible = false,
Position = home,
Size = UDim2.fromOffset(WIDTH, HEAD),
BackgroundColor3 = T.card,
BorderSizePixel = 0,
ZIndex = if APP.mobile then 30 else 0,
}))
corner(panel, R)
stroke(panel, T.line, 1, 0)
halo(panel, Color3.new(0, 0, 0), R, 0.45, 5, 10, 0)
Hoisted.followScale(panel)
local glyph = Icons.draw(panel, "keyboard", accentInk(), nil, 13, 11, 1, IC.card)
local title = label(panel, "Keybinds", FS.card, T.ink, Enum.FontWeight.SemiBold, 1)
title.Position = UDim2.fromOffset(42, 0)
title.Size = UDim2.new(1, -54, 0, HEAD)
local rule = new("Frame", {
Parent = panel,
BackgroundColor3 = T.line,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, HEAD - 1),
Size = UDim2.new(1, 0, 0, 1),
ZIndex = 1,
})
local list = new("Frame", {
Parent = panel,
BackgroundTransparency = 1,
Position = UDim2.fromOffset(0, HEAD + PAD),
Size = UDim2.new(1, 0, 1, -(HEAD + PAD * 2)),
ZIndex = 1,
})
new("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })
local handle = hit(panel, 3)
if APP.mobile then
handle.Size = UDim2.new(1, 0, 0, HEAD)
handle.Position = UDim2.fromOffset(0, 0)
end
makeDraggable(handle, panel, function()
if KEYLIST.dropped then
KEYLIST.dropped()
end
end)
table.insert(ON_SCREEN, panel)
table.insert(APP.conns, panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreen))
local on = false
local entries = {}
local function refresh()
local n = 0
for _, e in ipairs(entries) do
local bound = e.el.Bind.Value ~= false
local show = if APP.mobile then bound else (e.el.Value == true and bound)
e.row.Visible = show
if show then
n += 1
e.name.TextColor3 = if e.el.Value == true or not APP.mobile then accentInk() else T.dim
e.key.Text = keyLabel(e.el.Bind.Value)
end
end
rule.Visible = n > 0
panel.Size = UDim2.fromOffset(WIDTH, if n > 0 then HEAD + PAD * 2 + n * ROW else HEAD)
if APP.mobile then
panel.Visible = on and root.Visible and n > 0
else
panel.Visible = on and (n > 0 or root.Visible)
end
handle.Visible = root.Visible
end
onAccent(function()
Icons.recolour(glyph, accentInk())
refresh()
end)
table.insert(APP.conns, root:GetPropertyChangedSignal("Visible"):Connect(refresh))
function KEYLIST.add(name: string, el: any)
local row = new("Frame", {
Parent = list,
LayoutOrder = #entries + 1,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, ROW),
Visible = false,
ZIndex = 1,
})
local text = label(row, name, FS.desc, accentInk(), Enum.FontWeight.Medium, 1)
text.Position = UDim2.fromOffset(15, 0)
text.Size = UDim2.new(1, -100, 1, 0)
local chip = new("Frame", {
Parent = row,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(26, 20),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = T.chip,
BorderSizePixel = 0,
ZIndex = 1,
})
corner(chip, 6)
stroke(chip, T.line, 1, 0)
local key = new("TextLabel", {
Parent = chip,
BackgroundTransparency = 1,
Size = UDim2.fromOffset(26, 20),
AutomaticSize = Enum.AutomaticSize.X,
FontFace = PF(Enum.FontWeight.SemiBold),
TextSize = FS.chip,
TextColor3 = T.dim,
Text = "",
ZIndex = 1,
})
new("UIPadding", { Parent = key, PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) })
table.insert(entries, { el = el, row = row, name = text, key = key })
if APP.mobile then
local rowHit = new("TextButton", {
Parent = row,
Name = "QuickHit",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
Text = "",
AutoButtonColor = false,
ZIndex = 5,
})
rowHit.Activated:Connect(function()
if el.Locked == true or el.Disabled == true then
return
end
pcall(el.Set, el, not (el.Value == true))
end)
end
el:OnChanged(refresh)
el.Bind:OnChanged(refresh)
refresh()
end
function KEYLIST.remove(el: any)
for i, e in ipairs(entries) do
if e.el == el then
e.row:Destroy()
table.remove(entries, i)
return refresh()
end
end
end
function KEYLIST.setOn(v: boolean)
on = v
refresh()
end
KEYLIST.panel, KEYLIST.home = panel, home
end
do
local function mountKaitun()
local HUD: any = {
visible = true,
small = false,
placed = false,
changed = nil,
requestVisible = nil,
}
APP.hud = HUD
local CARD_W, PATH_H, VIEW_H, FOOT_H, SMALL_H = 680, 14, 128, 40, 44
local CARD_H = PATH_H + VIEW_H + FOOT_H
local HOLD = 2.2
local MAX_SEGMENTS = 20
local LEAN = 24
local GREEN, BLUE, RED = Color3.fromRGB(63, 210, 124), Color3.fromRGB(85, 167, 255), Color3.fromRGB(240, 82, 95)
local SHADOW = Color3.fromRGB(62, 68, 80)
local GLIDE = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local LINEAR = TweenInfo.new(0.13, Enum.EasingStyle.Linear)
local current: any = nil
local function clock(sec: number): string
sec = math.max(0, math.floor(sec))
if sec >= 3600 then
return ("%dh %02dm"):format(sec // 3600, sec % 3600 // 60)
end
return if sec >= 60 then ("%d min"):format(sec // 60) else sec .. " s"
end
local function ratio(a: any, b: any): number
a, b = tonumber(a) or 0, tonumber(b) or 0
return if b > 0 and a == a then math.clamp(a / b, 0, 1) else 0
end
function HUD.read(st: any): (string, number, string)
if st.Fight then
local f = st.Fight
local n = math.max(1, tonumber(f.Total) or 1)
local at = math.clamp(tonumber(f.Count) or 1, 1, n)
return "versus", math.clamp((at - ratio(f.Health, f.MaxHealth)) / n, 0, 1), ""
elseif st.Timer then
local left = math.max(0, math.ceil(tonumber(st.Timer[1]) or 0))
return "number", 1 - ratio(left, st.Timer[2]), ("%d:%02d"):format(left // 60, left % 60)
elseif st.Count then
local have, need = tonumber(st.Count[1]) or 0, tonumber(st.Count[2]) or 0
return "number", ratio(have, need), ("%d<small>/%d</small>"):format(math.min(have, need), need)
elseif st.Percent then
local p = ratio(st.Percent, 1)
return "number", p, ("%d<small>%%</small>"):format(math.floor(p * 100))
end
return "route", ratio(st.Progress, 1), ""
end
local function lookOf(l: any)
local own = type(l) == "table"
l = if own then l else {}
local family = FONT_ID
if typeof(l.Font) == "EnumItem" then
family = Font.fromEnum(l.Font).Family
elseif type(l.Font) == "string" then
family = l.Font
end
return {
own = own,
a = l.A or T.a1,
b = l.B or l.A or T.a2,
panel = l.Panel or T.panel,
soft = l.Soft or T.card,
line = l.Line or T.line,
ink = l.Ink or T.ink,
dim = l.Dim or T.dim,
off = l.Off or T.line,
on = l.OnAccent or (if own then T.white else T.onAccent),
corner = l.Corner or 10,
thick = l.Thickness or 1,
size = l.TextScale or 1,
font = function(weight: Enum.FontWeight)
return Font.new(family, weight, if l.Italic then Enum.FontStyle.Italic else Enum.FontStyle.Normal)
end,
}
end
local function build(spec: any)
local P = lookOf(spec.Look)
local card: any = { spec = spec, small = HUD.small, face = "", faceAt = 0, stepAt = 0, step = 0 }
local function paint(o: GuiObject, rotation: number): UIGradient
if not P.own then
return accentFill(o, rotation)
end
o.BackgroundColor3 = T.white
o:SetAttribute("KeepColour", true)
return new("UIGradient", { Parent = o, Rotation = rotation, Color = ColorSequence.new(P.a, P.b) })
end
local function frame(parent: Instance, colour: Color3?, x: number, y: number, w: number, h: number, z: number): any
return new("Frame", {
Parent = parent,
BackgroundColor3 = colour or T.white,
BackgroundTransparency = if colour then 0 else 1,
BorderSizePixel = 0,
Position = UDim2.fromOffset(x, y),
Size = UDim2.fromOffset(w, h),
ZIndex = z,
})
end
local function text(parent: Instance, size: number, colour: Color3, weight: Enum.FontWeight, x: number, y: number, w: number, h: number, z: number, align: string?): TextLabel
local l = label(parent, "", math.floor(size * P.size), colour, weight, z)
l.FontFace = P.font(weight)
l.Position = UDim2.fromOffset(x, y)
l.Size = UDim2.fromOffset(w, h)
l.TextXAlignment = (Enum.TextXAlignment :: any)[align or "Left"]
return l
end
local B, M = Enum.FontWeight.Bold, Enum.FontWeight.Medium
local function stripe(parent: Instance, x: UDim, width: number, clear: number, z: number, length: number?): any
local s = new("Frame", {
Parent = parent,
Name = "Stripe",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(x, UDim.new(0.5, 0)),
Size = UDim2.fromOffset(width, length or 230),
Rotation = LEAN,
BackgroundTransparency = clear,
BorderSizePixel = 0,
ZIndex = z,
})
paint(s, 90)
return s
end
local function meter(parent: Instance, x: number, y: number, w: number, h: number, colour: Color3?, right: boolean?)
local track = frame(parent, P.off, x, y, w, h, 4)
corner(track, -1)
local fill = frame(track, colour or T.white, 0, 0, 0, h, 5)
corner(fill, -1)
if not colour then
paint(fill, 0)
end
if right then
fill.AnchorPoint = Vector2.new(1, 0)
fill.Position = UDim2.fromScale(1, 0)
end
local at = -1
return function(v: number)
if math.abs(v - at) > 0.002 then
at = v
fill.Visible = v > 0.004
TweenService:Create(fill, LINEAR, { Size = UDim2.new(v, 0, 1, 0) }):Play()
end
end, track
end
local function art(holder: any, item: any, colour: Color3, z: number)
local key = tostring(item.Image or item.Icon)
local img = holder:FindFirstChild("Art")
if holder:GetAttribute("Key") ~= key then
holder:SetAttribute("Key", key)
if img then
img:Destroy()
end
if item.Image then
img = new("ImageLabel", { Parent = holder, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = item.Image, ZIndex = z })
else
img = Icons.draw(holder, if Icons.exists(item.Icon or "") then item.Icon else "target", colour, nil, 0, 0, z, 16)
end
img.Name = "Art"
img.Size = UDim2.fromScale(1, 1)
end
if not item.Image then
img.ImageColor3 = colour
end
return img
end
local panel = frame(screen, P.panel, 0, 0, CARD_W, CARD_H, 8)
panel.Name = "KaitunCard"
panel.Visible = false
if not P.own then
GLASS.add(panel)
end
corner(panel, P.corner)
stroke(panel, P.line, P.thick, 0)
card.panel = panel
local scale = new("UIScale", { Parent = panel })
local full = frame(panel, nil, 0, 0, CARD_W, CARD_H, 2)
full.Name = "Full"
local path = frame(full, nil, 9, 7, CARD_W - 18, 5, 3)
path.Name = "Path"
local pieces: { any } = {}
local function setPath(n: number, done: number)
local count = math.clamp(n, 1, MAX_SEGMENTS)
if #pieces ~= count then
path:ClearAllChildren()
pieces = {}
local w = (CARD_W - 18 - (count - 1) * 3) / count
for i = 1, count do
pieces[i] = meter(path, (i - 1) * (w + 3), 0, w, 5)
end
end
for i, set in ipairs(pieces) do
set(math.clamp(done / math.max(n, 1) * count - (i - 1), 0, 1))
end
end
local view = frame(full, nil, 0, PATH_H, CARD_W, VIEW_H, 3)
view.Name = "View"
view.ClipsDescendants = true
local faces: { [string]: any } = {}
for _, name in ipairs({ "route", "versus", "number" }) do
faces[name] = frame(view, nil, 0, 0, CARD_W, VIEW_H, 3)
faces[name].Name = name
faces[name].Visible = false
end
local COL = CARD_W / 5
stripe(faces.route, UDim.new(0.5, -4), 74, 0.15, 3)
stripe(faces.route, UDim.new(0.5, 51), 12, 0.4, 3)
local lineTrack = frame(faces.route, P.off, 0, 70, CARD_W, 4, 4)
local lineFill = frame(lineTrack, T.white, 0, 0, 0, 4, 5)
paint(lineFill, 0)
local nodes: { [number]: any } = {}
local function setNodes(steps: any, at: number)
for i, n in pairs(nodes) do
if math.abs(i - at) > 3 or n.of ~= steps[i] then
n.box:Destroy()
nodes[i] = nil
end
end
for i = math.max(1, at - 3), math.min(#steps, at + 3) do
local s, n, d = steps[i], nodes[i], i - at
local to = UDim2.fromOffset((d + 2) * COL, 0)
if not n then
local box = frame(faces.route, nil, 0, 0, COL, VIEW_H, 6)
box.Position = to
local pic = frame(box, nil, 0, 0, 34, 34, 7)
pic.AnchorPoint = Vector2.new(0.5, 0.5)
pic.Position = UDim2.new(0.5, 0, 0, 37)
local ring = frame(box, P.panel, 0, 0, 18, 18, 6)
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.Position = UDim2.new(0.5, 0, 0, 72)
corner(ring, -1)
local dot = frame(ring, P.off, 3, 3, 12, 12, 7)
corner(dot, -1)
local name = text(box, 12, P.dim, M, 5, 84, COL - 10, 34, 7, "Center")
name.TextWrapped = true
name.TextYAlignment = Enum.TextYAlignment.Top
new("UIStroke", { Parent = name, Color = P.panel, Thickness = 2 })
n = { of = s, box = box, pic = pic, dot = dot, name = name }
nodes[i] = n
else
TweenService:Create(n.box, GLIDE, { Position = to }):Play()
end
local hidden = s.Hidden and d > 0
local item = if hidden then { Icon = "circle-question-mark" } else s
local img = art(n.pic, item, if d == 0 then P.on elseif d < 0 then P.dim else P.dim:Lerp(P.panel, 0.4), 7)
if item.Image then
img.ImageColor3 = if d > 0 then SHADOW else T.white
end
local size = if d ~= 0 then 34 elseif item.Image then 62 else 50
TweenService:Create(n.pic, MOTION.spring, { Size = UDim2.fromOffset(size, size), Position = UDim2.new(0.5, 0, 0, if d == 0 then 33 else 40) }):Play()
n.dot.BackgroundColor3 = if d == 0 then P.ink elseif d < 0 then P.b else P.off
n.name.Text = if hidden then s.HiddenName or "Not known yet" else tostring(s.Name or "")
n.name.TextColor3 = if d == 0 then P.ink elseif d < 0 then P.dim else P.dim:Lerp(P.panel, 0.25)
n.name.FontFace = P.font(if d == 0 then B else M)
end
end
local vs = faces.versus
stripe(vs, UDim.new(0.5, 0), 102, 0, 4)
stripe(vs, UDim.new(0.5, -73), 5, 0.3, 4)
stripe(vs, UDim.new(0.5, 73), 5, 0.3, 4)
local vsCount = text(vs, 27, P.on, B, 265, 36, 150, 32, 6, "Center")
local vsUnder = text(vs, 13, P.on, M, 265, 68, 150, 18, 6, "Center")
local SIDE = 226
local function side(right: boolean)
local x = if right then CARD_W - 14 - SIDE else 14
local face = frame(vs, P.off, if right then CARD_W - 60 else 14, 25, 46, 46, 5)
corner(face, math.floor(P.corner * 0.7))
local pic = frame(face, nil, 4, 4, 38, 38, 6)
local align = if right then "Right" else "Left"
local nx = if right then x else x + 56
return pic, text(vs, 16, P.ink, B, nx, 28, SIDE - 56, 21, 6, align), text(vs, 13, P.dim, M, nx, 49, SIDE - 56, 18, 6, align), x
end
local youPic, youName, youSub, youX = side(false)
local foePic, foeName, foeSub, foeX = side(true)
local setHealth = meter(vs, youX, 82, SIDE - 24, 8, GREEN)
local setEnergy, energyTrack = meter(vs, youX, 95, SIDE - 24, 5, BLUE)
local setFoe = meter(vs, foeX + 24, 82, SIDE - 24, 8, RED, true)
local nv = faces.number
stripe(nv, UDim.new(1, -84), 84, 0.15, 4)
stripe(nv, UDim.new(1, -23), 12, 0.4, 4)
local row = frame(nv, nil, 15, 0, CARD_W - 130, VIEW_H, 5)
new("UIListLayout", { Parent = row, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 18), SortOrder = Enum.SortOrder.LayoutOrder })
local big = text(row, 84, T.white, Enum.FontWeight.Heavy, 0, 0, 0, 92, 6)
big.AutomaticSize = Enum.AutomaticSize.X
big.RichText = true
big.TextTruncate = Enum.TextTruncate.None
big:SetAttribute("KeepColour", true)
local bigFill = new("UIGradient", { Parent = big, Rotation = LEAN })
local col = frame(row, nil, 0, 0, 290, 76, 6)
col.LayoutOrder = 2
local nTitle = text(col, 18, P.ink, B, 0, 6, 290, 24, 6)
local nSub = text(col, 13, P.ink, M, 0, 32, 290, 18, 6)
local setNumber = meter(col, 0, 60, 270, 8)
local nPic = frame(nv, nil, CARD_W - 115, 33, 62, 62, 7)
local function setBig(rich: string, f: number)
local size = math.floor(84 * math.min(1, 5 / math.max(1, #(rich:gsub("<[^>]*>", "")))))
big.TextSize = size
big.Text = rich:gsub("<small>", ('<font size="%d">'):format(math.floor(size * 0.45))):gsub("</small>", "</font>")
local a, b = if P.own then P.a else T.a1, if P.own then P.b else T.a2
local p, k = math.clamp(f, 0.004, 0.994), ColorSequenceKeypoint.new
local rest = if P.own then P.off else T.faint
bigFill.Color = if f >= 0.995 then ColorSequence.new(a, b) else ColorSequence.new({ k(0, a), k(p, b), k(p + 0.002, rest), k(1, rest) })
end
local wipe = stripe(view, UDim.new(0.5, -900), 700, 0, 12, 430)
wipe.Name = "Wipe"
local wipeTurn = 0
local function show(name: string)
if name == card.face then
return
end
local first = card.face == ""
card.face, card.faceAt = name, os.clock()
local function swap()
for k, f in pairs(faces) do
f.Visible = k == card.face
end
end
if first or card.small or not panel.Visible then
return swap()
end
wipeTurn += 1
local mine = wipeTurn
wipe.Position = UDim2.new(0.5, -860, 0.5, 0)
local inn = TweenService:Create(wipe, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(0.5, 0.5) })
inn.Completed:Once(function()
if mine ~= wipeTurn or not panel.Parent then
return
end
swap()
TweenService:Create(wipe, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.03), { Position = UDim2.new(0.5, 860, 0.5, 0) }):Play()
end)
inn:Play()
end
local foot = frame(full, P.soft, 0, CARD_H - FOOT_H, CARD_W, FOOT_H, 3)
corner(foot, P.corner)
frame(foot, P.soft, 0, 0, CARD_W, P.corner, 3)
local footPic = frame(foot, nil, 13, 11, 18, 18, 5)
local footText = text(foot, 13, P.ink, M, 39, 0, 340, FOOT_H, 5)
local footRight = frame(foot, nil, CARD_W - 12 - 58 - 14 - 250, 0, 250, FOOT_H, 5)
new("UIListLayout", { Parent = footRight, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
local function stat(order: number): TextLabel
local l = text(footRight, 13, P.dim, M, 0, 0, 0, FOOT_H, 5)
l.AutomaticSize = Enum.AutomaticSize.X
l.RichText = true
l.LayoutOrder = order
return l
end
local hourText, timeText = stat(1), stat(2)
timeText.FontFace = P.font(B)
timeText.TextColor3 = P.ink
local stop = frame(foot, P.off, CARD_W - 12 - 58, 7, 58, 26, 6)
stop.Name = "Stop"
corner(stop, math.floor(P.corner * 0.7))
text(stop, 13, P.ink, B, 0, 0, 58, 26, 7, "Center").Text = "Stop"
local small = frame(panel, nil, 0, 0, 200, SMALL_H, 2)
small.Name = "Small"
small.AutomaticSize = Enum.AutomaticSize.X
new("UIListLayout", { Parent = small, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder })
new("UIPadding", { Parent = small, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 14) })
small.Size = UDim2.fromOffset(0, SMALL_H)
local smallPic = frame(small, nil, 0, 0, 26, 26, 3)
local smallName = text(small, 15, P.ink, B, 0, 0, 0, SMALL_H, 3)
smallName.AutomaticSize = Enum.AutomaticSize.X
smallName.LayoutOrder = 2
local smallPct = text(small, 14, P.dim, M, 0, 0, 0, SMALL_H, 3)
smallPct.AutomaticSize = Enum.AutomaticSize.X
smallPct.LayoutOrder = 3
local off = new("Frame", { Parent = screen, Name = "KaitunScreen", Visible = false, BackgroundColor3 = P.panel, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0, ClipsDescendants = true })
local offPic, offWhere, offName, offText, offScale
do
for _, s in ipairs({ { 0.715, 0.11, 0.12 }, { 0.825, 0.034, 0.3 }, { 0.868, 0.012, 0.4 } }) do
local bar = stripe(off, UDim.new(s[1], 0), 0, 0, 1)
bar.Position = UDim2.fromScale(s[1], 0.2)
bar.Size = UDim2.fromScale(s[2], 1.1)
local g = bar:FindFirstChildOfClass("UIGradient")
g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, s[3]), NumberSequenceKeypoint.new(0.55, s[3]), NumberSequenceKeypoint.new(0.95, 1), NumberSequenceKeypoint.new(1, 1) })
end
offPic = frame(off, nil, 0, 0, 0, 0, 3)
offPic.AnchorPoint = Vector2.new(0.5, 0.5)
offPic.Position = UDim2.fromScale(0.74, 0.32)
offPic.Size = UDim2.fromScale(0.4, 0.4)
offPic.SizeConstraint = Enum.SizeConstraint.RelativeYY
local words = frame(off, nil, 0, 0, 640, 240, 3)
words.Position = UDim2.fromScale(0.05, 0.1)
offScale = new("UIScale", { Parent = words })
offWhere = text(words, 16, P.dim, M, 0, 0, 640, 22, 3)
offName = text(words, 48, P.ink, Enum.FontWeight.Heavy, 0, 28, 640, 0, 3)
offName.TextWrapped = true
offName.TextTruncate = Enum.TextTruncate.None
offName.AutomaticSize = Enum.AutomaticSize.Y
offText = text(words, 17, P.ink, M, 0, 0, 640, 24, 3)
offName:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
offText.Position = UDim2.fromOffset(0, 36 + offName.AbsoluteSize.Y / offScale.Scale)
end)
end
local function place()
local s = screen.AbsoluteSize
scale.Scale = math.min(rootScale.Scale, math.max(0.3, (s.X - 16) / CARD_W))
offScale.Scale = scale.Scale * math.clamp(s.Y / 800, 0.6, 1.6)
local w = if card.small then small.AbsoluteSize.X / scale.Scale else CARD_W
local h = if card.small then SMALL_H else CARD_H
panel.Size = UDim2.fromOffset(w, h)
if not HUD.placed then
local spot = Vector2.new(math.floor((s.X - w * scale.Scale) / 2), math.floor(s.Y - h * scale.Scale - 14))
SPOT.want[panel] = spot
panel.Position = UDim2.fromOffset(spot.X, spot.Y)
end
keepOnScreen()
end
card.place = place
small:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if card.small then
place()
end
end)
function card.setSmall(on: boolean)
card.small = on
HUD.small = on
full.Visible = not on
small.Visible = on
card.stopHit.Visible = not on
place()
end
local stopHit = hit(panel, 15, "StopHit")
local grab = hit(panel, 14, "Drag")
local before = panel.Position
grab.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
before = panel.Position
end
end)
makeDraggable(grab, panel, function()
local d = panel.Position - before
if math.abs(d.X.Offset) + math.abs(d.Y.Offset) < 6 then
panel.Position = before
card.setSmall(not card.small)
else
HUD.placed = true
end
if HUD.changed then
HUD.changed()
end
end)
card.stopHit = stopHit
stopHit.Position = UDim2.fromOffset(CARD_W - 12 - 58, CARD_H - FOOT_H + 7)
stopHit.Size = UDim2.fromOffset(58, 26)
stopHit.MouseEnter:Connect(function()
TweenService:Create(stop, QUICK, { BackgroundColor3 = RED }):Play()
end)
stopHit.MouseLeave:Connect(function()
TweenService:Create(stop, QUICK, { BackgroundColor3 = P.off }):Play()
end)
stopHit.Activated:Connect(function()
if spec.Stop then
spec.Stop()
end
end)
local me = Players.LocalPlayer
local lastFight: any, lastNumber: any = nil, nil
function card.refresh()
local st = spec.Get()
if type(st) ~= "table" or type(st.Steps) ~= "table" or #st.Steps == 0 then
return
end
if not P.own then
P.on = T.onAccent
end
local steps = st.Steps
local at = math.clamp(math.floor(tonumber(st.Step) or 1), 1, #steps)
local s, now = steps[at], os.clock()
if at ~= card.step or s ~= card.of or #steps ~= card.count then
card.step, card.of, card.count, card.stepAt = at, s, #steps, now
setNodes(steps, at)
end
local want, f, rich = HUD.read(st)
local name, doing = tostring(s.Name or ""), tostring(st.Text or "")
local lead = now - card.stepAt < HOLD
if lead then
show("route")
elseif now - card.faceAt >= HOLD then
show(want)
end
setPath(#steps, at - 1 + f)
TweenService:Create(lineFill, LINEAR, { Size = UDim2.new(0.3 + 0.2 * f, 0, 1, 0) }):Play()
local nextUp = steps[at + 1]
local after = if not nextUp then nil elseif nextUp.Hidden then nextUp.HiddenName or "not known yet" else nextUp.Name
footText.Text = if lead and want ~= "route" then "Next up: " .. name
elseif want == "number" and after then "Then: " .. after
elseif want == "versus" and doing == "" then "Fighting " .. tostring(st.Fight.Name)
elseif doing ~= "" then doing
else name
art(footPic, { Icon = s.Icon or (if want == "versus" then "swords" else "target") }, if P.own then P.a else accentInk(), 5)
local hour = tostring(st.Hour or "")
hourText.Visible = hour ~= ""
hourText.Text = ('<font color="#%s"><b>%s</b></font> an hour'):format(P.ink:ToHex(), hour)
timeText.Text = if st.Time then clock(st.Time) else ""
local togo = tostring(st.Left or (if st.Count then ("%d %s to go"):format(math.max(0, st.Count[2] - st.Count[1]), st.Count[3] or "") else doing))
card.now = { goal = tostring(spec.Goal or ""), name = name, step = at, steps = #steps, doing = doing, rich = rich, f = f, left = togo, hour = hour, time = timeText.Text }
if want == "versus" then
lastFight = st.Fight
elseif want == "number" then
lastNumber = { rich, f, togo }
end
if lastFight then
local e, you = lastFight, st.You or {}
local over = want ~= "versus"
vsCount.Text = if e.Total then ("%d / %d"):format(e.Count or 1, e.Total) else "VS"
vsCount.TextColor3, vsUnder.TextColor3 = P.on, P.on
vsCount.TextSize = if e.Total then 27 else 46
vsCount.Position = UDim2.fromOffset(265, if e.Total then 36 else 48)
vsUnder.Text = if not e.Total then "" elseif e.Total == 1 then "enemy" else "enemies"
foeName.Text = tostring(e.Name or "")
foeSub.Text = if over then "Down" else tostring(e.Sub or ("%d / %d"):format(math.ceil(tonumber(e.Health) or 0), math.ceil(tonumber(e.MaxHealth) or 0)))
setFoe(if over then 0 else ratio(e.Health, e.MaxHealth))
art(foePic, { Image = e.Image, Icon = e.Icon or "skull" }, P.ink, 6)
youName.Text = tostring(you.Name or me.DisplayName)
youSub.Text = if you.MaxHealth then ("%d%% health"):format(math.ceil(ratio(you.Health, you.MaxHealth) * 100)) else ""
setHealth(ratio(you.Health, you.MaxHealth))
energyTrack.Visible = you.MaxEnergy ~= nil
setEnergy(ratio(you.Energy, you.MaxEnergy))
art(youPic, { Image = you.Image or ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(me.UserId) }, P.ink, 6)
end
if lastNumber then
setBig(lastNumber[1], lastNumber[2])
setNumber(lastNumber[2])
nTitle.Text, nSub.Text = name, lastNumber[3]
art(nPic, s, P.on, 7)
end
if card.small then
smallName.Text, smallPct.Text = name, math.floor(f * 100) .. "%"
art(smallPic, s, if P.own then P.a else accentInk(), 3)
end
if off.Visible then
offWhere.Text = ("%s, step %d of %d"):format(tostring(spec.Goal or ""), at, #steps)
offName.Text = name
offText.Text = if doing ~= "" then doing else tostring(st.Left or footText.Text)
offPic.Size = if s.Image then UDim2.fromScale(0.4, 0.4) else UDim2.fromScale(0.16, 0.16)
art(offPic, s, P.on, 3)
end
end
function card.destroy()
panel:Destroy()
off:Destroy()
end
local shown = false
function card.setShown(on: boolean)
local cover = on and spec.ScreenOff ~= nil and spec.ScreenOff() == true
if off.Visible ~= cover then
off.Visible = cover
end
if on == shown then
return
end
shown = on
if on then
card.face, card.step = "", 0
panel.Visible = true
place()
card.refresh()
MOTION.fade(panel, 1, 0, MOTION.enter)
else
MOTION.fade(panel, 0, 1, MOTION.exit, function()
if not shown then
panel.Visible = false
end
end)
end
end
table.insert(ON_SCREEN, panel)
card.setSmall(HUD.small)
local own = { full = full, small = small, smallPic = smallPic, stopHit = stopHit, font = P.font, now = function()
return card.now
end }
Hoisted.SKIN.attach("kaitun", panel, own)
Hoisted.SKIN.attach("cover", off, own)
return card
end
local function tick()
if not current then
return
end
local on = HUD.visible and current.spec.Running() == true
current.setShown(on)
if on then
current.refresh()
end
end
local said = false
local function safeTick()
local ok, err = pcall(tick)
if not ok and not said then
said = true
warn("Zentynal: kaitun card: " .. tostring(err))
end
end
local acc = 0
table.insert(APP.conns, RunService.Heartbeat:Connect(function(dt: number)
acc += dt
if acc >= 0.12 then
acc = 0
safeTick()
end
end))
local function replace()
if current then
current.place()
end
end
table.insert(APP.conns, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(replace))
table.insert(APP.conns, rootScale:GetPropertyChangedSignal("Scale"):Connect(replace))
function HUD.setVisible(on: boolean)
HUD.visible = on == true
safeTick()
end
function HUD.save(): any
if screen.Parent == nil then
return nil
end
local pos = current and HUD.placed and SPOT.want[current.panel] or HUD.at
if HUD.visible and not HUD.small and not pos then
return nil
end
return {
hidden = if not HUD.visible then true else nil,
small = if HUD.small then true else nil,
x = if pos then pos.X else nil,
y = if pos then pos.Y else nil,
}
end
local function moveTo(at: Vector2)
SPOT.want[current.panel] = at
current.panel.Position = UDim2.fromOffset(at.X, at.Y)
keepOnScreen()
end
function HUD.load(v: any)
HUD.small = v.small == true
if type(v.x) == "number" and type(v.y) == "number" and math.abs(v.x) <= 1e4 and math.abs(v.y) <= 1e4 then
HUD.placed = true
HUD.at = Vector2.new(math.floor(v.x), math.floor(v.y))
end
if current then
current.setSmall(HUD.small)
if HUD.at then
moveTo(HUD.at)
end
end
if v.hidden == true and HUD.requestVisible then
HUD.requestVisible(false)
end
end
function Library:Kaitun(spec: any)
assert(type(spec) == "table" and type(spec.Get) == "function" and type(spec.Running) == "function", "Kaitun needs Running and Get")
if current then
local i = table.find(ON_SCREEN, current.panel)
if i then
table.remove(ON_SCREEN, i)
end
current.destroy()
end
local mine = build(spec)
current = mine
if HUD.at then
moveTo(HUD.at)
end
local handle = {}
function handle:Refresh()
safeTick()
end
function handle:Destroy()
if current == mine then
current = nil
table.remove(ON_SCREEN, table.find(ON_SCREEN, mine.panel))
mine.destroy()
end
end
return handle
end
end
mountKaitun()
end
Hoisted.ROW_H = { toggle = 38, slider = 52, dropdown = 42, colour = 40, keybind = 40, button = 42, textbox = 42, label = 34 }
local SEARCH = {}
local SETTERS: { [string]: (any) -> boolean } = {}
local TIER: any = {
premium = false,
title = "Premium feature",
message = "Purchase Zentynal Premium in the Discord to use this feature. Invite copied to your clipboard.",
invite = "https://discord.gg/gyxMuJcUU6",
copyInvite = true,
duration = 5,
onLocked = nil,
rows = {},
}
function Hoisted.applyTier()
for _, apply in ipairs(TIER.rows) do
apply()
end
end
local function rowLife(c, row: Frame, entry, api, rs)
local me = { row = row, api = api }
c.items = c.items or {}
table.insert(c.items, me)
local function closePopups()
if ddCurrent and ddCurrent.box:IsDescendantOf(row) then
closeDropdown()
end
if pickOwner and pickOwner:IsDescendantOf(row) then
closePicker()
end
end
if rs then
rs.closePopups = closePopups
end
function api:SetVisible(on: boolean)
if api.Destroyed then
return
end
api.shown = on == true
row.Visible = api.shown and api.revealed ~= false
if entry then
entry.hidden = not row.Visible
end
if not row.Visible then
closePopups()
end
end
function api:Destroy()
if api.Destroyed then
return
end
api.Destroyed = true
closePopups()
if rs then
for i = #BINDS, 1, -1 do
if BINDS[i].rs == rs then
release(BINDS[i])
table.remove(BINDS, i)
end
end
if capture and capture.bind.rs == rs then
capture = nil
end
for _, undo in ipairs(rs.undo) do
undo()
end
end
KEYLIST.remove(api)
for _, el in pairs({ api, api.Bind, api.Transparency }) do
if el.Flag then
el.Destroyed = true
Library.Flags[el.Flag], SETTERS[el.Flag] = nil, nil
end
end
if entry then
table.remove(SEARCH, table.find(SEARCH, entry))
end
table.remove(c.items, table.find(c.items, me))
row:Destroy()
end
end
local noteBind: (GuiObject, GuiButton, TextLabel, () -> string) -> ()
do
local NOTE_W = 320
local NOTE_IN = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local NOTE_OUT = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local NOTE_LIFT = 5
local SHADOW_REST = 0.72
local descNote = new("Frame", {
Parent = root,
Name = "DescNote",
Visible = false,
BackgroundColor3 = T.card,
BorderSizePixel = 0,
Size = UDim2.fromOffset(NOTE_W, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ClipsDescendants = true,
ZIndex = 46,
})
corner(descNote, 10)
local noteStroke = stroke(descNote, T.line, 1, 0)
Hoisted.SKIN.attach("note", descNote)
local noteShadow = new("Frame", {
Parent = root,
Name = "DescNoteShadow",
Visible = false,
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = SHADOW_REST,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0, 0),
Size = UDim2.fromOffset(NOTE_W, 40),
ZIndex = 45,
})
corner(noteShadow, 10)
local noteEdge = new("Frame", {
Parent = descNote,
Name = "Edge",
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 0),
Size = UDim2.new(0, 2, 1, 0),
ZIndex = 47,
})
accentFill(noteEdge, 90)
local noteBody = new("Frame", {
Parent = descNote,
Name = "Body",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Position = UDim2.fromOffset(2, 0),
Size = UDim2.new(1, -2, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 47,
})
new("UIPadding", {
Parent = noteBody,
PaddingLeft = UDim.new(0, 12),
PaddingRight = UDim.new(0, 13),
PaddingTop = UDim.new(0, 9),
PaddingBottom = UDim.new(0, 11),
})
new("UIListLayout", {
Parent = noteBody,
FillDirection = Enum.FillDirection.Vertical,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 3),
})
local noteTitle = label(noteBody, "", FS.desc, T.ink, Enum.FontWeight.SemiBold, 47)
noteTitle.Name = "Title"
noteTitle.LayoutOrder = 1
noteTitle.Size = UDim2.new(1, 0, 0, 0)
noteTitle.AutomaticSize = Enum.AutomaticSize.Y
noteTitle.TextWrapped = true
noteTitle.TextTruncate = Enum.TextTruncate.None
noteTitle.TextYAlignment = Enum.TextYAlignment.Top
noteTitle.LineHeight = 1.15
local noteText = label(noteBody, "", FS.desc, T.dim, Enum.FontWeight.Regular, 47)
noteText.Name = "Text"
noteText.LayoutOrder = 2
noteText.Size = UDim2.new(1, 0, 0, 0)
noteText.AutomaticSize = Enum.AutomaticSize.Y
noteText.TextWrapped = true
noteText.TextTruncate = Enum.TextTruncate.None
noteText.TextYAlignment = Enum.TextYAlignment.Top
noteText.LineHeight = 1.15
local noteWant: GuiObject? = nil
local noteToken: any = nil
local noteRow: GuiObject? = nil
local noteMuted: GuiObject? = nil
local noteClosedRow: GuiObject? = nil
local noteClosedAt: number? = nil
local noteSettle: any = nil
local noteAlpha = 1
local noteLift = 0
local noteLiftSign = -1
local noteAnim: RBXScriptConnection? = nil
local notePosX, notePosY, noteW, noteH = 0, 0, NOTE_W, 0
local function setNoteAlpha(a: number)
a = math.clamp(a, 0, 1)
descNote.BackgroundTransparency = a
noteStroke.Transparency = a
noteEdge.BackgroundTransparency = a
noteTitle.TextTransparency = a
noteText.TextTransparency = a
noteShadow.BackgroundTransparency = SHADOW_REST + (1 - SHADOW_REST) * a
end
local function applyNotePos()
local y = notePosY + noteLiftSign * noteLift
descNote.Position = UDim2.fromOffset(notePosX, y)
noteShadow.Position = UDim2.fromOffset(notePosX, y + 4)
noteShadow.Size = UDim2.fromOffset(noteW, noteH)
end
local function stopNoteAnim()
if noteAnim then
noteAnim:Disconnect()
noteAnim = nil
end
end
local function runNoteAnim(close: boolean)
stopNoteAnim()
local fromA, fromL = noteAlpha, noteLift
local toA, toL = if close then 1 else 0, if close then 3 else 0
local info = if close then NOTE_OUT else NOTE_IN
local t0 = os.clock()
noteAnim = RunService.Heartbeat:Connect(function()
if not descNote.Parent then
stopNoteAnim()
return
end
local p = math.clamp((os.clock() - t0) / info.Time, 0, 1)
local e = TweenService:GetValue(p, info.EasingStyle, info.EasingDirection)
noteAlpha = fromA + (toA - fromA) * e
noteLift = fromL + (toL - fromL) * e
setNoteAlpha(noteAlpha)
applyNotePos()
if p >= 1 then
stopNoteAnim()
if close and noteRow == nil then
descNote.Visible = false
noteShadow.Visible = false
noteAlpha, noteLift = 1, 0
end
end
end)
end
local function hideDescNote()
if noteSettle then
noteSettle:Disconnect()
noteSettle = nil
end
if noteRow == nil then
return
end
noteRow = nil
runNoteAnim(true)
end
local function placeDescNote(row: GuiObject)
local k = rootScale.Scale
if k <= 0 then
return
end
local rp, rsz = row.AbsolutePosition, row.AbsoluteSize
local rr, rws = root.AbsolutePosition, root.AbsoluteSize / k
local x, y = (rp.X - rr.X) / k, (rp.Y - rr.Y) / k
local rh = rsz.Y / k
local tw = math.min(NOTE_W, math.max(120, rws.X - 16))
local nx = math.clamp(x + 14, 8, math.max(8, rws.X - tw - 8))
local below = y + rh + 6
notePosX, notePosY, noteW, noteH = nx, below, tw, 0
noteLiftSign = -1
descNote.Size = UDim2.fromOffset(tw, 0)
applyNotePos()
if noteSettle then
noteSettle:Disconnect()
noteSettle = nil
end
local last, stable, frames = -1, 0, 0
noteSettle = RunService.Heartbeat:Connect(function()
frames += 1
if noteRow ~= row or not descNote.Visible or frames > 40 then
noteSettle:Disconnect()
noteSettle = nil
return
end
local ok, oh = pcall(function()
return descNote.AbsoluteSize.Y / math.max(0.01, rootScale.Scale)
end)
if not ok or type(oh) ~= "number" or oh <= 0 then
return
end
if math.abs(oh - last) < 0.25 then
stable += 1
if stable >= 2 then
noteSettle:Disconnect()
noteSettle = nil
end
return
end
stable = 0
last = oh
local top, sign = below, -1
if below + oh > rws.Y - 8 then
local above = y - 6 - oh
if above >= 8 then
top, sign = above, 1
end
end
notePosX, notePosY, noteW, noteH = nx, top, tw, oh
noteLiftSign = sign
applyNotePos()
end)
end
local function showDescNote(row: GuiObject, titleLbl: TextLabel, getDesc: () -> string)
if not (root.Visible and screen.Enabled) or not row.Parent then
return
end
local text = getDesc()
if row.AbsoluteSize.X <= 0 or row.AbsoluteSize.Y <= 0 or text == "" then
return
end
if noteRow == nil and noteAnim == nil then
noteAlpha = 1
noteLift = NOTE_LIFT
end
noteRow = row
noteTitle.Text = if titleLbl then titleLbl.Text else ""
noteText.Text = text
placeDescNote(row)
setNoteAlpha(noteAlpha)
descNote.Visible = true
noteShadow.Visible = true
applyNotePos()
runNoteAnim(false)
end
table.insert(
APP.conns,
UserInputService.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
local cur = noteRow or noteWant
if cur then
noteMuted = cur
if noteRow then
noteClosedRow, noteClosedAt = cur, os.clock()
hideDescNote()
end
end
end
end)
)
table.insert(
APP.conns,
root:GetPropertyChangedSignal("Visible"):Connect(function()
if not root.Visible then
hideDescNote()
end
end)
)
noteBind = function(row: GuiObject, hitRow: GuiButton, titleLbl: TextLabel, getDesc: () -> string)
hitRow.MouseEnter:Connect(function()
noteWant = row
local token = {}
noteToken = token
task.delay(0.32, function()
if noteToken ~= token or noteWant ~= row or noteMuted == row then
return
end
if not row.Parent then
return
end
showDescNote(row, titleLbl, getDesc)
end)
end)
hitRow.MouseLeave:Connect(function()
if noteWant == row then
noteWant = nil
end
noteMuted = nil
if noteRow == row then
hideDescNote()
end
end)
if APP.mobile then
hitRow.Activated:Connect(function()
if noteClosedRow == row and noteClosedAt and os.clock() - noteClosedAt < 0.4 then
noteClosedRow, noteClosedAt = nil, nil
return
end
noteClosedRow, noteClosedAt = nil, nil
if noteRow == row then
hideDescNote()
return
end
noteWant = nil
noteMuted = nil
showDescNote(row, titleLbl, getDesc)
end)
end
row.Destroying:Connect(function()
if noteRow == row or noteWant == row then
noteWant = nil
hideDescNote()
end
end)
end
end
local function rowBase(c, o, kind: string, api)
local name, desc = o.Name, o.Desc
local h = Hoisted.ROW_H[kind]
c.rows += 1
local row = new("Frame", {
Parent = c.body,
Name = "Row_" .. name,
LayoutOrder = c.rows,
BackgroundColor3 = T.hover,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, h),
ZIndex = 6,
})
local title = label(row, name, FS.row, T.ink, Enum.FontWeight.Medium, 7)
title.Position = UDim2.fromOffset(14, if kind == "slider" then 8 else math.floor((h - 17) / 2))
local marker = new("Frame", {
Parent = row,
Name = "Modified",
Visible = false,
BorderSizePixel = 0,
Size = UDim2.fromOffset(2, h - 22),
Position = UDim2.fromOffset(0, 11),
ZIndex = 8,
})
accentFill(marker, 90)
corner(marker, 1)
local hitRow = hit(row, 6)
hoverTint(row, hitRow, 1)
local descNow = desc or ""
if desc ~= nil then
noteBind(row, hitRow, title, function(): string
return descNow
end)
end
local entry = c.search and {
name = name,
lname = string.lower(name),
ldesc = string.lower(desc or ""),
row = row,
card = c.search,
order = #SEARCH + 1,
}
if entry then
table.insert(SEARCH, entry)
entry.api = api
end
function api:SetTitle(s: string)
title.Text = s
if entry then
entry.name, entry.lname = s, string.lower(s)
end
end
function api:SetDesc(s: string)
assert(desc ~= nil, "Zentynal: SetDesc needs a row made with a Desc")
descNow = s
if entry then
entry.ldesc = string.lower(s)
end
end
local rs = { disabled = false, locked = false, premium = false, undo = {} }
local veil: TextButton? = nil
api.Disabled = false
function api:SetDisabled(on: boolean)
if api.Destroyed then
return
end
on = on == true
if on and not veil then
veil = new("TextButton", {
Parent = row,
Name = "Disabled",
Text = "",
AutoButtonColor = false,
BackgroundColor3 = T.card,
BackgroundTransparency = 0.45,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 1),
Size = UDim2.new(1, 0, 1, -1),
ZIndex = 20,
})
corner(veil :: TextButton, R)
end
if veil then
veil.Visible = on and not rs.locked
end
rs.disabled = on
api.Disabled = on
if api.retally then
api.retally()
end
if on then
for _, b in ipairs(BINDS) do
if b.rs == rs then
release(b)
end
end
end
end
if o.Requires ~= nil then
local src, want = o.Requires, nil
if type(src) == "table" and src.Flag == nil then
src, want = src[1], src[2]
end
assert(
type(src) == "table" and type(src.OnChanged) == "function",
"Zentynal: Requires takes an element, or { element, value }"
)
local child = src.card == c and src.row ~= nil
local token, first = 0, true
if child then
new("UIPadding", { Parent = row, PaddingLeft = UDim.new(0, 14) })
local twig = new("Frame", { Parent = row, Name = "Twig", BorderSizePixel = 0, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(0, 2, 1, -8), ZIndex = 7 })
corner(twig, 1)
accentFill(twig, 90).Transparency = NumberSequence.new(0.55, 0.8)
marker.Position, marker.Size = twig.Position, twig.Size
end
local function slide(open: boolean)
if api.revealed == open then
return
end
token += 1
local mine = token
api.revealed = open
for _, look in ipairs(api.kids or {}) do
look()
end
local size = UDim2.new(1, 0, 0, if open then h else 0)
if first then
row.Size, row.Visible = size, open
return
end
row.ClipsDescendants = true
row.Visible = api.shown ~= false
local tw = TweenService:Create(row, MOTION.enter, { Size = size })
tw.Completed:Once(function()
if token == mine then
row.ClipsDescendants = false
row.Visible = open and api.shown ~= false
end
end)
tw:Play()
end
local function check(v: any)
local met = if want == nil
then v ~= false and v ~= "" and not (type(v) == "table" and #v == 0)
elseif type(v) == "table" then table.find(v, want) ~= nil
else v == want
api:SetDisabled(not met)
if child then
slide(met and src.revealed ~= false)
end
first = false
end
if child then
api.host = src
src.kids = src.kids or {}
table.insert(src.kids, function()
check(src:Get())
end)
end
src:OnChanged(check)
table.insert(rs.undo, function()
local i = table.find(src.listeners, check)
if i then
table.remove(src.listeners, i)
end
end)
check(src:Get())
elseif o.Disabled then
api:SetDisabled(true)
end
local lockVeil: TextButton? = nil
local lockGlyph: ImageLabel? = nil
local lockCtl: GuiObject? = nil
local lockRight, lockY = 18, math.floor(h / 2)
local function placeLock()
if not lockGlyph then
return
end
local ctl, scale = lockCtl, rootScale.Scale
if ctl and ctl.Parent and scale > 0 and ctl.AbsoluteSize.X > 0 and row.AbsoluteSize.X > 0 then
local right = (row.AbsolutePosition.X + row.AbsoluteSize.X - ctl.AbsolutePosition.X) / scale
local cy = (ctl.AbsolutePosition.Y + ctl.AbsoluteSize.Y / 2 - row.AbsolutePosition.Y) / scale
lockGlyph.Position = UDim2.new(1, -math.floor(right + 7 + 0.5), 0, math.floor(cy + 0.5))
else
lockGlyph.Position = UDim2.new(1, -lockRight, 0, lockY)
end
end
function rs.anchorLock(ctl: GuiObject, fallbackRight: number, fallbackY: number?)
lockCtl, lockRight = ctl, fallbackRight
lockY = fallbackY or math.floor(h / 2)
ctl:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeLock)
placeLock()
end
local lockHooks: { (boolean) -> () } = {}
function rs.onLock(fn: (boolean) -> ())
table.insert(lockHooks, fn)
fn(rs.locked == true)
end
local function lockClick()
local t = TIER
if t.onLocked then
local ok, err = pcall(t.onLocked, api)
if not ok then
warn(("Zentynal: OnLocked: %s"):format(tostring(err)))
end
return
end
local copied, invite = false, t.invite
if t.copyInvite and invite ~= "" then
copied = pcall(function()
setclipboard(invite)
end)
end
local name = title.Text
local function fill(str: string): string
return (string.gsub(str, "{name}", function()
return name
end))
end
local text = fill(t.message)
if t.copyInvite and not copied and invite ~= "" then
text ..= "\n" .. invite
end
Library:Notify({ Title = fill(t.title), Text = text, Icon = "lock", Duration = t.duration })
end
local function ensureLockUI()
if lockVeil then
return
end
local v = new("TextButton", {
Parent = row,
Name = "Locked",
Text = "",
AutoButtonColor = false,
BackgroundColor3 = T.card,
BackgroundTransparency = 0.45,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 1),
Size = UDim2.new(1, 0, 1, -1),
ZIndex = 20,
})
corner(v, R)
lockVeil = v
local g = Icons.draw(row, "lock", T.dim, nil, 0, 0, 21, 14)
g.Name = "LockIcon"
g.AnchorPoint = Vector2.new(1, 0.5)
lockGlyph = g
placeLock()
v.MouseEnter:Connect(function()
TweenService:Create(v, QUICK, { BackgroundTransparency = 0.6 }):Play()
Icons.recolour(g, accentInk())
end)
v.MouseLeave:Connect(function()
TweenService:Create(v, QUICK, { BackgroundTransparency = 0.45 }):Play()
Icons.recolour(g, T.dim)
end)
v.Activated:Connect(function()
if rs.locked and not api.Destroyed then
lockClick()
end
end)
end
local function applyLock()
local locked = rs.premium == true and not TIER.premium
local was = rs.locked
rs.locked = locked
api.Locked = locked
for _, fn in ipairs(lockHooks) do
fn(locked)
end
if locked then
ensureLockUI()
end
if lockVeil then
lockVeil.Visible = locked
if not locked then
lockVeil.BackgroundTransparency = 0.45
end
end
if lockGlyph then
lockGlyph.Visible = locked
if not locked then
Icons.recolour(lockGlyph, T.dim)
end
end
if veil then
veil.Visible = rs.disabled and not locked
end
if locked and not was then
for _, b in ipairs(BINDS) do
if b.rs == rs then
release(b)
end
end
if capture and capture.bind.rs == rs then
capture.finish(capture.bind.key)
end
if rs.closePopups then
rs.closePopups()
end
end
end
api.Locked = false
local lockListed = false
function api:SetLocked(on: boolean)
if api.Destroyed then
return
end
rs.premium = on == true
if rs.premium and not lockListed then
lockListed = true
table.insert(TIER.rows, applyLock)
table.insert(rs.undo, function()
local i = table.find(TIER.rows, applyLock)
if i then
table.remove(TIER.rows, i)
end
end)
end
applyLock()
end
if o.Locked then
api:SetLocked(true)
end
rowLife(c, row, entry, api, rs)
api.card, api.row = c, row
return row, title, marker, rs
end
local function reserve(title: TextLabel, px: number)
title.Size = UDim2.new(1, -px, 0, 17)
end
function Hoisted.boxHue(k: number): Color3
local n = (k - 1) % 3
if n < 2 then
return if n == 0 then T.a1 else T.a2
end
local h, s, v = Color3.toHSV(T.a2)
return Color3.fromHSV((h + 0.13) % 1, s * 0.85, math.max(v, 0.9))
end
function Hoisted.buildCard(parent: GuiObject, name: string, icon: string?, order: number)
local card = GLASS.add(new("Frame", {
Parent = parent,
Name = "Card_" .. name,
LayoutOrder = order,
BackgroundColor3 = T.card,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 5,
}))
corner(card, R)
card.BackgroundColor3 = T.white
local sheen = new("UIGradient", { Parent = card, Rotation = 90 })
local edge = new("UIGradient", { Parent = stroke(card, T.white, 1, 0), Rotation = 90 })
onAccent(function()
local hue = Hoisted.boxHue(order)
sheen.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, T.card:Lerp(hue, 0.13)),
ColorSequenceKeypoint.new(0.55, T.card:Lerp(hue, 0.03)),
ColorSequenceKeypoint.new(1, T.card),
})
edge.Color = ColorSequence.new(T.line:Lerp(hue, 0.42), T.line)
end)
Hoisted.SKIN.attach("card", card)
new("UIListLayout", { Parent = card, SortOrder = Enum.SortOrder.LayoutOrder })
local band = new("Frame", {
Parent = card,
LayoutOrder = 1,
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 46),
ZIndex = 5,
})
corner(band, R)
new("UIGradient", {
Parent = band,
Rotation = 0,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, T.bandHi),
ColorSequenceKeypoint.new(0.55, T.band),
ColorSequenceKeypoint.new(1.00, T.bandLo),
}),
})
local foot = new("Frame", {
Parent = band,
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, R),
Position = UDim2.new(0, 0, 1, -R),
ZIndex = 5,
})
new("UIGradient", {
Parent = foot,
Rotation = 0,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, T.bandHi),
ColorSequenceKeypoint.new(0.55, T.band),
ColorSequenceKeypoint.new(1.00, T.bandLo),
}),
})
local rule = new("Frame", {
Parent = band,
Name = "HeaderRule",
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, -1),
ZIndex = 7,
})
local ruleInk = new("UIGradient", { Parent = rule })
local clip = new("Frame", { Parent = band, Name = "Art", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = 6 })
local wash = new("Frame", { Parent = clip, BackgroundColor3 = T.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1 })
corner(wash, R)
new("UIGradient", { Parent = wash, Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.72),
NumberSequenceKeypoint.new(0.6, 0.93),
NumberSequenceKeypoint.new(1, 0.86),
}) })
local slashes = {}
for i, s in ipairs({ { -122, 26, 0.86 }, { -98, 9, 0.8 }, { -86, 3, 0.7 } }) do
slashes[i] = new("Frame", { Parent = clip, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, s[1], 0.5, 0), Size = UDim2.fromOffset(s[2], 110), Rotation = 24, BackgroundTransparency = s[3], ZIndex = 2 })
end
local ghost = if icon then Icons.draw(clip, icon, T.a1, nil, 0, 0, 3, 74) else nil
if ghost then
ghost.Name = "Ghost"
ghost.AnchorPoint = Vector2.new(0.5, 0.5)
ghost.Position = UDim2.new(1, -72, 0.5, 8)
ghost.Rotation = -12
ghost.ImageTransparency = 0.78
end
local tile = if icon then new("Frame", { Parent = band, Name = "Tile", BackgroundColor3 = T.white, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(28, 28), ZIndex = 7 }) else nil
local tileInk = tile and new("UIGradient", { Parent = tile, Rotation = 60 })
local tileGlow = tile and new("UIShadow", { Parent = tile, BlurRadius = UDim.new(0, 14), Transparency = 0.45 })
if tile then
corner(tile, 7)
end
onAccent(function()
local hue = Hoisted.boxHue(order)
wash.BackgroundColor3 = hue
ruleInk.Color = ColorSequence.new(hue, T.line)
for _, s in ipairs(slashes) do
s.BackgroundColor3 = hue
end
if ghost then
ghost.ImageColor3 = hue
end
if tile then
tileInk.Color = ColorSequence.new(hue:Lerp(T.white, 0.12), hue:Lerp(Color3.new(), 0.22))
tileGlow.Color = hue
end
end)
local textX = 15
local bandIcon = nil
if icon then
bandIcon = Icons.draw(band, icon, T.white, T.band, 15, 14, 8, 18)
onAccent(function()
Icons.recolour(bandIcon, T.onAccent)
end)
textX = 48
end
local title = label(band, name, FS.card, T.ink, Enum.FontWeight.SemiBold, 7)
title.Position = UDim2.fromOffset(textX, 0)
title.Size = UDim2.new(1, -(textX + 38), 1, 0)
local chev = Icons.draw(band, "chevron", T.dim, T.band, 0, 0, 7, IC.chev)
chev.Position = UDim2.new(1, -33, 0, 15)
Hoisted.SKIN.attach("band", band, { icon = bandIcon, title = title, baseX = textX })
local body = new("Frame", {
Parent = card,
LayoutOrder = 2,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 5,
})
new("UIListLayout", { Parent = body, SortOrder = Enum.SortOrder.LayoutOrder })
new("UIPadding", { Parent = body, PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 7) })
local open = true
local fullH = 0
local token = 0
local function setOpen(v: boolean, instant: boolean?)
open = v
token += 1
local mine = token
TweenService:Create(chev, MOTION.enter, { Rotation = v and 0 or 180 }):Play()
local bandH = band.Size.Y.Offset
local k = band.AbsoluteSize.Y / bandH
if instant or k <= 0 then
body.Visible = v
card.AutomaticSize = Enum.AutomaticSize.Y
card.Size = UDim2.new(1, 0, 0, 0)
card.ClipsDescendants = false
return
end
local now = card.AbsoluteSize.Y / k
if not v and card.AutomaticSize == Enum.AutomaticSize.Y then
fullH = math.floor(now - bandH + 0.5)
end
card.AutomaticSize = Enum.AutomaticSize.None
card.ClipsDescendants = true
card.Size = UDim2.new(1, 0, 0, math.floor(now + 0.5))
if v then
body.Visible = true
MOTION.fade(body, 1, 0, TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.07))
else
MOTION.fade(body, 0, 1, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), function()
if not open then
body.Visible = false
end
end)
end
local tw = TweenService:Create(card, MOTION.enter, { Size = UDim2.new(1, 0, 0, bandH + (if v then fullH else 0)) })
tw.Completed:Once(function()
if token == mine then
card.AutomaticSize = Enum.AutomaticSize.Y
card.Size = UDim2.new(1, 0, 0, 0)
card.ClipsDescendants = false
end
end)
tw:Play()
end
hit(band, 8).MouseButton1Click:Connect(function()
setOpen(not open)
end)
return card, body, function()
if not open then
setOpen(true, true)
end
end
end
function Hoisted.makePill(parent: GuiObject, text: string, order: number, z: number)
local frame = new("Frame", {
Parent = parent,
Name = "Tab_" .. text,
LayoutOrder = order,
BackgroundColor3 = T.ctrl,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.fromOffset(10, 22),
AutomaticSize = Enum.AutomaticSize.X,
ZIndex = z,
})
corner(frame, 6)
local grad = accentFill(frame, 0)
grad.Enabled = false
frame.BackgroundColor3 = T.ctrl
local t = new("TextLabel", {
Parent = frame,
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromScale(0, 1),
FontFace = PF(Enum.FontWeight.Medium),
TextSize = FS.tab,
TextColor3 = T.dim,
Text = text,
ZIndex = z + 1,
})
new("UIPadding", { Parent = t, PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
return { frame = frame, grad = grad, text = t, button = hit(frame, z + 2), idle = "ctrl" }
end
local function paintPill(p, on: boolean, glide: boolean?)
local fill = on and not glide
if p.mark then
p.mark.Visible = fill
p.frame.BackgroundColor3 = T.ctrl
p.glow.Visible = on or p.on > 0
else
p.grad.Enabled = fill
p.frame.BackgroundColor3 = if fill then T.white else T[p.idle]
end
if glide and on then
TweenService:Create(p.frame, QUICK, { BackgroundTransparency = 1 }):Play()
else
p.frame.BackgroundTransparency = if fill then 0 else 1
end
local ink = if not on then T.dim elseif p.mark then T.ink else T.onAccent
local iconInk = if p.mark and (on or p.on > 0) then accentInk() else ink
if glide then
TweenService:Create(p.text, MOTION.enter, { TextColor3 = ink }):Play()
if p.icon then
TweenService:Create(p.icon, MOTION.enter, { ImageColor3 = iconInk }):Play()
end
else
p.text.TextColor3 = ink
if p.icon then
Icons.recolour(p.icon, iconInk)
end
end
end
function Hoisted.buildTabPage(name: string)
local page = new("ScrollingFrame", {
Parent = pageHolder,
Name = "Page_" .. name,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = T.scroll,
ScrollBarImageTransparency = 0.55,
Visible = false,
ZIndex = 5,
})
local holder = new("Frame", {
Parent = page,
Name = "Cols",
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 5,
})
new("UIPadding", {
Parent = holder,
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 16),
PaddingBottom = UDim.new(0, 14),
})
local list = new("UIListLayout", {
Parent = holder,
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 14),
SortOrder = Enum.SortOrder.LayoutOrder,
})
local cols = {}
for c = 1, 2 do
local col = new("Frame", {
Parent = holder,
Name = "Col" .. c,
LayoutOrder = c,
BackgroundTransparency = 1,
Size = UDim2.new(0.5, -7, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 5,
})
new("UIListLayout", { Parent = col, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
cols[c] = col
end
return page, cols, list
end
function Hoisted.buildNavItem(name: string, icon: string?, order: number)
local b = new("Frame", {
Parent = navHolder,
Name = "Nav_" .. name,
LayoutOrder = order,
BackgroundColor3 = T.white,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 34),
ZIndex = 5,
})
corner(b, R)
b.BackgroundColor3 = T.ctrl
local glow = new("Frame", { Parent = b, Name = "Glow", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(21, 17), Size = UDim2.fromOffset(46, 46), Visible = false, ZIndex = 1 })
corner(glow, -1)
local lamp = accentFill(glow, 0)
lamp.Type = Enum.GradientType.Radial
lamp.Transparency = NumberSequence.new(0.62, 1)
local glyph = icon and Icons.draw(b, icon, T.dim, T.panel, 12, 9, 7, IC.nav)
local textX = if glyph then 40 else 12
local t = label(b, name, FS.nav, T.dim, Enum.FontWeight.Bold, 7)
t.Position = UDim2.fromOffset(textX, 0)
t.Size = UDim2.new(1, -(textX + 10), 1, 0)
return {
frame = b,
mark = Hoisted.navMark(b),
glow = glow,
on = 0,
icon = glyph,
text = t,
button = hit(b, 8, "Hit"),
name = name,
idle = "hover",
}
end
local navItems, tabButtons = {}, {}
local activeNav, activeTab
local function setActiveNav(index: number, tabIndex: number?)
local t = tabIndex or 1
local fromNav, fromTab = activeNav, activeTab
activeNav, activeTab = index, t
closeDropdown()
closePicker()
local tabs = tabButtons[index]
local sameItem = index == fromNav
local tab = tabs[t]
MOTION.swap(
pageHolder,
tab and tab.page,
if sameItem then math.sign(t - fromTab) else 0,
if sameItem or not fromNav then 0 else math.sign(navItems[index].frame.LayoutOrder - navItems[fromNav].frame.LayoutOrder)
)
if not sameItem then
if fromNav then
local item = navItems[index]
paintPill(navItems[fromNav], false, true)
paintPill(item, true, true)
Hoisted.GLIDE.nav(navItems[fromNav].frame, item.frame, function()
if activeNav == index then
paintPill(item, true)
end
end)
else
for i, item in ipairs(navItems) do
paintPill(item, i == index)
end
end
for i, list in ipairs(tabButtons) do
for _, entry in ipairs(list) do
entry.frame.Visible = i == index
end
end
end
if sameItem and fromTab ~= t and tabs[fromTab] and tabs[t] then
local entry = tabs[t]
paintPill(tabs[fromTab], false, true)
paintPill(entry, true, true)
Hoisted.GLIDE.tab(tabs[fromTab].frame, entry.frame, function()
if activeNav == index and activeTab == t then
paintPill(entry, true)
end
end)
else
for i, entry in ipairs(tabs) do
paintPill(entry, i == t)
end
end
Hoisted.crumbPage.Text = navItems[index].name
if not sameItem then
Hoisted.headArt(navItems[index], fromNav ~= nil)
Hoisted.showOn(navItems[index])
end
end
function Hoisted.showOn(item)
Hoisted.onPill.Visible = item.on > 0
Hoisted.onText.Text = item.on .. " on"
end
function Hoisted.tally(item, by: number)
item.on += by
if navItems[activeNav] == item then
Hoisted.showOn(item)
else
paintPill(item, false)
end
end
onAccent(function()
for i, other in ipairs(navItems) do
if i ~= activeNav and other.on > 0 then
paintPill(other, false)
end
end
local item = activeNav and navItems[activeNav]
if item then
paintPill(item, true)
local tab = tabButtons[activeNav][activeTab]
if tab then
paintPill(tab, true)
end
end
end)
function Hoisted.setTheme(name: string)
local to = TH.variants[name]
if not to or name == theme then
return
end
closeDropdown()
closePicker()
local from = theme
local map = {}
for k, c in pairs(TH.variants[from]) do
map[c:ToHex()] = to[k]
end
theme = name
for k, c in pairs(to) do
T[k] = c
end
local function swap(c: Color3): Color3
return map[c:ToHex()] or c
end
for _, o in ipairs(screen:GetDescendants()) do
if o:IsA("GuiObject") then
if not o:GetAttribute("KeepColour") then
o.BackgroundColor3 = swap(o.BackgroundColor3)
end
if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
o.TextColor3 = swap(o.TextColor3)
if o:IsA("TextBox") then
o.PlaceholderColor3 = swap(o.PlaceholderColor3)
end
elseif o:IsA("ImageLabel") then
o.ImageColor3 = swap(o.ImageColor3)
elseif o:IsA("ScrollingFrame") then
o.ScrollBarImageColor3 = swap(o.ScrollBarImageColor3)
end
elseif o:IsA("UIStroke") then
o.Color = swap(o.Color)
elseif o:IsA("UIGradient") then
local points = {}
for i, p in ipairs(o.Color.Keypoints) do
points[i] = ColorSequenceKeypoint.new(p.Time, swap(p.Value))
end
o.Color = ColorSequence.new(points)
end
end
moonBtn.Icon.Visible = not TH.isLight()
moonBtn.Sun.Visible = TH.isLight()
local oldFam, newFam = TH.family(from), TH.family(name)
if oldFam ~= newFam then
if T.a1:ToHex():upper() == oldFam.accent[1] and T.a2:ToHex():upper() == oldFam.accent[2] then
T.a1, T.a2 = TH.accent(newFam)
end
end
setAccent(T.a1, T.a2)
TH.setFont(newFam.fontId or TH.baseFont)
if Hoisted.SKIN then
Hoisted.SKIN.refresh()
end
end
local DOCK: any = {
side = "left",
tabs = "top",
sideW = SIDE_W,
w = W,
h = H,
sideAt = nil,
tabsAt = nil,
changed = function() end,
hooks = {},
grids = {},
}
function Hoisted.searchScore(e, q: string): number?
local s = fuzzyScore(e.lname, q)
if s and s >= 5e4 then
return 4e6 + s
end
local c = fuzzyScore(e.card.lcard, q)
if c and c >= 5e4 then
return 3e6 + c
end
local d = fuzzyScore(e.ldesc, q)
if d and d >= 5e4 then
return 2e6 + d
end
return if s then 1e6 + s else nil
end
local closeSearch: () -> ()
do
local RESULT_W, RESULT_H, RESULT_ROWS, RESULT_MAX = 300, 40, 8, 50
local field = new("TextBox", {
Parent = search,
Name = "Query",
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
TextXAlignment = Enum.TextXAlignment.Left,
FontFace = PF(Enum.FontWeight.Regular),
TextSize = FS.desc,
TextColor3 = T.ink,
PlaceholderText = "Search",
PlaceholderColor3 = T.faint,
ClearTextOnFocus = false,
Text = "",
ZIndex = 6,
})
new("UIPadding", { Parent = field, PaddingLeft = UDim.new(0, 32), PaddingRight = UDim.new(0, 8) })
local fieldStroke = search:FindFirstChildOfClass("UIStroke")
local results = new("Frame", {
Parent = root,
Name = "SearchResults",
Visible = false,
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
Position = UDim2.fromOffset(12, 94),
Size = UDim2.fromOffset(RESULT_W, 0),
ZIndex = 40,
})
corner(results, R)
stroke(results, T.line, 1, 0)
halo(results, T.black, R, 0.45, 5, 10, 39)
hit(results, 39, "Sink")
Hoisted.SKIN.attach("popup", results, { frameZ = 39, radius = R, pieceName = "panel", imageTr = 0.1 })
local list = new("ScrollingFrame", {
Parent = results,
Name = "Items",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, MENU_PAD),
Size = UDim2.new(1, 0, 1, -MENU_PAD * 2),
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = T.scroll,
ScrollBarImageTransparency = 0.55,
ZIndex = 40,
})
new("UIListLayout", {
Parent = list,
SortOrder = Enum.SortOrder.LayoutOrder,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, ITEM_GAP),
})
local best = nil
closeSearch = function()
MOTION.fold(results)
if field:IsFocused() then
field:ReleaseFocus()
end
field.Text = ""
end
local function go(e)
closeSearch()
e.card.expand()
e.card.open()
task.spawn(function()
RunService.Heartbeat:Wait()
local page, row = e.card.scroller, e.row
local a = e.api
while a and a.revealed == false and a.host do
a = a.host
row = a.row
end
if not row.Parent then
return
end
local y = row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
local most = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)
page.CanvasPosition = Vector2.new(0, math.clamp(y - 60 * rootScale.Scale, 0, most))
row.BackgroundColor3 = T.a1
row.BackgroundTransparency = 0.75
local fade = TweenService:Create(
row,
TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
{ BackgroundTransparency = 1 }
)
fade.Completed:Once(function()
row.BackgroundColor3 = T.hover
end)
fade:Play()
end)
end
local function render(q: string)
for _, c in ipairs(list:GetChildren()) do
if c:IsA("GuiObject") then
c:Destroy()
end
end
best = nil
if q == "" then
MOTION.fold(results)
return
end
local fresh = not MOTION.isOpen(results)
local frames = {}
local ranked = {}
for _, e in ipairs(SEARCH) do
local s = not (e.hidden or e.card.hidden) and Hoisted.searchScore(e, q)
if s then
table.insert(ranked, { e = e, s = s })
end
end
table.sort(ranked, function(a, b)
if a.s ~= b.s then
return a.s > b.s
end
return a.e.order < b.e.order
end)
local shown = math.min(#ranked, RESULT_MAX)
for i = 1, shown do
local e = ranked[i].e
local rest = if i == 1 then 0.5 else 1
local item = new("Frame", {
Parent = list,
LayoutOrder = i,
Size = UDim2.new(1, -MENU_PAD * 2, 0, RESULT_H),
BackgroundColor3 = T.hover,
BackgroundTransparency = rest,
BorderSizePixel = 0,
ZIndex = 41,
})
corner(item, 6)
table.insert(frames, item)
local name = label(item, e.name, FS.row, T.ink, Enum.FontWeight.Medium, 42)
name.Position = UDim2.fromOffset(10, 4)
name.Size = UDim2.new(1, -20, 0, 17)
local where = label(item, e.card.path, FS.section, T.faint, Enum.FontWeight.Regular, 42)
where.Position = UDim2.fromOffset(10, 21)
where.Size = UDim2.new(1, -20, 0, 15)
local b = hit(item, 43)
hoverTint(item, b, rest)
b.MouseButton1Click:Connect(function()
if MOTION.isOpen(results) then
go(e)
end
end)
end
if shown == 0 then
local none = label(list, "No matches", FS.desc, T.faint, Enum.FontWeight.Regular, 41)
none.Size = UDim2.new(1, -MENU_PAD * 2, 0, RESULT_H)
none.TextXAlignment = Enum.TextXAlignment.Center
end
best = if ranked[1] then ranked[1].e else nil
local rows = math.clamp(shown, 1, RESULT_ROWS)
local h = MENU_PAD * 2 + rows * RESULT_H + (rows - 1) * ITEM_GAP
local x, y, up = DOCK.resultsAt(RESULT_W, h)
MOTION.unfold(results, x, y, RESULT_W, h, up)
list.CanvasPosition = Vector2.zero
if fresh then
MOTION.cascade(frames, RESULT_ROWS)
end
end
field:GetPropertyChangedSignal("Text"):Connect(function()
render(normaliseQuery(field.Text))
end)
field.Focused:Connect(function()
fieldStroke.Color = accentInk()
render(normaliseQuery(field.Text))
end)
field.FocusLost:Connect(function(enter)
fieldStroke.Color = T.line
if enter and best then
go(best)
end
end)
table.insert(
APP.conns,
UserInputService.InputBegan:Connect(function(input)
if
results.Visible
and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
and not inside(results, input.Position)
and not inside(search, input.Position)
then
MOTION.fold(results)
end
end)
)
end
local settingsWin = new("Frame", {
Parent = root,
Name = "Settings",
Visible = false,
BackgroundTransparency = 1,
Position = UDim2.fromOffset(W - 434, 52),
Size = UDim2.fromOffset(420, 514),
ZIndex = 30,
})
table.insert(ON_SCREEN, settingsWin)
local SETTINGS_TABS = {}
local refreshConfigs = function() end
local setSettingsTab: (number) -> ()
local setSettingsOpen: (boolean?) -> ()
do
local body = new("Frame", {
Parent = settingsWin,
Name = "Body",
BackgroundColor3 = T.well,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
ZIndex = 30,
})
corner(body, R)
stroke(body, T.line, 1, 0)
Hoisted.SKIN.attach("settings", body)
halo(body, T.black, R, 0.5, 5.5, 14, 29)
hit(body, 30, "Sink")
local pop = new("UIScale", { Parent = body })
local shown = false
setSettingsOpen = function(open: boolean?)
if open == nil then
open = not shown
end
if open == shown then
return
end
shown = open
closeDropdown()
closePicker()
if open and not settingsWin:GetAttribute("Moved") then
settingsWin.Position = UDim2.fromOffset(root.Size.X.Offset - 434, 52)
end
keepOnScreen()
MOTION.pop(settingsWin, pop, open, function()
if not shown then
settingsWin.Visible = false
end
end)
if open then
refreshConfigs()
end
end
end
do
local body = settingsWin.Body
local header = new("Frame", {
Parent = body,
Name = "Header",
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 46),
ZIndex = 31,
})
makeDraggable(hit(header, 31), settingsWin, function()
settingsWin:SetAttribute("Moved", true)
end)
local icon = Icons.draw(header, "settings", T.a1, T.well, 14, 14, 32, IC.card)
onAccent(function()
Icons.recolour(icon, accentInk())
end)
local title = label(header, "Settings", FS.card, T.ink, Enum.FontWeight.SemiBold, 32)
title.Position = UDim2.fromOffset(42, 0)
title.Size = UDim2.new(1, -90, 1, 0)
local close = new("Frame", {
Parent = header,
Name = "Close",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -10, 0.5, 0),
Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = T.ctrl,
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 33,
})
corner(close, 6)
Icons.draw(close, "close", T.dim, T.well, 4, 4, 34, IC.bar)
local closeHit = hit(close, 35)
closeHit.MouseEnter:Connect(function()
TweenService:Create(close, QUICK, { BackgroundTransparency = 0 }):Play()
end)
closeHit.MouseLeave:Connect(function()
TweenService:Create(close, QUICK, { BackgroundTransparency = 1 }):Play()
end)
MOTION.press(close, closeHit)
closeHit.Activated:Connect(function()
setSettingsOpen(false)
end)
new("Frame", {
Parent = body,
Name = "HeaderRule",
BackgroundColor3 = T.line,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 46),
Size = UDim2.new(1, 0, 0, 1),
ZIndex = 31,
})
local tray = new("Frame", {
Parent = body,
Name = "Tabs",
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
Position = UDim2.fromOffset(14, 58),
Size = UDim2.fromOffset(10, 32),
AutomaticSize = Enum.AutomaticSize.X,
ZIndex = 31,
})
corner(tray, R)
new("UIPadding", {
Parent = tray,
PaddingLeft = UDim.new(0, 3),
PaddingRight = UDim.new(0, 3),
PaddingTop = UDim.new(0, 3),
PaddingBottom = UDim.new(0, 3),
})
local row = new("Frame", {
Parent = tray,
Name = "Row",
BackgroundTransparency = 1,
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
ZIndex = 32,
})
new("UIListLayout", {
Parent = row,
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 2),
SortOrder = Enum.SortOrder.LayoutOrder,
})
local glide = MOTION.glide(tray, row, 31, 6, 0)
for k, name in ipairs({ "Settings", "Configuration" }) do
local pill = Hoisted.makePill(row, name, k, 32)
local page = new("ScrollingFrame", {
Parent = body,
Name = "Page_" .. name,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 102),
Size = UDim2.new(1, 0, 1, -102),
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = T.scroll,
ScrollBarImageTransparency = 0.55,
Visible = false,
ZIndex = 31,
})
local holder = new("Frame", {
Parent = page,
Name = "Cards",
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 31,
})
new("UIPadding", {
Parent = holder,
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 16),
PaddingBottom = UDim.new(0, 14),
})
new("UIListLayout", { Parent = holder, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
SETTINGS_TABS[k] = { name = name, pill = pill, page = page, holder = holder }
pill.button.MouseButton1Click:Connect(function()
setSettingsTab(k)
end)
end
local active: number? = nil
setSettingsTab = function(k: number)
closeDropdown()
closePicker()
local from = active
active = k
local tab = SETTINGS_TABS[k]
MOTION.swap(body, tab.page, if from then math.sign(k - from) else 0, 0)
if from and from ~= k then
paintPill(SETTINGS_TABS[from].pill, false, true)
paintPill(tab.pill, true, true)
glide(SETTINGS_TABS[from].pill.frame, tab.pill.frame, function()
if active == k then
paintPill(tab.pill, true)
end
end)
else
for i, t in ipairs(SETTINGS_TABS) do
paintPill(t.pill, i == k)
end
end
end
setSettingsTab(1)
onAccent(function()
if active then
paintPill(SETTINGS_TABS[active].pill, true)
end
end)
end
Hoisted.gearBtn.Hit.Activated:Connect(function()
setSettingsOpen()
end)
do
local TextService = game:GetService("TextService")
local BAR, SLIM_W, TRAY_W = 52, 58, 104
Hoisted.HEAD = function(): number
return if DOCK.tabs == "top" then 98 else 58
end
local PAGE_MIN, COLS_W = Vector2.new(320, 180), 624
local GRIP = 24
local EDGES = { left = true, right = true, top = true, bottom = true, float = true }
local tray = segment.Parent :: Frame
local field = search:FindFirstChild("Query") :: TextBox
local navList = navHolder:FindFirstChildOfClass("UIListLayout") :: UIListLayout
local rowList = segment:FindFirstChildOfClass("UIListLayout") :: UIListLayout
local slimSearch, barSearch = false, false
local shownForm: string? = nil
local narrow = false
local SIZE = { dragging = false, easing = false }
local function estimate(text: string, t: TextLabel): number
return math.ceil(#text * t.TextSize * 0.6)
end
local function sections(): ({ Frame }, number)
local list, rules = {}, 0
for _, c in ipairs(navHolder:GetChildren()) do
if c.Name == "Section" then
table.insert(list, c)
rules += if c.LayoutOrder > 10 then 1 else 0
end
end
table.sort(list, function(a, b)
return a.LayoutOrder < b.LayoutOrder
end)
return list, rules
end
local function gripRoom(): number
return GRIP
end
local function dots(): number
return if APP.locked then 0 else 20
end
local function barLead(): number
return if APP.locked then 50 else 66
end
local function panelLook(f: GuiObject, inset: number): (boolean) -> ()
local line = stroke(f, T.line, 1, 0)
table.insert(APP.lines, line)
local edge = new("Frame", {
Parent = f,
Name = "Edge",
BackgroundTransparency = 1,
Position = UDim2.fromOffset(-inset, -inset),
Size = UDim2.new(1, 2 * inset, 1, 2 * inset),
Visible = false,
ZIndex = 1,
})
halo(edge, T.black, R, 0.5, 5.5, 14, 1)
hit(edge, 1, "Sink")
return function(on: boolean)
line.Enabled, edge.Visible = on, on
local i = table.find(ON_SCREEN, f)
if on and not i then
table.insert(ON_SCREEN, f)
elseif not on and i then
table.remove(ON_SCREEN, i)
end
end
end
local sideFloats, trayFloats = panelLook(side, 0), panelLook(tray, 3)
local function fitTray()
local column = DOCK.tabs == "left" or DOCK.tabs == "right"
local long, n = 6, 0
for _, c in ipairs(segment:GetChildren()) do
if c:IsA("GuiObject") and c.Visible then
long += if column then c.Size.Y.Offset else c.Size.X.Offset
n += 1
end
end
long += 2 * math.max(0, n - 1)
tray.Size = if column then UDim2.fromOffset(TRAY_W, long) else UDim2.fromOffset(long, 32)
if DOCK.tabs == "float" then
keepOnScreen()
end
end
rowList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitTray)
local searchTo: UDim2? = nil
local function fitSearch()
local wide = not slimSearch or field:IsFocused() or field.Text ~= ""
field.PlaceholderText = if wide then "Search" else ""
search.ZIndex = if slimSearch and wide then 9 else 4
local size = if not slimSearch
then UDim2.new(1, -24, 0, 30)
elseif wide then UDim2.fromOffset(220, 30)
else UDim2.fromOffset(if barSearch then 30 else 34, 30)
if size ~= searchTo then
searchTo = size
TweenService:Create(search, MOTION.enter, { Size = size }):Play()
end
end
field.Focused:Connect(fitSearch)
field.FocusLost:Connect(fitSearch)
field:GetPropertyChangedSignal("Text"):Connect(fitSearch)
local function navLook(item, form: string)
local f, t, g = item.frame, item.text, item.icon
local icon, names = form == "icon", form == "names"
local x = if icon then 0 elseif g then 40 else 12
f.Size = if form == "list"
then UDim2.new(1, 0, 0, 34)
elseif icon then UDim2.fromOffset(34, 34)
else UDim2.fromOffset(x + 12 + (item.nameW or estimate(item.name, t)), 34)
if g then
g.Position = UDim2.fromOffset(if icon then 8 else 12, 9)
end
t.Visible = not (icon and g)
t.Text = if icon then string.match(item.name, utf8.charpattern) or "" else item.name
t.TextXAlignment = if icon then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
t.Position = UDim2.fromOffset(x, 0)
t.Size = if icon then UDim2.fromScale(1, 1) else UDim2.new(1, -(x + (if names then 12 else 10)), 1, 0)
end
local function sectionLook(holder: Frame, first: boolean, form: string)
holder.Visible = form == "list" or not first
holder.Size = if form == "list"
then UDim2.new(1, 0, 0, 30)
elseif form == "stack" then UDim2.new(1, 0, 0, 14)
else UDim2.fromOffset(15, 34)
holder:FindFirstChildOfClass("TextLabel").Visible = form == "list"
local rule = holder:FindFirstChild("Rule") :: Frame
rule.Visible = form ~= "list"
rule.Size = if form == "across" then UDim2.fromOffset(1, 20) else UDim2.fromOffset(20, 1)
end
local function barWidth(names: boolean): number
local _, rules = sections()
local need = 15 * rules
for _, item in ipairs(navItems) do
local name = item.nameW or estimate(item.name, item.text)
need += if not names then 34 elseif item.icon then 52 + name else 24 + name
end
return need + 2 * math.max(0, #navItems + rules - 1)
end
local function floatHeight(): number
local slim = DOCK.sideW < 140
local list, rules = sections()
local heads = if slim then rules else #list
local n = #navItems + heads
local top = if slim and not APP.locked then 114 else 100
return top + 34 * #navItems + (if slim then 14 else 30) * heads + 2 * math.max(0, n - 1) + 12 + 58
end
local function pillLook(p, column: boolean)
p.frame.AutomaticSize, p.text.AutomaticSize = Enum.AutomaticSize.None, Enum.AutomaticSize.None
p.frame.Size = if column
then UDim2.new(1, 0, 0, 30)
else UDim2.fromOffset(28 + (p.nameW or estimate(p.text.Text, p.text)), 22)
p.text.Size = UDim2.fromScale(1, 1)
p.text.TextXAlignment = if column then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
p.text.TextTruncate = if column then Enum.TextTruncate.AtEnd else Enum.TextTruncate.None
end
function DOCK.minSize(): (number, number)
local s, t = DOCK.side, DOCK.tabs
local row, column = 0, 0
for _, pills in ipairs(tabButtons) do
local gaps = 2 * math.max(0, #pills - 1)
local w = 6 + gaps + dots()
for _, p in ipairs(pills) do
w += 28 + (p.nameW or estimate(p.text.Text, p.text))
end
row = math.max(row, w)
column = math.max(column, 6 + 30 * #pills + gaps + dots())
end
local w, h = PAGE_MIN.X, Hoisted.HEAD() + PAGE_MIN.Y + (if t == "bottom" then 52 else 12)
if t == "top" then
w = math.max(w, 14 + row + 12 + Hoisted.cluster.Size.X.Offset + 14)
elseif t == "bottom" then
w = math.max(w, 14 + row + 14 + gripRoom())
elseif t == "left" or t == "right" then
w += TRAY_W + 16
h = math.max(h, Hoisted.HEAD() + 2 + column + 12 + gripRoom())
end
if s == "top" or s == "bottom" then
return math.max(w, barLead() + 90 + (if s == "bottom" then gripRoom() else 0) + barWidth(false)), h + BAR
end
return w + DOCK.sideW, h
end
function DOCK.cols(tab)
local two = tab.counts[1] > 0 and tab.counts[2] > 0 and not narrow
tab.list.FillDirection = if two then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
for c, col in ipairs(tab.cols) do
col.Visible = tab.counts[c] > 0
col.Size = if two then UDim2.new(0.5, -7, 0, 0) else UDim2.new(1, 0, 0, 0)
end
end
local function fit()
local s, t, sw = DOCK.side, DOCK.tabs, DOCK.sideW
local across = s == "top" or s == "bottom"
local minW, minH = DOCK.minSize()
if APP.fitPC then
APP.fitPC()
end
local most = math.floor(screen.AbsoluteSize.X / rootScale.Scale) + (if s == "float" then sw else 0)
DOCK.w, DOCK.h = math.max(math.min(DOCK.w, most), minW), math.max(DOCK.h, minH)
root.Size = UDim2.fromOffset(if s == "float" then DOCK.w - sw else DOCK.w, DOCK.h)
local form = if not across
then (if sw < 140 then "icon" else "list")
elseif barWidth(true) <= DOCK.w - barLead() - 90 - (if s == "bottom" then gripRoom() else 0) then "names"
else "icon"
if form ~= shownForm then
shownForm = form
for _, item in ipairs(navItems) do
navLook(item, form)
end
end
local n = DOCK.w - (if across then 0 else sw) - (if t == "left" or t == "right" then TRAY_W + 16 else 0) < COLS_W
if n ~= narrow then
narrow = n
for _, tab in ipairs(DOCK.grids) do
DOCK.cols(tab)
end
end
end
function DOCK.apply()
local s, t, sw = DOCK.side, DOCK.tabs, DOCK.sideW
local floating, across = s == "float", s == "top" or s == "bottom"
local slim = not across and sw < 140
local room = if s == "bottom" then gripRoom() else 0
for _, holder in ipairs((sections())) do
sectionLook(holder, holder.LayoutOrder < 10, if across then "across" elseif slim then "stack" else "list")
end
local below = if slim and not APP.locked then 14 else 0
navHolder.Position = if across then UDim2.fromOffset(barLead(), 9) else UDim2.fromOffset(12, 100 + below)
navHolder.Size = if across
then UDim2.new(1, -(barLead() + 90 + room), 0, 34)
else UDim2.new(1, -24, 1, -(170 + below))
navList.FillDirection = if across then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
navList.VerticalAlignment = if across then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top
brand.Position = UDim2.fromOffset(
if slim then (sw - 28) // 2 elseif across then barLead() - 38 else 12,
if across then 9 else 14
)
brand.Size = if across or slim then UDim2.fromOffset(28, 34) else UDim2.new(1, -24, 0, 34)
brandText.Visible = not (across or slim)
brandText.Size = UDim2.new(1, -(38 + dots() + 4), 1, 0)
slimSearch, barSearch = across or slim, across
local fromRight = slim and s == "right"
search.AnchorPoint = if across then Vector2.new(1, 0.5) elseif fromRight then Vector2.new(1, 0) else Vector2.zero
search.Position = if across
then UDim2.new(1, -(50 + room), 0.5, 0)
elseif fromRight then UDim2.new(1, -12, 0, 58 + below)
else UDim2.fromOffset(12, 58 + below)
search.Icon.Position = UDim2.fromOffset(if across then 7 else 9, 7)
fitSearch()
footer.AnchorPoint = if across then Vector2.new(1, 0.5) else Vector2.new(0, 1)
footer.Position = if across then UDim2.new(1, -(12 + room), 0.5, 0) else UDim2.fromScale(0, 1)
footer.Size = if across then UDim2.fromOffset(28, 28) else UDim2.new(1, 0, 0, 58)
footer.Rule.Visible = not across
avatar.Position = if across then UDim2.new() else UDim2.fromOffset(if slim then (sw - 30) // 2 else 13, 13)
avatar.Size = if across then UDim2.fromOffset(28, 28) else UDim2.fromOffset(30, 30)
nameLbl.Visible = not (across or slim)
userLbl.Visible = nameLbl.Visible
userLbl.Size = UDim2.new(1, -(62 + (if s == "right" then gripRoom() else 0)), 0, 13)
side.Parent = if floating then root else win
local at = DOCK.sideAt or Vector2.new(-(sw + 12), 0)
side.Position = if floating
then UDim2.fromOffset(at.X, at.Y)
elseif s == "right" then UDim2.new(1, -sw, 0, 0)
elseif s == "bottom" then UDim2.new(0, 0, 1, -BAR)
else UDim2.new()
side.Size = if across
then UDim2.new(1, 0, 0, BAR)
elseif floating then UDim2.fromOffset(sw, floatHeight())
else UDim2.new(0, sw, 1, 0)
sideFloats(floating)
local fill = side.EdgeClip.Fill
fill.Size = if floating
then UDim2.fromScale(1, 1)
elseif across then UDim2.new(1, 0, 1, R)
else UDim2.new(1, R, 1, 0)
fill.Position = if floating
then UDim2.new()
elseif s == "right" then UDim2.fromOffset(-R, 0)
elseif s == "bottom" then UDim2.fromOffset(0, -R)
else UDim2.new()
content.Position = UDim2.fromOffset(if s == "left" then sw else 0, if s == "top" then BAR else 0)
content.Size = UDim2.new(1, if s == "left" or s == "right" then -sw else 0, 1, if across then -BAR else 0)
local column = t == "left" or t == "right"
tray.Parent = if t == "top" then topbar elseif t == "float" then root else content
tray.AnchorPoint = Vector2.new(if t == "right" then 1 else 0, if t == "bottom" then 1 else 0)
local tat = DOCK.tabsAt or Vector2.new((if s == "left" then sw else 0) + 14, (if s == "top" then BAR else 0) + 10)
tray.Position = if t == "float"
then UDim2.fromOffset(tat.X, tat.Y)
elseif t == "bottom" then UDim2.new(0, 14, 1, -12)
elseif t == "left" then UDim2.fromOffset(14, Hoisted.HEAD() + 2)
elseif t == "right" then UDim2.new(1, -16, 0, Hoisted.HEAD() + 2)
else UDim2.fromOffset(14, 54)
rowList.FillDirection = if column then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
for _, pills in ipairs(tabButtons) do
for _, p in ipairs(pills) do
pillLook(p, column)
end
end
trayFloats(t == "float")
topbar.Size = UDim2.new(1, 0, 0, Hoisted.HEAD())
pageHolder.Position = UDim2.fromOffset(if t == "left" then TRAY_W + 14 else 0, Hoisted.HEAD())
pageHolder.Size = UDim2.new(
1,
if t == "left" then -(TRAY_W + 14) elseif t == "right" then -(TRAY_W + 16) else 0,
1,
-(Hoisted.HEAD() + (if t == "bottom" then 52 else 12))
)
shownForm = nil
fit()
for _, hook in ipairs(DOCK.hooks) do
hook()
end
fitTray()
keepOnScreen()
end
function DOCK.set(t: { [string]: any })
SIZE.dragging, SIZE.easing, SIZE.origin = false, false, nil
local was, k = DOCK.side, rootScale.Scale
if t.tabs == "float" and DOCK.tabs ~= "float" and not t.tabsAt then
local p = (tray.AbsolutePosition - root.AbsolutePosition) / k
t.tabsAt = Vector2.new(math.floor(p.X + 0.5), math.floor(p.Y + 0.5))
end
for key, v in pairs(t) do
DOCK[key] = v
end
if DOCK.sideW < 140 then
DOCK.sideW = SLIM_W
end
local sw = DOCK.sideW
if DOCK.side == "float" and was ~= "float" and not t.sideAt then
DOCK.sideAt = Vector2.new(if was == "right" then DOCK.w - sw + 12 elseif was == "left" then -12 else -(sw + 12), 0)
end
local shift = if was == "left" and DOCK.side == "float" then sw elseif was == "float" and DOCK.side == "left" then -sw else 0
if shift ~= 0 then
root.Position += UDim2.fromOffset(math.floor(shift * k + 0.5), 0)
settingsWin.Position -= UDim2.fromOffset(shift, 0)
for _, key in ipairs({ "sideAt", "tabsAt" }) do
if DOCK[key] then
DOCK[key] -= Vector2.new(shift, 0)
end
end
end
DOCK.apply()
DOCK.changed()
end
function DOCK.reset()
local room = screen.AbsoluteSize / rootScale.Scale
DOCK.set({
side = "left",
tabs = "top",
sideW = SIDE_W,
w = math.min(W, math.floor(room.X)),
h = math.min(H, math.floor(room.Y)),
})
DOCK.sideAt, DOCK.tabsAt = nil, nil
end
function DOCK.save(): any
if DOCK.side == "left" and DOCK.tabs == "top" and DOCK.sideW == SIDE_W and DOCK.w == W and DOCK.h == H then
return nil
end
local function spot(on: boolean, p: Vector2?): { number }?
return if on and p then { p.X, p.Y } else nil
end
return {
side = DOCK.side,
tabs = DOCK.tabs,
sideW = DOCK.sideW,
w = DOCK.w,
h = DOCK.h,
sideAt = spot(DOCK.side == "float", DOCK.sideAt),
tabsAt = spot(DOCK.tabs == "float", DOCK.tabsAt),
}
end
function DOCK.load(v: any)
if type(v) ~= "table" then
return
end
local function num(x: any, lo: number, hi: number): number?
return if type(x) == "number" and x >= lo and x <= hi then math.floor(x) else nil
end
local function spot(p: any): Vector2?
if type(p) ~= "table" then
return nil
end
local x, y = num(p[1], -1e4, 1e4), num(p[2], -1e4, 1e4)
return if x and y then Vector2.new(x, y) else nil
end
DOCK.side = if EDGES[v.side] then v.side else DOCK.side
DOCK.tabs = if EDGES[v.tabs] then v.tabs else DOCK.tabs
DOCK.sideW = num(v.sideW, SLIM_W, 360) or DOCK.sideW
if DOCK.sideW < 140 then
DOCK.sideW = SLIM_W
end
local room = screen.AbsoluteSize
DOCK.w = math.min(num(v.w, 200, 4000) or DOCK.w, math.floor(room.X))
DOCK.h = math.min(num(v.h, 200, 4000) or DOCK.h, math.floor(room.Y))
DOCK.sideAt = spot(v.sideAt) or DOCK.sideAt
DOCK.tabsAt = spot(v.tabsAt) or DOCK.tabsAt
DOCK.apply()
end
function DOCK.resultsAt(w: number, h: number): (number, number, boolean)
local k = rootScale.Scale
local p = (search.AbsolutePosition - root.AbsolutePosition) / k
local size = search.AbsoluteSize / k
local up = DOCK.side == "bottom"
local x = if DOCK.side == "right" or barSearch then p.X + size.X - w else p.X
if root.AbsolutePosition.X + (x + w) * k > screen.AbsoluteSize.X then
x = p.X + size.X - w
end
local y = if up then p.Y - 6 - h else p.Y + size.Y + 6
return math.floor(x + 0.5), math.floor(y + 0.5), up
end
local function measure(text: string, t: TextLabel, done: (number) -> ())
task.spawn(function()
local ok, size = pcall(function()
local params = Instance.new("GetTextBoundsParams")
params.Text = text
params.Font = t.FontFace
params.Size = t.TextSize
params.Width = 1e4
return TextService:GetTextBoundsAsync(params)
end)
if ok and t.Parent then
done(math.ceil(size.X))
end
end)
end
function DOCK.item(item)
DOCK.apply()
measure(item.name, item.text, function(w)
item.nameW = w
DOCK.apply()
end)
end
function DOCK.pill(p)
local function look()
pillLook(p, DOCK.tabs == "left" or DOCK.tabs == "right")
end
look()
measure(p.text.Text, p.text, function(w)
p.nameW = w
look()
fit()
end)
end
;(function()
local dir = Vector2.zero
local startMouse, startSize, far, from = Vector3.zero, Vector2.zero, Vector2.zero, Vector2.zero
local shown, target = Vector2.zero, Vector2.zero
local active: GuiButton? = nil
local paints = {}
local function now(): Vector2
return Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
end
local function follow(d: Vector2, old: Vector2)
local function move(p: Vector2, w: number): Vector2
return p + Vector2.new(if p.X + w / 2 > old.X / 2 then d.X else 0, if p.Y > old.Y / 2 then d.Y else 0)
end
if DOCK.side == "float" and DOCK.sideAt then
DOCK.sideAt = move(DOCK.sideAt, DOCK.sideW)
side.Position = UDim2.fromOffset(DOCK.sideAt.X, DOCK.sideAt.Y)
end
if DOCK.tabs == "float" and DOCK.tabsAt then
DOCK.tabsAt = move(DOCK.tabsAt, tray.Size.X.Offset)
tray.Position = UDim2.fromOffset(DOCK.tabsAt.X, DOCK.tabsAt.Y)
end
local pos = settingsWin.Position
local sp = move(
if pos == SPOT.set[settingsWin] then SPOT.want[settingsWin] else Vector2.new(pos.X.Offset, pos.Y.Offset),
settingsWin.Size.X.Offset
)
settingsWin.Position = UDim2.fromOffset(sp.X, sp.Y)
end
table.insert(
APP.conns,
RunService.RenderStepped:Connect(function(dt)
if not SIZE.easing then
return
end
shown += (target - shown) * (1 - math.exp(-30 * dt))
if not SIZE.dragging and (target - shown).Magnitude < 0.5 then
shown, SIZE.easing = target, false
end
local k = rootScale.Scale
local old = now()
DOCK.w = math.floor(shown.X + 0.5) + (if DOCK.side == "float" then DOCK.sideW else 0)
DOCK.h = math.floor(shown.Y + 0.5)
fit()
local size = now()
local p = root.Position
root.Position = UDim2.fromOffset(
if dir.X < 0 then math.floor(far.X - size.X * k + 0.5) else p.X.Offset,
if dir.Y < 0 then math.floor(far.Y - size.Y * k + 0.5) else p.Y.Offset
)
if size ~= old then
follow(size - old, old)
end
if not SIZE.easing and size ~= from then
DOCK.changed()
end
end)
)
local function press(input: InputObject, d: Vector2)
SIZE.dragging, SIZE.origin, dir = true, input, d
if not SIZE.easing then
SIZE.easing, from = true, now()
shown = from
end
startMouse, startSize, target = input.Position, shown, shown
far = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset) + now() * rootScale.Scale
end
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
if not SIZE.dragging or not APP.pointerMove(SIZE.origin, input) then
return
end
local k = rootScale.Scale
local d = (input.Position - startMouse) / k
local minW, minH = DOCK.minSize()
local least = Vector2.new(minW - (if DOCK.side == "float" then DOCK.sideW else 0), minH)
local room = screen.AbsoluteSize / k
local at = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset) / k
local most = Vector2.new(
if dir.X < 0 then math.floor(far.X / k) elseif dir.X > 0 then math.floor(room.X - at.X) else math.huge,
if dir.Y < 0 then math.floor(far.Y / k) elseif dir.Y > 0 then math.floor(room.Y - at.Y) else math.huge
):Max(least)
target = Vector2.new(startSize.X + dir.X * d.X, startSize.Y + dir.Y * d.Y):Max(least):Min(most)
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
if SIZE.dragging and APP.pointerEnd(SIZE.origin, input) then
SIZE.dragging, SIZE.origin = false, nil
for _, paint in ipairs(paints) do
paint()
end
end
end)
)
local function handle(b: GuiButton, d: Vector2, show: (boolean) -> ())
local hovered = false
local function paint()
show(hovered or (SIZE.dragging and active == b))
end
b.MouseEnter:Connect(function()
hovered = true
paint()
end)
b.MouseLeave:Connect(function()
hovered = false
paint()
end)
b.InputBegan:Connect(function(input)
if SIZE.origin then
return
end
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
active = b
press(input, d)
paint()
end
end)
table.insert(paints, paint)
end
local grip = new("Frame", {
Parent = win,
Name = "ResizeGrip",
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, -2, 1, -2),
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
ZIndex = 40,
})
local arrow = Icons.draw(grip, "resize", T.faint, nil, 4, 4, 40, 14)
local gripHit
if APP.mobile then
gripHit = new("TextButton", {
Parent = grip,
Name = "Hit",
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.fromOffset(29, 29),
Size = UDim2.fromOffset(36, 36),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
ZIndex = 41,
})
else
gripHit = hit(grip, 41)
end
handle(gripHit, Vector2.new(1, 1), function(on)
Icons.recolour(arrow, if on then T.ink else T.faint)
end)
for _, d in ipairs({ Vector2.new(-1, 0), Vector2.new(1, 0), Vector2.new(0, -1), Vector2.new(0, 1) }) do
local tall = d.X ~= 0
local b = hit(root, 3, "Edge")
local thick = if APP.mobile then 12 else 6
local half = if APP.mobile then thick / 2 else 0
local span = if APP.mobile then 36 else 28
b.AnchorPoint = Vector2.new(if d.X < 0 then 1 else 0, if d.Y < 0 then 1 else 0)
if tall then
b.Position = UDim2.new(if d.X > 0 then 1 else 0, if d.X > 0 then -half else half, 0, span / 2)
b.Size = UDim2.new(0, thick, 1, -span)
else
b.Position = UDim2.new(0, span / 2, if d.Y > 0 then 1 else 0, if d.Y > 0 then -half else half)
b.Size = UDim2.new(1, -span, 0, thick)
end
local line = new("Frame", {
Parent = b,
Visible = false,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = if tall
then UDim2.fromScale(if APP.mobile then 0.5 elseif d.X < 0 then 1 else 0, 0.5)
else UDim2.fromScale(0.5, if APP.mobile then 0.5 elseif d.Y < 0 then 1 else 0),
Size = if tall then UDim2.new(0, 2, 1, 0) else UDim2.new(1, 0, 0, 2),
ZIndex = 3,
})
accentFill(line, if tall then 90 else 0)
handle(b, d, function(on)
line.Visible = on
end)
end
end)()
;(function()
local drag: any = nil
local ghostTween: Tween? = nil
local sideGrip = new("Frame", {
Parent = side,
Name = "Grip",
BackgroundTransparency = 1,
Size = UDim2.fromOffset(26, 26),
ZIndex = 8,
})
local sideDots = Icons.draw(sideGrip, "grip", T.dim, nil, 4, 4, 8, 18)
local tabGrip = new("Frame", {
Parent = segment,
Name = "Grip",
LayoutOrder = 1e6,
BackgroundTransparency = 1,
Size = UDim2.fromOffset(18, 22),
ZIndex = 7,
})
local tabDots = Icons.draw(tabGrip, "grip", T.dim, nil, 0, 0, 7, 16)
tabDots.AnchorPoint, tabDots.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
for _, g in ipairs({ { sideGrip, sideDots, "side" }, { tabGrip, tabDots, "tabs" } }) do
local b = hit(g[1], 9)
b.MouseEnter:Connect(function()
Icons.recolour(g[2], T.ink)
end)
b.MouseLeave:Connect(function()
Icons.recolour(g[2], T.dim)
end)
b.InputBegan:Connect(function(input)
if
not drag
and not APP.locked
and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
then
drag = { which = g[3], start = input.Position, on = false, input = input }
end
end)
end
local veil = new("Frame", {
Parent = root,
Name = "DockVeil",
Visible = false,
BackgroundColor3 = T.well,
BackgroundTransparency = 0.28,
BorderSizePixel = 0,
ZIndex = 50,
})
corner(veil, R)
local ghost = new("Frame", {
Parent = root,
Name = "DockGhost",
Visible = false,
BackgroundColor3 = T.a2,
BackgroundTransparency = 0.88,
BorderSizePixel = 0,
ZIndex = 55,
})
corner(ghost, R)
do
local function dashImage(vertical: boolean): any
local ok, img = pcall(function()
local size = if vertical then Vector2.new(2, 10) else Vector2.new(10, 2)
local buf = buffer.create(80)
for i = 0, 19 do
local along = if vertical then i // 2 else i % 10
buffer.writeu32(buf, i * 4, if along < 6 then 0xFFFFFFFF else 0x00FFFFFF)
end
local e = game:GetService("AssetService"):CreateEditableImage({ Size = size })
e:WritePixelsBuffer(Vector2.zero, size, buf)
return e
end)
return if ok then img else nil
end
local dashes = {}
local flat, upright = dashImage(false), dashImage(true)
if flat and upright then
for _, e in ipairs({ { false, 0 }, { false, 1 }, { true, 0 }, { true, 1 } }) do
local vertical, far = e[1], e[2]
table.insert(
dashes,
new("ImageLabel", {
Parent = ghost,
BackgroundTransparency = 1,
ImageContent = Content.fromObject(if vertical then upright else flat),
ScaleType = Enum.ScaleType.Tile,
TileSize = if vertical then UDim2.fromOffset(2, 10) else UDim2.fromOffset(10, 2),
Position = if vertical then UDim2.new(far, -2 * far, 0, R) else UDim2.new(0, R, far, -2 * far),
Size = if vertical then UDim2.new(0, 2, 1, -2 * R) else UDim2.new(1, -2 * R, 0, 2),
ZIndex = 56,
})
)
end
else
table.insert(dashes, stroke(ghost, T.a2, 2, 0.1))
end
onAccent(function(_, a2)
ghost.BackgroundColor3 = a2
for _, l in ipairs(dashes) do
if l:IsA("ImageLabel") then
l.ImageColor3 = a2
else
l.Color = a2
end
end
end)
end
local sideChip = new("Frame", {
Parent = root,
Name = "DockChip",
Visible = false,
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
Size = UDim2.fromOffset(SIDE_W, 52),
Rotation = -1.2,
ZIndex = 60,
})
corner(sideChip, R)
halo(sideChip, T.black, R, 0.5, 5.5, 14, 59)
do
local edge = stroke(sideChip, T.a2, 1, 0.4)
onAccent(function(_, a2)
edge.Color = a2
end)
local grip = Icons.draw(sideChip, "grip", T.dim, nil, 0, 17, 61, 18)
grip.AnchorPoint, grip.Position = Vector2.new(1, 0), UDim2.new(1, -10, 0, 17)
end
local chipName = label(sideChip, "", 15, T.ink, Enum.FontWeight.SemiBold, 61)
chipName.Position, chipName.Size = UDim2.fromOffset(50, 0), UDim2.new(1, -86, 1, 0)
local chipTile: Frame? = nil
local function begin(d)
d.on = true
closeDropdown()
closePicker()
closeSearch()
local k = rootScale.Scale
local strip: GuiObject = if d.which == "side" then side else tray
local at = (strip.AbsolutePosition - root.AbsolutePosition) / k
local size = strip.AbsoluteSize / k
veil.Position = UDim2.fromOffset(math.floor(at.X + 0.5), math.floor(at.Y + 0.5))
veil.Size = UDim2.fromOffset(math.floor(size.X + 0.5), math.floor(size.Y + 0.5))
veil.Visible = true
local grab = (Vector2.new(d.start.X, d.start.Y) - strip.AbsolutePosition) / k
if d.which == "side" then
if chipTile then
chipTile:Destroy()
end
local t = Hoisted.tile:Clone()
t.Position, t.ZIndex, t.Parent = UDim2.fromOffset(12, 12), 61, sideChip
chipTile = t
chipName.Text = brandText.Text
d.chip = sideChip
d.grab = Vector2.new(math.clamp(grab.X, 8, SIDE_W - 8), math.clamp(grab.Y, 8, 44))
else
local c = tray:Clone()
c.Glide:Destroy()
c.Edge.Visible = true
local edge = c:FindFirstChildOfClass("UIStroke") :: UIStroke
edge.Enabled, edge.Color, edge.Transparency = true, T.a2, 0.4
c.AnchorPoint, c.Rotation, c.ZIndex = Vector2.zero, -1.2, 60
c.Parent = root
d.chip = c
d.grab = grab
end
d.chip.Visible = true
end
local function landing(which: string, target: string, spot: Vector2): (Vector2, Vector2)
local w, h = root.Size.X.Offset, root.Size.Y.Offset
if which == "side" then
local sw, floating = DOCK.sideW, DOCK.side == "float"
if target == "float" then
return spot, Vector2.new(sw, floatHeight())
elseif target == "left" then
return Vector2.new(if floating then -sw else 0, 0), Vector2.new(sw, h)
elseif target == "right" then
return Vector2.new(if floating then w else w - sw, 0), Vector2.new(sw, h)
end
return Vector2.new(0, if target == "bottom" then h - BAR else 0), Vector2.new(DOCK.w, BAR)
end
local k = rootScale.Scale
local c0 = (content.AbsolutePosition - root.AbsolutePosition) / k
local cs = content.AbsoluteSize / k
local pills = tabButtons[activeNav or 0] or {}
local gaps = 2 * math.max(0, #pills - 1)
local row = 6 + gaps + dots()
for _, p in ipairs(pills) do
row += 28 + (p.nameW or estimate(p.text.Text, p.text))
end
local column = Vector2.new(TRAY_W, 6 + 30 * #pills + gaps + dots())
if target == "float" then
return spot, Vector2.new(row, 32)
elseif target == "top" then
return c0 + Vector2.new(14, 10), Vector2.new(row, 32)
elseif target == "bottom" then
return c0 + Vector2.new(14, cs.Y - 44), Vector2.new(row, 32)
elseif target == "left" then
return c0 + Vector2.new(14, 52), column
end
return c0 + Vector2.new(cs.X - 16 - TRAY_W, 52), column
end
local function targetFor(which: string, p: Vector2): string
local w, h = root.Size.X.Offset, root.Size.Y.Offset
if p.X < -40 or p.Y < -40 or p.X > w + 40 or p.Y > h + 40 then
return "float"
end
local x0, y0, x1, y1 = 0, 0, w, h
if which == "tabs" then
local k = rootScale.Scale
local c0 = (content.AbsolutePosition - root.AbsolutePosition) / k
local cs = content.AbsoluteSize / k
x0, y0, x1, y1 = c0.X, c0.Y, c0.X + cs.X, c0.Y + cs.Y
end
local best, dist = DOCK[which], math.huge
for _, e in ipairs({
{ "left", math.max(0, p.X - x0), x1 - x0 },
{ "right", math.max(0, x1 - p.X), x1 - x0 },
{ "top", math.max(0, p.Y - y0), y1 - y0 },
{ "bottom", math.max(0, y1 - p.Y), y1 - y0 },
}) do
if e[2] < dist and e[2] <= math.max(60, 0.2 * e[3]) then
best, dist = e[1], e[2]
end
end
return best
end
local function track(d, input: InputObject)
local k = rootScale.Scale
local p = (Vector2.new(input.Position.X, input.Position.Y) - root.AbsolutePosition) / k
local at = p - d.grab
local spot = Vector2.new(math.floor(at.X + 0.5), math.floor(at.Y + 0.5))
d.chip.Position = UDim2.fromOffset(spot.X, spot.Y)
local t = targetFor(d.which, p)
if t == d.target and t ~= "float" then
return
end
local glide = d.target ~= nil and t ~= "float"
d.target = t
local pos, size = landing(d.which, t, spot)
local to = { Position = UDim2.fromOffset(pos.X, pos.Y), Size = UDim2.fromOffset(size.X, size.Y) }
if ghostTween then
ghostTween:Cancel()
end
if glide then
ghostTween = TweenService:Create(ghost, MOTION.enter, to)
ghostTween:Play()
else
ghost.Position, ghost.Size = to.Position, to.Size
end
ghost.Visible = true
end
local function drop(d)
local spot = Vector2.new(d.chip.Position.X.Offset, d.chip.Position.Y.Offset)
veil.Visible = false
if ghostTween then
ghostTween:Cancel()
end
ghost.Visible = false
if d.which == "side" then
sideChip.Visible = false
else
d.chip:Destroy()
end
if d.target == "float" then
DOCK.set({ [d.which] = "float", [d.which .. "At"] = spot })
elseif d.target and d.target ~= DOCK[d.which] then
DOCK.set({ [d.which] = d.target })
end
end
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
local d = drag
if not d or not APP.pointerMove(d.input, input) then
return
end
if not d.on then
if (input.Position - d.start).Magnitude < 6 then
return
end
begin(d)
end
track(d, input)
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
local d = drag
if d and APP.pointerEnd(d.input, input) then
drag = nil
if d.on then
drop(d)
end
end
end)
)
table.insert(DOCK.hooks, function()
local free = not APP.locked
local s, sw = DOCK.side, DOCK.sideW
local slim = s ~= "top" and s ~= "bottom" and sw < 140
sideGrip.Visible, tabGrip.Visible = free, free
sideGrip.Position = if s == "top" or s == "bottom"
then UDim2.fromOffset(2, 13)
elseif slim then UDim2.fromOffset((sw - 26) // 2, 46)
else UDim2.fromOffset(sw - 31, 18)
sideDots.Rotation = if slim then 90 else 0
local column = DOCK.tabs == "left" or DOCK.tabs == "right"
tabGrip.Size = if column then UDim2.new(1, 0, 0, 18) else UDim2.fromOffset(18, 22)
tabDots.Rotation = if column then 90 else 0
end)
end)()
;(function()
local SEAM_W = if APP.mobile then 14 else 6
local seam = hit(side, 9, "Seam")
seam.Size = UDim2.new(0, SEAM_W, 1, 0)
local seamLine = new("Frame", {
Parent = seam,
Visible = false,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.fromScale(0.5, 0),
Size = UDim2.new(0, 2, 1, 0),
ZIndex = 9,
})
accentFill(seamLine, 90)
local seamFrom: { x: number, w: number, input: InputObject }? = nil
local seamOver = false
local function seamPaint()
seamLine.Visible = seamOver or seamFrom ~= nil
end
seam.MouseEnter:Connect(function()
seamOver = true
seamPaint()
end)
seam.MouseLeave:Connect(function()
seamOver = false
seamPaint()
end)
seam.InputBegan:Connect(function(input)
if
not seamFrom
and not APP.locked
and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
then
seamFrom = { x = input.Position.X, w = DOCK.sideW, input = input }
seamPaint()
end
end)
table.insert(
APP.conns,
UserInputService.InputChanged:Connect(function(input)
local from = seamFrom
if not from or not APP.pointerMove(from.input, input) then
return
end
local dx = (input.Position.X - from.x) / rootScale.Scale
local want = from.w + (if DOCK.side == "right" then -dx else dx)
local floating = DOCK.side == "float"
local minW = DOCK.minSize()
local most = if floating then 320 else math.min(320, DOCK.w - (minW - DOCK.sideW))
local sw = if want < 99 then SLIM_W else math.clamp(math.floor(want + 0.5), 140, math.max(140, most))
if sw ~= DOCK.sideW then
if floating then
DOCK.w += sw - DOCK.sideW
end
DOCK.sideW = sw
DOCK.apply()
end
end)
)
table.insert(
APP.conns,
UserInputService.InputEnded:Connect(function(input)
local from = seamFrom
if from and APP.pointerEnd(from.input, input) then
seamFrom = nil
seamPaint()
if DOCK.sideW ~= from.w then
DOCK.changed()
end
end
end)
)
table.insert(DOCK.hooks, function()
seam.Visible = not APP.locked and DOCK.side ~= "top" and DOCK.side ~= "bottom"
seam.Position = if DOCK.side == "right"
then UDim2.new(0, -(SEAM_W / 2), 0, 0)
else UDim2.new(1, -(SEAM_W / 2), 0, 0)
end)
end)()
;(function()
local pad = Hoisted.iconButton(76, "unlock", 6)
DOCK.pad = pad
local shut = Icons.draw(pad, "lock", T.a2, nil, 4, 4, 7, IC.bar)
shut.Name = "Shut"
local ring = stroke(pad, T.a2, 1, 0.45)
onAccent(function(_, a2)
Icons.recolour(shut, a2)
ring.Color = a2
end)
local function paintPad()
local on = APP.locked == true
pad.Icon.Visible, shut.Visible, ring.Enabled = not on, on, on
end
function DOCK.lock(on: boolean)
if (APP.locked == true) == on then
return
end
APP.locked = on
paintPad()
DOCK.apply()
end
paintPad()
end)()
DOCK.apply()
end
function TH.setFont(id: string)
if id == FONT_ID then
return
end
local old = FONT_ID
FONT_ID = id
for _, t in ipairs(screen:GetDescendants()) do
if (t:IsA("TextLabel") or t:IsA("TextButton") or t:IsA("TextBox")) and t.FontFace.Family == old then
t.FontFace = Font.new(id, t.FontFace.Weight, t.FontFace.Style)
end
end
for i, item in ipairs(navItems) do
DOCK.item(item)
for _, pill in ipairs(tabButtons[i]) do
DOCK.pill(pill)
end
end
end
local UNLOAD_FNS: { () -> () } = {}
local function copy(v: any): any
return if type(v) == "table" then table.clone(v) else v
end
local function sameValue(a: any, b: any): boolean
if typeof(a) == "Color3" and typeof(b) == "Color3" then
return hex(a) == hex(b)
end
if type(a) == "table" and type(b) == "table" then
if #a ~= #b then
return false
end
for _, v in ipairs(a) do
if not table.find(b, v) then
return false
end
end
return true
end
return a == b
end
local function validKey(name: any): boolean
if type(name) ~= "string" then
return false
end
if name == "MB1" or name == "MB2" or name == "MB3" or name == "MB4" then
return true
end
local ok, item = pcall(function()
return (Enum.KeyCode :: any)[name]
end)
return ok and item ~= nil and item ~= Enum.KeyCode.Unknown
end
type Element = {
Flag: string,
Value: any,
Default: any,
Callback: ((any) -> ())?,
listeners: { (any) -> () },
marker: Frame?,
}
Hoisted.unsaved = {}
local function flagFor(c, o): string
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: elements need a Name")
local flag = o.Flag or (c.path .. "." .. o.Name)
Hoisted.unsaved[flag] = o.Save == false or nil
return flag
end
local function newElement(flag: string, default: any, callback: ((any) -> ())?): Element
Library.Flags[flag] = copy(default)
return { Flag = flag, Value = copy(default), Default = copy(default), Callback = callback, listeners = {} }
end
local function publish(el: Element, value: any)
if el.Destroyed then
return
end
el.Value = copy(value)
Library.Flags[el.Flag] = copy(value)
if el.marker then
el.marker.Visible = not sameValue(value, el.Default)
end
if el.Callback then
task.spawn(el.Callback, copy(value))
end
for _, fn in ipairs(el.listeners) do
task.spawn(fn, copy(value))
end
end
local PENDING: { [string]: any } = {}
local function expose(el: any, setter: (any) -> boolean)
if SETTERS[el.Flag] then
error(("Zentynal: flag %q is used twice; give one of them its own Flag"):format(el.Flag), 3)
end
local guard = function(v: any): boolean
if el.Locked == true then
return false
end
if setthreadidentity and getthreadidentity then
setthreadidentity(getthreadidentity())
end
return setter(v)
end
SETTERS[el.Flag] = guard
function el:Set(v: any)
if not guard(v) then
error(("Zentynal: %s cannot be set to %s%s"):format(el.Flag, tostring(v), if el.Locked == true then " while locked" else ""), 2)
end
end
function el:Get(): any
return copy(el.Value)
end
function el:OnChanged(fn: (any) -> ())
table.insert(el.listeners, fn)
end
local saved = PENDING[el.Flag]
if saved ~= nil then
PENDING[el.Flag] = nil
pcall(guard, saved)
end
return el
end
local CONFIG = { folder = "Zentynal" }
local function sanitiseName(s: string): string
return (string.gsub((string.gsub(s, '[\\/:*?"<>|]', "_")), "^%s*(.-)%s*$", "%1"))
end
local function configNameOf(path: string): string?
return string.match(path, "([^/\\]+)%.json$")
end
local function encodeValue(v: any): any
if typeof(v) == "Color3" then
return { c = v:ToHex() }
end
return v
end
local function decodeValue(v: any): any
if type(v) == "table" and type(v.c) == "string" then
local ok, c = pcall(Color3.fromHex, v.c)
return if ok then c else nil
end
return v
end
local Window, Page, Tab, Card = {}, {}, {}, {}
Window.__index, Page.__index, Tab.__index, Card.__index = Window, Page, Tab, Card
function Window:SetTier(tier: string)
assert(tier == "free" or tier == "premium", 'Zentynal: SetTier takes "free" or "premium"')
TIER.premium = tier == "premium"
Hoisted.applyTier()
end
function Window:GetTier(): string
return if TIER.premium then "premium" else "free"
end
function Window:SetUpgrade(o: any)
assert(type(o) == "table", "Zentynal: SetUpgrade takes a table")
if o.Title ~= nil then
assert(type(o.Title) == "string", "Zentynal: Upgrade Title is a string")
TIER.title = o.Title
end
if o.Message ~= nil then
assert(type(o.Message) == "string", "Zentynal: Upgrade Message is a string")
TIER.message = o.Message
end
if o.Invite ~= nil then
assert(type(o.Invite) == "string", "Zentynal: Upgrade Invite is a string")
TIER.invite = o.Invite
end
if o.CopyInvite ~= nil then
assert(type(o.CopyInvite) == "boolean", "Zentynal: Upgrade CopyInvite is true or false")
TIER.copyInvite = o.CopyInvite
end
if o.Duration ~= nil then
assert(type(o.Duration) == "number" and o.Duration >= 0, "Zentynal: Upgrade Duration is seconds, or 0 to stay")
TIER.duration = o.Duration
end
if o.OnLocked ~= nil then
assert(type(o.OnLocked) == "function" or o.OnLocked == false, "Zentynal: Upgrade OnLocked is a function or false")
TIER.onLocked = if type(o.OnLocked) == "function" then o.OnLocked else nil
end
end
local windowMade = false
local lanes: { [string]: number }, laneCount, lane = {}, 0, 0
function Window:Page(o: { Name: string, Icon: string?, Section: string? })
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: Page needs a Name")
local i = #navItems + 1
if o.Section and lanes[o.Section] then
lane = lanes[o.Section]
elseif o.Section then
laneCount += if i > 1 then 1 else 0
lane = laneCount * 1000
lanes[o.Section] = lane
local holder = new("Frame", {
Parent = navHolder,
Name = "Section",
LayoutOrder = lane + 5,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 30),
ZIndex = 5,
})
local t = label(holder, o.Section, FS.section, T.dim, Enum.FontWeight.Bold, 6)
t.Position = UDim2.fromOffset(4, 10)
t.Size = UDim2.new(1, -4, 0, 16)
new("Frame", {
Parent = holder,
Name = "Rule",
Visible = false,
BackgroundColor3 = T.line,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(1, 20),
ZIndex = 6,
})
end
local item = Hoisted.buildNavItem(o.Name, o.Icon, lane + i * 10)
navItems[i] = item
tabButtons[i] = {}
DOCK.item(item)
item.button.MouseButton1Click:Connect(function()
setActiveNav(i)
end)
item.button.MouseEnter:Connect(function()
if activeNav ~= i then
TweenService:Create(item.frame, QUICK, { BackgroundTransparency = 0.6 }):Play()
end
end)
item.button.MouseLeave:Connect(function()
if activeNav ~= i then
TweenService:Create(item.frame, QUICK, { BackgroundTransparency = 1 }):Play()
end
end)
return setmetatable({ index = i, path = o.Name }, Page)
end
function Page:Tab(o: { Name: string })
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: Tab needs a Name")
local i = self.index
local j = #tabButtons[i] + 1
local page, cols, list = Hoisted.buildTabPage(o.Name)
local pill = Hoisted.makePill(segment, o.Name, i * 10 + j, 6)
DOCK.pill(pill)
pill.frame.Visible = activeNav == i
pill.page = page
tabButtons[i][j] = pill
pill.button.MouseButton1Click:Connect(function()
setActiveNav(i, j)
end)
if not activeNav then
setActiveNav(i)
elseif activeNav == i and j == 1 then
setActiveNav(i, 1)
end
local tab = setmetatable({
cols = cols,
list = list,
counts = { 0, 0 },
made = 0,
path = self.path .. "." .. o.Name,
name = o.Name,
pageIndex = i,
tabIndex = j,
}, Tab)
table.insert(DOCK.grids, tab)
return tab
end
function Page:Select()
setActiveNav(self.index)
end
function Tab:Select()
setActiveNav(self.pageIndex, self.tabIndex)
end
function Tab:Card(o: { Name: string, Icon: string?, Side: number? })
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: Card needs a Name")
local counts = self.counts
local side = o.Side or (if counts[1] <= counts[2] then 1 else 2)
assert(side == 1 or side == 2, "Zentynal: Card Side is 1 (left) or 2 (right)")
counts[side] += 1
self.made += 1
local frame, body, expand = Hoisted.buildCard(self.cols[side], o.Name, o.Icon, self.made)
DOCK.cols(self)
local p, t = self.pageIndex, self.tabIndex
return setmetatable({
body = body,
rows = 0,
name = o.Name,
path = self.path .. "." .. o.Name,
frame = frame,
tab = self,
side = side,
search = {
path = navItems[p].name .. " › " .. self.name .. " › " .. o.Name,
lcard = string.lower(o.Name),
scroller = tabButtons[p][t].page,
expand = expand,
open = function()
setSettingsOpen(false)
setActiveNav(p, t)
end,
},
}, Card)
end
function Card:SetVisible(on: boolean)
on = on == true
if self.Destroyed or self.frame.Visible == on then
return
end
self.frame.Visible = on
self.search.hidden = not on
self.tab.counts[self.side] += if on then 1 else -1
DOCK.cols(self.tab)
if not on then
if ddCurrent and ddCurrent.box:IsDescendantOf(self.frame) then
closeDropdown()
end
if pickOwner and pickOwner:IsDescendantOf(self.frame) then
closePicker()
end
end
end
function Card:Destroy()
if self.Destroyed then
return
end
self.Destroyed = true
for _, it in ipairs(table.clone(self.items or {})) do
it.api:Destroy()
end
if self.frame.Visible then
self.tab.counts[self.side] -= 1
end
self.frame:Destroy()
DOCK.cols(self.tab)
end
function Card:Toggle(o)
local el = newElement(flagFor(self, o), o.Default == true, o.Callback)
local row, title, marker, rs = rowBase(self, o, "toggle", el)
el.marker = marker
reserve(title, if o.Bind ~= nil then 176 else 118)
local lit = el.Value
local glow = new("Frame", { Parent = row, Name = "Lit", BorderSizePixel = 0, Position = UDim2.fromOffset(6, 2), Size = UDim2.new(1, -12, 1, -4), BackgroundTransparency = if lit then 0 else 1, ZIndex = 1 })
corner(glow, 6)
accentFill(glow, 0).Transparency = NumberSequence.new(0.8, 0.97)
title.TextColor3 = if lit then T.ink else T.dim
local item = self.tab and navItems[self.tab.pageIndex]
local counted = false
function el.retally()
local now = lit and not el.Disabled
if item and now ~= counted then
counted = now
Hoisted.tally(item, if now then 1 else -1)
end
end
table.insert(rs.undo, function()
lit = false
el.retally()
end)
el.retally()
local holder, set, get = Hoisted.makeToggle(row, el.Value, function(on)
lit = on
TweenService:Create(title, MOTION.enter, { TextColor3 = if on then T.ink else T.dim }):Play()
TweenService:Create(glow, MOTION.enter, { BackgroundTransparency = if on then 0 else 1 }):Play()
el.retally()
publish(el, on)
end)
rs.anchorLock(holder, 59)
expose(el, function(v)
if type(v) ~= "boolean" then
return false
end
set(v)
return true
end)
if o.Bind == nil then
return el
end
assert(o.Bind == false or validKey(o.Bind), ("Zentynal: %q is not a key name"):format(tostring(o.Bind)))
assert(o.Mode == nil or o.Mode == "Toggle" or o.Mode == "Hold", "Zentynal: Mode is \"Toggle\" or \"Hold\"")
local bindEl = newElement(el.Flag .. ".Bind", o.Bind, nil)
local bind: Bind = { key = o.Bind or nil, held = false, down = function() end, rs = rs }
if o.Mode == "Hold" then
bind.down = function()
set(true)
end
bind.up = function()
set(false)
end
else
bind.down = function()
set(not get())
end
end
table.insert(BINDS, bind)
local setKey, chip = Hoisted.makeBindChip(row, bind, 64, function(key)
publish(bindEl, key or false)
end)
rs.anchorLock(chip, 97)
el.Bind = expose(bindEl, function(v)
if v ~= false and not validKey(v) then
return false
end
setKey(v or nil)
return true
end)
KEYLIST.add(if o.Name == "Enabled" and self.name then self.name else o.Name, el)
return el
end
function Card:Slider(o)
local flag = flagFor(self, o)
local min, max, step = o.Min, o.Max, o.Step or 1
assert(type(min) == "number" and type(max) == "number" and min < max, "Zentynal: Slider needs Min < Max")
assert(type(step) == "number" and step > 0, "Zentynal: Slider Step must be above 0")
local unit = o.Unit or ""
local el = newElement(flag, Hoisted.snapValue(o.Default or min, min, max, step), o.Callback)
local row, title, marker, rs = rowBase(self, o, "slider", el)
el.marker = marker
reserve(title, 118)
local chip, chipText = Hoisted.valueChip(row, Hoisted.sliderText(el.Value, step, unit), 54, 8)
rs.anchorLock(chip, 75, 19)
local set = Hoisted.makeSlider(row, el.Value, min, max, step, function(v)
chipText.Text = Hoisted.sliderText(v, step, unit)
publish(el, v)
end)
return expose(el, function(v)
if type(v) ~= "number" or v ~= v then
return false
end
set(v)
return true
end)
end
function Card:Dropdown(o)
local flag = flagFor(self, o)
local players = o.Players == true
local function others(leaving: Player?): { string }
local names = {}
for _, p in ipairs(Players:GetPlayers()) do
if p ~= Players.LocalPlayer and p ~= leaving then
table.insert(names, p.Name)
end
end
table.sort(names, function(a, b)
return a:lower() < b:lower()
end)
return names
end
assert(players or type(o.Options) == "table", "Zentynal: Dropdown needs Options")
assert(not (players and o.Default ~= nil), "Zentynal: a Players dropdown starts empty")
local options = if players then others() else table.clone(o.Options)
local multi = o.Multi == true
local allowNone = o.AllowNone == true or (players and o.AllowNone ~= false)
if multi and o.Default then
for _, v in ipairs(o.Default) do
assert(table.find(options, v), ("Zentynal: %q is not an option of %s"):format(tostring(v), flag))
end
end
local default = fitDropdown(options, multi, allowNone, if o.Default ~= nil then o.Default elseif multi then {} else false)
if default == nil and o.Default == nil then
default = options[1]
end
assert(default ~= nil, ("Zentynal: Default of %s is not one of its Options"):format(flag))
local el = newElement(flag, default, o.Callback)
local row, title, marker, rs = rowBase(self, o, "dropdown", el)
el.marker = marker
reserve(title, 150)
local box = new("Frame", {
Parent = row,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -14, 0.5, 0),
Size = UDim2.fromOffset(128, 26),
BackgroundColor3 = T.chip,
BorderSizePixel = 0,
ZIndex = 8,
})
corner(box, 6)
stroke(box, T.line, 1, 0)
rs.anchorLock(box, 149)
local t = label(box, Hoisted.dropdownText(options, multi, default, o.Empty), FS.desc, T.ink, Enum.FontWeight.Medium, 9)
t.Position = UDim2.fromOffset(11, 0)
t.Size = UDim2.new(1, -34, 1, 0)
local chev = Icons.draw(box, "chevron", T.dim, T.chip, 0, 0, 9, IC.chev)
chev.Position = UDim2.new(1, -25, 0.5, -9)
Hoisted.SKIN.attach("box", box)
local dd: Dropdown
dd = {
box = box,
chev = chev,
options = options,
multi = multi,
allowNone = allowNone,
value = copy(default),
refresh = function()
t.Text = Hoisted.dropdownText(dd.options, dd.multi, dd.value, o.Empty)
end,
changed = function()
publish(el, dd.value)
end,
}
local b = hit(box, 10)
hoverTint(box, b, 0)
MOTION.press(box, b)
b.MouseButton1Click:Connect(function()
Hoisted.openDropdown(dd)
end)
local function apply(v: any)
local before = dd.value
dd.value = v
dd.refresh()
if ddCurrent == dd then
Hoisted.openDropdown(dd, true)
end
if not sameValue(before, v) then
dd.changed()
end
end
function el:SetOptions(list: { string })
dd.options = table.clone(list)
local v = fitDropdown(dd.options, multi, allowNone, dd.value)
if v == nil then
v = if allowNone or #dd.options == 0 then false else dd.options[1]
end
apply(v)
end
if players then
local joined = Players.PlayerAdded:Connect(function()
el:SetOptions(others())
end)
local left = Players.PlayerRemoving:Connect(function(p)
el:SetOptions(others(p))
end)
table.insert(APP.conns, joined)
table.insert(APP.conns, left)
table.insert(rs.undo, function()
joined:Disconnect()
left:Disconnect()
end)
end
return expose(el, function(v)
local fitted = fitDropdown(dd.options, multi, allowNone, v)
if fitted == nil then
return false
end
apply(fitted)
return true
end)
end
function Card:Colour(o)
local flag = flagFor(self, o)
local default = o.Default or Color3.new(1, 1, 1)
assert(typeof(default) == "Color3", "Zentynal: Colour Default must be a Color3")
local alpha = o.Transparency
assert(
alpha == nil or (type(alpha) == "number" and alpha >= 0 and alpha <= 1),
"Zentynal: Colour Transparency is a number from 0 to 1"
)
local cb, alphaEl = o.Callback, nil
local el = newElement(flag, default, if cb and alpha
then function(c)
cb(c, alphaEl.Value)
end
else cb)
local row, title, marker, rs = rowBase(self, o, "colour", el)
el.marker = marker
reserve(title, 118)
local sw = new("Frame", {
Parent = row,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -14, 0.5, 0),
Size = UDim2.fromOffset(44, 24),
BackgroundColor3 = default,
BorderSizePixel = 0,
ZIndex = 8,
})
corner(sw, 6)
stroke(sw, T.line, 1, 0)
rs.anchorLock(sw, 65)
sw:SetAttribute("KeepColour", true)
sw.BackgroundTransparency = alpha or 0
if alpha then
alphaEl = newElement(flag .. ".Transparency", alpha, cb and function(t)
cb(el.Value, t)
end)
end
local function set(c: Color3, _: any, t: number?)
if hex(c) ~= hex(el.Value) then
sw.BackgroundColor3 = c
publish(el, c)
end
if alphaEl and t and t ~= alphaEl.Value then
sw.BackgroundTransparency = t
publish(alphaEl, t)
end
if alphaEl then
marker.Visible = hex(el.Value) ~= hex(el.Default) or alphaEl.Value ~= alphaEl.Default
end
end
local swHit = hit(sw, 10)
MOTION.press(sw, swHit)
swHit.Activated:Connect(function()
Hoisted.openPicker(sw, { el.Value }, set, alphaEl and alphaEl.Value)
end)
if alphaEl then
el.Transparency = expose(alphaEl, function(v)
if type(v) ~= "number" or not (v >= 0 and v <= 1) then
return false
end
set(el.Value, nil, v)
return true
end)
end
return expose(el, function(v)
if typeof(v) ~= "Color3" then
return false
end
set(v)
return true
end)
end
function Card:Keybind(o)
local flag = flagFor(self, o)
local default = if o.Default == nil then false else o.Default
assert(default == false or validKey(default), ("Zentynal: %q is not a key name"):format(tostring(default)))
local el = newElement(flag, default, o.Changed)
local row, title, marker, rs = rowBase(self, o, "keybind", el)
el.marker = marker
reserve(title, 118)
local action = o.Callback
local bind: Bind = {
key = default or nil,
held = false,
down = function()
if action then
task.spawn(action)
end
end,
rs = rs,
}
table.insert(BINDS, bind)
local setKey, chip = Hoisted.makeBindChip(row, bind, 14, function(key)
publish(el, key or false)
end)
rs.anchorLock(chip, 47)
return expose(el, function(v)
if v ~= false and not validKey(v) then
return false
end
setKey(v or nil)
return true
end)
end
function Card:Button(o)
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: elements need a Name")
assert(o.Icon == nil or Icons.exists(o.Icon), ("Zentynal: unknown icon %q"):format(tostring(o.Icon)))
local text = o.Text or "Run"
local api = {}
local row, title, _, rs = rowBase(self, o, "button", api)
reserve(title, 130)
local box = new("Frame", {
Parent = row,
Name = "Button",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -14, 0.5, 0),
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
ZIndex = 8,
})
corner(box, 6)
local boxStroke = stroke(box, T.line, 1, if o.Primary then 1 else 0)
if o.Primary then
accentFill(box, 0)
end
rs.anchorLock(box, 69)
local content = new("Frame", {
Parent = box,
Name = "Content",
BackgroundTransparency = 1,
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
ZIndex = 9,
})
new("UIListLayout", {
Parent = content,
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 6),
})
local pad = new("UIPadding", { Parent = content, PaddingRight = UDim.new(0, 12) })
local rest = if o.Primary then T.onAccent else T.dim
local glyph = o.Icon and Icons.draw(content, o.Icon, rest, nil, 0, 0, 9, 16)
local warn = Icons.draw(content, "warning", rest, nil, 0, 0, 9, 16)
warn.Visible = false
local t = new("TextLabel", {
Parent = content,
BackgroundTransparency = 1,
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
FontFace = PF(Enum.FontWeight.SemiBold),
TextSize = FS.chip,
TextColor3 = if o.Primary then T.onAccent else T.ink,
Text = text,
LayoutOrder = 2,
ZIndex = 9,
})
local bar = new("Frame", {
Parent = box,
Name = "Countdown",
Visible = false,
Position = UDim2.new(0, 7, 1, -5),
Size = UDim2.new(1, -14, 0, 2),
BorderSizePixel = 0,
ZIndex = 9,
})
corner(bar, 1)
Hoisted.SKIN.attach("button", box, { primary = o.Primary == true, label = t })
local function padLeft()
pad.PaddingLeft = UDim.new(0, if glyph or warn.Visible then 9 else 12)
end
padLeft()
local hovered, armed, token = false, false, 0
local countdown: Tween? = nil
local function paintGlyph()
local lit = (hovered or armed) and not o.Primary
local c = if lit then accentInk() elseif o.Primary then T.onAccent else T.dim
if glyph then
Icons.recolour(glyph, c)
end
Icons.recolour(warn, c)
end
if o.Primary then
onAccent(function()
t.TextColor3 = T.onAccent
paintGlyph()
end)
end
local function arm(on: boolean)
armed = on
local _, size = MOTION.rest(box)
box.Size = UDim2.fromOffset(if on then math.ceil(size.X / rootScale.Scale) else 0, 26)
t.Text = if on then "Confirm" else text
boxStroke.Color = if on then accentInk() else T.line
boxStroke.Transparency = if on or not o.Primary then 0 else 1
if glyph then
glyph.Visible = not on
end
warn.Visible = on
padLeft()
paintGlyph()
if countdown then
countdown:Cancel()
countdown = nil
end
bar.Visible = on
if on then
bar.BackgroundColor3 = if o.Primary then T.onAccent else accentInk()
bar.Size = UDim2.new(1, -14, 0, 2)
countdown = TweenService:Create(bar, TweenInfo.new(3, Enum.EasingStyle.Linear), {
Size = UDim2.new(0, 0, 0, 2),
})
countdown:Play()
end
end
local b = hit(box, 10)
MOTION.press(box, b)
b.MouseEnter:Connect(function()
hovered = true
paintGlyph()
TweenService:Create(box, QUICK, if o.Primary
then { BackgroundTransparency = 0.2 }
else { BackgroundColor3 = T.hover }):Play()
end)
b.MouseLeave:Connect(function()
hovered = false
if armed then
arm(false)
end
paintGlyph()
TweenService:Create(box, QUICK, if o.Primary
then { BackgroundTransparency = 0 }
else { BackgroundColor3 = T.ctrl }):Play()
end)
b.Activated:Connect(function()
if o.Confirm and not armed then
arm(true)
token += 1
local mine = token
task.delay(3, function()
if armed and token == mine then
arm(false)
end
end)
return
end
if armed then
arm(false)
end
if o.Callback then
task.spawn(o.Callback)
end
end)
function api:SetText(s: string)
text = s
if not armed then
t.Text = s
end
end
return api
end
function Card:Textbox(o)
local flag = flagFor(self, o)
local numeric, live, max = o.Numeric == true, o.Live == true, o.MaxLength
local clear = o.ClearTextOnFocus == true
assert(
max == nil or (type(max) == "number" and max >= 1 and max == math.floor(max)),
"Zentynal: MaxLength is a whole number of characters"
)
local default = if o.Default ~= nil then o.Default elseif numeric then 0 else ""
assert(
type(default) == (if numeric then "number" else "string"),
"Zentynal: Textbox Default must be a " .. (if numeric then "number" else "string")
)
local el = newElement(flag, default, o.Callback)
local row, title, marker, rs = rowBase(self, o, "textbox", el)
el.marker = marker
reserve(title, 186)
local field = new("Frame", {
Parent = row,
Name = "Field",
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -14, 0.5, 0),
Size = UDim2.fromOffset(160, 26),
BackgroundColor3 = T.ctrl,
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 8,
})
corner(field, 6)
local fieldStroke = stroke(field, T.line, 1, 0)
Hoisted.SKIN.attach("box", field)
rs.anchorLock(field, 181)
local box = new("TextBox", {
Parent = field,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
TextXAlignment = Enum.TextXAlignment.Left,
FontFace = PF(Enum.FontWeight.Regular),
TextSize = FS.desc,
TextColor3 = T.ink,
PlaceholderText = o.Placeholder or "",
PlaceholderColor3 = T.faint,
ClearTextOnFocus = clear,
Text = tostring(default),
ZIndex = 9,
})
new("UIPadding", { Parent = box, PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
local function fit(s: string): string
local cut = max and utf8.offset(s, max + 1)
return if cut then string.sub(s, 1, cut - 1) else s
end
local function parse(s: string): any
if not numeric then
return fit(s)
end
local n = tonumber(s)
return if n and n == n and math.abs(n) ~= math.huge then n else nil
end
local function set(v: any)
box.Text = tostring(v)
if v ~= el.Value then
publish(el, v)
end
end
local typed = box.Text
box.Focused:Connect(function()
fieldStroke.Color = accentInk()
typed = if clear then "" else box.Text
end)
box.FocusLost:Connect(function(enter: boolean)
fieldStroke.Color = T.line
local v = parse(box.Text)
if v == nil or (clear and box.Text == "" and not enter) then
box.Text = tostring(el.Value)
else
set(v)
end
end)
if max or numeric or live then
box:GetPropertyChangedSignal("Text"):Connect(function()
if not box:IsFocused() then
return
end
local s = fit(box.Text)
if numeric and not string.match(s, "^%-?%d*%.?%d*$") then
s = typed
end
if s ~= box.Text then
box.Text = s
return
end
typed = s
local v = live and not (clear and s == "") and parse(s)
if v ~= nil and v ~= false and v ~= el.Value then
publish(el, v)
end
end)
end
return expose(el, function(v)
if numeric and type(v) == "string" then
v = parse(v)
end
if type(v) ~= (if numeric then "number" else "string") or v ~= v or v == math.huge or v == -math.huge then
return false
end
set(if numeric then v else fit(v))
return true
end)
end
function Card:Label(o)
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: elements need a Name")
local api = {}
local row, title, _, rs = rowBase(self, o, "label", api)
title.Size = UDim2.new(0.55, -14, 0, 17)
title.TextColor3 = T.dim
local value = label(row, tostring(o.Text or ""), FS.row, T.ink, Enum.FontWeight.SemiBold, 7)
value.Name = "Value"
value.AnchorPoint = Vector2.new(1, 0.5)
value.Position = UDim2.new(1, -14, 0.5, 0)
value.Size = UDim2.new(0.45, -14, 0, 18)
value.TextXAlignment = Enum.TextXAlignment.Right
rs.onLock(function(locked: boolean)
local x = if locked then -38 else -14
value.Position = UDim2.new(1, x, 0.5, 0)
value.Size = UDim2.new(0.45, x, 0, 18)
end)
function api:SetText(s: any)
value.Text = tostring(s)
end
return api
end
function Card:Stats(list: { any }): { any }
self.rows += 1
local lines = math.ceil(#list / 2)
local row = new("Frame", { Parent = self.body, Name = "Stats", LayoutOrder = self.rows, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, lines * 74 + 6), ZIndex = 6 })
new("UIPadding", { Parent = row, PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 5) })
new("UIGridLayout", { Parent = row, CellSize = UDim2.new(0.5, -4, 0, 66), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder })
local out = {}
for i, s in ipairs(list) do
local tile = new("Frame", { Parent = row, Name = "Stat_" .. s.Name, LayoutOrder = i, BackgroundColor3 = T.track, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 6 })
corner(tile, R)
stroke(tile, T.line, 1, 0.35)
local name = label(tile, s.Name, 12, T.dim, Enum.FontWeight.Medium, 3)
name.Position, name.Size = UDim2.fromOffset(12, 9), UDim2.new(1, -20, 0, 14)
local num = label(tile, tostring(s.Text or "-"), 25, T.ink, Enum.FontWeight.Bold, 3)
num.Position, num.Size = UDim2.fromOffset(11, 27), UDim2.new(1, -16, 0, 28)
local unit = label(tile, s.Unit or "", 12, T.faint, Enum.FontWeight.SemiBold, 3)
unit.Size = UDim2.fromOffset(60, 16)
local function seat()
unit.Position = UDim2.fromOffset(16 + math.ceil(num.TextBounds.X / math.max(0.01, rootScale.Scale)), 36)
end
num:GetPropertyChangedSignal("TextBounds"):Connect(seat)
seat()
local api, points = {}, {}
function api:SetText(v: any, u: string?)
num.Text = tostring(v)
if u then
unit.Text = u
end
end
if s.Graph then
local plot = new("Frame", { Parent = tile, BackgroundTransparency = 1, Position = UDim2.new(0.55, 0, 0, 10), Size = UDim2.new(0.45, 0, 1, -20), ZIndex = 1 })
local path = new("Path2D", { Parent = plot, Thickness = 2, ZIndex = 1 })
onAccent(function()
path.Color3 = Hoisted.boxHue(i)
end)
function api:Push(n: number)
table.insert(points, n)
if #points > 24 then
table.remove(points, 1)
end
if #points < 2 then
return
end
local lo, hi = math.huge, -math.huge
for _, p in ipairs(points) do
lo, hi = math.min(lo, p), math.max(hi, p)
end
local span = math.max(hi - lo, hi * 0.25, 1)
local mid = (hi + lo) / 2
local cps = {}
for k, p in ipairs(points) do
cps[k] = Path2DControlPoint.new(UDim2.fromScale((k - 1) / (#points - 1), 0.5 - (p - mid) / span * 0.8))
end
path:SetControlPoints(cps)
end
end
out[i] = api
end
return out
end
function Card:Order(o)
assert(type(o) == "table" and type(o.Name) == "string", "Zentynal: elements need a Name")
self.rows += 1
local PITCH = if APP.mobile then 42 else 36
local holder = new("Frame", { Parent = self.body, Name = "Order_" .. o.Name, LayoutOrder = self.rows, BackgroundTransparency = 1, ZIndex = 6 })
local list: { any } = {}
local held: any = nil
local api = {}
function api:Get(): { string }
local ids = {}
for i, r in ipairs(list) do
ids[i] = r.id
end
return ids
end
local function settle(glide: boolean)
for i, r in ipairs(list) do
r.num.Text = tostring(i)
local at = UDim2.fromOffset(10, 6 + (i - 1) * PITCH)
if held and held.row == r then
continue
elseif glide then
TweenService:Create(r.frame, MOTION.enter, { Position = at }):Play()
else
r.frame.Position = at
end
end
holder.Size = UDim2.new(1, 0, 0, #list * PITCH + 8)
end
local function drop()
if not held then
return
end
local was, r = held, held.row
held = nil
if self.search then
self.search.scroller.ScrollingEnabled = true
end
r.frame.ZIndex = 6
r.ring.Color, r.ring.Transparency = T.line, 0.35
settle(true)
if o.Callback and table.concat(was.before, "\n") ~= table.concat(api:Get(), "\n") then
task.spawn(o.Callback, api:Get())
end
end
local function line(id: string, name: string): any
local frame = new("Frame", { Parent = holder, Name = "Line_" .. name, BackgroundColor3 = T.track, BorderSizePixel = 0, Size = UDim2.new(1, -20, 0, PITCH - 6), ZIndex = 6 })
corner(frame, 6)
local r: any = { id = id, name = name, frame = frame, ring = stroke(frame, T.line, 1, 0.35) }
local mid = (PITCH - 6) / 2
Icons.draw(frame, "grip", T.faint, nil, 7, mid - 7, 7, 14)
r.num = label(frame, "", FS.desc, T.dim, Enum.FontWeight.Bold, 7)
r.num.Position, r.num.Size = UDim2.fromOffset(28, mid - 9), UDim2.fromOffset(18, 18)
local title = label(frame, name, FS.row, T.ink, Enum.FontWeight.Medium, 7)
title.Position, title.Size = UDim2.fromOffset(48, mid - 9), UDim2.new(1, -164, 0, 18)
r.state = label(frame, "", FS.desc, T.dim, Enum.FontWeight.Medium, 7)
r.state.AnchorPoint = Vector2.new(1, 0)
r.state.Position, r.state.Size = UDim2.new(1, -11, 0, mid - 9), UDim2.fromOffset(104, 18)
r.state.TextXAlignment = Enum.TextXAlignment.Right
local b = hit(frame, 10)
hoverTint(frame, b, 0)
b.InputBegan:Connect(function(input)
local touch = input.UserInputType == Enum.UserInputType.Touch
if held or not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
return
elseif touch and input.Position.X > frame.AbsolutePosition.X + 48 * rootScale.Scale then
return
end
held = { row = r, input = input, grab = input.Position.Y - frame.AbsolutePosition.Y, before = api:Get() }
if self.search then
self.search.scroller.ScrollingEnabled = false
end
frame.ZIndex = 9
r.ring.Color, r.ring.Transparency = accentInk(), 0
end)
return r
end
table.insert(APP.conns, UserInputService.InputChanged:Connect(function(input)
if not held or not APP.pointerMove(held.input, input) then
return
end
local y = (input.Position.Y - holder.AbsolutePosition.Y - held.grab) / math.max(rootScale.Scale, 0.01)
y = math.clamp(y, 6, 6 + (#list - 1) * PITCH)
held.row.frame.Position = UDim2.fromOffset(10, y)
local to = math.floor((y - 6) / PITCH + 0.5) + 1
local at = table.find(list, held.row)
if to ~= at then
table.remove(list, at)
table.insert(list, to, held.row)
settle(true)
end
end))
table.insert(APP.conns, UserInputService.InputEnded:Connect(function(input)
if held and APP.pointerEnd(held.input, input) then
drop()
end
end))
function api:SetItems(items: { any })
if held then
return
end
local old = {}
for _, r in ipairs(list) do
old[r.id] = r
end
list = {}
for i, it in ipairs(items) do
local r = old[it.Id]
if not r or r.name ~= it.Name then
r = line(it.Id, it.Name)
else
old[it.Id] = nil
end
list[i] = r
end
for _, r in pairs(old) do
r.frame:Destroy()
end
settle(false)
end
function api:SetState(id: string, text: string, lit: boolean?)
for _, r in ipairs(list) do
if r.id == id then
r.state.Text = text
r.state.TextColor3 = if lit then accentInk() else T.dim
end
end
end
local entry = self.search and { name = o.Name, lname = string.lower(o.Name), ldesc = string.lower(o.Desc or ""), row = holder, card = self.search, order = #SEARCH + 1 }
if entry then
table.insert(SEARCH, entry)
end
rowLife(self, holder, entry, api, nil)
api:SetItems(o.Items or {})
return api
end
function Card:Paragraph(o)
assert(type(o) == "table" and type(o.Text) == "string", "Zentynal: a Paragraph needs Text")
self.rows += 1
local row = new("Frame", {
Parent = self.body,
Name = "Paragraph_" .. (o.Name or tostring(self.rows)),
LayoutOrder = self.rows,
BackgroundColor3 = T.hover,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 6,
})
local holder = new("Frame", {
Parent = row,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 6,
})
new("UIPadding", {
Parent = holder,
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 14),
PaddingTop = UDim.new(0, 10),
PaddingBottom = UDim.new(0, 12),
})
new("UIListLayout", { Parent = holder, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
if o.Name then
local t = label(holder, o.Name, FS.row, T.ink, Enum.FontWeight.Medium, 7)
t.Size = UDim2.new(1, 0, 0, 17)
end
local body = label(holder, o.Text, FS.desc, T.dim, Enum.FontWeight.Regular, 7)
body.LayoutOrder = 1
body.Size = UDim2.new(1, 0, 0, 0)
body.AutomaticSize = Enum.AutomaticSize.Y
body.TextWrapped = true
body.TextTruncate = Enum.TextTruncate.None
body.TextYAlignment = Enum.TextYAlignment.Top
body.LineHeight = 1.15
new("UIPadding", { Parent = body, PaddingLeft = UDim.new(0, 2) })
local entry = self.search
and {
name = o.Name or (string.sub(o.Text, 1, 40) .. if #o.Text > 40 then "…" else ""),
lname = string.lower(o.Name or ""),
ldesc = string.lower(o.Text),
row = row,
card = self.search,
order = #SEARCH + 1,
}
if entry then
table.insert(SEARCH, entry)
end
local api = {
SetText = function(_, s: string)
body.Text = s
end,
}
rowLife(self, row, entry, api, nil)
return api
end
function Card:Divider(o)
o = o or {}
assert(o.Text == nil or type(o.Text) == "string", "Zentynal: a Divider's Text is a string")
self.rows += 1
local row = new("Frame", {
Parent = self.body,
Name = "Heading_" .. tostring(self.rows),
LayoutOrder = self.rows,
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 6,
})
local t = label(row, o.Text or "", FS.section, T.dim, Enum.FontWeight.Bold, 7)
t.Position = UDim2.fromOffset(14, 12)
t.Size = UDim2.new(1, -28, 0, 16)
local function size()
row.Size = UDim2.new(1, 0, 0, if t.Text ~= "" then 32 else 12)
end
size()
local api = {
SetText = function(_, s: string)
t.Text = s
size()
end,
}
rowLife(self, row, nil, api, nil)
return api
end
function Library:SetAccent(a1: Color3, a2: Color3)
setAccent(a1, a2)
end
function Library:SetFlag(flag: string, v: any): boolean
local set = SETTERS[flag]
return set ~= nil and select(2, pcall(set, v)) == true
end
function Library:Value(flag: string, default: any, callback: ((any) -> ())?): any
local el = newElement(flag, default, callback)
return expose(el, function(v)
if type(v) ~= type(default) then
return false
end
publish(el, v)
return true
end)
end
function Library:ReadFlags(prefix: string): { [string]: any }
local out = {}
for flag, v in pairs(Library.Flags) do
if string.sub(flag, 1, #prefix) == prefix and not string.match(flag, "%.Bind$") then
out[flag] = encodeValue(v)
end
end
return out
end
function Library:WriteFlags(values: { [string]: any }): (number, number)
local done, skipped = 0, 0
for flag, raw in pairs(values) do
local v = decodeValue(raw)
if v ~= nil and Library:SetFlag(flag, v) then
done += 1
else
skipped += 1
end
end
return done, skipped
end
function Library:OnToggle(fn: (boolean) -> ())
table.insert(Hoisted.toggleFns, fn)
end
function Library:OnUnload(fn: () -> ())
table.insert(UNLOAD_FNS, fn)
end
APP.shown = true
Hoisted.toggleFns = {}
function Library:Toggle(open: boolean?)
if open == nil then
open = not APP.shown
end
if open == APP.shown then
return
end
APP.shown = open
Hoisted.SOUND.play(if open then "windowopen" else "windowclose")
for _, fn in ipairs(Hoisted.toggleFns) do
pcall(fn, open)
end
if Hoisted.CURSOR then
Hoisted.CURSOR.refresh()
end
if not open then
closeDropdown()
closePicker()
closeSearch()
end
MOTION.pop(root, popScale, open, function()
if not APP.shown then
root.Visible = false
end
end)
end
do
local SIZE = 48
local button = new("Frame", {
Parent = screen,
Name = "ZentynalMobileToggle",
Visible = false,
Size = UDim2.fromOffset(SIZE, SIZE),
BorderSizePixel = 0,
ZIndex = 60,
})
corner(button, -1)
accentFill(button, 12)
stroke(button, T.white, 2, 0.7)
local okMark, mark = pcall(Icons.draw, button, "zentynal-mark", T.white, nil, 10, 10, 62, 28)
if not okMark or not mark then
new("TextLabel", {
Parent = button,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
FontFace = PF(Enum.FontWeight.Bold),
TextSize = 22,
TextColor3 = T.white,
Text = "S",
ZIndex = 62,
})
end
local tap = hit(button, 63, "Hit")
local dragging: InputObject? = nil
local startMouse, startPos, moved = nil, nil, false
local function place(x: number, y: number)
local area = screen.AbsoluteSize
if area.X <= 0 or area.Y <= 0 then
return
end
button.Position = UDim2.fromOffset(
math.clamp(math.floor(x + 0.5), 0, math.max(0, area.X - SIZE)),
math.clamp(math.floor(y + 0.5), 0, math.max(0, area.Y - SIZE))
)
end
local function refreshButton()
button.Visible = APP.mobile
and screen.Enabled
and screen:FindFirstChild("Loader") == nil
and not Library.Unloaded
end
table.insert(APP.conns, tap.InputBegan:Connect(function(input)
if dragging then
return
end
if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = input
startMouse = input.Position
startPos = button.AbsolutePosition - screen.AbsolutePosition
moved = false
end
end))
table.insert(APP.conns, UserInputService.InputChanged:Connect(function(input)
if not dragging or not APP.pointerMove(dragging, input) then
return
end
local d = input.Position - startMouse
if not moved and d.Magnitude > 8 then
moved = true
end
if not moved then
return
end
place(startPos.X + d.X, startPos.Y + d.Y)
end))
table.insert(APP.conns, UserInputService.InputEnded:Connect(function(input)
if not dragging or not APP.pointerEnd(dragging, input) then
return
end
local wasTap = not moved
dragging = nil
moved = false
if wasTap then
Library:Toggle()
end
end))
table.insert(APP.conns, screen:GetPropertyChangedSignal("Enabled"):Connect(refreshButton))
table.insert(APP.conns, screen.ChildAdded:Connect(function(c)
if c.Name == "Loader" then
refreshButton()
end
end))
table.insert(APP.conns, screen.ChildRemoved:Connect(function(c)
if c.Name == "Loader" then
refreshButton()
end
end))
table.insert(APP.conns, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
place(button.Position.X.Offset, button.Position.Y.Offset)
end))
local okInset, inset = pcall(function()
return game:GetService("GuiService"):GetGuiInset()
end)
button.Position = UDim2.fromOffset(12, math.max(if okInset then inset.Y else 0, 58) + 12)
refreshButton()
end
do
local Lighting = game:GetService("Lighting")
local NAME = "ZentynalBlur" .. HttpService:GenerateGUID(false)
local tray = segment.Parent :: Frame
local on, bound, active = false, false, false
local dof: DepthOfFieldEffect? = nil
local paused: { [Instance]: boolean } = {}
local parts: { [GuiObject]: { part: Part, mesh: BlockMesh } } = {}
local PART_SIZE = 0.01
local wants: { [GuiObject]: () -> boolean } = {
[win] = function()
return true
end,
[side] = function()
return side.Parent == root
end,
[tray] = function()
return tray.Parent == root
end,
}
local function nearPlane(cam: Camera): number
local ok, z = pcall(function()
return cam.NearPlaneZ
end)
if ok and type(z) == "number" and z <= 0 then
return z
end
return -0.1
end
local function parentTo(inst: Instance, p: Instance?): boolean
return (pcall(function()
inst.Parent = p
end))
end
local function setActive(want: boolean)
if want == active then
return
end
active = want
if want then
local cam = workspace.CurrentCamera
for _, list in ipairs({ Lighting:GetChildren(), if cam then cam:GetChildren() else {} }) do
for _, e in ipairs(list) do
if e:IsA("DepthOfFieldEffect") and e ~= dof and e.Enabled then
paused[e] = true
e.Enabled = false
end
end
end
if not (dof and parentTo(dof, Lighting)) then
dof = new("DepthOfFieldEffect", { Name = NAME, FarIntensity = 0, InFocusRadius = 0, NearIntensity = 1, FocusDistance = 0.25 })
parentTo(dof :: any, Lighting)
end
else
for e in pairs(paused) do
pcall(function()
e.Enabled = true
end)
end
table.clear(paused)
if dof and not parentTo(dof, nil) then
dof = nil
end
for f, e in pairs(parts) do
if not parentTo(e.part, nil) then
parts[f] = nil
end
end
end
end
local function newPart(): { part: Part, mesh: BlockMesh }
local part = new("Part", {
Name = NAME,
Material = Enum.Material.Glass,
Color = Color3.new(0, 0, 0),
Transparency = 1 - 1e-7,
Size = Vector3.new(PART_SIZE, PART_SIZE, PART_SIZE),
Anchored = true,
CanCollide = false,
CastShadow = false,
})
part.CanQuery, part.CanTouch = false, false
local mesh = new("BlockMesh", { Parent = part })
return { part = part, mesh = mesh }
end
local function place(e: { part: Part, mesh: BlockMesh }, cam: Camera, f: GuiObject, nz: number)
local inset = math.ceil(R * 0.3 * rootScale.Scale)
local a = f.AbsolutePosition + Vector2.new(inset, inset)
local b = f.AbsolutePosition + f.AbsoluteSize - Vector2.new(inset, inset)
local cf = cam.CFrame
local normal = cf.LookVector
local planePos = cf.Position + normal * (0.05 - nz)
local function onPlane(x: number, y: number): Vector3
local ray = cam:ScreenPointToRay(x, y)
local den = normal:Dot(ray.Direction)
if math.abs(den) < 1e-6 then
return planePos
end
local t = (planePos - ray.Origin):Dot(normal) / den
return ray.Origin + ray.Direction * t
end
local p0 = cf:PointToObjectSpace(onPlane(a.X, a.Y))
local p1 = cf:PointToObjectSpace(onPlane(b.X, b.Y))
e.part.CFrame = cf
e.mesh.Offset = (p0 + p1) / 2
e.mesh.Scale = Vector3.new(math.abs(p1.X - p0.X), math.abs(p1.Y - p0.Y), 0) / PART_SIZE
return parentTo(e.part, cam)
end
local function step()
local cam = workspace.CurrentCamera
local want = on and GLASS.t > 0 and APP.shown and root.Visible and cam ~= nil
setActive(want)
if not want then
return
end
local nz = nearPlane(cam)
if dof then
dof.Enabled = true
dof.FarIntensity = 0
dof.InFocusRadius = 0
dof.NearIntensity = 1
dof.FocusDistance = 0.25 - nz
if dof.Parent ~= Lighting and not parentTo(dof, Lighting) then
dof = nil
active = false
end
end
for f, wanted in pairs(wants) do
local e = parts[f]
if wanted() and f.Visible then
e = e or newPart()
parts[f] = e
if not place(e, cam, f, nz) then
parts[f] = nil
end
elseif e and not parentTo(e.part, nil) then
parts[f] = nil
end
end
end
function GLASS.blur(want: boolean)
on = want
if want and not bound then
bound = true
RunService:BindToRenderStep(NAME, Enum.RenderPriority.Camera.Value + 1, step)
elseif not want and bound then
bound = false
RunService:UnbindFromRenderStep(NAME)
setActive(false)
end
end
Library:OnUnload(function()
GLASS.blur(false)
for _, e in pairs(parts) do
e.part:Destroy()
end
if dof then
dof:Destroy()
end
end)
end
do
local KINDS = {
Info = { glyph = "info", duration = 5 },
Success = {
glyph = "success",
duration = 5,
a = Color3.fromHex("22C77A"),
b = Color3.fromHex("0E9AA7"),
la = Color3.fromHex("16804E"),
lb = Color3.fromHex("0B7680"),
},
Warning = {
glyph = "warning",
duration = 8,
a = Color3.fromHex("FFA000"),
b = Color3.fromHex("FF5A1F"),
la = Color3.fromHex("996000"),
lb = Color3.fromHex("993613"),
},
Error = {
glyph = "error",
duration = 8,
a = Color3.fromHex("FF5A5F"),
b = Color3.fromHex("F03E6B"),
la = Color3.fromHex("993639"),
lb = Color3.fromHex("992844"),
},
}
local MAX, WIDTH = 3, 340
local SLIDE = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local stack: Frame? = nil
local live = {}
local order = 0
local function pair(a: Color3, b: Color3): ColorSequence
return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(1, b) })
end
local function darker(c: Color3): Color3
local h, s = c:ToHSV()
return Color3.fromHSV(h, s, 0.6)
end
local function makeStack(): Frame
local f = new("Frame", {
Parent = screen,
Name = "Toasts",
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, -24, 1, -24),
Size = UDim2.new(0, WIDTH, 1, -48),
BackgroundTransparency = 1,
ZIndex = 2,
})
new("UIListLayout", {
Parent = f,
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
Padding = UDim.new(0, 14),
})
Hoisted.followScale(f)
table.insert(
APP.conns,
RunService.Heartbeat:Connect(function(dt)
if screen.Enabled then
for i = #live, 1, -1 do
live[i].tick(dt)
end
end
end)
)
return f
end
function Library:Notify(o)
assert(type(o) == "table" and type(o.Title) == "string", "Zentynal: Notify needs a Title")
local kind = KINDS[o.Kind or "Info"]
assert(kind, "Zentynal: Kind is Info, Success, Warning or Error")
assert(o.Icon == nil or Icons.exists(o.Icon), ("Zentynal: unknown icon %q"):format(tostring(o.Icon)))
Hoisted.SOUND.play("notify" .. string.lower(tostring(o.Kind or "Info")))
local duration = if o.Duration ~= nil then o.Duration else kind.duration
assert(type(duration) == "number" and duration >= 0, "Zentynal: Duration is seconds, or 0 to stay")
stack = stack or makeStack()
local a, b = kind.a or T.a1, kind.b or T.a2
local ink = if not TH.isLight() then pair(a, b) else pair(kind.la or darker(a), kind.lb or darker(b))
order += 1
local slot = new("Frame", {
Parent = stack,
Name = "Toast",
LayoutOrder = order,
BackgroundTransparency = 1,
Size = UDim2.fromOffset(WIDTH, 0),
ZIndex = 2,
})
local toast = GLASS.add(new("Frame", {
Parent = slot,
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, WIDTH + 40, 1, 0),
Size = UDim2.fromOffset(WIDTH, 65),
BackgroundColor3 = T.card,
BorderSizePixel = 0,
ZIndex = 2,
}))
corner(toast, R)
stroke(toast, T.line, 1, 0)
halo(toast, b, R, 0.5, 3.5, 10, 2)
local hover = hit(toast, 3)
Hoisted.SKIN.attach("popup", toast, { frameZ = 2, radius = R, pieceName = "panel_soft", imageTr = 0.06 })
local glyph = Icons.draw(toast, o.Icon or kind.glyph, T.white, nil, 14, 14, 4, 24)
new("UIGradient", { Parent = glyph, Color = ink })
local content = new("Frame", {
Parent = toast,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ZIndex = 4,
})
new("UIPadding", {
Parent = content,
PaddingLeft = UDim.new(0, 50),
PaddingRight = UDim.new(0, 40),
PaddingTop = UDim.new(0, 14),
PaddingBottom = UDim.new(0, 15),
})
new("UIListLayout", { Parent = content, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) })
local title = label(content, o.Title, FS.card, T.white, Enum.FontWeight.SemiBold, 4)
title.Size = UDim2.fromOffset(0, 18)
title.AutomaticSize = Enum.AutomaticSize.X
new("UISizeConstraint", { Parent = title, MaxSize = Vector2.new(WIDTH - 90, 18) })
new("UIGradient", { Parent = title, Color = ink })
local body = label(content, o.Text or "", FS.desc, T.dim, Enum.FontWeight.Regular, 4)
body.LayoutOrder = 1
body.Visible = body.Text ~= ""
body.Size = UDim2.new(1, 0, 0, 0)
body.AutomaticSize = Enum.AutomaticSize.Y
body.TextWrapped = true
body.TextTruncate = Enum.TextTruncate.None
body.LineHeight = 1.15
new("UIPadding", { Parent = body, PaddingLeft = UDim.new(0, 2) })
local track = new("Frame", {
Parent = toast,
BackgroundTransparency = 1,
Position = UDim2.new(0, 14, 1, -8),
Size = UDim2.new(1, -28, 0, 2),
ZIndex = 4,
})
local bar = new("Frame", {
Parent = track,
Visible = duration > 0,
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 4,
})
corner(bar, 1)
new("UIGradient", { Parent = bar, Color = ink })
local closeBox = new("Frame", {
Parent = toast,
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -8, 0, 8),
Size = UDim2.fromOffset(24, 24),
ZIndex = 5,
})
local x = Icons.draw(closeBox, "close", T.dim, nil, 4, 4, 5, 16)
local closeHit = hit(closeBox, 6)
local grow = Instance.new("NumberValue")
local function fit()
local ch = math.floor(content.AbsoluteSize.Y / rootScale.Scale + 0.5)
local h = math.max(65, ch)
local pad = math.floor((h - ch) / 2)
content.Position = UDim2.fromOffset(0, pad)
glyph.Position = UDim2.fromOffset(14, 14 + pad)
toast.Size = UDim2.fromOffset(WIDTH, h)
slot.Size = UDim2.fromOffset(WIDTH, math.ceil(grow.Value * h))
end
grow.Changed:Connect(fit)
content:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
TweenService:Create(grow, SLIDE, { Value = 1 }):Play()
TweenService:Create(toast, SLIDE, { Position = UDim2.new(0, 0, 1, 0) }):Play()
local state = { left = duration, hovered = false, closing = false }
function state.close()
if state.closing then
return
end
state.closing = true
table.remove(live, table.find(live, state))
TweenService:Create(toast, SLIDE, { Position = UDim2.new(0, WIDTH + 40, 1, 0) }):Play()
task.delay(SLIDE.Time, function()
local shrink = TweenService:Create(grow, SLIDE, { Value = 0 })
shrink.Completed:Connect(function()
slot:Destroy()
grow:Destroy()
end)
shrink:Play()
end)
end
function state.tick(dt: number)
if duration == 0 or state.hovered then
return
end
state.left -= dt
bar.Size = UDim2.fromScale(math.max(state.left, 0) / duration, 1)
if state.left <= 0 then
state.close()
end
end
hover.MouseEnter:Connect(function()
state.hovered = true
end)
hover.MouseLeave:Connect(function()
state.hovered = false
end)
closeHit.MouseEnter:Connect(function()
x.ImageColor3 = T.ink
end)
closeHit.MouseLeave:Connect(function()
x.ImageColor3 = T.dim
end)
closeHit.Activated:Connect(state.close)
table.insert(live, state)
if #live > MAX then
live[1].close()
end
return {
Close = function()
state.close()
end,
SetTitle = function(_, s: string)
title.Text = s
end,
SetText = function(_, s: string)
body.Text = s
body.Visible = s ~= ""
end,
}
end
end
function Library:Dialog(o)
assert(type(o) == "table" and type(o.Title) == "string", "Zentynal: a Dialog needs a Title")
assert(o.Text == nil or type(o.Text) == "string", "Zentynal: a Dialog's Text is a string")
local buttons = o.Buttons or { { Text = "OK", Primary = true } }
assert(type(buttons) == "table" and #buttons > 0, "Zentynal: a Dialog's Buttons is a list of buttons")
local veil = new("TextButton", {
Parent = root,
Name = "Dialog",
Visible = false,
Text = "",
AutoButtonColor = false,
BackgroundColor3 = T.black,
BackgroundTransparency = 0.45,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 80,
})
corner(veil, R)
local panel = new("Frame", {
Parent = veil,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(340, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = T.panel,
BorderSizePixel = 0,
ZIndex = 81,
})
corner(panel, R)
stroke(panel, T.line, 1, 0)
Hoisted.SKIN.attach("dialog", panel)
local scale = new("UIScale", { Parent = panel })
new("UIPadding", {
Parent = panel,
PaddingLeft = UDim.new(0, 16),
PaddingRight = UDim.new(0, 16),
PaddingTop = UDim.new(0, 14),
PaddingBottom = UDim.new(0, 14),
})
new("UIListLayout", { Parent = panel, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) })
local title = label(panel, o.Title, FS.card, T.ink, Enum.FontWeight.SemiBold, 82)
title.Size = UDim2.new(1, 0, 0, 20)
if o.Text then
local body = label(panel, o.Text, FS.desc, T.dim, Enum.FontWeight.Regular, 82)
body.LayoutOrder = 1
body.Size = UDim2.new(1, 0, 0, 0)
body.AutomaticSize = Enum.AutomaticSize.Y
body.TextWrapped = true
body.TextTruncate = Enum.TextTruncate.None
body.LineHeight = 1.15
end
local row = new("Frame", {
Parent = panel,
LayoutOrder = 2,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 36),
ZIndex = 82,
})
new("UIListLayout", {
Parent = row,
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Right,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 8),
})
local handle, closed = {}, false
function handle:Close()
if closed then
return
end
closed = true
MOTION.pop(veil, scale, false, function()
veil:Destroy()
end)
end
for i, b in ipairs(buttons) do
assert(type(b) == "table" and type(b.Text) == "string", "Zentynal: a Dialog button needs Text")
local box = new("Frame", {
Parent = row,
LayoutOrder = i,
Size = UDim2.fromOffset(0, 28),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundColor3 = if b.Primary then T.white else T.ctrl,
BorderSizePixel = 0,
ZIndex = 83,
})
corner(box, 6)
if b.Primary then
new("UIGradient", { Parent = box, Color = ColorSequence.new(T.a1, T.a2) })
else
stroke(box, T.line, 1, 0)
end
local t = label(box, b.Text, FS.desc, if b.Primary then T.onAccent else T.ink, Enum.FontWeight.Medium, 84)
t.Size = UDim2.fromOffset(0, 28)
t.AutomaticSize = Enum.AutomaticSize.X
new("UIPadding", { Parent = t, PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) })
Hoisted.SKIN.attach("button", box, { primary = b.Primary == true, label = t })
local h = hit(box, 85)
MOTION.press(box, h)
h.MouseEnter:Connect(function()
TweenService:Create(box, QUICK, if b.Primary
then { BackgroundTransparency = 0.2 }
else { BackgroundColor3 = T.hover }):Play()
end)
h.MouseLeave:Connect(function()
TweenService:Create(box, QUICK, if b.Primary
then { BackgroundTransparency = 0 }
else { BackgroundColor3 = T.ctrl }):Play()
end)
h.Activated:Connect(function()
if closed then
return
end
handle:Close()
if b.Callback then
task.spawn(b.Callback)
end
end)
end
MOTION.pop(veil, scale, true)
return handle
end
function Library:Unload()
if self.Unloaded then
return
end
self.Unloaded = true
if Hoisted.CURSOR then
Hoisted.CURSOR.release()
end
for _, b in ipairs(BINDS) do
release(b)
end
for _, fn in ipairs(UNLOAD_FNS) do
task.spawn(fn)
end
for _, c in ipairs(APP.conns) do
c:Disconnect()
end
screen:Destroy()
if _G.__Zentynal == self then
_G.__Zentynal = nil
end
local genv = (getgenv and getgenv()) or _G
if type(genv.Zentynal) == "table" and type(genv.Zentynal.loaded) == "table" then
genv.Zentynal.loaded = {}
end
end
local loadSettings, runAutoload
local function buildSettingsContent()
local filesOk = type(writefile) == "function"
and type(readfile) == "function"
and type(isfile) == "function"
and type(isfolder) == "function"
and type(makefolder) == "function"
and type(listfiles) == "function"
and type(delfile) == "function"
local SCALE_MIN = if APP.mobile then 30 else 75
local function configPath(name: string): string
return CONFIG.folder .. "/configs/" .. name .. ".json"
end
local function settingsPath(): string
return CONFIG.folder .. "/settings.json"
end
local function autoloadPath(): string
return CONFIG.folder .. "/autoload.txt"
end
local function ensureFolders()
for _, path in ipairs({ CONFIG.folder, CONFIG.folder .. "/configs" }) do
if not isfolder(path) then
makefolder(path)
end
end
end
local function migrateLegacy()
if CONFIG.folder ~= "Zentynal" or not filesOk or not isfolder("Exterium") then
return
end
pcall(function()
ensureFolders()
local function carry(from: string, to: string)
if isfile(from) and not isfile(to) then
writefile(to, readfile(from))
end
end
carry("Exterium/settings.json", "Zentynal/settings.json")
carry("Exterium/autoload.txt", "Zentynal/autoload.txt")
local ok, list = pcall(listfiles, "Exterium/configs")
if ok and type(list) == "table" then
for _, path in ipairs(list) do
local name = string.match(path, "[^/\\]+$")
if name then
carry(path, "Zentynal/configs/" .. name)
end
end
end
end)
end
local function isSetting(flag: string): boolean
return string.match(flag, "^Zentynal%.[^.]+$") ~= nil
end
local function saveConfig(name: string)
local flags = {}
for flag, v in pairs(Library.Flags) do
if not isSetting(flag) and not Hoisted.unsaved[flag] then
flags[flag] = encodeValue(v)
end
end
ensureFolders()
writefile(configPath(name), HttpService:JSONEncode({ version = 1, flags = flags }))
end
local function loadConfig(name: string, pending: boolean?): (number, number)
local data = HttpService:JSONDecode(readfile(configPath(name)))
if type(data) ~= "table" or type(data.flags) ~= "table" then
error("not an Zentynal config", 0)
end
local applied, skipped = 0, 0
for flag, raw in pairs(data.flags) do
local v = decodeValue(raw)
if type(flag) ~= "string" or isSetting(flag) or v == nil then
skipped += 1
elseif SETTERS[flag] then
if select(2, pcall(SETTERS[flag], v)) == true then
applied += 1
else
skipped += 1
end
elseif pending then
PENDING[flag] = v
else
skipped += 1
end
end
return applied, skipped
end
local function listConfigs(): { string }
local names = {}
local ok, files = pcall(listfiles, CONFIG.folder .. "/configs")
if ok and type(files) == "table" then
for _, path in ipairs(files) do
local name = configNameOf(path)
if name then
table.insert(names, name)
end
end
end
table.sort(names)
return names
end
local function readAutoload(): string?
local ok, text = pcall(readfile, autoloadPath())
local name = if ok and type(text) == "string" then sanitiseName(text) else ""
return if name ~= "" then name else nil
end
local function writeAutoload(name: string?)
ensureFolders()
if name then
writefile(autoloadPath(), name)
elseif isfile(autoloadPath()) then
delfile(autoloadPath())
end
end
local MENU_KEY = "RightShift"
local settingsReady, settingsQueued = false, false
local function saveSettingsSoon()
if not (filesOk and settingsReady) or settingsQueued then
return
end
settingsQueued = true
task.delay(1, function()
settingsQueued = false
pcall(function()
ensureFolders()
local kp = SPOT.want[KEYLIST.panel]
or Vector2.new(KEYLIST.panel.Position.X.Offset, KEYLIST.panel.Position.Y.Offset)
local ra1, ra2 = TH.resetAccent()
writefile(
settingsPath(),
HttpService:JSONEncode({
theme = if TH.family().name ~= TH.default then TH.family().name else nil,
light = if TH.isLight() then true else nil,
menuKey = if Library.Flags["Zentynal.MenuKey"] ~= MENU_KEY
then Library.Flags["Zentynal.MenuKey"]
else nil,
accent = if T.a1:ToHex() ~= ra1:ToHex() or T.a2:ToHex() ~= ra2:ToHex()
then { T.a1:ToHex(), T.a2:ToHex() }
else nil,
uiScale = if math.abs(rootScale.Scale - 1) > 0.001
then (APP.chosenScale or math.floor(rootScale.Scale * 100 + 0.5) / 100)
else nil,
transparency = if GLASS.t > 0 then math.floor(GLASS.t * 100 + 0.5) else nil,
blur = if Library.Flags["Zentynal.Blur"] then true else nil,
keybindList = if Library.Flags["Zentynal.KeybindList"] then true else nil,
sfx = Hoisted.SOUND.save(),
cursor = if Library.Flags["Zentynal.Cursor"] == false then false else nil,
keybindPos = if UDim2.fromOffset(kp.X, kp.Y) ~= KEYLIST.home then { kp.X, kp.Y } else nil,
layout = DOCK.save(),
locked = if APP.locked then true else nil,
kaitun = APP.hud.save(),
})
)
end)
end)
end
onAccent(saveSettingsSoon)
KEYLIST.dropped = saveSettingsSoon
DOCK.changed = saveSettingsSoon
APP.hud.changed = saveSettingsSoon
APP.hud.requestVisible = function(on: boolean)
SETTERS["Zentynal.Hud"](on)
end
local function settingsCard(k: number, name: string, icon: string, order: number)
local tab = SETTINGS_TABS[k]
local frame, body, expand = Hoisted.buildCard(tab.holder, name, icon, order)
GLASS.drop(frame)
return setmetatable({
body = body,
rows = 0,
path = "Zentynal",
search = {
path = tab.name .. " › " .. name,
lcard = string.lower(name),
scroller = tab.page,
expand = expand,
open = function()
setSettingsTab(k)
setSettingsOpen(true)
end,
},
}, Card)
end
local interfaceCard = settingsCard(1, "Interface", "monitor", 1)
interfaceCard:Keybind({
Name = "Menu key",
Desc = "Shows and hides the window",
Default = MENU_KEY,
Flag = "Zentynal.MenuKey",
Callback = function()
Library:Toggle()
end,
Changed = saveSettingsSoon,
})
local LIGHT_DESC = "The moon in the top bar flips it too"
local lightSwitch
local themePick = interfaceCard:Dropdown({
Name = "Theme",
Desc = "Colour family, in dark or light",
Options = TH.names,
Default = TH.default,
Flag = "Zentynal.Theme",
Callback = function(v)
local hasLight = TH.variants[v .. " Light"] ~= nil
Hoisted.setTheme(if TH.isLight() and hasLight then v .. " Light" else v)
lightSwitch:SetDisabled(not hasLight)
lightSwitch:SetDesc(if hasLight then LIGHT_DESC else v .. " has no light twin")
if not hasLight then
lightSwitch:Set(false)
end
saveSettingsSoon()
end,
})
lightSwitch = interfaceCard:Toggle({
Name = "Light mode",
Desc = LIGHT_DESC,
Flag = "Zentynal.LightMode",
Callback = function(on)
local fam = themePick:Get()
if on and not TH.variants[fam .. " Light"] then
task.defer(lightSwitch.Set, lightSwitch, false)
return
end
Hoisted.setTheme(if on then fam .. " Light" else fam)
saveSettingsSoon()
end,
})
moonBtn.Hit.Activated:Connect(function()
local fam = themePick:Get()
if not TH.variants[fam .. " Light"] then
return Library:Notify({ Title = "Dark only", Text = fam .. " has no light twin" })
end
SETTERS["Zentynal.LightMode"](not TH.isLight())
end)
function Library:AddSkin(themeName: string, skin: any)
assert(not windowMade, "Zentynal: AddSkin goes before Window()")
local fam = TH.byName[themeName]
assert(fam, ("Zentynal: no theme named %q"):format(tostring(themeName)))
assert(type(skin) == "table" and type(skin.build) == "function", "Zentynal: AddSkin needs a skin with build(rec, env)")
fam.skin = skin
end
function Library:AddTheme(spec)
assert(not windowMade, "Zentynal: AddTheme goes before Window()")
assert(type(spec) == "table" and type(spec.Name) == "string", "Zentynal: AddTheme needs a Name")
local name = spec.Name
assert(name ~= "" and not TH.byName[name] and not TH.isLight(name), ("Zentynal: theme name %q is taken"):format(name))
assert(spec.Font == nil or type(spec.Font) == "string", "Zentynal: a theme's Font is a family name or content id")
local function colour(v: any, what: string): Color3
local c = if type(v) == "string" then select(2, pcall(Color3.fromHex, v)) else v
assert(typeof(c) == "Color3", ("Zentynal: %s of theme %s is not a colour"):format(what, name))
return c
end
local function roles(src: any, which: string)
assert(type(src) == "table", ("Zentynal: theme %s needs %s roles"):format(name, which))
local out, seen = {}, { ffffff = "white", ["000000"] = "black" }
for k in pairs(TH.variants[TH.names[1]]) do
local c = colour(src[k], which .. "." .. k)
local hex = c:ToHex():lower()
assert(not seen[hex], ("Zentynal: %s.%s of theme %s is the same as %s"):format(which, k, name, seen[hex] or ""))
seen[hex], out[k] = k, c
end
return out
end
local dark = roles(spec.Dark, "Dark")
local light = spec.Light ~= nil and roles(spec.Light, "Light")
assert(type(spec.Accent) == "table", ("Zentynal: theme %s needs an Accent pair"):format(name))
local a1, a2 = colour(spec.Accent[1], "Accent[1]"), colour(spec.Accent[2], "Accent[2]")
for _, v in ipairs({ dark, light or {} }) do
for k, c in pairs(v) do
local h = c:ToHex()
assert(h ~= a1:ToHex() and h ~= a2:ToHex(), ("Zentynal: %s of theme %s is its accent colour"):format(k, name))
end
end
local fontId = spec.Font and Fonts.id(spec.Font)
if fontId and not Fonts.loads(fontId) then
warn(("Zentynal: theme %s's font %q did not load; it uses the window's"):format(name, spec.Font))
fontId = nil
end
local sfx = Hoisted.SOUND.resolve(spec.Sfx)
TH.byName[name] = { name = name, accent = { a1:ToHex():upper(), a2:ToHex():upper() }, fontId = fontId, sfx = sfx }
TH.names[#TH.names + 1] = name
TH.variants[name] = dark
if light then
TH.variants[name .. " Light"] = light
end
themePick:SetOptions(TH.names)
end
do
local rest = 0
local scaleSlider: any
local function scaleTo(s: number, pivotX: number?)
local size = Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
local at = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)
local mid = at + size * rootScale.Scale / 2
local x = if pivotX then pivotX - (pivotX - at.X) * s / rootScale.Scale else mid.X - size.X * s / 2
root.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(mid.Y - size.Y * s / 2 + 0.5))
rootScale.Scale = s
keepOnScreen()
rest += 1
local mine = rest
task.delay(0.4, function()
if rest == mine then
Icons.setDensity(s, screen)
saveSettingsSoon()
end
end)
end
local function fitMobile(force: boolean?)
if not APP.mobile then
return
end
local s = screen.AbsoluteSize
if s.X <= 0 or s.Y <= 0 then
return
end
local rw = math.max(1, root.Size.X.Offset)
local rh = math.max(1, root.Size.Y.Offset)
local fit = math.clamp(math.min((s.X - 16) / rw, (s.Y - 16) / rh), SCALE_MIN / 100, 1)
local pct = math.floor(fit * 100 + 0.5)
local curPct = math.floor(rootScale.Scale * 100 + 0.5)
if force or APP.autoFit ~= nil then
APP.autoFit = pct / 100
scaleTo(pct / 100, nil)
local w = root.Size.X.Offset * rootScale.Scale
local h = root.Size.Y.Offset * rootScale.Scale
root.Position = UDim2.fromOffset(
math.max(0, math.floor((s.X - w) / 2 + 0.5)),
math.max(0, math.floor((s.Y - h) / 2 + 0.5))
)
keepOnScreen()
if scaleSlider then
scaleSlider:Set(pct)
end
else
local fits = math.max(SCALE_MIN, math.floor(math.min(s.X / rw, s.Y / rh) * 100))
if curPct > fits then
scaleTo(fits / 100, nil)
if scaleSlider then
scaleSlider:Set(fits)
end
end
end
end
APP.fitMobile = fitMobile
scaleSlider = interfaceCard:Slider({
Name = "UI scale",
Desc = "The window, toasts and keybind list",
Min = SCALE_MIN,
Max = 150,
Unit = "%",
Default = 100,
Flag = "Zentynal.UIScale",
Callback = function(v)
if APP.autoFit == nil or math.abs(v / 100 - APP.autoFit) > 0.005 then
APP.autoFit = nil
end
local room = screen.AbsoluteSize
local fits = math.max(SCALE_MIN, math.floor(math.min(room.X / root.Size.X.Offset, room.Y / root.Size.Y.Offset) * 100))
if v > fits then
SETTERS["Zentynal.UIScale"](fits)
return
end
local held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
local pointerX = if held then UserInputService:GetMouseLocation().X else APP.sliderDragX
APP.chosenScale = nil
scaleTo(v / 100, pointerX)
end,
})
function APP.fitPC()
local room, own = screen.AbsoluteSize, APP.chosenScale or rootScale.Scale
if APP.mobile or room.X <= 0 or room.Y <= 0 then
return
end
local w, h = DOCK.minSize()
local s = math.min(own, math.max(SCALE_MIN / 100, math.floor(math.min(room.X / w, room.Y / h) * 1000) / 1000))
APP.chosenScale = if s < own then own else nil
if s ~= rootScale.Scale then
scaleTo(s, nil)
if s < own then
local gap = (room - Vector2.new(root.Size.X.Offset, root.Size.Y.Offset) * s) / 2
root.Position = UDim2.fromOffset(math.max(0, math.floor(gap.X)), math.max(0, math.floor(gap.Y)))
keepOnScreen()
end
end
end
table.insert(APP.conns, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if APP.mobile and APP.fitMobile then
APP.fitMobile()
end
APP.fitPC()
end))
end
do
local blurSwitch
interfaceCard:Slider({
Name = "Transparency",
Desc = "Lets the game show through the window",
Min = 0,
Max = 80,
Unit = "%",
Default = 0,
Flag = "Zentynal.Transparency",
Callback = function(v)
GLASS.set(v / 100)
if blurSwitch then
blurSwitch:SetDisabled(v <= 0)
end
saveSettingsSoon()
end,
})
blurSwitch = interfaceCard:Toggle({
Name = "Blur",
Desc = "Blurs the game (quality 8+ required)",
Flag = "Zentynal.Blur",
Callback = function(on)
GLASS.blur(on)
saveSettingsSoon()
end,
})
blurSwitch:SetDisabled(GLASS.t <= 0)
end
interfaceCard:Button({
Name = "Accent",
Desc = "Back to this theme's accent",
Text = "Reset",
Icon = "reset",
Callback = function()
closePicker()
setAccent(TH.resetAccent())
end,
})
interfaceCard:Toggle({
Name = "Keybind list",
Desc = if APP.mobile then "Tappable list of key-bound toggles" else "Shows the bound toggles that are on",
Flag = "Zentynal.KeybindList",
Callback = function(on)
KEYLIST.setOn(on)
saveSettingsSoon()
end,
})
interfaceCard:Toggle({
Name = "Custom cursor",
Desc = "Arrow in your accent colour while the window is open (desktop only)",
Flag = "Zentynal.Cursor",
Default = true,
Callback = function(on)
Hoisted.CURSOR.setOn(on)
saveSettingsSoon()
end,
})
interfaceCard:Toggle({
Name = "Kaitun Card",
Desc = "Shows what a kaitun is doing, outside the window",
Flag = "Zentynal.Hud",
Default = true,
Callback = function(on)
APP.hud.setVisible(on)
saveSettingsSoon()
end,
})
local lockSwitch = interfaceCard:Toggle({
Name = "Lock layout",
Desc = "Holds the sidebar and tab strips where they are; the window still moves and resizes",
Flag = "Zentynal.LockLayout",
Callback = function(on)
DOCK.lock(on)
saveSettingsSoon()
end,
})
DOCK.pad.Hit.Activated:Connect(function()
lockSwitch:Set(not APP.locked)
end)
interfaceCard:Button({
Name = "Reset layout",
Desc = "Puts the sidebar, tabs and window size back",
Text = "Reset",
Icon = "reset",
Callback = DOCK.reset,
})
do
local SOUND = Hoisted.SOUND
local soundsOn = interfaceCard:Toggle({
Name = "Sounds",
Desc = "Menu open and close, switches and warnings",
Flag = "Zentynal.Sounds",
Default = true,
Callback = function(on)
SOUND.enabled = on
saveSettingsSoon()
end,
})
interfaceCard:Slider({
Name = "Volume",
Requires = soundsOn,
Min = 0,
Max = 100,
Step = 5,
Unit = "%",
Default = math.floor(SOUND.volume + 0.5),
Flag = "Zentynal.SoundVolume",
Callback = function(v)
SOUND.volume = v
saveSettingsSoon()
end,
})
end
local scriptCard = settingsCard(1, "Script", "zap", 2)
scriptCard:Button({
Name = "Unload",
Desc = "Removes the window and its binds",
Text = "Unload",
Icon = "power",
Confirm = true,
Callback = function()
Library:Unload()
end,
})
local configs = settingsCard(2, "Configs", "layers", 1)
local status = label(SETTINGS_TABS[2].holder, "", FS.desc, T.dim, Enum.FontWeight.Regular, 31)
status.LayoutOrder = 2
status.Size = UDim2.new(1, 0, 0, 18)
local function say(kind: string, title: string, detail: string?)
status.Text = if detail then title .. ": " .. detail else title
Library:Notify({ Title = title, Text = detail, Kind = kind })
end
local autoloadButton
local function paintAutoload()
local current = readAutoload()
local picked = Library.Flags["Zentynal.Config"]
autoloadButton:SetDesc(if current then current .. " loads on start" else "Nothing loads on start")
autoloadButton:SetText(if current and (not picked or picked == current) then "Clear" else "Set")
end
local configPick = configs:Dropdown({
Name = "Config",
Desc = "Saved in the script's folder",
Options = {},
AllowNone = true,
Flag = "Zentynal.Config",
Callback = function()
paintAutoload()
end,
})
local nameBox = configs:Textbox({
Name = "Name",
Desc = "Save under a new name",
Placeholder = "config name",
Flag = "Zentynal.ConfigName",
})
configs:Button({
Name = "Save",
Icon = "save",
Desc = "A new name, or over the selected config",
Text = "Save",
Primary = true,
Callback = function()
local name = sanitiseName(Library.Flags["Zentynal.ConfigName"])
if name == "" then
name = Library.Flags["Zentynal.Config"] or ""
end
if not filesOk then
return say("Warning", "Configs unavailable", "This executor has no file functions")
elseif name == "" then
return say("Warning", "Nothing to save", "Type a name, or pick a config to save over")
end
local ok, err = pcall(saveConfig, name)
if not ok then
return say("Error", "Save failed", tostring(err))
end
refreshConfigs()
SETTERS["Zentynal.Config"](name)
nameBox:Set("")
say("Success", "Config saved", name)
end,
})
configs:Button({
Name = "Load",
Icon = "folder",
Desc = "Applies the selected config",
Text = "Load",
Callback = function()
local name = Library.Flags["Zentynal.Config"]
if not (filesOk and name) then
return say("Warning", "Pick a config first")
end
local ok, applied, skipped = pcall(loadConfig, name)
if not ok then
return say("Error", "Load failed", tostring(applied))
end
say("Success", "Config loaded", ("%s: %d applied, %d skipped"):format(name, applied, skipped))
end,
})
configs:Button({
Name = "Delete",
Icon = "trash",
Desc = "Removes the selected config",
Text = "Delete",
Confirm = true,
Callback = function()
local name = Library.Flags["Zentynal.Config"]
if not (filesOk and name) then
return say("Warning", "Pick a config first")
end
local ok, err = pcall(function()
delfile(configPath(name))
if readAutoload() == name then
writeAutoload(nil)
end
end)
if not ok then
return say("Error", "Delete failed", tostring(err))
end
refreshConfigs()
say("Success", "Config deleted", name)
end,
})
autoloadButton = configs:Button({
Name = "Autoload",
Icon = "pin",
Desc = "Nothing loads on start",
Text = "Set",
Callback = function()
if not filesOk then
return say("Warning", "Configs unavailable", "This executor has no file functions")
end
local current = readAutoload()
local picked = Library.Flags["Zentynal.Config"]
local ok, err = pcall(function()
if current and (not picked or picked == current) then
writeAutoload(nil)
say("Success", "Autoload off")
elseif picked then
writeAutoload(picked)
say("Success", "Autoload set", picked .. " loads on start")
else
say("Warning", "Pick a config first")
end
end)
if not ok then
say("Error", "Autoload failed", tostring(err))
end
paintAutoload()
end,
})
refreshConfigs = function()
configPick:SetOptions(listConfigs())
paintAutoload()
end
loadSettings = function(default: string?)
migrateLegacy()
if default then
TH.default, themePick.Default = default, default
TH.defaultAccent = { TH.accent(TH.byName[default]) }
SETTERS["Zentynal.Theme"](default)
end
if T.a1 ~= TH.defaultAccent[1] or T.a2 ~= TH.defaultAccent[2] then
TH.scriptAccent = { T.a1, T.a2 }
end
local ok, data = pcall(function()
return HttpService:JSONDecode(readfile(settingsPath()))
end)
if ok and type(data) == "table" then
if type(data.theme) == "string" then
if TH.variants[data.theme] then
SETTERS["Zentynal.Theme"](TH.family(data.theme).name)
if TH.isLight(data.theme) then
SETTERS["Zentynal.LightMode"](true)
end
elseif data.theme == "Light" then
SETTERS["Zentynal.LightMode"](true)
end
end
if data.light == true then
SETTERS["Zentynal.LightMode"](true)
end
if type(data.accent) == "table" then
local ok1, a1 = pcall(Color3.fromHex, data.accent[1])
local ok2, a2 = pcall(Color3.fromHex, data.accent[2])
if ok1 and ok2 then
setAccent(a1, a2)
end
end
if data.menuKey ~= nil then
SETTERS["Zentynal.MenuKey"](data.menuKey)
end
DOCK.load(data.layout)
if data.locked == true then
SETTERS["Zentynal.LockLayout"](true)
end
local us = data.uiScale
if type(us) == "number" and us >= (SCALE_MIN / 100 - 0.0001) and us <= 1.5 then
local pct = math.floor(us * 100 + 0.5)
if not (APP.mobile and APP.autoFit and math.abs(us - APP.autoFit) <= 0.005) then
APP.autoFit = nil
end
SETTERS["Zentynal.UIScale"](pct)
end
local tr = data.transparency
if type(tr) == "number" and tr > 0 and tr <= 80 then
SETTERS["Zentynal.Transparency"](math.floor(tr + 0.5))
end
if data.blur == true then
SETTERS["Zentynal.Blur"](true)
end
if data.keybindList == true then
SETTERS["Zentynal.KeybindList"](true)
end
if type(data.sfx) == "table" then
Hoisted.SOUND.load(data.sfx)
SETTERS["Zentynal.Sounds"](Hoisted.SOUND.enabled)
SETTERS["Zentynal.SoundVolume"](math.floor(Hoisted.SOUND.volume + 0.5))
end
if data.cursor == false then
SETTERS["Zentynal.Cursor"](false)
end
local pos = data.keybindPos
if type(pos) == "table" and type(pos[1]) == "number" and type(pos[2]) == "number" then
KEYLIST.panel.Position = UDim2.fromOffset(math.floor(pos[1]), math.floor(pos[2]))
keepOnScreen()
end
if type(data.kaitun) == "table" then
APP.hud.load(data.kaitun)
end
end
settingsReady = true
end
runAutoload = function()
local name = filesOk and readAutoload()
if not name then
return
end
local ok, applied, skipped = pcall(loadConfig, name, true)
if not ok then
return say("Error", "Autoload failed", ("%s: %s"):format(name, tostring(applied)))
end
SETTERS["Zentynal.Config"](name)
say("Success", "Config autoloaded", ("%s: %d applied, %d skipped"):format(name, applied, skipped))
end
end
buildSettingsContent()
function Library:Window(o: { Title: string?, Folder: string?, Theme: string?, Font: string? }?)
assert(not windowMade, "Zentynal: one window per script")
windowMade = true
local title = (o and o.Title) or "Zentynal"
brandText.Text = title
Hoisted.tileLetter.Text = string.upper(string.match(title, utf8.charpattern) or "")
local folder = sanitiseName((o and o.Folder) or title)
CONFIG.folder = if folder ~= "" then folder else "Zentynal"
local fam = o and o.Theme and TH.byName[o.Theme]
assert(fam or not (o and o.Theme), ("Zentynal: no theme named %q"):format(tostring(o and o.Theme)))
if o and o.Font then
assert(type(o.Font) == "string", "Zentynal: Font is a family name or content id")
local id = Fonts.id(o.Font)
if Fonts.loads(id) then
TH.baseFont = id
else
warn(("Zentynal: font %q did not load; keeping %s"):format(o.Font, Hoisted.FONT_FAMILY))
end
end
if APP.mobile and APP.fitMobile then
APP.fitMobile(true)
else
do
local s = screen.AbsoluteSize
if s.X > 0 and s.Y > 0 then
local k = rootScale.Scale
root.Position = UDim2.fromOffset(
math.clamp(360, 0, math.max(0, math.floor(s.X - W * k))),
math.clamp(170, 0, math.max(0, math.floor(s.Y - H * k)))
)
end
end
end
loadSettings(fam and fam.name)
TH.setFont(TH.family().fontId or TH.baseFont)
if Hoisted.SKIN then
Hoisted.SKIN.refresh()
end
if APP.mobile and APP.fitMobile then
APP.fitMobile()
end
keepOnScreen()
refreshConfigs()
task.defer(runAutoload)
root.Visible = false
task.defer(function()
if APP.mobile and APP.fitMobile then
APP.fitMobile()
end
if APP.shown and not root.Visible then
APP.shown = false
Library:Toggle(true)
end
end)
screen.Enabled = true
return setmetatable({}, Window)
end
local LOADER_ACCENTS = {
{ name = "Blue", a1 = "38E1FF", a2 = "1D4ED8" },
{ name = "Violet", a1 = "8F7BFF", a2 = "5B3BF0" },
{ name = "Orange", a1 = "FF9A4C", a2 = "F24A26" },
{ name = "Emerald", a1 = "34E08B", a2 = "12A86C" },
}
function Library:Loader(spec: any): any
assert(type(spec) == "table", "Zentynal: Loader needs a spec table")
local self = Library
local W, H, RAIL = 1060, 640, 66
local MAIN_W = W - RAIL
local TOP_H = 62
local CONTENT_H = H - TOP_H
local PADX = 20
local CW = MAIN_W - PADX * 2
local C = {
text = Color3.fromRGB(238, 243, 255),
sub = Color3.fromRGB(169, 182, 209),
soft = Color3.fromRGB(195, 206, 228),
label = Color3.fromRGB(154, 168, 196),
dim = Color3.fromRGB(143, 157, 183),
faint = Color3.fromRGB(125, 138, 165),
nav = Color3.fromRGB(147, 160, 189),
green = Color3.fromRGB(98, 227, 161),
greenInk = Color3.fromRGB(189, 245, 216),
amber = Color3.fromRGB(255, 196, 107),
rose = Color3.fromRGB(255, 123, 144),
violet = Color3.fromRGB(91, 59, 240),
white = Color3.fromRGB(255, 255, 255),
cover = Color3.fromRGB(12, 18, 34),
rail = Color3.fromRGB(10, 14, 28),
well = Color3.fromRGB(5, 7, 15),
badge = Color3.fromRGB(255, 77, 109),
quickInk = Color3.fromRGB(199, 209, 230),
avatarInk = Color3.fromRGB(6, 16, 24),
stateInk = Color3.fromRGB(201, 213, 234),
mute = Color3.fromRGB(182, 194, 219),
shade = Color3.fromRGB(6, 9, 20),
}
local function lighter(c: Color3, t: number): Color3
return Color3.new(c.R + (1 - c.R) * t, c.G + (1 - c.G) * t, c.B + (1 - c.B) * t)
end
local function hexCol(c: Color3): string
return ("%02X%02X%02X"):format(math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function glass(frame: Frame, radius: number?, a1: number?, a2: number?, edge: boolean?): Frame
corner(frame, radius or 22)
frame.BackgroundColor3 = C.white
frame.BackgroundTransparency = 0
frame.BorderSizePixel = 0
local top, bottom
if a1 == nil then
top, bottom = 0.085, 0.028
else
top, bottom = a1, a2 or a1
end
if top ~= bottom then
local g = new("UIGradient", { Parent = frame, Rotation = 65 })
g.Color = ColorSequence.new(C.white)
g.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1 - top),
NumberSequenceKeypoint.new(1, 1 - bottom),
})
else
frame.BackgroundTransparency = 1 - top
end
if edge then
local st = stroke(frame, C.white, 1, 0)
local sg = new("UIGradient", { Parent = st, Rotation = 45 })
sg.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.40),
NumberSequenceKeypoint.new(0.28, 0.90),
NumberSequenceKeypoint.new(0.72, 0.90),
NumberSequenceKeypoint.new(1, 0.44),
})
onAccent(function(c1, c2)
sg.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, lighter(c1, 0.06)),
ColorSequenceKeypoint.new(0.28, C.white),
ColorSequenceKeypoint.new(0.72, C.white),
ColorSequenceKeypoint.new(1, lighter(c2, 0.24)),
})
end)
else
stroke(frame, C.white, 1, 0.91)
end
if top ~= bottom and (radius or 22) > 3 then
local hl = new("Frame", {
Parent = frame, Name = "Gloss", BackgroundColor3 = C.white, BackgroundTransparency = 0, BorderSizePixel = 0,
Position = UDim2.new(0, radius or 22, 0, 0), Size = UDim2.new(1, -(radius or 22) * 2, 0, 1), ZIndex = 4,
})
local hg = new("UIGradient", { Parent = hl, Rotation = 0 })
hg.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.2, 0.88),
NumberSequenceKeypoint.new(0.8, 0.88),
NumberSequenceKeypoint.new(1, 1),
})
end
return frame
end
local function autoRow(parent: Instance, o: any): Frame
o = o or {}
local h = o.height or 22
local f = new("Frame", {
Parent = parent,
Name = o.name or "Row",
BackgroundTransparency = if o.bg then 1 - (o.bgAlpha or 1) else 1,
BackgroundColor3 = if o.bg then o.bg else C.white,
BorderSizePixel = 0,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, h),
ZIndex = o.z or 9,
})
if o.bg then
corner(f, o.radius or (h / 2))
stroke(f, if o.lineCol then o.lineCol else C.white, 1, 1 - (o.lineA or 0.1))
end
if o.padding and o.padding > 0 then
new("UIPadding", { Parent = f, PaddingLeft = UDim.new(0, o.padding), PaddingRight = UDim.new(0, o.padding) })
end
new("UIListLayout", {
Parent = f,
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = o.align or Enum.HorizontalAlignment.Left,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, o.gap or 0),
SortOrder = Enum.SortOrder.LayoutOrder,
})
return f
end
local function autoText(parent: Instance, text: string, size: number, colour: Color3, weight: Enum.FontWeight, z: number, order: number): TextLabel
local l = label(parent, text, size, colour, weight, z)
l.Size = UDim2.new(0, 0, 1, 0)
l.AutomaticSize = Enum.AutomaticSize.X
l.TextYAlignment = Enum.TextYAlignment.Center
l.TextTruncate = Enum.TextTruncate.None
l.LayoutOrder = order or 1
return l
end
local function safeHex(v: any, fallback: Color3): Color3
if typeof(v) == "Color3" then
return v
end
if type(v) == "string" then
local ok, c = pcall(Color3.fromHex, (string.gsub(v, "#", "")))
if ok and typeof(c) == "Color3" then
return c
end
end
return fallback
end
local games = {}
for _, g in ipairs(type(spec.Games) == "table" and spec.Games or {}) do
if type(g) == "table" and type(g.name) == "string" then
local e = table.clone(g)
e.id = tostring(g.id or g.name)
e.path = if type(g.path) == "string" then g.path else nil
e.placeIds = if type(g.placeIds) == "table" then g.placeIds else {}
e.gameIds = if type(g.gameIds) == "table" then g.gameIds else {}
e.status = if g.status == "dev" then "dev" else "working"
e.key = (g.key == true or g.key == "required")
e.statusText = if e.status == "dev" then "In development" else "Working"
e.pill = if e.status == "dev" then "IN DEV" else "WORKING"
local letters = {}
for w in string.gmatch(g.name, "[%w]+") do
letters[#letters + 1] = string.upper(string.sub(w, 1, 1))
if #letters == 3 then
break
end
end
e.initials = if #letters > 0 then table.concat(letters) else "S"
games[#games + 1] = e
end
end
local function findGame(id: any): any
for _, g in ipairs(games) do
if g.id == id then
return g
end
end
return nil
end
local function detectGame(): any
for _, g in ipairs(games) do
for _, id in ipairs(g.placeIds) do
if id == game.PlaceId then
return g
end
end
for _, id in ipairs(g.gameIds) do
if id == game.GameId then
return g
end
end
end
return nil
end
local folder = string.gsub(tostring(spec.Folder or "ZentynalLoader"), '[\\/:*?"<>|]', "_")
local repo = if type(spec.Repo) == "string" then spec.Repo else ""
local discord = if type(spec.Discord) == "string" then spec.Discord else ""
local autoSeconds = math.max(1, tonumber(spec.AutoLoadSeconds) or 5)
local filesOk = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
and type(isfolder) == "function" and type(makefolder) == "function"
local settingsPath = folder .. "/settings.json"
local coversDir = folder .. "/covers"
local state: any = { selectGame = true, autoLoad = false, accent = tostring(spec.Accent or "Blue"), selected = nil, activity = {}, cancelKey = "X" }
if filesOk then
local ok, txt = pcall(readfile, settingsPath)
if ok and type(txt) == "string" and txt ~= "" then
local ok2, d = pcall(function()
return HttpService:JSONDecode(txt)
end)
if ok2 and type(d) == "table" then
if type(d.selectGame) == "boolean" then
state.selectGame = d.selectGame
end
if type(d.autoLoad) == "boolean" then
state.autoLoad = d.autoLoad
end
if type(d.accent) == "string" then
state.accent = d.accent
end
if type(d.selected) == "string" then
state.selected = d.selected
end
if type(d.activity) == "table" then
state.activity = d.activity
end
if type(d.cancelKey) == "string" then
state.cancelKey = d.cancelKey
end
if type(d.winX) == "number" and type(d.winY) == "number" then
state.winX = d.winX
state.winY = d.winY
end
end
end
end
local function saveState()
if not filesOk then
return
end
pcall(function()
if not isfolder(folder) then
makefolder(folder)
end
writefile(settingsPath, HttpService:JSONEncode(state))
end)
end
local accents = {}
for _, a in ipairs(type(spec.Accents) == "table" and spec.Accents or LOADER_ACCENTS) do
if type(a) == "table" then
accents[#accents + 1] = {
name = tostring(a.name or #accents + 1),
a1 = safeHex(a.a1, Color3.fromHex("38E1FF")),
a2 = safeHex(a.a2, Color3.fromHex("1D4ED8")),
}
end
end
if #accents == 0 then
accents[1] = { name = "Blue", a1 = Color3.fromHex("38E1FF"), a2 = Color3.fromHex("1D4ED8") }
end
local function findAccent(name: any): any
for _, a in ipairs(accents) do
if a.name == name then
return a
end
end
return nil
end
local accent = findAccent(state.accent) or accents[1]
state.accent = accent.name
setAccent(accent.a1, accent.a2)
local supportMap = { solara = "unsupported", xeno = "unsupported" }
if type(spec.Executors) == "table" then
for k, v in pairs(spec.Executors) do
local lv = if v == "limited" or v == "unsupported" or v == "supported" then v else "supported"
supportMap[string.lower(tostring(k))] = lv
end
end
local function resolveExecutor(): (string, string)
local raw = nil
pcall(function()
local a, b = identifyexecutor()
if type(a) == "string" and a ~= "" then
raw = a
elseif type(b) == "string" and b ~= "" then
raw = b
end
end)
local name = if type(raw) == "string" then (string.gsub(raw, "^%s*(.-)%s*$", "%1")) else ""
if name == "" then
name = "Unknown"
end
local low = string.lower(name)
local tier = "supported"
for key, level in pairs(supportMap) do
if low == key or string.find(low, key, 1, true) then
tier = level
break
end
end
return name, tier
end
local execName, execTier = resolveExecutor()
local TIER = {
supported = {
label = "Supported", icon = "check",
text = Color3.fromRGB(189, 245, 216), bg = Color3.fromRGB(98, 227, 161), bgA = 0.13, lineA = 0.4,
dot = Color3.fromRGB(98, 227, 161),
},
limited = {
label = "Limited", icon = "circle-dot",
text = Color3.fromRGB(255, 226, 179), bg = Color3.fromRGB(255, 196, 107), bgA = 0.13, lineA = 0.4,
dot = Color3.fromRGB(255, 196, 107), trace1 = Color3.fromRGB(255, 207, 122), trace2 = Color3.fromRGB(232, 128, 42),
},
unsupported = {
label = "Unsupported", icon = "close",
text = Color3.fromRGB(255, 197, 207), bg = Color3.fromRGB(255, 108, 132), bgA = 0.14, lineA = 0.45,
dot = Color3.fromRGB(255, 123, 144), trace1 = Color3.fromRGB(255, 138, 156), trace2 = Color3.fromRGB(217, 58, 88),
},
}
local tierMeta = TIER[execTier] or TIER.supported
local env = if getfenv then getfenv() else _G
local getCustom = env.getcustomasset
local requestFn = env.request or env.http_request
local TRACE_W, TRACE_H = 328, 46
local TRACE: any = nil
local function makeTrace()
local ok, res = pcall(function()
local asset = game:GetService("AssetService")
local w, h = TRACE_W, TRACE_H
local raw = {
{ 0, 24 }, { 34, 24 }, { 40, 28 }, { 46, 20 }, { 52, 24 }, { 78, 24 }, { 84, 31 }, { 92, 4 }, { 100, 42 },
{ 108, 21 }, { 114, 26 }, { 150, 26 }, { 156, 28 }, { 162, 20 }, { 168, 24 }, { 196, 24 }, { 202, 31 },
{ 210, 4 }, { 218, 42 }, { 226, 21 }, { 232, 26 }, { 270, 26 }, { 276, 28 }, { 282, 20 }, { 288, 24 }, { 320, 24 },
}
local pts, cum = {}, { 0 }
for i, p in ipairs(raw) do
pts[i] = { p[1] / 320 * w, p[2] / 44 * h }
end
for i = 2, #pts do
local dx, dy = raw[i][1] - raw[i - 1][1], raw[i][2] - raw[i - 1][2]
cum[i] = cum[i - 1] + math.sqrt(dx * dx + dy * dy)
end
local lenUnits = cum[#pts]
local segs = {}
for i = 1, #pts - 1 do
local dx, dy = pts[i + 1][1] - pts[i][1], pts[i + 1][2] - pts[i][2]
local len = math.sqrt(dx * dx + dy * dy)
segs[i] = { pts[i][1], pts[i][2], dx, dy, math.max(len * len, 1e-9), len, cum[i] }
end
local lenPx = 0
local cumPx = { 0 }
for i = 1, #segs do
lenPx += segs[i][6]
cumPx[i + 1] = lenPx
end
local k = lenPx / lenUnits
local half = 1.15
local inv1 = 1 / (2 * 4.2 * 4.2)
local inv2 = 1 / (2 * 10.5 * 10.5)
local gp1, gp2 = 0.52, 0.20
local bufDim = buffer.create(w * h * 4)
local bufCore = buffer.create(w * h * 4)
local bufGlow = buffer.create(w * h * 4)
local actIdx, actS, actX, actY, actCore, actGlow = {}, {}, {}, {}, {}, {}
for y = 0, h - 1 do
local fy = y + 0.5
for x = 0, w - 1 do
local fx = x + 0.5
local best, bestS = math.huge, 0
for _, sg in ipairs(segs) do
local wx, wy = fx - sg[1], fy - sg[2]
local tt = math.clamp((wx * sg[3] + wy * sg[4]) / sg[5], 0, 1)
local dx, dy = wx - sg[3] * tt, wy - sg[4] * tt
local dd = dx * dx + dy * dy
if dd < best then
best = dd
bestS = sg[7] + tt * sg[6]
end
end
local d = math.sqrt(best)
local core = math.clamp(half - d + 0.5, 0, 1)
local ov = math.max(0, d - half)
local glow = 0.52 * math.exp(-(ov * ov) * inv1) + 0.20 * math.exp(-(ov * ov) * inv2)
local idx = y * w + x
local i = idx * 4
buffer.writeu8(bufDim, i, 255); buffer.writeu8(bufDim, i + 1, 255); buffer.writeu8(bufDim, i + 2, 255)
buffer.writeu8(bufDim, i + 3, math.floor(core * 255 + 0.5))
buffer.writeu8(bufCore, i, 255); buffer.writeu8(bufCore, i + 1, 255); buffer.writeu8(bufCore, i + 2, 255)
buffer.writeu8(bufGlow, i, 255); buffer.writeu8(bufGlow, i + 1, 255); buffer.writeu8(bufGlow, i + 2, 255)
if core > 0.004 or glow > 0.012 then
actIdx[#actIdx + 1] = i
actS[#actS + 1] = bestS
actX[#actX + 1] = fx
actY[#actY + 1] = fy
actCore[#actCore + 1] = math.min(1, core)
actGlow[#actGlow + 1] = math.min(1, glow)
end
end
end
local dimImg = asset:CreateEditableImage({ Size = Vector2.new(w, h) })
dimImg:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), bufDim)
local coreImg = asset:CreateEditableImage({ Size = Vector2.new(w, h) })
coreImg:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), bufCore)
local glowImg = asset:CreateEditableImage({ Size = Vector2.new(w, h) })
glowImg:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), bufGlow)
return {
dim = dimImg, core = coreImg, glow = glowImg, bufCore = bufCore, bufGlow = bufGlow,
actIdx = actIdx, actS = actS, actX = actX, actY = actY, actCore = actCore, actGlow = actGlow,
lenUnits = lenUnits, lenPx = lenPx, k = k, cumPx = cumPx, ptsPx = pts,
half = half, inv1 = inv1, inv2 = inv2, gp1 = gp1, gp2 = gp2, cut2 = 26 * 26, w = w, h = h,
}
end)
if ok and type(res) == "table" then
return res
end
return nil
end
TRACE = makeTrace()
local alive = true
local warned: { [string]: boolean } = {}
local function every(interval: number, fn: () -> ())
task.spawn(function()
while alive do
local ok, err = pcall(fn)
if not ok then
local key = tostring(err)
if not warned[key] then
warned[key] = true
warn("[Zentynal loader] " .. key)
end
end
task.wait(interval)
end
end)
end
screen.Enabled = true
root.Visible = false
local loader = new("Frame", {
Parent = screen,
Name = "Loader",
BackgroundTransparency = 1,
Size = UDim2.fromOffset(W, H),
Position = UDim2.fromOffset(0, 0),
ZIndex = 20,
})
local loaderScale = new("UIScale", { Parent = loader, Scale = 1 })
halo(loader, T.black, 18, 0.55, 6, 14, 1, 6)
local shell = new("Frame", {
Parent = loader,
Name = "Shell",
BackgroundColor3 = C.well,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 2,
ClipsDescendants = true,
})
corner(shell, 18)
stroke(shell, C.white, 1, 0.91)
local auroraLabel: ImageLabel? = nil
local auroraImg: any = nil
local auroraScale: UIScale? = nil
local auroraFade: ImageLabel? = nil
local destroyAuroraCache: (() -> ())? = nil
local function buildAurora(a1: Color3, a2: Color3): any
local ok, img = pcall(function()
local asset = game:GetService("AssetService")
local w, h = 265, 160
local buf = buffer.create(w * h * 4)
local bgR, bgG, bgB = 5, 7, 15
local mix = 0.70
local blobs = {
{ 107.6, 10.8, 260, 210, (a2.R * mix + a1.R * (1 - mix)) * 255, (a2.G * mix + a1.G * (1 - mix)) * 255, (a2.B * mix + a1.B * (1 - mix)) * 255, 0.50 },
{ 960.4, 173.8, 280, 230, a2.R * 255, a2.G * 255, a2.B * 255, 0.68 },
{ 522.1, 647.6, 230, 190, 91, 59, 240, 0.62 },
}
local vcx, vcy, vrx, vry = 529.2, 229.8, 1185.4, 715.0
local kx, ky = 1060 / w, 640 / h
for iy = 0, h - 1 do
local y = (iy + 0.5) * ky
for ix = 0, w - 1 do
local x = (ix + 0.5) * kx
local cr, cg, cb, ca = 0, 0, 0, 0
for _, b in ipairs(blobs) do
local dx = (x - b[1]) / b[3]
local dy = (y - b[2]) / b[4]
local nd = math.sqrt(dx * dx + dy * dy)
local d
if nd < 1e-9 then
d = -math.min(b[3], b[4])
else
local mag = math.sqrt((dx / b[3]) ^ 2 + (dy / b[4]) ^ 2)
d = (nd - 1) * nd / math.max(mag, 1e-12)
end
local tt = math.clamp(0.5 - d / 280, 0, 1)
local al = b[8] * tt * tt * (3 - 2 * tt)
cr = b[5] * al + cr * (1 - al)
cg = b[6] * al + cg * (1 - al)
cb = b[7] * al + cb * (1 - al)
ca = al + ca * (1 - al)
end
local vdx = (x - vcx) / vrx
local vdy = (y - vcy) / vry
local vt = math.clamp((math.sqrt(vdx * vdx + vdy * vdy) - 0.30) / 0.70, 0, 1)
local va = 0.90 * vt
cr = bgR * va + cr * (1 - va)
cg = bgG * va + cg * (1 - va)
cb = bgB * va + cb * (1 - va)
ca = va + ca * (1 - va)
cr *= 0.85
cg *= 0.85
cb *= 0.85
ca *= 0.85
local i = (iy * w + ix) * 4
buffer.writeu8(buf, i, math.clamp(math.floor(cr + bgR * (1 - ca) + 0.5), 0, 255))
buffer.writeu8(buf, i + 1, math.clamp(math.floor(cg + bgG * (1 - ca) + 0.5), 0, 255))
buffer.writeu8(buf, i + 2, math.clamp(math.floor(cb + bgB * (1 - ca) + 0.5), 0, 255))
buffer.writeu8(buf, i + 3, 255)
end
end
local im = asset:CreateEditableImage({ Size = Vector2.new(w, h) })
im:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
return im
end)
if ok then
return img
end
return nil
end
do
local cache: { [string]: any } = {}
local warming: { [string]: boolean } = {}
local fadeTween: any = nil
local fadeToken = 0
local function keyOf(a1: Color3, a2: Color3): string
return hexCol(a1) .. hexCol(a2)
end
local function bake(a1: Color3, a2: Color3, async: boolean?): any
local ok, img = pcall(function()
local asset = game:GetService("AssetService")
local w, h = 265, 160
local buf = buffer.create(w * h * 4)
local bgR, bgG, bgB = 5, 7, 15
local mix = 0.70
local blobs = {
{ 107.6, 10.8, 260, 210, (a2.R * mix + a1.R * (1 - mix)) * 255, (a2.G * mix + a1.G * (1 - mix)) * 255, (a2.B * mix + a1.B * (1 - mix)) * 255, 0.50 },
{ 960.4, 173.8, 280, 230, a2.R * 255, a2.G * 255, a2.B * 255, 0.68 },
{ 522.1, 647.6, 230, 190, 91, 59, 240, 0.62 },
}
local vcx, vcy, vrx, vry = 529.2, 229.8, 1185.4, 715.0
local kx, ky = 1060 / w, 640 / h
for iy = 0, h - 1 do
local y = (iy + 0.5) * ky
for ix = 0, w - 1 do
local x = (ix + 0.5) * kx
local cr, cg, cb, ca = 0, 0, 0, 0
for _, b in ipairs(blobs) do
local dx = (x - b[1]) / b[3]
local dy = (y - b[2]) / b[4]
local nd = math.sqrt(dx * dx + dy * dy)
local d
if nd < 1e-9 then
d = -math.min(b[3], b[4])
else
local mag = math.sqrt((dx / b[3]) ^ 2 + (dy / b[4]) ^ 2)
d = (nd - 1) * nd / math.max(mag, 1e-12)
end
local tt = math.clamp(0.5 - d / 280, 0, 1)
local al = b[8] * tt * tt * (3 - 2 * tt)
cr = b[5] * al + cr * (1 - al)
cg = b[6] * al + cg * (1 - al)
cb = b[7] * al + cb * (1 - al)
ca = al + ca * (1 - al)
end
local vdx = (x - vcx) / vrx
local vdy = (y - vcy) / vry
local vt = math.clamp((math.sqrt(vdx * vdx + vdy * vdy) - 0.30) / 0.70, 0, 1)
local va = 0.90 * vt
cr = bgR * va + cr * (1 - va)
cg = bgG * va + cg * (1 - va)
cb = bgB * va + cb * (1 - va)
ca = va + ca * (1 - va)
cr *= 0.85
cg *= 0.85
cb *= 0.85
ca *= 0.85
local i = (iy * w + ix) * 4
buffer.writeu8(buf, i, math.clamp(math.floor(cr + bgR * (1 - ca) + 0.5), 0, 255))
buffer.writeu8(buf, i + 1, math.clamp(math.floor(cg + bgG * (1 - ca) + 0.5), 0, 255))
buffer.writeu8(buf, i + 2, math.clamp(math.floor(cb + bgB * (1 - ca) + 0.5), 0, 255))
buffer.writeu8(buf, i + 3, 255)
end
if async and iy % 16 == 15 then
task.wait()
end
end
local im = asset:CreateEditableImage({ Size = Vector2.new(w, h) })
im:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), buf)
return im
end)
if ok then
return img
end
return nil
end
local function warm()
for _, a in ipairs(accents) do
if not alive then
return
end
local k = keyOf(a.a1, a.a2)
if cache[k] == nil and not warming[k] then
warming[k] = true
local img = bake(a.a1, a.a2, true)
warming[k] = nil
if img then
if alive and cache[k] == nil and auroraLabel ~= nil then
cache[k] = img
else
pcall(function()
img:Destroy()
end)
end
end
end
end
end
destroyAuroraCache = function()
for k, img in pairs(cache) do
pcall(function()
img:Destroy()
end)
cache[k] = nil
end
end
onAccent(function(a1, a2)
local key = keyOf(a1, a2)
local img = cache[key]
if not img then
img = bake(a1, a2, false)
if not img then
return
end
cache[key] = img
end
if not auroraLabel then
auroraImg = img
auroraLabel = new("ImageLabel", {
Parent = shell,
Name = "Aurora",
BackgroundTransparency = 1,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(W, H),
ImageContent = Content.fromObject(img),
ZIndex = 2,
})
corner(auroraLabel, 18)
auroraScale = new("UIScale", { Parent = auroraLabel, Scale = 1 })
auroraFade = new("ImageLabel", {
Parent = shell,
Name = "AuroraFade",
BackgroundTransparency = 1,
BorderSizePixel = 0,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(W, H),
Visible = false,
ZIndex = 3,
})
corner(auroraFade, 18)
task.delay(0.8, function()
if alive then
warm()
end
end)
return
end
if img == auroraImg then
return
end
local oldContent = auroraLabel.ImageContent
fadeToken += 1
local tok = fadeToken
if fadeTween then
pcall(function()
fadeTween:Cancel()
end)
fadeTween = nil
end
auroraImg = img
auroraLabel.ImageContent = Content.fromObject(img)
if oldContent ~= nil then
auroraFade.ImageContent = oldContent
auroraFade.ImageTransparency = 0
auroraFade.Visible = true
fadeTween = TweenService:Create(auroraFade, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 })
fadeTween:Play()
task.delay(0.34, function()
if fadeToken == tok and alive and auroraFade then
auroraFade.Visible = false
end
end)
end
end)
end
local moved = type(state.winX) == "number" and type(state.winY) == "number"
local fitScale = 1
local GRAB = 96
local DRAG_L = RAIL + 352
local DRAG_R = RAIL + MAIN_W - PADX - 34 * 3 - 16 - 8
local function placeWindow(x: number, y: number): (number, number)
local s = screen.AbsoluteSize
if s.X <= 0 or s.Y <= 0 then
return x, y
end
local fs = fitScale
local minX = math.floor(GRAB - DRAG_R * fs)
local maxX = math.floor(s.X - DRAG_L * fs - GRAB)
if maxX < minX then
local mid = math.floor((s.X - W * fs) / 2)
minX, maxX = mid, mid
end
local maxY = math.max(0, math.floor(s.Y - TOP_H * fs))
return math.clamp(math.floor(x + 0.5), minX, maxX), math.clamp(math.floor(y + 0.5), 0, maxY)
end
local function fit()
local s = screen.AbsoluteSize
if s.X <= 0 or s.Y <= 0 then
return
end
fitScale = math.clamp(math.min((s.X - 24) / W, (s.Y - 24) / H), 0.45, 1)
loaderScale.Scale = fitScale
if moved then
local cx, cy = placeWindow(state.winX or loader.Position.X.Offset, state.winY or loader.Position.Y.Offset)
state.winX, state.winY = cx, cy
loader.Position = UDim2.fromOffset(cx, cy)
else
loader.Position = UDim2.fromOffset(
math.max(0, math.floor((s.X - W * fitScale) / 2)),
math.max(0, math.floor((s.Y - H * fitScale) / 2))
)
end
end
table.insert(APP.conns, screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
every(1, function()
if not moved then
fit()
end
end)
local currentPage = "dashboard"
local picked, current, countdown = nil, nil, nil
local coreState = "idle"
local coreToken = 0
local loadingName, loadedName = nil, nil
local unseen = 0
local navItems: { [string]: any } = {}
local badges: { any } = {}
local pages: { [string]: Frame } = {}
local function newPage(key: string): Frame
local f = new("Frame", { Parent = nil, Name = "Page_" .. key, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 5 })
pages[key] = f
return f
end
local renderGames, renderActivity, refreshVitals, refreshAll, showPage, cancelCountdown, refreshHint, doLoad
local paintAutoButton, updateSwatches, refreshBadges, refreshDashboard, paintTiles, paintQuick, paintLoadBtn
local syncAutoLoad, refreshCardKeyHint, paintKeySetting = nil, nil, nil
local keyCapture = false
local CD, cdShow, cdHide, cdTick = nil, nil, nil, nil
local D: any = {}
local V: any = {}
local G: any = {}
local A: any = {}
local S: any = {}
local inlineHold = { text = "", kind = "dim", token = 0 }
local function kindColor(kind: string): Color3
if kind == "ok" then
return C.green
elseif kind == "err" then
return C.rose
elseif kind == "accent" then
return lighter(T.a1, 0.12)
end
return C.dim
end
local rail = new("Frame", { Parent = shell, Name = "Rail", BackgroundColor3 = C.rail, BackgroundTransparency = 0.24, BorderSizePixel = 0, Size = UDim2.fromOffset(RAIL, H), ZIndex = 3 })
corner(rail, 18)
new("Frame", { Parent = rail, BackgroundColor3 = C.rail, BackgroundTransparency = 0.24, BorderSizePixel = 0, Position = UDim2.fromOffset(RAIL - 20, 0), Size = UDim2.fromOffset(20, H), ZIndex = 3 })
new("Frame", { Parent = shell, BackgroundColor3 = C.white, BackgroundTransparency = 0.93, BorderSizePixel = 0, Position = UDim2.fromOffset(RAIL - 1, 0), Size = UDim2.new(0, 1, 1, 0), ZIndex = 4 })
local orb = new("Frame", { Parent = rail, Name = "Orb", BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(14, 16), Size = UDim2.fromOffset(38, 38), ZIndex = 7 })
corner(orb, 13)
accentFill(orb, 45)
stroke(orb, C.white, 1, 0.55)
local orbGlow = halo(orb, T.a2, 13, 0.32, 4.6, 6, 6)
onAccent(function()
haloColour(orbGlow, T.a2)
end)
do
local ok, mk = pcall(Icons.draw, orb, "zentynal-mark", C.white, nil, 9, 9, 9, 20)
if not ok or not mk then
local fb = label(orb, "S", 18, C.white, Enum.FontWeight.Bold, 9)
fb.Size = UDim2.fromScale(1, 1)
fb.TextXAlignment = Enum.TextXAlignment.Center
end
end
local function makeBadge(parent: GuiObject): any
local b = new("Frame", {
Parent = parent,
Name = "Badge",
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, 2, 0, -2),
Size = UDim2.fromOffset(17, 16),
BackgroundColor3 = C.badge,
BorderSizePixel = 0,
ZIndex = 14,
Visible = false,
})
corner(b, 8)
stroke(b, C.well, 2, 0.15)
local t = label(b, "1", 10, C.white, Enum.FontWeight.Bold, 15)
t.Size = UDim2.fromScale(1, 1)
t.TextXAlignment = Enum.TextXAlignment.Center
t.TextYAlignment = Enum.TextYAlignment.Center
local u = new("UIScale", { Parent = b, Scale = 1 })
local entry = { frame = b, label = t, scale = u, tween = nil, last = nil }
badges[#badges + 1] = entry
return entry
end
refreshBadges = function()
local text = if unseen <= 0 then "" elseif unseen > 9 then "9+" else tostring(unseen)
for _, b in ipairs(badges) do
local changed = b.last ~= text
b.last = text
b.label.Text = text
b.frame.Visible = unseen > 0
b.frame.Size = UDim2.fromOffset(if #text >= 2 then 23 else 17, 16)
if changed and unseen > 0 then
b.scale.Scale = 1.35
if b.tween then
pcall(function()
b.tween:Cancel()
end)
end
b.tween = TweenService:Create(b.scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
b.tween:Play()
end
end
end
local NAV_Y = { dashboard = 77, games = 125, activity = 173, settings = 221 }
local navPill = new("Frame", { Parent = rail, Name = "NavPill", BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(13, 77), Size = UDim2.fromOffset(40, 40), ZIndex = 6, Visible = false })
corner(navPill, 13)
accentFill(navPill, 45)
stroke(navPill, C.white, 1, 0.55)
local navPillGlow = halo(navPill, T.a1, 13, 0.40, 5.0, 7, 5)
onAccent(function()
haloColour(navPillGlow, T.a1)
end)
local navTween: any = nil
local function selectNav(key: string, instant: boolean?)
local y = NAV_Y[key]
if not y then
return
end
if navTween then
pcall(function()
navTween:Cancel()
end)
navTween = nil
end
if instant or not navPill.Visible then
navPill.Position = UDim2.fromOffset(13, y)
navPill.Visible = true
return
end
navTween = TweenService:Create(navPill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(13, y) })
navTween:Play()
end
local function buildNav(key: string, icon: string, y: number, onClick: (() -> ())?, hasBadge: boolean?): Frame
local item = new("Frame", { Parent = rail, Name = "Nav_" .. string.upper(string.sub(key, 1, 1)) .. string.sub(key, 2), BackgroundColor3 = C.white, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(13, y), Size = UDim2.fromOffset(40, 40), ZIndex = 7 })
corner(item, 13)
local ic = Icons.draw(item, icon, C.nav, nil, 11, 11, 9, 18)
local active = false
local hovered = false
local bgTween: any = nil
local icTween: any = nil
local function tint(c: Color3)
if icTween then
pcall(function()
icTween:Cancel()
end)
end
icTween = TweenService:Create(ic, QUICK, { ImageColor3 = c })
icTween:Play()
end
local function paint()
item.BackgroundColor3 = C.white
if bgTween then
pcall(function()
bgTween:Cancel()
end)
end
bgTween = TweenService:Create(item, QUICK, { BackgroundTransparency = if hovered and not active then 0.90 else 1 })
bgTween:Play()
tint(if active then T.onAccent else if hovered then C.white else C.nav)
end
local h = hit(item, 12, "NavHit")
h.MouseEnter:Connect(function()
hovered = true
paint()
end)
h.MouseLeave:Connect(function()
hovered = false
paint()
end)
h.Activated:Connect(function()
if onClick then
onClick()
end
end)
onAccent(function()
paint()
end)
local badge = if hasBadge then makeBadge(item) else nil
navItems[key] = {
frame = item,
badge = badge,
setActive = function(v: boolean)
active = v
paint()
end,
}
return item
end
buildNav("dashboard", "home", 77, function() end, false)
buildNav("games", "grid", 125, function() end, false)
buildNav("activity", "activity", 173, function() end, true)
buildNav("settings", "settings", 221, function() end, false)
new("Frame", { Parent = rail, BackgroundColor3 = C.white, BackgroundTransparency = 0.88, BorderSizePixel = 0, Position = UDim2.fromOffset(20, 275), Size = UDim2.fromOffset(26, 1), ZIndex = 7 })
if discord ~= "" then
buildNav("discord", "chat", 290, nil, false)
end
do
local av = new("Frame", { Parent = rail, Name = "Avatar", BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(14, H - 16 - 38), Size = UDim2.fromOffset(38, 38), ZIndex = 7, ClipsDescendants = true })
corner(av, -1)
accentFill(av, 45)
stroke(av, C.white, 2, 0.6)
local plr = Players.LocalPlayer
local disp = (plr and plr.DisplayName) or "Player"
local ini = label(av, string.upper(string.sub(disp, 1, 1)), 14, C.avatarInk, Enum.FontWeight.ExtraBold, 8)
ini.Size = UDim2.fromScale(1, 1)
ini.TextXAlignment = Enum.TextXAlignment.Center
ini.TextYAlignment = Enum.TextYAlignment.Center
local img = new("ImageLabel", { Parent = av, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 9 })
task.spawn(function()
if not plr then
return
end
local ok, url = pcall(function()
return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size150x150)
end)
if ok and type(url) == "string" and url ~= "" and alive and img.Parent then
img.Image = url
ini.Visible = false
end
end)
end
local function copyText(text: string, titleText: string, okText: string, inlineText: string?)
local ok = pcall(function()
setclipboard(text)
end)
if ok then
self:Notify({ Title = titleText, Text = okText, Kind = "Success" })
if inlineText then
inlineHold.token += 1
local tok = inlineHold.token
inlineHold.text = inlineText
inlineHold.kind = "ok"
refreshHint()
task.delay(5, function()
if inlineHold.token == tok then
inlineHold.text = ""
if alive then
refreshHint()
end
end
end)
end
else
self:Notify({ Title = titleText, Text = "Clipboard unavailable on this executor.", Kind = "Warning" })
end
end
local function copyDiscord()
copyText(discord, "Discord", "Invite link copied to the clipboard.", "Discord invite copied to your clipboard")
end
local function rejoin()
local ok = pcall(function()
game:GetService("TeleportService"):Teleport(game.PlaceId, Players.LocalPlayer)
end)
if not ok then
self:Notify({ Title = "Rejoin", Text = "Teleport refused.", Kind = "Error" })
end
end
local coverCache: { [string]: string } = {}
local coverPending: { [string]: any } = {}
local function refreshCoverImages()
for _, d in ipairs(loader:GetDescendants()) do
if d:IsA("ImageLabel") and d:GetAttribute("CoverId") then
local id = d:GetAttribute("CoverId")
local content = coverCache[id]
if content and d.Image ~= content then
d.Image = content
end
end
end
end
local function wantCover(g: any)
if coverCache[g.id] or coverPending[g.id] then
return
end
local placeId = tonumber(g.coverPlaceId or g.placeIds[1])
if not placeId or not filesOk or type(getCustom) ~= "function" or type(requestFn) ~= "function" then
return
end
local token = {}
coverPending[g.id] = token
local file = ("%s/%d.png"):format(coversDir, placeId)
local function tryCustom(): string?
if isfile(file) then
local okC, c = pcall(getCustom, file)
if okC and type(c) == "string" and c ~= "" then
return c
end
end
return nil
end
local function fetchOnce(): string?
local okJ, body = pcall(function()
return game:HttpGet(("https://thumbnails.roblox.com/v1/places/gameicons?placeIds=%d&returnPolicy=PlaceHolder&size=256x256&format=Png&isCircular=false"):format(placeId))
end)
local imageUrl = nil
if okJ and type(body) == "string" then
local okD, d = pcall(function()
return HttpService:JSONDecode(body)
end)
if okD and type(d) == "table" and type(d.data) == "table" and type(d.data[1]) == "table" then
imageUrl = d.data[1].imageUrl
end
end
if type(imageUrl) ~= "string" or imageUrl == "" then
return nil
end
local okR, r = pcall(requestFn, { Url = imageUrl, Method = "GET" })
if not (okR and type(r) == "table" and type(r.Body) == "string" and #r.Body > 100) then
return nil
end
pcall(function()
if not isfolder(folder) then
makefolder(folder)
end
if not isfolder(coversDir) then
makefolder(coversDir)
end
writefile(file, r.Body)
end)
return tryCustom()
end
task.spawn(function()
local content = tryCustom()
if not content then
for attempt = 1, 2 do
if not alive or coverCache[g.id] then
break
end
if attempt > 1 then
task.wait(0.8)
if not alive or coverCache[g.id] then
break
end
end
content = fetchOnce()
if content then
break
end
end
end
if content and alive and not coverCache[g.id] then
coverCache[g.id] = content
refreshCoverImages()
end
if coverPending[g.id] == token then
coverPending[g.id] = nil
end
end)
task.delay(15, function()
if coverPending[g.id] == token then
coverPending[g.id] = nil
end
end)
end	local function attachCover(img: ImageLabel, g: any)
img:SetAttribute("CoverId", g.id)
local c = coverCache[g.id]
img.Image = c or ""
wantCover(g)
end
local main = new("Frame", { Parent = shell, Name = "Main", BackgroundTransparency = 1, Position = UDim2.fromOffset(RAIL, 0), Size = UDim2.fromOffset(MAIN_W, H), ZIndex = 4 })
local topbar = new("Frame", { Parent = main, Name = "Topbar", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOP_H), ZIndex = 6 })
local searchBox = glass(new("Frame", { Parent = topbar, Name = "Search", Position = UDim2.fromOffset(PADX, 13), Size = UDim2.fromOffset(320, 36), ZIndex = 7 }), 18, 0.06)
Icons.draw(searchBox, "search", C.dim, nil, 13, 10, 8, 16)
local searchInput = new("TextBox", {
Parent = searchBox,
Name = "Query",
BackgroundTransparency = 1,
Position = UDim2.fromOffset(38, 0),
Size = UDim2.new(1, -50, 1, 0),
FontFace = PF(Enum.FontWeight.Regular),
TextSize = 14,
TextColor3 = C.text,
PlaceholderColor3 = C.dim,
PlaceholderText = "Search games...",
Text = "",
ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ZIndex = 9,
})
local searchText = ""
local searchHit = hit(searchBox, 10, "FocusHit")
searchHit.Activated:Connect(function()
if keyCapture then
keyCapture = false
if paintKeySetting then
paintKeySetting()
end
end
searchInput:CaptureFocus()
end)
local function topButton(name: string, glyph: string, x: number, onClick: (() -> ())?): any
local b = glass(new("Frame", { Parent = topbar, Name = name, Position = UDim2.fromOffset(x, 14), Size = UDim2.fromOffset(34, 34), ZIndex = 8 }), 12, 0.05)
local ic = Icons.draw(b, glyph, Color3.fromRGB(182, 194, 219), nil, 8, 8, 9, 17)
local h = hit(b, 11, "Hit")
h.MouseEnter:Connect(function()
TweenService:Create(b, QUICK, { BackgroundTransparency = 0.88 }):Play()
Icons.recolour(ic, C.white)
end)
h.MouseLeave:Connect(function()
TweenService:Create(b, QUICK, { BackgroundTransparency = 0.95 }):Play()
Icons.recolour(ic, Color3.fromRGB(182, 194, 219))
end)
if onClick then
h.Activated:Connect(onClick)
end
return { frame = b, icon = ic }
end
local bellX = MAIN_W - PADX - 34 * 3 - 16
local bellBtn = topButton("Bell", "bell", bellX, function()
showPage("activity")
end)
local bellBadge = makeBadge(bellBtn.frame)
bellBadge.frame.Position = UDim2.new(1, 4, 0, -4)
do
local av = new("Frame", { Parent = topbar, Name = "TopAvatar", BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(MAIN_W - PADX - 34 * 2 - 8, 14), Size = UDim2.fromOffset(34, 34), ZIndex = 8, ClipsDescendants = true })
corner(av, -1)
accentFill(av, 45)
local plr = Players.LocalPlayer
local disp = (plr and plr.DisplayName) or "Player"
local ini = label(av, string.upper(string.sub(disp, 1, 1)), 14, C.avatarInk, Enum.FontWeight.ExtraBold, 9)
ini.Size = UDim2.fromScale(1, 1)
ini.TextXAlignment = Enum.TextXAlignment.Center
ini.TextYAlignment = Enum.TextYAlignment.Center
local img = new("ImageLabel", { Parent = av, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 10 })
task.spawn(function()
if not plr then
return
end
local ok, url = pcall(function()
return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if ok and type(url) == "string" and url ~= "" and alive and img.Parent then
img.Image = url
ini.Visible = false
end
end)
end
topButton("Close", "close", MAIN_W - PADX - 34, function()
self:Unload()
end)
local dragHit = hit(topbar, 2, "Drag")
dragHit.Position = UDim2.fromOffset(352, 0)
dragHit.Size = UDim2.new(1, -352 - (MAIN_W - bellX) - 8, 1, 0)
makeDraggable(dragHit, loader, function()
moved = true
local cx, cy = placeWindow(loader.Position.X.Offset, loader.Position.Y.Offset)
state.winX, state.winY = cx, cy
loader.Position = UDim2.fromOffset(cx, cy)
saveState()
end)
local content = new("Frame", { Parent = main, Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.fromOffset(MAIN_W, CONTENT_H), ZIndex = 5 })
local pageVeil = new("Frame", { Parent = content, Name = "PageVeil", BackgroundColor3 = C.shade, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 30 })
local pageShown: string? = nil
local pageAnim = 0
local pageVeilTween: any = nil
local pagePosTweens: any = {}
local pageOrder = { dashboard = 1, games = 2, activity = 3, settings = 4 }
local ECG_OPACITY = { idle = 0.4, ready = 1, loading = 1, loaded = 0.7 }
local dash = newPage("dashboard")
dash.Parent = content
do
local hero = glass(new("Frame", { Parent = dash, Name = "Hero", Position = UDim2.fromOffset(PADX, 2), Size = UDim2.fromOffset(CW, 206), ZIndex = 5, ClipsDescendants = true }), 24, nil, nil, true)
D.hero = hero
D.poster = new("Frame", { Parent = hero, Name = "Poster", BackgroundColor3 = C.cover, BorderSizePixel = 0, Position = UDim2.fromOffset(CW - 26 - 246, 23), Size = UDim2.fromOffset(246, 161), ZIndex = 6, ClipsDescendants = true })
corner(D.poster, 18)
stroke(D.poster, C.white, 1, 0.86)
local fb = new("Frame", { Parent = D.poster, BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 })
accentFill(fb, 35)
for i = -6, 18 do
new("Frame", { Parent = fb, BackgroundColor3 = C.white, BackgroundTransparency = 0.90, BorderSizePixel = 0, Position = UDim2.fromOffset(i * 16 - 20, -50), Size = UDim2.fromOffset(2, 280), Rotation = 25, ZIndex = 6 })
end
local sheen = new("Frame", { Parent = fb, BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 6 })
local shg = new("UIGradient", { Parent = sheen, Rotation = 135 })
shg.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.78),
NumberSequenceKeypoint.new(0.62, 1),
NumberSequenceKeypoint.new(1, 1),
})
D.heroInit = label(fb, "", 42, C.white, Enum.FontWeight.ExtraBold, 7)
D.heroInit.Size = UDim2.new(1, -16, 1, -6)
D.heroInit.TextXAlignment = Enum.TextXAlignment.Right
D.heroInit.TextYAlignment = Enum.TextYAlignment.Bottom
D.heroInit.TextTransparency = 0.68
D.heroBack = new("ImageLabel", { Parent = D.poster, Name = "HeroBack", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.22, 1.22), ScaleType = Enum.ScaleType.Crop, Image = "", ImageTransparency = 0.55, ZIndex = 8 })
local heroShade = new("Frame", { Parent = D.poster, BackgroundColor3 = C.shade, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9 })
local hshg = new("UIGradient", { Parent = heroShade, Rotation = 90 })
hshg.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.80),
NumberSequenceKeypoint.new(1, 0.42),
})
local heroIconHolder = new("Frame", { Parent = D.poster, Name = "HeroIconHolder", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(141, 141), ZIndex = 10 })
halo(heroIconHolder, C.well, 16, 0.40, 4.6, 6, 11)
D.heroFront = new("Frame", { Parent = heroIconHolder, Name = "HeroIcon", BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 12 })
corner(D.heroFront, 16)
accentFill(D.heroFront, 45)
D.heroFrontInit = label(D.heroFront, "", 36, C.white, Enum.FontWeight.ExtraBold, 12)
D.heroFrontInit.Size = UDim2.fromScale(1, 1)
D.heroFrontInit.TextXAlignment = Enum.TextXAlignment.Center
D.heroFrontInit.TextYAlignment = Enum.TextYAlignment.Center
D.heroFrontInit.TextTransparency = 0.25
D.heroFrontImg = new("ImageLabel", { Parent = D.heroFront, Name = "HeroIconImg", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 13 })
corner(D.heroFrontImg, 16)
local heroIconRing = new("Frame", { Parent = D.heroFront, Name = "HeroIconRing", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 14 })
corner(heroIconRing, 16)
stroke(heroIconRing, C.white, 1, 0.82)
local pill = autoRow(hero, { name = "HeroPill", height = 27, gap = 8, padding = 12, bg = C.white, bgAlpha = 0.09, lineA = 0.14, z = 8 })
pill.Position = UDim2.fromOffset(26, 22)
D.pill = pill
D.pillDot = new("Frame", { Parent = pill, Size = UDim2.fromOffset(7, 7), BackgroundColor3 = T.a1, BorderSizePixel = 0, ZIndex = 9, LayoutOrder = 1 })
corner(D.pillDot, -1)
D.pillText = autoText(pill, "Working", 13, C.white, Enum.FontWeight.SemiBold, 9, 2)
D.h1a = label(hero, "Pick a game", 36, C.white, Enum.FontWeight.ExtraBold, 8)
D.h1a.Position = UDim2.fromOffset(26, 63)
D.h1a.Size = UDim2.fromOffset(640, 40)
D.h1b = label(hero, "to get started.", 36, C.white, Enum.FontWeight.ExtraBold, 8)
D.h1b.Position = UDim2.fromOffset(26, 101)
D.h1b.Size = UDim2.new(0, 0, 0, 40)
D.h1b.AutomaticSize = Enum.AutomaticSize.X
D.h1b.TextTruncate = Enum.TextTruncate.None
D.h1bGrad = new("UIGradient", { Parent = D.h1b, Rotation = 0 })
D.name = label(hero, "No game selected", 17, C.white, Enum.FontWeight.Bold, 8)
D.name.Position = UDim2.fromOffset(26, 153)
D.name.Size = UDim2.fromOffset(630, 22)
D.meta = label(hero, "Pick a build from the Games page", 13, C.sub, Enum.FontWeight.Regular, 8)
D.meta.Position = UDim2.fromOffset(26, 178)
D.meta.Size = UDim2.fromOffset(630, 16)
local bar = glass(new("Frame", { Parent = dash, Name = "LoadBar", Position = UDim2.fromOffset(PADX, 220), Size = UDim2.fromOffset(CW, 56), ZIndex = 5 }), 28, nil, nil, true)
D.bar = bar
D.unlock = Icons.draw(bar, "unlock", C.white, nil, 20, 19, 8, 17)
D.lock = Icons.draw(bar, "lock", C.white, nil, 20, 19, 8, 17)
D.loadInfo = label(bar, "", 14, C.soft, Enum.FontWeight.Medium, 8)
D.loadInfo.Position = UDim2.fromOffset(48, 0)
D.loadInfo.Size = UDim2.new(1, -48 - 140, 1, 0)
D.loadInfo.TextYAlignment = Enum.TextYAlignment.Center
D.loadBtn = new("Frame", { Parent = bar, Name = "LoadBtn", BackgroundColor3 = C.white, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CW - 66, 28), Size = UDim2.fromOffset(110, 40), ZIndex = 9 })
corner(D.loadBtn, 20)
D.loadScale = new("UIScale", { Parent = D.loadBtn, Scale = 1 })
D.loadGrad = accentFill(D.loadBtn, 10)
D.loadStroke = stroke(D.loadBtn, C.white, 1, 0.82)
D.loadGlow = halo(D.loadBtn, T.a2, 20, 0.36, 5.6, 7, 8)
D.loadLabel = label(D.loadBtn, "Load", 15, C.white, Enum.FontWeight.ExtraBold, 10)
D.loadLabel.Position = UDim2.fromOffset(26, 0)
D.loadLabel.Size = UDim2.fromOffset(40, 40)
D.loadLabel.TextYAlignment = Enum.TextYAlignment.Center
D.loadArrow = Icons.draw(D.loadBtn, "arrow", C.white, nil, 72, 12, 10, 16)
D.loadSpin = Icons.draw(D.loadBtn, "rotate-cw", C.white, nil, 80, 12, 10, 16)
D.loadSpin.AnchorPoint = Vector2.new(0.5, 0.5)
D.loadSpin.Position = UDim2.fromOffset(88, 20)
D.loadSpin.Visible = false
D.loadCheck = Icons.draw(D.loadBtn, "check", C.white, nil, 76, 12, 10, 16)
D.loadCheck.Visible = false
D.loadX = Icons.draw(D.loadBtn, "close", C.white, nil, 73, 13, 10, 14)
D.loadX.Visible = false
D.spinAngle = 0
D.dashHint = label(dash, "", 13, C.dim, Enum.FontWeight.Medium, 7)
D.dashHint.Position = UDim2.fromOffset(PADX, 284)
D.dashHint.Size = UDim2.fromOffset(CW, 18)
D.dashHint.TextXAlignment = Enum.TextXAlignment.Center
local qrow = new("Frame", { Parent = dash, Name = "Quick", BackgroundTransparency = 1, Position = UDim2.fromOffset(PADX, 308), Size = UDim2.fromOffset(CW, 38), ZIndex = 5 })
local qdefs: { any } = {
{ key = "auto", label = "Auto load", icon = "zap", onClick = function()
state.autoLoad = not state.autoLoad
saveState()
if S.autoToggle then
S.autoToggle:Set(state.autoLoad)
end
paintQuick()
if syncAutoLoad then
syncAutoLoad()
end
end },
}
if discord ~= "" then
table.insert(qdefs, { key = "discord", label = "Copy Discord", icon = "chat", onClick = copyDiscord })
end
table.insert(qdefs, { key = "rejoin", label = "Rejoin", icon = "rejoin", onClick = rejoin })
table.insert(qdefs, { key = "activity", label = "Activity", icon = "activity", onClick = function()
showPage("activity")
end })
D.quick = {}
local qw = math.floor((CW - (#qdefs - 1) * 10) / #qdefs)
for i, q in ipairs(qdefs) do
local qx = (i - 1) * (qw + 10)
local b = glass(new("Frame", { Parent = qrow, Name = "Q_" .. q.key, Position = UDim2.fromOffset(qx, 0), Size = UDim2.fromOffset(qw, 38), ZIndex = 6 }), 19, 0.055)
local outline = b:FindFirstChildOfClass("UIStroke")
outline.Enabled = false
local row = autoRow(b, { height = 22, gap = 8, z = 8 })
row.AnchorPoint = Vector2.new(0.5, 0.5)
row.Position = UDim2.fromScale(0.5, 0.5)
local ic = Icons.draw(row, q.icon, C.quickInk, nil, 0, 0, 8, 16)
ic.LayoutOrder = 1
local tx = autoText(row, q.label, 14, C.quickInk, Enum.FontWeight.SemiBold, 8, 2)
local h = hit(b, 10, "QuickHit")
local function moveQ(dy: number)
TweenService:Create(b, QUICK, { Position = UDim2.fromOffset(qx, dy) }):Play()
end
h.MouseEnter:Connect(function()
moveQ(-1)
TweenService:Create(b, QUICK, { BackgroundTransparency = if q.key == "auto" and state.autoLoad then 0.78 else 0.90 }):Play()
end)
h.MouseLeave:Connect(function()
moveQ(0)
if q.key == "auto" then
paintQuick()
else
TweenService:Create(b, QUICK, { BackgroundTransparency = 0.945 }):Play()
end
end)
h.MouseButton1Down:Connect(function()
moveQ(0)
end)
h.MouseButton1Up:Connect(function()
moveQ(-1)
end)
h.Activated:Connect(q.onClick)
D.quick[q.key] = { frame = b, icon = ic, text = tx, stroke = outline, base = q.label }
end
paintQuick = function()
for key, e in pairs(D.quick) do
if key == "auto" then
e.text.Text = if state.autoLoad then "Auto load · On" else "Auto load"
if state.autoLoad then
e.frame.BackgroundColor3 = T.a1
e.frame.BackgroundTransparency = 0.86
e.stroke.Enabled = true
e.stroke.Color = T.a1
e.stroke.Transparency = 0.45
e.text.TextColor3 = C.white
Icons.recolour(e.icon, lighter(T.a1, 0.15))
else
e.frame.BackgroundColor3 = C.white
e.frame.BackgroundTransparency = 0.945
e.stroke.Enabled = false
e.text.TextColor3 = C.quickInk
Icons.recolour(e.icon, C.quickInk)
end
end
end
end
paintAutoButton = paintQuick
local listCard = glass(new("Frame", { Parent = dash, Name = "GamesCard", Position = UDim2.fromOffset(PADX, 358), Size = UDim2.fromOffset(582, 202), ZIndex = 5 }), 22)
local lt = label(listCard, "Games", 16, C.white, Enum.FontWeight.Bold, 8)
lt.Position = UDim2.fromOffset(18, 13)
lt.Size = UDim2.fromOffset(120, 20)
D.viewAll = label(listCard, "View all", 13, T.a1, Enum.FontWeight.SemiBold, 8)
D.viewAll.AnchorPoint = Vector2.new(1, 0)
D.viewAll.Position = UDim2.new(1, -18, 0, 15)
D.viewAll.Size = UDim2.fromOffset(70, 16)
D.viewAll.TextXAlignment = Enum.TextXAlignment.Right
local vh = hit(listCard, 10, "ViewAll")
vh.Position = UDim2.fromOffset(582 - 100, 6)
vh.Size = UDim2.fromOffset(94, 32)
vh.Activated:Connect(function()
showPage("games")
end)
D.tileHolder = new("Frame", { Parent = listCard, Name = "QuickList", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 44), Size = UDim2.fromOffset(554, 146), ZIndex = 6 })
D.tileEntries = {}
D.tilePool = {}
paintTiles = function()
for _, e in ipairs(D.tileEntries) do
local sel = e.g == current
e.tile.BackgroundColor3 = if sel then T.a1 else C.white
e.tile.BackgroundTransparency = if sel then 0.89 else 0.965
e.nameDot.BackgroundColor3 = if e.g.status == "dev" then C.amber else C.green
end
end
local function makeTile(g: any): any
local tw, th = 178, 146
local tile = new("Frame", { Parent = D.tileHolder, Name = "Tile_" .. g.id, BackgroundColor3 = C.white, BackgroundTransparency = 0.965, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(tw, th), ZIndex = 6, Visible = false })
corner(tile, 16)
stroke(tile, C.white, 1, 0.93)
local cover = new("Frame", { Parent = tile, BackgroundColor3 = C.cover, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(tw - 12, 70), ZIndex = 7, ClipsDescendants = true })
corner(cover, 12)
local fb = new("Frame", { Parent = cover, BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 7 })
accentFill(fb, 35)
local ini = label(fb, g.initials, 20, C.white, Enum.FontWeight.ExtraBold, 8)
ini.Size = UDim2.fromScale(1, 1)
ini.TextXAlignment = Enum.TextXAlignment.Center
ini.TextYAlignment = Enum.TextYAlignment.Center
ini.TextTransparency = 0.3
local back = new("ImageLabel", { Parent = cover, Name = "Back", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.22, 1.22), ScaleType = Enum.ScaleType.Crop, Image = "", ImageTransparency = 0.55, ZIndex = 8 })
attachCover(back, g)
local shade = new("Frame", { Parent = cover, BackgroundColor3 = C.shade, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9 })
local shg = new("UIGradient", { Parent = shade, Rotation = 90 })
shg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.80), NumberSequenceKeypoint.new(1, 0.42) })
local holder = new("Frame", { Parent = cover, Name = "IconHolder", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(48, 48), ZIndex = 10 })
halo(holder, C.well, 10, 0.42, 3.5, 5, 11)
local icn = new("Frame", { Parent = holder, Name = "Icon", BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 12 })
corner(icn, 10)
accentFill(icn, 45)
local iIni = label(icn, g.initials, 15, C.white, Enum.FontWeight.ExtraBold, 12)
iIni.Size = UDim2.fromScale(1, 1)
iIni.TextXAlignment = Enum.TextXAlignment.Center
iIni.TextYAlignment = Enum.TextYAlignment.Center
iIni.TextTransparency = 0.25
local img = new("ImageLabel", { Parent = icn, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 13 })
corner(img, 10)
attachCover(img, g)
local iRing = new("Frame", { Parent = icn, Name = "IconRing", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 14 })
corner(iRing, 10)
stroke(iRing, C.white, 1, 0.82)
local nameDot = new("Frame", { Parent = tile, Name = "NameDot", Position = UDim2.fromOffset(10, 88), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = if g.status == "dev" then C.amber else C.green, BorderSizePixel = 0, ZIndex = 9 })
corner(nameDot, -1)
local nm = label(tile, g.name, 13.5, C.white, Enum.FontWeight.Bold, 8)
nm.Position = UDim2.fromOffset(22, 82)
nm.Size = UDim2.new(1, -30, 0, 18)
local e: any = { tile = tile, nameDot = nameDot, g = g, tx = 0, hovered = false, moveTween = nil }
e.place = function(dy: number)
if e.moveTween then
pcall(function()
e.moveTween:Cancel()
end)
end
e.moveTween = TweenService:Create(tile, QUICK, { Position = UDim2.fromOffset(e.tx, dy) })
e.moveTween:Play()
end
local hb = hit(tile, 12, "TileHit")
hb.MouseEnter:Connect(function()
e.hovered = true
e.place(-2)
TweenService:Create(tile, QUICK, { BackgroundTransparency = if e.g == current then 0.83 else 0.87 }):Play()
end)
hb.MouseLeave:Connect(function()
e.hovered = false
e.place(0)
paintTiles()
end)
hb.MouseButton1Down:Connect(function()
e.place(0)
end)
hb.MouseButton1Up:Connect(function()
e.place(if e.hovered then -2 else 0)
end)
hb.Activated:Connect(function()
cancelCountdown()
picked = e.g
state.selected = e.g.id
saveState()
refreshAll()
end)
return e
end
local function rebuildQuickTiles()
local list = {}
if current then
list[#list + 1] = current
end
for _, g in ipairs(games) do
if #list >= 3 then
break
end
if g ~= current then
list[#list + 1] = g
end
end
local gap, tw = 10, 178
local seen = {}
table.clear(D.tileEntries)
for i, g in ipairs(list) do
local e = D.tilePool[g.id]
if not e then
e = makeTile(g)
D.tilePool[g.id] = e
end
seen[g.id] = true
if e.moveTween then
pcall(function()
e.moveTween:Cancel()
end)
e.moveTween = nil
end
e.tx = (i - 1) * (tw + gap)
e.tile.Position = UDim2.fromOffset(e.tx, 0)
e.tile.Visible = true
D.tileEntries[#D.tileEntries + 1] = e
end
for id, e in pairs(D.tilePool) do
if not seen[id] then
e.tile.Visible = false
end
end
paintTiles()
end
D.rebuildTiles = rebuildQuickTiles
local loadHit = hit(D.loadBtn, 11, "LoadHit")
local function loadPress(scale: number, info: TweenInfo)
TweenService:Create(D.loadScale, info, { Scale = scale }):Play()
end
loadHit.MouseEnter:Connect(function()
if D.loadBtnOn and coreState ~= "loading" then
TweenService:Create(D.loadArrow, QUICK, { Position = UDim2.fromOffset(76, 12) }):Play()
end
end)
loadHit.MouseLeave:Connect(function()
TweenService:Create(D.loadArrow, QUICK, { Position = UDim2.fromOffset(72, 12) }):Play()
loadPress(1, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end)
loadHit.MouseButton1Down:Connect(function()
loadPress(0.96, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
end)
loadHit.MouseButton1Up:Connect(function()
loadPress(1, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
end)
loadHit.Activated:Connect(function()
if coreState == "loading" then
return
end
if not current then
self:Notify({ Title = "Load", Text = "Pick a game from the Games page first.", Kind = "Warning" })
return
end
cancelCountdown()
doLoad(current)
end)
local vitals = glass(new("Frame", { Parent = dash, Name = "Vitals", Position = UDim2.fromOffset(PADX + 582 + 12, 358), Size = UDim2.fromOffset(360, 202), ZIndex = 5, ClipsDescendants = true }), 22, nil, nil, true)
V.card = vitals
V.dot = new("Frame", { Parent = vitals, Name = "ExecDot", Position = UDim2.fromOffset(16, 22), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = tierMeta.dot, BorderSizePixel = 0, ZIndex = 8 })
corner(V.dot, -1)
V.lbl = label(vitals, "EXECUTOR", 11, C.label, Enum.FontWeight.Bold, 8)
V.lbl.Position = UDim2.fromOffset(30, 17)
V.lbl.Size = UDim2.fromOffset(150, 16)
local function makeChip(parent: Instance, order: number, glyph: string?): any
local chip = new("Frame", { Parent = parent, Name = "Chip", BackgroundColor3 = C.white, BackgroundTransparency = 0.945, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), ZIndex = 9, LayoutOrder = order })
corner(chip, 12)
local outline = stroke(chip, C.white, 1, 0.87)
new("UIPadding", { Parent = chip, PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
new("UIListLayout", { Parent = chip, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
local ic = nil
if glyph then
ic = Icons.draw(chip, glyph, C.white, nil, 0, 0, 10, 10)
ic.LayoutOrder = 1
end
local tx = label(chip, "", 10, C.white, Enum.FontWeight.ExtraBold, 10)
tx.Size = UDim2.new(0, 0, 1, 0)
tx.AutomaticSize = Enum.AutomaticSize.X
tx.TextYAlignment = Enum.TextYAlignment.Center
tx.TextTruncate = Enum.TextTruncate.None
tx.LayoutOrder = 2
return { frame = chip, icon = ic, text = tx, stroke = outline }
end
local chipsRow = new("Frame", { Parent = vitals, Name = "Chips", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 12), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 9 })
new("UIListLayout", { Parent = chipsRow, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
V.tierChip = makeChip(chipsRow, 1, tierMeta.icon)
V.stateChip = makeChip(chipsRow, 2, nil)
V.tierChip.text.Text = string.upper(tierMeta.label)
V.tierChip.text.TextColor3 = tierMeta.text
V.tierChip.frame.BackgroundColor3 = tierMeta.bg
V.tierChip.frame.BackgroundTransparency = 1 - tierMeta.bgA
V.tierChip.stroke.Color = tierMeta.bg
V.tierChip.stroke.Transparency = 1 - tierMeta.lineA
V.tierChip.icon.ImageColor3 = tierMeta.text
V.name = label(vitals, execName, 26, C.white, Enum.FontWeight.ExtraBold, 8)
V.name.Position = UDim2.fromOffset(16, 39)
V.name.Size = UDim2.fromOffset(328, 30)
local strip = glass(new("Frame", { Parent = vitals, Name = "Strip", Position = UDim2.fromOffset(16, 73), Size = UDim2.fromOffset(328, 46), ZIndex = 6, ClipsDescendants = true }), 12, 0.035)
V.strip = strip
for i = 1, 14 do
new("Frame", { Parent = strip, BackgroundColor3 = C.white, BackgroundTransparency = 0.95, BorderSizePixel = 0, Position = UDim2.fromOffset(i * 22, 0), Size = UDim2.fromOffset(1, 46), ZIndex = 2 })
end
new("Frame", { Parent = strip, BackgroundColor3 = C.white, BackgroundTransparency = 0.93, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 23), Size = UDim2.fromOffset(328, 1), ZIndex = 2 })
if TRACE then
V.dimImg = new("ImageLabel", { Parent = strip, Name = "TraceDim", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(TRACE_W, TRACE_H), ImageContent = Content.fromObject(TRACE.dim), ImageColor3 = T.a1, ImageTransparency = 0.78, ZIndex = 3 })
V.traceGlow = new("ImageLabel", { Parent = strip, Name = "TraceGlow", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(TRACE_W, TRACE_H), ImageContent = Content.fromObject(TRACE.glow), ImageColor3 = T.a1, ImageTransparency = 0, ZIndex = 4 })
V.traceCore = new("ImageLabel", { Parent = strip, Name = "TraceCore", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(TRACE_W, TRACE_H), ImageContent = Content.fromObject(TRACE.core), ImageColor3 = C.white, ImageTransparency = 0, ZIndex = 5 })
else
V.fallbackLine = new("Frame", { Parent = strip, BackgroundColor3 = T.a1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 22), Size = UDim2.fromOffset(328, 2), ZIndex = 3 })
end
V.sub = label(vitals, "", 13, C.sub, Enum.FontWeight.Medium, 8)
V.sub.Position = UDim2.fromOffset(16, 126)
V.sub.Size = UDim2.fromOffset(328, 18)
local function applyTraceColours()
local r1
if execTier == "supported" then
r1 = T.a1
elseif execTier == "limited" then
r1 = TIER.limited.trace1
else
r1 = TIER.unsupported.trace1
end
if V.dimImg then
V.dimImg.ImageColor3 = r1
V.traceGlow.ImageColor3 = r1
elseif V.fallbackLine then
V.fallbackLine.BackgroundColor3 = r1
end
end
applyTraceColours()
onAccent(applyTraceColours)
V.paintStateChip = function()
local text = string.upper(({ idle = "Idle", ready = "Ready", loading = "Loading", loaded = "Loaded" })[coreState] or coreState)
V.stateChip.text.Text = text
if coreState == "loading" then
V.stateChip.text.TextColor3 = C.white
V.stateChip.frame.BackgroundColor3 = T.a1
V.stateChip.frame.BackgroundTransparency = 0.80
V.stateChip.stroke.Color = T.a1
V.stateChip.stroke.Transparency = 0.58
elseif coreState == "loaded" then
V.stateChip.text.TextColor3 = C.greenInk
V.stateChip.frame.BackgroundColor3 = C.green
V.stateChip.frame.BackgroundTransparency = 0.87
V.stateChip.stroke.Color = C.green
V.stateChip.stroke.Transparency = 0.60
else
V.stateChip.text.TextColor3 = C.stateInk
V.stateChip.frame.BackgroundColor3 = C.white
V.stateChip.frame.BackgroundTransparency = 0.945
V.stateChip.stroke.Color = C.white
V.stateChip.stroke.Transparency = 0.87
end
end
local ECG_PERIOD = { idle = 7.5, ready = 3.4, loading = 1.05, loaded = 5.5 }
local sweepT = 0.26
local traceShown = false
local function tracePointAt(sUnits: number): (number, number)
local sp = math.clamp(sUnits * TRACE.k, 0, TRACE.lenPx)
local cp, pts = TRACE.cumPx, TRACE.ptsPx
for i = 1, #pts - 1 do
if sp <= cp[i + 1] or i == #pts - 1 then
local segLen = cp[i + 1] - cp[i]
local tt = if segLen > 1e-9 then (sp - cp[i]) / segLen else 0
return pts[i][1] + (pts[i + 1][1] - pts[i][1]) * tt, pts[i][2] + (pts[i + 1][2] - pts[i][2]) * tt
end
end
return pts[#pts][1], pts[#pts][2]
end
local function capAlpha(fx: number, fy: number, cx: number, cy: number): (number, number)
local dx, dy = fx - cx, fy - cy
local d2 = dx * dx + dy * dy
if d2 > TRACE.cut2 then
return 0, 0
end
local d = math.sqrt(d2)
local core = math.clamp(TRACE.half - d + 0.5, 0, 1)
local ov = math.max(0, d - TRACE.half)
local glow = TRACE.gp1 * math.exp(-(ov * ov) * TRACE.inv1) + TRACE.gp2 * math.exp(-(ov * ov) * TRACE.inv2)
return core, glow
end
local function updateTrace(u: number)
if not TRACE or not V.traceCore then
return
end
local off = 120 - 680 * u
local s0, s1 = -off, -off + 120
local bufC, bufG = TRACE.bufCore, TRACE.bufGlow
local idxs, sS, aX, aY, aC, aG = TRACE.actIdx, TRACE.actS, TRACE.actX, TRACE.actY, TRACE.actCore, TRACE.actGlow
if s1 <= 0 or s0 >= TRACE.lenUnits then
if traceShown then
traceShown = false
for j = 1, #idxs do
local i = idxs[j] + 3
buffer.writeu8(bufC, i, 0)
buffer.writeu8(bufG, i, 0)
end
TRACE.core:WritePixelsBuffer(Vector2.zero, Vector2.new(TRACE.w, TRACE.h), bufC)
TRACE.glow:WritePixelsBuffer(Vector2.zero, Vector2.new(TRACE.w, TRACE.h), bufG)
end
return
end
traceShown = true
local hasCap0 = s0 > 0
local hasCap1 = s1 < TRACE.lenUnits
local c0x, c0y, c1x, c1y = 0, 0, 0, 0
if hasCap0 then
c0x, c0y = tracePointAt(s0)
end
if hasCap1 then
c1x, c1y = tracePointAt(s1)
end
for j = 1, #idxs do
local sv = sS[j]
local cv, gv
if sv >= s0 and sv <= s1 then
cv, gv = aC[j], aG[j]
elseif sv < s0 and hasCap0 then
cv, gv = capAlpha(aX[j], aY[j], c0x, c0y)
elseif sv > s1 and hasCap1 then
cv, gv = capAlpha(aX[j], aY[j], c1x, c1y)
else
cv, gv = 0, 0
end
local i = idxs[j] + 3
buffer.writeu8(bufC, i, math.floor(cv * 255 + 0.5))
buffer.writeu8(bufG, i, math.floor(gv * 255 + 0.5))
end
TRACE.core:WritePixelsBuffer(Vector2.zero, Vector2.new(TRACE.w, TRACE.h), bufC)
TRACE.glow:WritePixelsBuffer(Vector2.zero, Vector2.new(TRACE.w, TRACE.h), bufG)
end
updateTrace(sweepT)
local dashAlive = true
local traceAcc = 0
table.insert(APP.conns, RunService.RenderStepped:Connect(function(dt: number)
if not alive or not dashAlive or not dash.Visible then
return
end
if auroraScale then
auroraScale.Scale = 1 + 0.007 + 0.007 * math.sin(os.clock() * 0.35)
end
if D.loadSpin and D.loadSpin.Visible then
D.spinAngle = (D.spinAngle + dt * 300) % 360
D.loadSpin.Rotation = D.spinAngle
end
if TRACE then
sweepT += dt / (ECG_PERIOD[coreState] or 3.4)
if sweepT >= 1 then
sweepT -= math.floor(sweepT)
end
traceAcc += dt
local traceStep = if coreState == "idle" then 1 / 15 elseif coreState == "loaded" then 1 / 20 else 1 / 30
if traceAcc >= traceStep then
traceAcc = 0
updateTrace(sweepT)
end
end
end))
end
refreshVitals = function()
if coreState ~= "loading" and coreState ~= "loaded" then
coreState = if current then "ready" else "idle"
end
V.paintStateChip()
local gn = if current then current.name else "this build"
local sub
if coreState == "loading" then
sub = "Loading " .. (loadingName or gn) .. (if execTier == "unsupported" then (" on " .. execName .. "...") else "...")
elseif coreState == "loaded" then
sub = (loadedName or gn) .. " is in. " .. (if execTier == "unsupported" then "Check the menu." else "Menu opening.")
elseif execTier == "unsupported" then
sub = execName .. " is not supported - loading may not work."
elseif execTier == "limited" then
sub = "Core features work. Some extras may not."
elseif coreState == "idle" then
sub = "Waiting for a build. Pick one and the core wakes up."
else
sub = "Press Load to load " .. gn .. "."
end
V.sub.Text = sub
local op = ECG_OPACITY[coreState] or 1
if V.traceCore then
V.traceCore.ImageTransparency = 1 - op
V.traceGlow.ImageTransparency = 1 - op
elseif V.fallbackLine then
V.fallbackLine.BackgroundTransparency = 1 - op
end
if paintLoadBtn then
paintLoadBtn()
end
end
local gamesPage = newPage("games")
gamesPage.Parent = content
do
local gTitle = label(gamesPage, "Games", 26, C.white, Enum.FontWeight.ExtraBold, 6)
gTitle.Position = UDim2.fromOffset(PADX, 4)
gTitle.Size = UDim2.fromOffset(220, 34)
G.sub = label(gamesPage, "", 13, C.label, Enum.FontWeight.Regular, 6)
G.sub.Position = UDim2.fromOffset(PADX, 40)
G.sub.Size = UDim2.fromOffset(360, 16)
local filterState = "all"
local filters = { { key = "all", label = "All", w = 60 }, { key = "working", label = "Working", w = 92 }, { key = "dev", label = "In dev", w = 82 } }
local filterPills: { any } = {}
local totalW = 0
for _, f in ipairs(filters) do
totalW += f.w
end
totalW += (#filters - 1) * 8
local fx = PADX + CW - totalW
for i, f in ipairs(filters) do
local pill = glass(new("Frame", { Parent = gamesPage, Name = "Filter_" .. f.key, Position = UDim2.fromOffset(fx, 13), Size = UDim2.fromOffset(f.w, 32), ZIndex = 7 }), 16, 0.055)
local grad = accentFill(pill, 0)
grad.Enabled = false
local tx = label(pill, f.label, 13.5, Color3.fromRGB(182, 194, 219), Enum.FontWeight.SemiBold, 8)
tx.Size = UDim2.fromScale(1, 1)
tx.TextXAlignment = Enum.TextXAlignment.Center
local h = hit(pill, 10, "FilterHit")
h.Activated:Connect(function()
filterState = f.key
if renderGames then
renderGames()
end
end)
filterPills[i] = { key = f.key, pill = pill, grad = grad, text = tx }
fx += f.w + 8
end
local function paintFilters()
for _, fp in ipairs(filterPills) do
local on = fp.key == filterState
fp.grad.Enabled = on
fp.pill.BackgroundColor3 = C.white
fp.pill.BackgroundTransparency = if on then 0 else 0.945
fp.text.TextColor3 = if on then T.onAccent else Color3.fromRGB(182, 194, 219)
end
end
onAccent(paintFilters)
G.grid = new("ScrollingFrame", {
Parent = gamesPage,
Name = "Grid",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Position = UDim2.fromOffset(PADX, 72),
Size = UDim2.fromOffset(CW, CONTENT_H - 72 - 12),
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = C.white,
ScrollBarImageTransparency = 0.7,
ZIndex = 5,
ClipsDescendants = true,
})
G.cards = {}
G.empty = label(G.grid, "No builds match that search.", 13, C.faint, Enum.FontWeight.Regular, 6)
G.empty.Name = "EmptyState"
G.empty.Position = UDim2.fromOffset(0, 30)
G.empty.Size = UDim2.new(1, -10, 0, 20)
G.empty.TextXAlignment = Enum.TextXAlignment.Center
G.empty.Visible = false
local COLS_G, GAP_G, CARD_W, CARD_H = 3, 12, math.floor((CW - 24) / 3), 156
local function makeCard(g: any): any
local card = glass(new("Frame", { Parent = G.grid, Name = "Card_" .. g.id, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(CARD_W, CARD_H), ZIndex = 6, Visible = false }), 20, 0.055)
local cover = new("Frame", { Parent = card, BackgroundColor3 = C.cover, BorderSizePixel = 0, Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(CARD_W - 16, 92), ZIndex = 7, ClipsDescendants = true })
corner(cover, 14)
local fb = new("Frame", { Parent = cover, BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 7 })
accentFill(fb, 35)
local ini = label(fb, g.initials, 24, C.white, Enum.FontWeight.ExtraBold, 8)
ini.Size = UDim2.fromScale(1, 1)
ini.TextXAlignment = Enum.TextXAlignment.Center
ini.TextYAlignment = Enum.TextYAlignment.Center
ini.TextTransparency = 0.28
local back = new("ImageLabel", { Parent = cover, Name = "Back", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.22, 1.22), ScaleType = Enum.ScaleType.Crop, Image = "", ImageTransparency = 0.55, ZIndex = 8 })
attachCover(back, g)
local shade = new("Frame", { Parent = cover, BackgroundColor3 = C.shade, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 9 })
local shg = new("UIGradient", { Parent = shade, Rotation = 90 })
shg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.80), NumberSequenceKeypoint.new(1, 0.42) })
local holder = new("Frame", { Parent = cover, Name = "IconHolder", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(72, 72), ZIndex = 10 })
halo(holder, C.well, 13, 0.42, 4.0, 5, 11)
local icn = new("Frame", { Parent = holder, Name = "Icon", BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 12 })
corner(icn, 13)
accentFill(icn, 45)
local iIni = label(icn, g.initials, 20, C.white, Enum.FontWeight.ExtraBold, 12)
iIni.Size = UDim2.fromScale(1, 1)
iIni.TextXAlignment = Enum.TextXAlignment.Center
iIni.TextYAlignment = Enum.TextYAlignment.Center
iIni.TextTransparency = 0.25
local img = new("ImageLabel", { Parent = icn, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 13 })
corner(img, 13)
attachCover(img, g)
local iRing = new("Frame", { Parent = icn, Name = "IconRing", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 14 })
corner(iRing, 13)
stroke(iRing, C.white, 1, 0.82)
local nameDot = new("Frame", { Parent = card, Name = "NameDot", Position = UDim2.fromOffset(14, 115), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = if g.status == "dev" then C.amber else C.green, BorderSizePixel = 0, ZIndex = 9 })
corner(nameDot, -1)
local nm = label(card, g.name, 14.5, C.white, Enum.FontWeight.Bold, 8)
nm.Position = UDim2.fromOffset(26, 109)
nm.Size = UDim2.new(1, -40, 0, 18)
local e: any = { card = card, g = g, sel = false, cx = 0, cy = 2, hovered = false, moveTween = nil }
e.setSel = function(v: boolean)
e.sel = v
card.BackgroundColor3 = if v then T.a1 else C.white
card.BackgroundTransparency = if v then 0.89 else 0.945
end
e.place = function(dy: number)
if e.moveTween then
pcall(function()
e.moveTween:Cancel()
end)
end
e.moveTween = TweenService:Create(card, QUICK, { Position = UDim2.fromOffset(e.cx, e.cy + dy) })
e.moveTween:Play()
end
local h = hit(card, 12, "CardHit")
h.MouseEnter:Connect(function()
e.hovered = true
e.place(-2)
TweenService:Create(card, QUICK, { BackgroundTransparency = if e.sel then 0.83 else 0.90 }):Play()
end)
h.MouseLeave:Connect(function()
e.hovered = false
e.place(0)
TweenService:Create(card, QUICK, { BackgroundTransparency = if e.sel then 0.89 else 0.945 }):Play()
end)
h.MouseButton1Down:Connect(function()
e.place(0)
end)
h.MouseButton1Up:Connect(function()
e.place(if e.hovered then -2 else 0)
end)
h.Activated:Connect(function()
cancelCountdown()
picked = e.g
state.selected = e.g.id
saveState()
refreshAll(true)
showPage("dashboard")
end)
return e
end
renderGames = function()
paintFilters()
local n = #games
G.sub.Text = ("%d build%s in your library"):format(n, if n == 1 then "" else "s")
local q = string.lower((string.gsub(searchText, "^%s*(.-)%s*$", "%1")))
local list = {}
for _, g in ipairs(games) do
local okF = (filterState == "all") or (g.status == filterState)
local okQ = q == "" or string.find(string.lower(g.name), q, 1, true) ~= nil
if okF and okQ then
list[#list + 1] = g
end
end
local rowsN = math.ceil(#list / COLS_G)
G.grid.CanvasSize = UDim2.new(0, 0, 0, rowsN * (CARD_H + GAP_G) + 6)
G.empty.Visible = #list == 0
local seen = {}
for i, g in ipairs(list) do
local col = (i - 1) % COLS_G
local row = (i - 1) // COLS_G
local e = G.cards[g.id]
if not e then
e = makeCard(g)
G.cards[g.id] = e
end
seen[g.id] = true
if e.moveTween then
pcall(function()
e.moveTween:Cancel()
end)
e.moveTween = nil
end
e.cx = col * (CARD_W + GAP_G)
e.cy = 2 + row * (CARD_H + GAP_G)
e.card.Position = UDim2.fromOffset(e.cx, e.cy)
e.card.Visible = true
e.setSel(g == current)
end
for id, e in pairs(G.cards) do
if not seen[id] then
e.card.Visible = false
end
end
end
end
local activityPage = newPage("activity")
activityPage.Parent = content
do
local aTitle = label(activityPage, "Activity", 26, C.white, Enum.FontWeight.ExtraBold, 6)
aTitle.Position = UDim2.fromOffset(PADX, 4)
aTitle.Size = UDim2.fromOffset(220, 34)
local aSub = label(activityPage, "Recent events on this device", 13, C.label, Enum.FontWeight.Regular, 6)
aSub.Position = UDim2.fromOffset(PADX, 40)
aSub.Size = UDim2.fromOffset(360, 16)
local clearBtn = glass(new("Frame", { Parent = activityPage, Name = "ClearActivity", Position = UDim2.fromOffset(PADX + CW - 104, 10), Size = UDim2.fromOffset(104, 30), ZIndex = 7 }), 15, 0.055)
clearBtn.Visible = false
local clearRow = autoRow(clearBtn, { height = 20, gap = 6, z = 8 })
clearRow.AnchorPoint = Vector2.new(0.5, 0.5)
clearRow.Position = UDim2.fromScale(0.5, 0.5)
local clearIcon = Icons.draw(clearRow, "trash", C.quickInk, nil, 0, 0, 8, 13)
clearIcon.LayoutOrder = 1
autoText(clearRow, "Clear", 13, C.quickInk, Enum.FontWeight.SemiBold, 8, 2)
local clearHit = hit(clearBtn, 9, "ClearActivityHit")
clearHit.MouseEnter:Connect(function()
TweenService:Create(clearBtn, QUICK, { BackgroundTransparency = 0.88 }):Play()
end)
clearHit.MouseLeave:Connect(function()
TweenService:Create(clearBtn, QUICK, { BackgroundTransparency = 0.945 }):Play()
end)
clearHit.Activated:Connect(function()
if type(state.activity) == "table" and #state.activity > 0 then
table.clear(state.activity)
saveState()
renderActivity()
end
end)
A.clear = clearBtn
A.rows = {}
local actEmpty = label(activityPage, "No activity yet", 14, C.faint, Enum.FontWeight.Regular, 6)
actEmpty.Position = UDim2.fromOffset(PADX, 96)
actEmpty.Size = UDim2.fromOffset(CW, 20)
actEmpty.TextXAlignment = Enum.TextXAlignment.Center
A.empty = actEmpty
renderActivity = function()
for _, r in ipairs(A.rows) do
r:Destroy()
end
table.clear(A.rows)
local items = state.activity
local isEmpty = type(items) ~= "table" or #items == 0
A.empty.Visible = isEmpty
if A.clear then
A.clear.Visible = not isEmpty
end
if type(items) ~= "table" then
return
end
for i = 1, math.min(#items, 8) do
local it = items[i]
if type(it) == "table" then
local row = glass(new("Frame", { Parent = activityPage, Name = "ActRow" .. i, Position = UDim2.fromOffset(PADX, 72 + (i - 1) * 52), Size = UDim2.fromOffset(CW, 44), ZIndex = 6 }), 16, 0.05)
local col = if it.kind == "ok" then T.a1 elseif it.kind == "err" then C.rose else C.dim
local dot = new("Frame", { Parent = row, BackgroundColor3 = col, BorderSizePixel = 0, Position = UDim2.fromOffset(16, 18), Size = UDim2.fromOffset(8, 8), ZIndex = 8 })
corner(dot, -1)
local tx = label(row, tostring(it.text or ""), 14, Color3.fromRGB(230, 237, 251), Enum.FontWeight.Medium, 8)
tx.Position = UDim2.fromOffset(38, 0)
tx.Size = UDim2.new(1, -38 - 70, 1, 0)
tx.TextYAlignment = Enum.TextYAlignment.Center
local timeText = ""
if type(it.t) == "number" then
local okD, s = pcall(os.date, "%H:%M", it.t)
if okD then
timeText = s
end
end
local tm = label(row, timeText, 12.5, C.label, Enum.FontWeight.Regular, 8)
tm.AnchorPoint = Vector2.new(1, 0.5)
tm.Position = UDim2.new(1, -16, 0.5, 0)
tm.Size = UDim2.fromOffset(56, 14)
tm.TextXAlignment = Enum.TextXAlignment.Right
A.rows[#A.rows + 1] = row
end
end
end
end
local function addActivity(text: string, kind: string)
table.insert(state.activity, 1, { text = text, kind = kind or "info", t = os.time() })
while #state.activity > 12 do
table.remove(state.activity)
end
saveState()
if currentPage == "activity" then
renderActivity()
else
unseen = math.min(unseen + 1, 99)
refreshBadges()
end
end
local settingsPage = newPage("settings")
settingsPage.Parent = content
do
local sTitle = label(settingsPage, "Settings", 26, C.white, Enum.FontWeight.ExtraBold, 6)
sTitle.Position = UDim2.fromOffset(PADX, 4)
sTitle.Size = UDim2.fromOffset(220, 34)
local sSub = label(settingsPage, "Saved on this device", 13, C.label, Enum.FontWeight.Regular, 6)
sSub.Position = UDim2.fromOffset(PADX, 40)
sSub.Size = UDim2.fromOffset(360, 16)
local sCard = glass(new("Frame", { Parent = settingsPage, Name = "SetCard", Position = UDim2.fromOffset(PADX, 72), Size = UDim2.fromOffset(CW, 272), ZIndex = 6 }), 22, nil, nil, true)
local function makeLoaderToggle(x: number, y: number, value: boolean, onChange: (boolean) -> ()): any
local track = new("Frame", { Parent = sCard, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(42, 24), BackgroundColor3 = C.white, BackgroundTransparency = 0.90, BorderSizePixel = 0, ZIndex = 8 })
corner(track, 12)
local outline = stroke(track, C.white, 1, 0.88)
local fill = new("Frame", { Parent = track, Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 8, Visible = false })
corner(fill, 12)
accentFill(fill, 0)
local knob = new("Frame", { Parent = track, Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = Color3.fromRGB(182, 194, 219), BorderSizePixel = 0, ZIndex = 9 })
corner(knob, -1)
local on = value == true
local function paint()
fill.Visible = on
outline.Enabled = not on
knob.Position = UDim2.fromOffset(if on then 22 else 4, 4)
knob.BackgroundColor3 = if on then T.white else Color3.fromRGB(182, 194, 219)
end
local h = hit(track, 10, "ToggleHit")
h.Activated:Connect(function()
on = not on
paint()
if onChange then
onChange(on)
end
end)
paint()
return {
Set = function(_, v: boolean)
on = v == true
paint()
end,
}
end
local function settingRow(i: number, name: string, desc: string): number
local y = 8 + (i - 1) * 64
local t = label(sCard, name, 15.5, C.white, Enum.FontWeight.SemiBold, 7)
t.Position = UDim2.fromOffset(22, y + 11)
t.Size = UDim2.new(1, -120, 0, 18)
local d = label(sCard, desc, 13, C.label, Enum.FontWeight.Regular, 7)
d.Position = UDim2.fromOffset(22, y + 31)
d.Size = UDim2.new(1, -230, 0, 15)
if i > 1 then
new("Frame", { Parent = sCard, BackgroundColor3 = C.white, BackgroundTransparency = 0.92, BorderSizePixel = 0, Position = UDim2.fromOffset(22, y), Size = UDim2.new(1, -44, 0, 1), ZIndex = 7 })
end
return y
end
local y1 = settingRow(1, "Select my game", "Pick the game you are in when the loader opens")
S.selectToggle = makeLoaderToggle(CW - 22 - 42, y1 + 20, state.selectGame, function(on)
state.selectGame = on
saveState()
end)
local y2 = settingRow(2, "Auto load selected game", ("Loads it by itself after %d seconds when the game matches"):format(autoSeconds))
S.autoToggle = makeLoaderToggle(CW - 22 - 42, y2 + 20, state.autoLoad, function(on)
state.autoLoad = on
saveState()
if paintAutoButton then
paintAutoButton()
end
if syncAutoLoad then
syncAutoLoad()
end
end)
local y3 = settingRow(3, "Accent", "Colour of the loader")
local swatches: { any } = {}
local function pickAccent(a: any)
state.accent = a.name
saveState()
setAccent(a.a1, a.a2)
updateSwatches()
end
for i, a in ipairs(accents) do
local x = CW - 22 - 28 - (#accents - i) * 34
local outer = new("Frame", { Parent = sCard, BackgroundColor3 = C.white, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(x, y3 + 18), Size = UDim2.fromOffset(28, 28), ZIndex = 8 })
corner(outer, -1)
local ring = stroke(outer, C.white, 2, 0)
ring.Enabled = false
local inner = new("Frame", { Parent = outer, BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(24, 24), ZIndex = 9 })
corner(inner, -1)
local g = new("UIGradient", { Parent = inner, Rotation = 45 })
g.Color = ColorSequence.new(a.a1, a.a2)
local h = hit(outer, 10, "SwatchHit")
h.Activated:Connect(function()
pickAccent(a)
end)
swatches[#swatches + 1] = { name = a.name, ring = ring }
end
updateSwatches = function()
for _, s in ipairs(swatches) do
s.ring.Enabled = (s.name == state.accent)
end
end
do
local y4 = settingRow(4, "Auto load cancel key", "Optional key that cancels a pending auto load")
local keyBtn = glass(new("Frame", { Parent = sCard, Name = "CancelKeyBtn", Position = UDim2.fromOffset(CW - 22 - 24 - 8 - 104, y4 + 17), Size = UDim2.fromOffset(104, 30), ZIndex = 8 }), 15, 0.055)
local keyStroke = keyBtn:FindFirstChildOfClass("UIStroke")
local keyLabel = label(keyBtn, "None", 13, C.label, Enum.FontWeight.SemiBold, 9)
keyLabel.Size = UDim2.fromScale(1, 1)
keyLabel.TextXAlignment = Enum.TextXAlignment.Center
keyLabel.TextYAlignment = Enum.TextYAlignment.Center
local keyHit = hit(keyBtn, 10, "CancelKeyHit")
local clearBtn = glass(new("Frame", { Parent = sCard, Name = "CancelKeyClear", Position = UDim2.fromOffset(CW - 22 - 24, y4 + 20), Size = UDim2.fromOffset(24, 24), ZIndex = 8 }), 12, 0.055)
local clearIcon = Icons.draw(clearBtn, "close", C.label, nil, 7, 7, 9, 10)
local clearHit = hit(clearBtn, 10, "CancelKeyClearHit")
paintKeySetting = function()
local has = type(state.cancelKey) == "string" and state.cancelKey ~= ""
clearBtn.Visible = has and not keyCapture
if keyCapture then
keyBtn.BackgroundColor3 = T.a1
keyBtn.BackgroundTransparency = 0.86
keyStroke.Color = T.a1
keyStroke.Transparency = 0.35
keyLabel.Text = "Press a key"
keyLabel.TextSize = 12.5
keyLabel.TextColor3 = lighter(T.a1, 0.25)
else
keyBtn.BackgroundColor3 = C.white
keyBtn.BackgroundTransparency = 0.945
keyStroke.Color = C.white
keyStroke.Transparency = 0.91
keyLabel.Text = if has then state.cancelKey else "None"
keyLabel.TextSize = 13
keyLabel.TextColor3 = if has then C.white else C.label
end
end
keyHit.MouseEnter:Connect(function()
if not keyCapture then
TweenService:Create(keyBtn, QUICK, { BackgroundTransparency = 0.90 }):Play()
end
end)
keyHit.MouseLeave:Connect(function()
if not keyCapture then
TweenService:Create(keyBtn, QUICK, { BackgroundTransparency = 0.945 }):Play()
end
end)
keyHit.Activated:Connect(function()
keyCapture = not keyCapture
if keyCapture then
pcall(function()
searchInput:ReleaseFocus()
end)
end
if paintKeySetting then
paintKeySetting()
end
end)
clearHit.MouseEnter:Connect(function()
TweenService:Create(clearBtn, QUICK, { BackgroundTransparency = 0.88 }):Play()
Icons.recolour(clearIcon, C.rose)
end)
clearHit.MouseLeave:Connect(function()
TweenService:Create(clearBtn, QUICK, { BackgroundTransparency = 0.945 }):Play()
Icons.recolour(clearIcon, C.label)
end)
clearHit.Activated:Connect(function()
keyCapture = false
state.cancelKey = ""
saveState()
if paintKeySetting then
paintKeySetting()
end
if refreshCardKeyHint then
refreshCardKeyHint()
end
end)
if paintKeySetting then
paintKeySetting()
end
onAccent(function()
if keyCapture and paintKeySetting then
paintKeySetting()
end
end)
end
updateSwatches()
onAccent(function()
updateSwatches()
end)
end
do
local CD_W, CD_H = 452, 150
local scrim = new("TextButton", {
Parent = content, Name = "AutoScrim", BackgroundColor3 = C.shade, BackgroundTransparency = 1,
BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false,
Visible = false, ZIndex = 38,
})
local card = new("Frame", {
Parent = content, Name = "AutoCard", BackgroundColor3 = C.cover, BackgroundTransparency = 0.02,
BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
Size = UDim2.fromOffset(CD_W, CD_H), Visible = false, ZIndex = 40,
})
glass(card, 24, 0, 0, true)
card.BackgroundColor3 = Color3.fromRGB(8, 12, 24)
card.BackgroundTransparency = 1
local cardScale = new("UIScale", { Parent = card, Scale = 1 })
halo(card, C.well, 24, 0.40, 6.8, 7, 2, 6)
local cardBg = new("Frame", { Parent = card, Name = "Bg", BackgroundColor3 = C.white, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1 })
corner(cardBg, 24)
local bgGrad = new("UIGradient", { Parent = cardBg, Rotation = 135 })
onAccent(function(a1, a2)
local function mix(base: Color3, accent: Color3, k: number): Color3
return Color3.new(base.R + (accent.R - base.R) * k, base.G + (accent.G - base.G) * k, base.B + (accent.B - base.B) * k)
end
bgGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, mix(Color3.fromRGB(17, 25, 50), a2, 0.26)),
ColorSequenceKeypoint.new(0.55, mix(Color3.fromRGB(11, 16, 34), a2, 0.09)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 10, 22)),
})
end)
local iconBox = new("Frame", { Parent = card, Name = "AutoIcon", BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(22, 20), Size = UDim2.fromOffset(50, 50), ZIndex = 7 })
corner(iconBox, 13)
accentFill(iconBox, 45)
local iconIni = label(iconBox, "RS", 19, C.white, Enum.FontWeight.ExtraBold, 8)
iconIni.Size = UDim2.fromScale(1, 1)
iconIni.TextXAlignment = Enum.TextXAlignment.Center
iconIni.TextYAlignment = Enum.TextYAlignment.Center
iconIni.TextTransparency = 0.25
local iconImg = new("ImageLabel", { Parent = card, Name = "AutoIconImg", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(22, 20), Size = UDim2.fromOffset(50, 50), ScaleType = Enum.ScaleType.Crop, Image = "", ZIndex = 8 })
corner(iconImg, 13)
local iconRing = new("Frame", { Parent = card, Name = "AutoIconRing", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(22, 20), Size = UDim2.fromOffset(50, 50), ZIndex = 9 })
corner(iconRing, 13)
stroke(iconRing, C.white, 1, 0.84)
local title = label(card, "Ragdoll Soccer", 20, C.white, Enum.FontWeight.ExtraBold, 8)
title.Position = UDim2.fromOffset(86, 21)
title.Size = UDim2.fromOffset(260, 26)
local sub = label(card, "Script loads automatically", 13.5, C.sub, Enum.FontWeight.Medium, 8)
sub.Position = UDim2.fromOffset(86, 49)
sub.Size = UDim2.fromOffset(260, 18)
local numLabel = label(card, "5", 36, C.white, Enum.FontWeight.ExtraBold, 8)
numLabel.AnchorPoint = Vector2.new(1, 0.5)
numLabel.Position = UDim2.new(1, -42, 0, 40)
numLabel.Size = UDim2.fromOffset(120, 42)
numLabel.TextXAlignment = Enum.TextXAlignment.Right
numLabel.TextYAlignment = Enum.TextYAlignment.Center
numLabel.TextTruncate = Enum.TextTruncate.None
local numGrad = new("UIGradient", { Parent = numLabel, Rotation = 90 })
onAccent(function(a1, a2)
numGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, lighter(a1, 0.42)),
ColorSequenceKeypoint.new(0.55, a1),
ColorSequenceKeypoint.new(1, lighter(a2, 0.14)),
})
end)
local numScale = new("UIScale", { Parent = numLabel, Scale = 1 })
local unitLabel = label(card, "s", 13.5, C.label, Enum.FontWeight.SemiBold, 8)
unitLabel.AnchorPoint = Vector2.new(0, 0.5)
unitLabel.Position = UDim2.new(1, -38, 0, 49)
unitLabel.Size = UDim2.fromOffset(16, 18)
unitLabel.TextXAlignment = Enum.TextXAlignment.Left
unitLabel.TextYAlignment = Enum.TextYAlignment.Center
unitLabel.TextTruncate = Enum.TextTruncate.None
local cancelBtn = glass(new("Frame", { Parent = card, Name = "AutoCancel", Position = UDim2.fromOffset(22, 86), Size = UDim2.fromOffset(198, 42), ZIndex = 7 }), 21, 0.06)
local cancelLabel = label(cancelBtn, "Cancel", 14.5, C.text, Enum.FontWeight.SemiBold, 9)
cancelLabel.Size = UDim2.fromScale(1, 1)
cancelLabel.TextXAlignment = Enum.TextXAlignment.Center
cancelLabel.TextYAlignment = Enum.TextYAlignment.Center
local keyCap = autoRow(cancelBtn, { name = "KeyCap", height = 22, gap = 0, padding = 8, bg = C.white, bgAlpha = 0.09, lineA = 0.16, radius = 7, z = 10 })
keyCap.AnchorPoint = Vector2.new(1, 0.5)
keyCap.Position = UDim2.new(1, -11, 0.5, 0)
local keyCapText = autoText(keyCap, "X", 11.5, C.soft, Enum.FontWeight.Bold, 11, 1)
local cancelHit = hit(cancelBtn, 11, "AutoCancelHit")
cancelHit.MouseEnter:Connect(function()
TweenService:Create(cancelBtn, QUICK, { BackgroundTransparency = 0.89 }):Play()
end)
cancelHit.MouseLeave:Connect(function()
TweenService:Create(cancelBtn, QUICK, { BackgroundTransparency = 0.94 }):Play()
end)
cancelHit.Activated:Connect(function()
cancelCountdown("cancel")
end)
local loadBtn = new("Frame", { Parent = card, Name = "AutoLoadNow", BackgroundColor3 = C.white, BorderSizePixel = 0, Position = UDim2.fromOffset(232, 86), Size = UDim2.fromOffset(198, 42), ZIndex = 7 })
corner(loadBtn, 21)
accentFill(loadBtn, 10)
stroke(loadBtn, C.white, 1, 0.82)
local loadLabel = label(loadBtn, "Load now", 14.5, C.white, Enum.FontWeight.ExtraBold, 9)
loadLabel.Position = UDim2.fromOffset(55, 0)
loadLabel.Size = UDim2.fromOffset(68, 42)
loadLabel.TextYAlignment = Enum.TextYAlignment.Center
local loadArrow = Icons.draw(loadBtn, "arrow", C.white, nil, 127, 13, 9, 15)
local loadHit = hit(loadBtn, 11, "AutoLoadNowHit")
loadHit.MouseEnter:Connect(function()
TweenService:Create(loadArrow, QUICK, { Position = UDim2.fromOffset(130, 13) }):Play()
end)
loadHit.MouseLeave:Connect(function()
TweenService:Create(loadArrow, QUICK, { Position = UDim2.fromOffset(127, 13) }):Play()
end)
loadHit.Activated:Connect(function()
local g = CD.game
if g then
doLoad(g)
end
end)
local track = new("Frame", { Parent = card, Name = "AutoTrack", BackgroundColor3 = C.white, BackgroundTransparency = 0.88, BorderSizePixel = 0, Position = UDim2.fromOffset(22, 136), Size = UDim2.fromOffset(CD_W - 44, 2), ZIndex = 7 })
corner(track, -1)
local fill = new("Frame", { Parent = track, Name = "Fill", BackgroundColor3 = C.white, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromScale(1, 1), ZIndex = 8 })
corner(fill, -1)
accentFill(fill, 0)
CD = {
anim = 0, game = nil, scrim = scrim, card = card, scale = cardScale,
iconIni = iconIni, iconImg = iconImg, title = title, sub = sub,
numLabel = numLabel, numScale = numScale, numTween = nil,
keyCap = keyCap, keyCapText = keyCapText,
fill = fill, fillTween = nil, posTween = nil, scaleTween = nil, scrimTween = nil,
}
refreshCardKeyHint = function()
local k = state.cancelKey
if type(k) ~= "string" then
k = ""
end
keyCapText.Text = k
keyCap.Visible = k ~= ""
end
local function cancelCardTweens()
for _, key in ipairs({ "posTween", "scaleTween", "scrimTween", "fillTween", "numTween" }) do
local tw = CD[key]
if tw then
pcall(function()
tw:Cancel()
end)
CD[key] = nil
end
end
end
cdShow = function(g: any)
CD.game = g
CD.anim += 1
cancelCardTweens()
CD.iconIni.Text = g.initials
attachCover(CD.iconImg, g)
CD.title.Text = g.name
CD.sub.Text = "Script loads automatically"
CD.numLabel.Text = ("%d"):format(math.ceil(autoSeconds))
CD.numScale.Scale = 1
refreshCardKeyHint()
CD.fill.Size = UDim2.fromScale(1, 1)
scrim.Visible = true
scrim.BackgroundTransparency = 1
card.Visible = true
card.Position = UDim2.new(0.5, 0, 0.5, 14)
cardScale.Scale = 0.97
CD.scrimTween = TweenService:Create(scrim, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.52 })
CD.scrimTween:Play()
CD.posTween = TweenService:Create(card, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0.5, 0) })
CD.posTween:Play()
CD.scaleTween = TweenService:Create(cardScale, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
CD.scaleTween:Play()
CD.fillTween = TweenService:Create(CD.fill, TweenInfo.new(autoSeconds, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 1, 1) })
CD.fillTween:Play()
end
cdTick = function(left: number)
CD.numLabel.Text = ("%d"):format(left)
CD.numScale.Scale = 1.12
if CD.numTween then
pcall(function()
CD.numTween:Cancel()
end)
end
CD.numTween = TweenService:Create(CD.numScale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
CD.numTween:Play()
end
cdHide = function(instant: boolean?)
CD.game = nil
CD.anim += 1
local tok = CD.anim
cancelCardTweens()
if instant then
card.Visible = false
scrim.Visible = false
return
end
if not card.Visible then
scrim.Visible = false
return
end
local exitInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
CD.scrimTween = TweenService:Create(scrim, exitInfo, { BackgroundTransparency = 1 })
CD.scrimTween:Play()
CD.posTween = TweenService:Create(card, exitInfo, { Position = UDim2.new(0.5, 0, 0.5, 8) })
CD.posTween:Play()
CD.scaleTween = TweenService:Create(cardScale, exitInfo, { Scale = 0.98 })
CD.scaleTween:Play()
task.delay(0.16, function()
if CD.anim == tok then
card.Visible = false
scrim.Visible = false
end
end)
end
end
local loadErrFlash: any = nil
local function flashLoadError()
local flash = {}
loadErrFlash = flash
paintLoadBtn()
task.delay(2.2, function()
if loadErrFlash == flash then
loadErrFlash = nil
if alive then
paintLoadBtn()
end
end
end)
end
paintLoadBtn = function()
local st = "normal"
if coreState == "loading" then
st = "loading"
elseif coreState == "loaded" then
st = "loaded"
elseif loadErrFlash then
st = "err"
end
local on = D.loadBtnOn == true or st ~= "normal"
D.loadBtn.BackgroundColor3 = C.white
D.loadBtn.BackgroundTransparency = if on then 0 else 0.93
D.loadGrad.Enabled = on
D.loadStroke.Enabled = on
local ink = if on then T.onAccent else C.faint
local fillA, fillB = T.a1, T.a2
local glow = T.a2
if st == "normal" then
D.loadLabel.Text = "Load"
D.loadLabel.TextSize = 15
D.loadLabel.Position = UDim2.fromOffset(26, 0)
D.loadLabel.Size = UDim2.fromOffset(40, 40)
D.loadArrow.Position = UDim2.fromOffset(72, 12)
D.loadArrow.Visible = on
D.loadSpin.Visible = false
D.loadCheck.Visible = false
D.loadX.Visible = false
elseif st == "loading" then
D.loadLabel.Text = "Loading"
D.loadLabel.TextSize = 14
D.loadLabel.Position = UDim2.fromOffset(17, 0)
D.loadLabel.Size = UDim2.fromOffset(60, 40)
ink = T.onAccent
D.loadArrow.Visible = false
D.loadSpin.Visible = true
D.loadCheck.Visible = false
D.loadX.Visible = false
Icons.recolour(D.loadSpin, ink)
elseif st == "loaded" then
D.loadLabel.Text = "Loaded"
D.loadLabel.TextSize = 14
D.loadLabel.Position = UDim2.fromOffset(20, 0)
D.loadLabel.Size = UDim2.fromOffset(54, 40)
ink = C.avatarInk
fillA, fillB = lighter(C.green, 0.18), C.green
glow = C.green
D.loadArrow.Visible = false
D.loadSpin.Visible = false
D.loadCheck.Visible = true
D.loadX.Visible = false
Icons.recolour(D.loadCheck, ink)
else
D.loadLabel.Text = "Failed"
D.loadLabel.TextSize = 14
D.loadLabel.Position = UDim2.fromOffset(22, 0)
D.loadLabel.Size = UDim2.fromOffset(48, 40)
ink = C.avatarInk
fillA, fillB = lighter(C.rose, 0.14), C.rose
glow = C.rose
D.loadArrow.Visible = false
D.loadSpin.Visible = false
D.loadCheck.Visible = false
D.loadX.Visible = true
Icons.recolour(D.loadX, ink)
end
if on then
D.loadGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, fillA),
ColorSequenceKeypoint.new(1, fillB),
})
end
D.loadLabel.TextColor3 = ink
Icons.recolour(D.loadArrow, ink)
if D.loadGlow then
D.loadGlow.Visible = on
haloColour(D.loadGlow, glow)
end
end
onAccent(function()
if D.loadBtnOn ~= nil then
paintLoadBtn()
end
end)	local function paintHeroAccent()
local endCol = Color3.new(
T.a2.R * 0.7 + (199 / 255) * 0.3,
T.a2.G * 0.7 + (179 / 255) * 0.3,
T.a2.B * 0.7 + (255 / 255) * 0.3
)
local wEnd, aStart
if current then
D.h1b.Text = "to load."
wEnd, aStart = 0.18, 0.30
else
D.h1b.Text = "to get started."
wEnd, aStart = 0.11, 0.20
end
D.h1bGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, C.white),
ColorSequenceKeypoint.new(wEnd, C.white),
ColorSequenceKeypoint.new(aStart, T.a1),
ColorSequenceKeypoint.new(1, endCol),
})
D.pillDot.BackgroundColor3 = if current and current.status == "dev" then C.amber else T.a1
local light = lighter(T.a1, 0.22)
Icons.recolour(D.unlock, light)
Icons.recolour(D.lock, light)
D.viewAll.TextColor3 = T.a1
end
onAccent(paintHeroAccent)
onAccent(function()
if paintQuick then
paintQuick()
end
if paintTiles then
paintTiles()
end
end)
refreshDashboard = function()
if current then
D.pillText.Text = if current.status == "dev" then "In development" else "Working"
D.h1a.Text = "Your game is ready"
D.heroInit.Text = current.initials
D.heroFrontInit.Text = current.initials
D.name.Text = current.name
D.meta.Text = (if current.key then "Key required · " else "") .. current.statusText .. (if type(current.updated) == "string" then (" · Updated " .. current.updated) else "")
D.loadInfo.Text = if current.key then "This build needs a key. Press Load to enter it." else "Ready when you are. Press Load to load it."
attachCover(D.heroBack, current)
attachCover(D.heroFrontImg, current)
else
D.pillText.Text = "Idle"
D.h1a.Text = "Pick a game"
D.heroInit.Text = "S"
D.heroFrontInit.Text = "S"
D.heroBack:SetAttribute("CoverId", nil)
D.heroBack.Image = ""
D.heroFrontImg:SetAttribute("CoverId", nil)
D.heroFrontImg.Image = ""
D.name.Text = "No game selected"
D.meta.Text = "Pick a build from the Games page"
D.loadInfo.Text = "Pick a game from the list to load."
end
D.lock.Visible = current ~= nil and current.key == true
D.unlock.Visible = not (current ~= nil and current.key == true)
D.loadBtnOn = current ~= nil
paintHeroAccent()
paintLoadBtn()
paintQuick()
refreshVitals()
refreshHint()
D.rebuildTiles()
end
refreshHint = function()
if inlineHold.text ~= "" then
D.dashHint.Text = inlineHold.text
D.dashHint.TextColor3 = kindColor(inlineHold.kind)
elseif current then
D.dashHint.Text = "Ready when you are - press Load, or pick another game from the Games page."
D.dashHint.TextColor3 = C.dim
else
D.dashHint.Text = "Pick a game from the list or the Games page."
D.dashHint.TextColor3 = C.dim
end
end
local function flashInline(text: string, kind: string, secs: number)
inlineHold.token += 1
local tok = inlineHold.token
inlineHold.text = text
inlineHold.kind = kind or "ok"
refreshHint()
task.delay(secs or 5, function()
if inlineHold.token == tok then
inlineHold.text = ""
if alive then
refreshHint()
end
end
end)
end
cancelCountdown = function(reason: string?)
if not countdown then
return
end
local c = countdown
countdown = nil
cdHide(false)
if refreshHint then
refreshHint()
end
if reason == "off" then
flashInline("Auto load turned off - countdown cancelled.", "dim", 4)
elseif reason == "cancel" or reason == "key" then
flashInline("Auto load cancelled - " .. c.g.name .. " was not loaded.", "dim", 4)
end
end
local function startCountdown(g: any)
if countdown then
return
end
local c = { left = math.ceil(autoSeconds), g = g }
countdown = c
cdShow(g)
task.spawn(function()
local elapsed = 0
local lastLeft = c.left
while countdown == c and alive do
local dt = task.wait(0.05)
if countdown ~= c or not alive then
return
end
elapsed += dt
local remaining = autoSeconds - elapsed
if remaining <= 0 then
countdown = nil
cdHide(false)
if refreshHint then
refreshHint()
end
if alive then
doLoad(g)
end
return
end
local left = math.max(0, math.ceil(remaining - 0.0001))
if left ~= lastLeft then
lastLeft = left
c.left = left
cdTick(left)
end
end
end)
end
syncAutoLoad = function()
if state.autoLoad then
if countdown then
return
end
local detected = detectGame()
if picked and detected == picked and coreState ~= "loading" and loadedName ~= picked.name then
startCountdown(picked)
end
elseif countdown then
cancelCountdown("off")
end
end
doLoad = function(g: any)
if not g then
return
end
cancelCountdown()
if type(spec.OnLoad) == "function" then
coreToken += 1
local token = coreToken
coreState = "loading"
loadingName = g.name
refreshVitals()
flashInline("Loading " .. g.name .. " - one moment.", "ok", 20)
local ok, err = pcall(spec.OnLoad, g, self)
if not alive then
return
end
if ok then
addActivity("Loaded " .. g.name, "ok")
if coreToken == token then
loadedName = g.name
coreState = "loaded"
refreshVitals()
flashInline("Loaded " .. g.name .. " - the menu is opening.", "ok", 6)
task.delay(3.2, function()
if alive and coreToken == token and coreState == "loaded" then
coreState = if current then "ready" else "idle"
refreshVitals()
end
end)
end
else
addActivity("Load failed: " .. g.name, "err")
self:Notify({ Title = "Load failed", Text = tostring(err), Kind = "Error" })
if coreToken == token then
coreState = if g == current then "ready" else "idle"
refreshVitals()
flashInline("Load failed: " .. g.name, "err", 5)
flashLoadError()
end
end
return
end
local function getSource(): (string?, string?, string?)
local cands = {}
if g.path then
cands[#cands + 1] = g.path
local base = string.match(g.path, "([^/\\]+)$")
if base then
cands[#cands + 1] = base
end
end
for _, cand in ipairs(cands) do
if type(isfile) == "function" and isfile(cand) then
local ok, body = pcall(readfile, cand)
if ok and type(body) == "string" and #body >= 16 then
return body, "local", cand
end
end
end
if repo ~= "" and g.path then
local ok, body = pcall(function()
return game:HttpGet(repo .. g.path)
end)
if ok and type(body) == "string" and #body >= 16 then
return body, "repo", nil
end
return nil, nil, tostring(body)
end
return nil, nil, "no local copy in the workspace and no Repo URL set"
end
coreToken += 1
local token = coreToken
loadingName = g.name
coreState = "loading"
refreshVitals()
flashInline(
if execTier == "unsupported"
then ("Loading %s on %s - unsupported, so it may not work."):format(g.name, execName)
else ("Loading %s - one moment."):format(g.name),
"ok",
20
)
task.spawn(function()
local src, where, detail = getSource()
if not src then
addActivity("Could not load " .. g.name, "err")
if alive then
if coreToken == token then
coreState = if g == current then "ready" else "idle"
refreshVitals()
flashInline("Could not load " .. g.name .. " - no script source.", "err", 5)
flashLoadError()
end
self:Notify({ Title = "Load failed", Text = "No script source: " .. tostring(detail), Kind = "Error" })
end
return
end
local chunk, cerr = loadstring((string.gsub(src, "^\239\187\191", "")))
if not chunk then
addActivity("Compile failed: " .. g.name, "err")
if alive then
if coreToken == token then
coreState = if g == current then "ready" else "idle"
refreshVitals()
flashInline("Compile failed: " .. g.name, "err", 5)
flashLoadError()
end
self:Notify({ Title = "Compile failed", Text = tostring(cerr), Kind = "Error" })
end
return
end
addActivity(("Loading %s (%s)"):format(g.name, if where == "local" then ("local: " .. tostring(detail)) else "repo"), "info")
local ok, runErr = pcall(chunk)
if not alive then
return
end
if ok then
addActivity("Loaded " .. g.name, "ok")
self:Notify({ Title = "Loaded", Text = g.name, Kind = "Success" })
if coreToken == token then
loadedName = g.name
coreState = "loaded"
refreshVitals()
flashInline(
if execTier == "unsupported"
then ("Load attempted on %s - check whether the menu opened."):format(execName)
else ("Loaded %s - the menu is opening."):format(g.name),
"ok",
6
)
task.delay(3.2, function()
if alive and coreToken == token and coreState == "loaded" then
coreState = if current then "ready" else "idle"
refreshVitals()
end
end)
end
else
addActivity("Crashed on startup: " .. g.name, "err")
self:Notify({ Title = "Script crashed", Text = tostring(runErr), Kind = "Error" })
if coreToken == token then
coreState = if g == current then "ready" else "idle"
refreshVitals()
flashInline("Crashed on startup: " .. g.name, "err", 5)
flashLoadError()
end
end
end)
end
local function stopPageMove(p: Frame?)
if p and pagePosTweens[p] then
pcall(function()
pagePosTweens[p]:Cancel()
end)
pagePosTweens[p] = nil
end
end
local function applyPage(key: string)
for k, p in pairs(pages) do
p.Visible = (k == key)
end
for k, n in pairs(navItems) do
n.setActive(k == key)
end
local p = pages[key]
stopPageMove(p)
p.Position = UDim2.fromOffset(0, 0)
if key == "games" and renderGames then
renderGames()
elseif key == "activity" then
if unseen > 0 then
unseen = 0
refreshBadges()
end
renderActivity()
elseif key == "dashboard" then
refreshDashboard()
end
end
showPage = function(key: string)
if not pages[key] then
return
end
if keyCapture then
keyCapture = false
if paintKeySetting then
paintKeySetting()
end
end
if pageShown == nil then
currentPage = key
pageShown = key
applyPage(key)
selectNav(key, true)
return
end
if key == currentPage then
pageAnim += 1
currentPage = key
pageShown = key
if pageVeilTween then
pcall(function()
pageVeilTween:Cancel()
end)
pageVeilTween = nil
end
pageVeil.Visible = false
applyPage(key)
selectNav(key, true)
return
end
local prev = pageShown or currentPage
pageAnim += 1
local tok = pageAnim
currentPage = key
local dx = if (pageOrder[key] or 1) >= (pageOrder[prev] or 1) then 14 else -14
selectNav(key, false)
pageVeil.Visible = true
pageVeil.BackgroundTransparency = 1
if pageVeilTween then
pcall(function()
pageVeilTween:Cancel()
end)
end
pageVeilTween = TweenService:Create(pageVeil, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.52 })
pageVeilTween:Play()
task.delay(0.055, function()
if not alive or pageAnim ~= tok then
return
end
applyPage(key)
pageShown = key
local p = pages[key]
p.Position = UDim2.fromOffset(dx, 0)
pagePosTweens[p] = TweenService:Create(p, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) })
pagePosTweens[p]:Play()
if pageVeilTween then
pcall(function()
pageVeilTween:Cancel()
end)
end
pageVeilTween = TweenService:Create(pageVeil, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
pageVeilTween:Play()
task.delay(0.22, function()
if alive and pageAnim == tok then
pageVeil.Visible = false
end
end)
end)
end
local function currentTargetFromState(): any
if picked then
return picked
end
return state.selected and findGame(state.selected) or nil
end
refreshAll = function(skipPageRender: boolean?)
inlineHold.text = ""
inlineHold.token += 1
current = currentTargetFromState()
if coreState ~= "loading" then
coreState = if current then "ready" else "idle"
coreToken += 1
end
refreshDashboard()
if not skipPageRender and currentPage == "games" and renderGames then
renderGames()
end
end
local searchRenderToken = 0
searchInput.Changed:Connect(function()
searchText = searchInput.Text or ""
if searchText ~= "" and currentPage ~= "games" then
showPage("games")
elseif currentPage == "games" and renderGames then
searchRenderToken += 1
local tok = searchRenderToken
task.delay(0.09, function()
if alive and searchRenderToken == tok and currentPage == "games" then
renderGames()
end
end)
end
end)
local navFrames = {
dashboard = "Nav_Dashboard",
games = "Nav_Games",
activity = "Nav_Activity",
settings = "Nav_Settings",
}
for key, name in pairs(navFrames) do
local f = rail:FindFirstChild(name)
local h = f and f:FindFirstChild("NavHit")
if h then
h.Activated:Connect(function()
showPage(key)
end)
end
end
local discordNav = rail:FindFirstChild("Nav_Discord")
if discordNav and discordNav:FindFirstChild("NavHit") then
discordNav.NavHit.Activated:Connect(copyDiscord)
end
do
local IGNORED = {
LeftShift = true, RightShift = true, LeftControl = true, RightControl = true,
LeftAlt = true, RightAlt = true, LeftMeta = true, RightMeta = true,
CapsLock = true, NumLock = true, ScrollLock = true, Unknown = true,
}
table.insert(APP.conns, UserInputService.InputBegan:Connect(function(input, gpe)
if not alive then
return
end
if input.UserInputType ~= Enum.UserInputType.Keyboard then
return
end
local name = if input.KeyCode then input.KeyCode.Name else ""
if keyCapture then
if gpe then
return
end
if name == "Escape" then
keyCapture = false
if paintKeySetting then
paintKeySetting()
end
return
end
if IGNORED[name] or name == "" then
return
end
keyCapture = false
state.cancelKey = name
saveState()
if paintKeySetting then
paintKeySetting()
end
if refreshCardKeyHint then
refreshCardKeyHint()
end
return
end
if countdown and not gpe and type(state.cancelKey) == "string" and state.cancelKey ~= "" and name == state.cancelKey then
cancelCountdown("key")
end
end))
end
onAccent(function()
if currentPage == "activity" and renderActivity and pages.activity.Visible then
renderActivity()
end
if currentPage == "games" and renderGames and pages.games.Visible then
renderGames()
end
end)
onAccent(refreshVitals)
Library:OnUnload(function()
alive = false
countdown = nil
pcall(function()
if TRACE then
TRACE.dim:Destroy()
TRACE.core:Destroy()
TRACE.glow:Destroy()
end
if destroyAuroraCache then
destroyAuroraCache()
end
end)
if loader and loader.Parent then
pcall(function()
loader:Destroy()
end)
end
end)
if state.selectGame then
picked = detectGame()
end
if not picked then
picked = state.selected and findGame(state.selected) or nil
end
if picked then
state.selected = picked.id
saveState()
end
refreshAll()
renderActivity()
refreshBadges()
showPage("dashboard")
fit()
task.defer(fit)
task.delay(0.15, fit)
for _, fn in ipairs({ paintQuick, paintHeroAccent, paintLoadBtn, paintTiles, refreshVitals }) do
pcall(fn)
end
updateSwatches()
if syncAutoLoad then
syncAutoLoad()
end
local handle = {
frame = loader,
state = state,
executor = { name = execName, tier = execTier },
showPage = function(key: string)
showPage(key)
end,
pick = function(id: any)
local g = findGame(id)
if g then
cancelCountdown()
picked = g
state.selected = g.id
saveState()
refreshAll()
end
end,
load = function(id: any)
local g = if id ~= nil then findGame(id) or current else current
if g then
doLoad(g)
end
end,
reload = function()
showPage("dashboard")
picked = if state.selectGame then detectGame() else nil
if not picked then
picked = state.selected and findGame(state.selected) or nil
end
refreshAll()
end,
close = function()
self:Unload()
end,
}
APP.loader = handle
return handle
end
APP.root = root
APP.binds = BINDS
APP.setters = SETTERS
APP.tier = TIER
APP.setNav = setActiveNav
APP.pickerOpen = function()
return MOTION.isOpen(picker)
end
APP.pickerState = function()
return { slot = slot, count = pickCount, a = { hsv[1][1], hsv[1][2], hsv[1][3] }, b = { hsv[2][1], hsv[2][2], hsv[2][3] } }
end
APP.dropdownOpen = function()
return ddCurrent ~= nil
end
APP.accentCount = function()
return #ACCENT_FNS
end
APP.theme = function()
return theme
end
APP.settings = settingsWin
APP.setSettingsOpen = setSettingsOpen
APP.dock = DOCK
APP.search = SEARCH
APP.pending = PENDING
APP.config = CONFIG
return Library
end)()
Zentynal:AddTheme((function()
return {
Name = "Calamity",
Font = "Sarpanch",
Accent = { "E22C3A", "FF8484" },
Dark = {
well = "0A0809",
panel = "0D0B0C",
card = "1A1819",
band = "131112",
bandHi = "171516",
bandLo = "100E0F",
ctrl = "2F2D2E",
chip = "262425",
hover = "222021",
line = "98918B",
ink = "F6F3EC",
dim = "B0AAA0",
faint = "8A847B",
track = "0E0E0E",
scroll = "D8D3CA",
},
Sfx = {
Name = "Calamity",
Sounds = {
click = { id = "rbxassetid://116080744084010", label = "Click", volume = 0.6, speed = 1 },
rolltick = { id = "rbxassetid://75290320204186", label = "RollTick", volume = 0.5, speed = 1 },
type_ = { id = "rbxassetid://2633343843", label = "Type", volume = 0.35, speed = 1 },
appear = { id = "rbxassetid://126804760422060", label = "Appear", volume = 0.7, speed = 1 },
done = { id = "rbxassetid://118290368506791", label = "Done", volume = 0.44, speed = 1 },
success = { id = "rbxassetid://99733114933336", label = "Success", volume = 0.57, speed = 1 },
phoneopen = { id = "rbxassetid://9114489535", label = "PhoneOpen", volume = 0.17, speed = 1 },
gradeup = { id = "rbxassetid://76478515124006", label = "GradeUp", volume = 0.4, speed = 1 },
},
Defaults = {
toggleon = { sound = "rolltick", volume = 100, speed = 1.05 },
toggleoff = { sound = "rolltick", volume = 90, speed = 0.85 },
windowopen = { sound = "appear", volume = 80 },
windowclose = { sound = "done", volume = 90 },
notifywarning = { sound = "click", volume = 90, speed = 0.8 },
notifyerror = { sound = "done", volume = 100, speed = 0.85 },
},
},
}
end)())
local PAID = false
local Start = { PLACE = 113191753203169 }
do
function Start.source()
return 'loadstring(game:HttpGet("https://raw.githubusercontent.com/ZentynalStar1/Zentynal/main/Scripts/calamity/calamity.lua"))()'
end
local function say(text)
pcall(function()
Zentynal:Notify({ Title = "Calamity", Text = text, Kind = "Info", Duration = 8 })
end)
end
function Start.run()
local run = {}
local first = _G.__CalamityStart == nil
_G.__CalamityStart = run
if first and queue_on_teleport then
queue_on_teleport('loadstring(game:HttpGet("https://raw.githubusercontent.com/ZentynalStar1/Zentynal/main/Loader/loader.lua"))()')
end
local byHand = queue_on_teleport and "Pick your slot and press PLAY. The menu opens by itself in the game." or "Pick your slot, press PLAY and run this again in the game."
say(byHand)
end
if game.PlaceId == Start.PLACE then
task.spawn(Start.run)
return
end
if os.clock() - (_G.__CalamityBoot or -100) < 10 then
return
end
_G.__CalamityBoot = os.clock()
end
local Core = {}
do
Core.Players = game:GetService("Players")
Core.RunService = game:GetService("RunService")
Core.RS = game:GetService("ReplicatedStorage")
Core.LP = Core.Players.LocalPlayer
Core.PLACE_ID = 92364864530407
Core.EXPECTED_VERSION = 1346
Core.FOLDER = "ZentynalCalamity"
Core.H = {}
Core.G = { unloaded = false, status = {}, labels = {} }
Core.cleanups = {}
function Core.addCleanup(fn)
table.insert(Core.cleanups, fn)
end
Core.toggle = LPH_NO_VIRTUALIZE(function(flag, default)
local h = Core.H[flag]
if h then
local ok, v = pcall(h.Get, h)
if ok and type(v) == "boolean" then
return v
end
end
return default == true
end)
Core.value = LPH_NO_VIRTUALIZE(function(flag, default)
local h = Core.H[flag]
if h then
local ok, v = pcall(h.Get, h)
if ok and v ~= nil then
return v
end
end
return default
end)
function Core.prompts()
return workspace:QueryDescendants("ProximityPrompt")
end
function Core.setFlag(flag, v)
local h = Core.H[flag]
if h then
pcall(h.Set, h, v)
end
end
function Core.notify(title, text, kind)
pcall(function()
Zentynal:Notify({ Title = title or "Calamity", Text = text or "", Kind = kind or "Info" })
end)
end
local Titan = Core.RS:WaitForChild("Titan", 20)
Core.Remotes = Titan and Titan:WaitForChild("Remotes", 20)
if not Core.Remotes then
warn("[Calamity] ReplicatedStorage.Titan.Remotes not found - the game may have updated; features stay idle")
end
function Core.remote(name)
return Core.Remotes and Core.Remotes:FindFirstChild(name)
end
function Core.fire(name, ...)
local r = Core.remote(name)
if not (r and r:IsA("RemoteEvent")) then
warn("[Calamity] remote missing: " .. tostring(name))
return false
end
local ok, err = pcall(r.FireServer, r, ...)
if not ok then
warn("[Calamity] " .. name .. " fire failed: " .. tostring(err))
end
return ok
end
function Core.invoke(name, timeout, ...)
local r = Core.remote(name)
if not (r and r:IsA("RemoteFunction")) then
return nil
end
local args, done, result = table.pack(...), false, { n = 0 }
task.spawn(function()
local res = table.pack(pcall(function()
return r:InvokeServer(table.unpack(args, 1, args.n))
end))
if res[1] then
result = table.pack(table.unpack(res, 2, res.n))
end
done = true
end)
local t0 = os.clock()
while not done and os.clock() - t0 < (timeout or 5) do
task.wait(0.05)
end
return table.unpack(result, 1, result.n)
end
function Core.mod(name)
local m = Core.isolated(function()
return require(Titan:WaitForChild(name, 10))
end, 12)
return type(m) == "table" and m or nil
end
function Core.isolated(fn, timeout)
local done, res = false, { n = 0 }
task.spawn(function()
res = table.pack(pcall(fn))
done = true
end)
local t0 = os.clock()
while not done and os.clock() - t0 < (timeout or 5) do
task.wait()
end
if res[1] then
return table.unpack(res, 2, res.n)
end
return nil
end
function Core.attr(name, default)
local v = Core.LP:GetAttribute(name)
if v == nil then
return default
end
return v
end
function Core.num(name)
local v = tonumber(Core.LP:GetAttribute(name))
return (v and v == v) and v or 0
end
function Core.inventory()
local inv = Core.LP:FindFirstChild("Inventory")
local out = {}
if inv then
for id, n in pairs(inv:GetAttributes()) do
n = tonumber(n)
if n and n > 0 then
out[id] = n
end
end
end
return out
end
function Core.humanoid()
local ch = Core.LP.Character
return ch and ch:FindFirstChildOfClass("Humanoid")
end
end
local Progression = {}
local Defense, Errands, World
do
local LP, G = Core.LP, Core.G
local Items, Tree, Crafting = Core.mod("Items"), Core.mod("SkillTree"), Core.mod("Crafting")
Progression.STATS = { "Output", "Strength", "Defense", "Agility", "Intelligence", "Reserves", "Barrier" }
function Progression.parseOrder(text)
local out, seen = {}, {}
for word in tostring(text or ""):gmatch("[^,%s]+") do
local w = word:lower()
for _, s in ipairs(Progression.STATS) do
if not seen[s] and s:lower():sub(1, #w) == w then
seen[s] = true
table.insert(out, s)
break
end
end
end
return out
end
local function statCap(stat)
return math.max(1, tonumber(LP:GetAttribute(stat .. "Cap")) or tonumber(LP:GetAttribute("StatCap")) or 50)
end
local function statStep()
if not Core.toggle("calStats", false) then
G.status.stats = "Off"
return 2
end
local points = Core.num("InvestmentPoints")
local order = Progression.parseOrder(table.concat({ Core.value("calStat1", ""), Core.value("calStat2", ""), Core.value("calStat3", "") }, ","))
if #order == 0 then
G.status.stats = "Pick a First Stat"
return 2
end
if points <= 0 then
G.status.stats = "No stat points to spend"
return 3
end
local pick, amount
if Core.value("calStatMode", "Fill in order") == "Fill in order" then
for _, s in ipairs(order) do
local room = statCap(s) - Core.num(s)
if room > 0 then
pick, amount = s, math.min(points, room)
break
end
end
else
local low
for _, s in ipairs(order) do
local v = Core.num(s)
if v < statCap(s) and (not low or v < low) then
pick, low, amount = s, v, 1
end
end
end
if not pick then
G.status.stats = string.format("%d points left · every listed stat is at its cap (%d)", points, statCap(order[1]))
return 5
end
local before = Core.num(pick)
local ok = Core.invoke("InvestStat", 5, pick, amount)
task.wait(0.3)
if ok and Core.num(pick) > before then
G.status.stats = string.format("%s %d → %d", pick, before, Core.num(pick))
return 0.3
end
G.status.stats = "The game refused " .. pick .. " (" .. tostring(ok) .. ")"
return 5
end
Progression.NODES = {}
local nodeOf = {}
if Tree and type(Tree.ById) == "table" then
local never = { technique = true, noenergy = true, special = true, later = true }
local reasons = Core.isolated(function()
local view, out = Tree.ViewOf(LP), {}
for id in pairs(Tree.ById) do
local ok, why = pcall(Tree.CheckAny, id, view)
out[id] = ok and why or nil
end
return out
end) or {}
local list = {}
for id, node in pairs(Tree.ById) do
if type(node) == "table" and not never[reasons[id]] then
table.insert(list, node)
end
end
table.sort(list, function(a, b)
if (a.Curse or 0) ~= (b.Curse or 0) then
return (a.Curse or 0) < (b.Curse or 0)
end
return tostring(a.Id) < tostring(b.Id)
end)
for _, node in ipairs(list) do
local label = string.format("%s · %s · lv %d · %d CP (%s)", tostring(node.Name or node.Skill or node.Id), tostring(node.Path or "?"), node.Curse or 0, node.Cost or 0, node.Id)
table.insert(Progression.NODES, label)
nodeOf[label] = node.Id
end
end
local treeFails = {}
local function treeStep()
if not (Core.toggle("calTree", false) and Tree) then
G.status.tree = Tree and "Off" or "Skill tree data not found"
return 2
end
local anything = Core.value("calTreeMode", "Picked upgrades") == "Anything I can buy"
local want = {}
if anything then
for id in pairs(Tree.ById) do
want[id] = true
end
else
for _, label in ipairs(Core.value("calTreeList", {}) or {}) do
local id = nodeOf[label]
if id then
want[id] = true
end
end
end
local best, points = Core.isolated(function()
local view, pick = Tree.ViewOf(LP), nil
for id in pairs(want) do
local node = Tree.ById[id]
local okC, why = pcall(Tree.CheckAny, id, view)
if okC and why == nil and (treeFails[id] or 0) < 2 and (not pick or (node.Cost or 0) < (Tree.ById[pick].Cost or 0)) then
pick = id
end
end
return pick, tonumber(view.Points) or 0
end)
if not best then
G.status.tree = points and string.format("Nothing to buy right now · %d CP", points) or "Couldn't read your skill tree"
return 5
end
local ok, reason = Core.invoke("TreeBuy", 5, best)
local node = Tree.ById[best]
if ok == true then
G.status.tree = "Bought " .. tostring(node.Name or node.Skill or best)
return 0.5
end
treeFails[best] = (treeFails[best] or 0) + 1
G.status.tree = string.format("Couldn't buy %s: %s", tostring(node.Name or best), tostring(reason))
return 3
end
local function useInfo(id)
local it = Items and Items.ById and Items.ById[id]
return type(it) == "table" and type(it.Use) == "table" and it.Use or nil
end
local function pickItem(field, gap, exclude)
local fit, fitV, big, bigV
for id in pairs(Core.inventory()) do
local use = useInfo(id)
local v = use and tonumber(use[field])
if v and v > 0 and not (exclude and use[exclude]) then
if v >= gap and (not fitV or v < fitV) then
fit, fitV = id, v
end
if not bigV or v > bigV then
big, bigV = id, v
end
end
end
return fit or big
end
local busyUntil = 0
local function use(id, verb)
local u = useInfo(id) or {}
local ok, reason = Core.invoke("UseItem", 5, id)
busyUntil = os.clock() + math.max(tonumber(u.Cooldown) or 2, tonumber(u.Over) or 0) + 0.5
if ok then
return true
end
return false, reason
end
local function eatStep()
if not Core.toggle("calEat", false) then
G.status.eat = "Off"
return 2
end
local hunger = Core.num("Hunger")
local below = tonumber(Core.value("calEatBelow", 40)) or 40
if hunger >= below then
G.status.eat = string.format("Hunger %d · eats below %d", hunger, below)
return 3
end
if os.clock() < busyUntil then
return 0.5
end
local id = pickItem("Feed", 100 - hunger)
if not id then
G.status.eat = string.format("Hunger %d · no food in your bag", hunger)
return 5
end
local ok, reason = use(id)
G.status.eat = ok and string.format("Ate %s (hunger was %d)", id, hunger) or ("Couldn't eat " .. id .. ": " .. tostring(reason))
return ok and 1 or 5
end
local function healStep()
if not Core.toggle("calHeal", false) then
G.status.heal = "Off"
return 2
end
local hum = Core.humanoid()
if not (hum and hum.MaxHealth > 0 and hum.Health > 0) then
G.status.heal = "Waiting for your character"
return 2
end
local pct = hum.Health / hum.MaxHealth * 100
local below = tonumber(Core.value("calHealBelow", 50)) or 50
if G.hiding then
below = math.max(below, G.hiding)
end
if pct >= below then
G.status.heal = string.format("Health %d%% · heals below %d%%", pct, below)
return 1
end
if os.clock() < busyUntil then
return 0.5
end
local id = pickItem("Heal", (100 - pct) / 100, "Feed")
if not id then
G.status.heal = string.format("Health %d%% · no healing items", pct)
return 3
end
local ok, reason = use(id)
G.status.heal = ok and string.format("Used %s at %d%%", id, pct) or ("Couldn't use " .. id .. ": " .. tostring(reason))
return ok and 1 or 4
end
Progression.RECIPES = {}
local recipeOf = {}
if Crafting and type(Crafting.Recipes) == "table" then
local list = {}
for key, r in pairs(Crafting.Recipes) do
if type(r) == "table" then
r.Id = r.Id or key
local forge = r.Section == "weapons" or r.Section == "charms"
if not forge and type(Crafting.ForgeOnly) == "table" then
forge = Crafting.ForgeOnly[r.Id] == true or Crafting.ForgeOnly[r.Section] == true
end
if not forge then
table.insert(list, r)
end
end
end
table.sort(list, function(a, b)
return tostring(a.Id) < tostring(b.Id)
end)
for _, r in ipairs(list) do
local parts = {}
for mat, n in pairs(r.In or {}) do
table.insert(parts, n .. " " .. mat)
end
if (tonumber(r.Yen) or 0) > 0 then
table.insert(parts, r.Yen .. " yen")
end
local label = string.format("%s x%d (%s)", r.Id, r.Count or 1, table.concat(parts, ", "))
table.insert(Progression.RECIPES, label)
recipeOf[label] = r
end
end
local craftFails = {}
local craftTurn = 0
local function craftStep()
if not (Core.toggle("calCraft", false) and Crafting) then
G.status.craft = Crafting and "Off" or "Crafting data not found"
return 2
end
local picked = Core.value("calCraftList", {}) or {}
if #picked == 0 then
G.status.craft = "Pick recipes below"
return 2
end
local inv, yen = Core.inventory(), Core.num("Yen")
local keep = tonumber(Core.value("calCraftKeepYen", 0)) or 0
for i = 1, #picked do
local at = (craftTurn + i - 1) % #picked + 1
local r = recipeOf[picked[at]]
if r and (craftFails[r.Id] or 0) < 3 then
local ok = yen - (tonumber(r.Yen) or 0) >= keep
for mat, n in pairs(r.In or {}) do
if (inv[mat] or 0) < n then
ok = false
end
end
if ok then
local res, reason = Core.invoke("Crafting", 5, "make", r.Id, 1)
if res then
craftTurn = at
G.status.craft = "Crafted " .. r.Id
return 1.5
end
craftFails[r.Id] = (craftFails[r.Id] or 0) + 1
G.status.craft = string.format("Couldn't craft %s: %s", r.Id, tostring(reason))
return 3
end
end
end
G.status.craft = "Not enough materials for the picked recipes"
return 8
end
local function codexStep()
if not Core.toggle("calCodex", false) then
G.status.codex = "Off"
return 2
end
local before = Core.num("Exp")
Core.fire("Journal", "claimall")
task.wait(1.5)
local gained = Core.num("Exp") - before
G.status.codex = gained > 0 and string.format("Claimed codex rewards (+%d EXP) · checks every minute", gained) or "Nothing new to claim · checks every minute"
return 60
end
function Progression.init()
local steps = { stats = statStep, tree = treeStep, eat = eatStep, heal = healStep, craft = craftStep, codex = codexStep }
local nextAt = {}
task.spawn(function()
while not G.unloaded do
for name, fn in pairs(steps) do
if G.unloaded then
break
end
if os.clock() >= (nextAt[name] or 0) then
local ok, delay = pcall(fn)
if not ok then
warn("[Calamity] " .. name .. " error: " .. tostring(delay))
delay = 5
end
nextAt[name] = os.clock() + (tonumber(delay) or 2)
end
end
task.wait(0.25)
end
end)
end
function Progression.stopAll()
for _, f in ipairs({ "calStats", "calTree", "calEat", "calHeal", "calCraft", "calCodex", "calFarm", "calAura", "calCharge", "calParry", "calDodge", "calFly", "calNoclip" }) do
Core.setFlag(f, false)
end
Errands.stop()
World.stopAll()
end
end
local Farm = {}
do
local CollectionService = game:GetService("CollectionService")
local World = workspace:WaitForChild("World", 20)
local Entities = World and World:WaitForChild("Entities", 20)
local Input, SafeAt
Core.isolated(function()
Input = require(Core.RS.Networking.Packets.EntityPacket).Input
end, 10)
Core.isolated(function()
SafeAt = require(Core.RS.Titan.SafeZone).At
end, 10)
if not Input then
warn("[Calamity] EntityPacket.Input not found - the game may have updated; the farm stays idle")
end
local function status(text)
Core.G.status.farm = text
end
local function me()
local ch = Core.LP.Character
local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if hrp and hum and hum.Health > 0 then
return hrp, hum
end
end
local function root(m)
if not (m and m.Parent == Entities) or m:GetAttribute("Slain") or m:GetAttribute("SummonOf") ~= nil
or m:GetAttribute("Dead") then
return nil
end
if Core.Players:GetPlayerFromCharacter(m) then
return nil
end
local h = m:FindFirstChildOfClass("Humanoid")
local r = m:FindFirstChild("HumanoidRootPart")
if h and r and h.Health > 0 then
return r
end
end
local function grade(m)
return tonumber(m:GetAttribute("CurseGrade") or m:GetAttribute("CurseUserGrade"))
end
Farm.KINDS = { "Normal", "Disease", "Imaginary", "Wandering", "Vengeful" }
local function kindOf(m)
local kind = m:GetAttribute("Vengeful") == "Spirit" and "Vengeful" or m:GetAttribute("CurseKind")
return table.find(Farm.KINDS, kind) and kind or "Normal"
end
local handed = setmetatable({}, { __mode = "k" })
function Farm.carried()
local hrp = me()
local weld = hrp and hrp:FindFirstChild("CarryWeld")
local m = weld and weld:IsA("JointInstance") and weld.Part1
while m and m.Parent ~= Entities do
m = m.Parent
end
return m
end
local function wanted(m)
if os.clock() - (handed[m] or -99) < 15 then
return false
end
if Farm.only then
return Farm.only(m) == true
end
if m:GetAttribute("Boss") ~= nil then
return Core.toggle("calFarmBosses")
end
if m:GetAttribute("Mammoth") ~= nil then
return Core.toggle("calFarmMammoths")
end
local g = grade(m)
local most = Core.value("calFarmMaxGrade", 1)
if not g or g > most or g < math.min(Core.value("calFarmMinGrade", 1), most) then
return false
end
if m:GetAttribute("CurseGrade") ~= nil then
local kinds = Core.value("calFarmKinds", {})
return Core.toggle("calFarmCurses") and (#kinds == 0 or table.find(kinds, kindOf(m)) ~= nil)
end
return Core.toggle("calFarmUsers")
end
local function nameOf(m)
local n = m:GetAttribute("Boss") or m:GetAttribute("KaisenName")
if n then
return tostring(n)
end
if m:GetAttribute("Mammoth") ~= nil then
return "Mammoth"
end
return string.format("grade %s %s", tostring(grade(m)), m:GetAttribute("CurseGrade") ~= nil and "curse" or "curse user")
end
local function pick(hrp, want, range)
local order = want == wanted and Core.value("calFarmOrder", "Closest") or "Closest"
local best, bestD
for _, m in ipairs(Entities and Entities:GetChildren() or {}) do
local r = root(m)
if r and want(m) and not (SafeAt and SafeAt(r.Position)) then
local d = (r.Position - hrp.Position).Magnitude
local far = d > (range or math.huge)
if order == "Lowest Health" then
d += m:FindFirstChildOfClass("Humanoid").Health * 1e4
elseif order == "Highest Grade" then
d -= (grade(m) or 0) * 1e4
end
if not far and (not bestD or d < bestD) then
best, bestD = m, d
end
end
end
return best
end
function Farm.stand(mode, cf, from, dist, side, up)
local facing = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
facing = facing.Magnitude > 0.1 and facing.Unit or Vector3.new(0, 0, -1)
local away = Vector3.new(from.X - cf.Position.X, 0, from.Z - cf.Position.Z)
away = away.Magnitude > 0.1 and away.Unit or -facing
local dir = ({ Behind = -facing, Front = facing, Above = Vector3.new(0, 1, 0), Below = Vector3.new(0, -1, 0) })[mode] or away
local right = Vector3.new(-facing.Z, 0, facing.X)
return cf.Position + dir * dist + right * side + Vector3.new(0, up, 0), dir.Y ~= 0 and facing or nil
end
local AREAS, AREA_AT = {}, {}
Core.isolated(function()
local Regions = require(Core.RS.Titan.Regions)
for _, r in ipairs(Regions and Regions.LIST or {}) do
local neg = r.Negativity
local good = (type(neg) == "number" and neg >= 0.3) or neg == "forest" or neg == "grove"
local cx, cz
if type(r.Box) == "table" and #r.Box == 4 then
cx, cz = (r.Box[1] + r.Box[2]) / 2, (r.Box[3] + r.Box[4]) / 2
elseif type(r.Poly) == "table" and #r.Poly > 0 then
cx, cz = 0, 0
for _, pt in ipairs(r.Poly) do
cx, cz = cx + pt[1] / #r.Poly, cz + pt[2] / #r.Poly
end
end
if good and cx and (r.Level or 1) >= 2 and not string.find(r.Name, "Bathhouse") and not (SafeAt and SafeAt(Vector3.new(cx, 50, cz))) then
local label = string.format("%s (%s)", r.Name, type(neg) == "number" and string.format("%.2f", neg) or neg)
table.insert(AREAS, label)
AREA_AT[label] = Vector2.new(cx, cz)
end
end
table.sort(AREAS)
end, 10)
Farm.AREAS = AREAS
local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
groundParams.RespectCanCollide = true
local function groundAt(x, z, fallbackY)
groundParams.FilterDescendantsInstances = { Entities, Core.LP.Character }
local hit = workspace:Raycast(Vector3.new(x, 1500, z), Vector3.new(0, -3000, 0), groundParams)
return hit and hit.Position.Y + 3 or fallbackY
end
local goal, trip, retreatAt
local hidPct, hidSince = 0, 0
local SAFE = Vector3.new(-1154.8, 63.6, 698.2)
function Farm.hideY(floor, low, high)
local deep = math.min(18, low and floor - low - 3 or 18)
return (deep >= 12 or not high) and floor - math.max(deep, 4) or high - 4
end
function Farm.stride(dist, step, now, hopAt)
if dist <= 30 then
return step, hopAt
elseif now < hopAt then
return dist < 100 and step or 0, hopAt
end
return 400, now + 0.4
end
local function watched()
return Core.G.assessing and Core.LP:GetAttribute("MissionWith") ~= nil
end
local function teleporting(hrp)
return Core.value("calFarmTravel", "Teleport") == "Teleport" and not watched()
and Core.LP:GetAttribute("Kidnapping") == nil and hrp:FindFirstChild("CarryWeld") == nil
end
local hopAt = 0
local heldAt, heldUntil, placedY = nil, 0, nil
local thrown = { n = 0, at = -99, till = -99 }
function Farm.throwback(t, from, to, now)
if to.Y - from.Y > 4 then
t.n = now - t.at < 3 and t.n + 1 or 1
t.at = now
if t.n >= 2 then
t.till = now + 300
end
end
return now < t.till
end
local mover = Core.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function(dt)
local g1, g2, g3
if trip then
g1, g2 = trip, trip
elseif goal then
g1, g2, g3 = goal()
end
local hrp = (g1 or heldAt) and me()
if not hrp then
return
elseif os.clock() < (Core.G.moverYield or 0) then
if placedY then
hrp.CFrame += Vector3.new(0, placedY - hrp.Position.Y, 0)
hrp.AssemblyLinearVelocity *= Vector3.new(1, 0, 1)
end
return
end
if g1 then
heldUntil = os.clock() + 1.5
if heldAt then
Farm.throwback(thrown, heldAt.Position, hrp.Position, os.clock())
end
elseif (goal or os.clock() < heldUntil) and (hrp.Position - heldAt.Position).Magnitude < 20 then
hrp.CFrame, hrp.AssemblyLinearVelocity = heldAt, Vector3.zero
return
else
heldAt, placedY = nil, nil
return
end
local d = g1 - hrp.Position
local stepLen = Core.value("calFarmSpeed", 150) * dt
local soft = Core.value("calFarmSmooth", 0)
if soft > 0 and not trip and d.Magnitude < 15 then
stepLen = math.min(stepLen, d.Magnitude * (1 - math.exp(-(22 - soft * 1.8) * dt)))
end
if teleporting(hrp) then
stepLen, hopAt = Farm.stride(d.Magnitude, stepLen, os.clock(), hopAt)
end
local pos = d.Magnitude <= math.max(stepLen, 0.01) and g1 or hrp.Position + d.Unit * stepLen
local look = Vector3.new(g2.X, pos.Y, g2.Z)
hrp.CFrame = g3 and (g2 - pos).Magnitude > 0.05 and CFrame.lookAt(pos, g2, g3)
or (look - pos).Magnitude > 0.05 and CFrame.lookAt(pos, look) or CFrame.new(pos) * hrp.CFrame.Rotation
hrp.AssemblyLinearVelocity = Vector3.zero
heldAt, placedY = hrp.CFrame, pos.Y
end))
local saved = {}
local function restoreCollide()
for part, was in pairs(saved) do
if part.Parent then
part.CanCollide = was
end
end
table.clear(saved)
end
local noclip = Core.RunService.Stepped:Connect(LPH_NO_VIRTUALIZE(function()
local ch = Core.LP.Character
if not ((goal or trip or heldAt or Core.toggle("calNoclip")) and ch) then
if next(saved) then
restoreCollide()
end
return
end
for _, part in ipairs(ch:GetDescendants()) do
if part:IsA("BasePart") and part.CanCollide then
if saved[part] == nil then
saved[part] = true
end
part.CanCollide = false
end
end
end))
Core.addCleanup(function()
mover:Disconnect()
noclip:Disconnect()
restoreCollide()
end)
function Farm.moving()
return goal ~= nil or trip ~= nil
end
function Farm.stay(pos)
trip = pos
heldAt = pos and heldAt
end
function Farm.goTo(pos, reach, alive)
local hrp = me()
if not hrp then
return false
end
local far = (pos - hrp.Position).Magnitude
local settle = far > 30 and teleporting(hrp) and math.min(0.2 + far / 1200, 1.4) or 0
if far > 300 then
task.spawn(pcall, Core.LP.RequestStreamAroundAsync, Core.LP, pos, 5)
end
trip = pos
local limit = os.clock() + far / math.max(Core.value("calFarmSpeed", 150), 1) + 5
while os.clock() < limit and not (Core.G.unloaded or retreatAt) and (not alive or alive()) do
hrp = me()
if not hrp or hrp.Parent:GetAttribute("KnockedDown") then
break
end
if (pos - hrp.Position).Magnitude <= (reach or 3) then
if settle <= 0 then
return true
end
task.wait(settle)
settle = 0
else
task.wait(0.05)
end
end
trip = nil
return false
end
Farm.me, Farm.root, Farm.grade, Farm.nameOf, Farm.groundAt = me, root, grade, nameOf, groundAt
Farm.entities, Farm.input, Farm.SAFE = Entities, Input, SAFE
function Farm.safeAt(pos)
return SafeAt ~= nil and SafeAt(pos) and true or false
end
function Farm.areaAt(label)
local c = AREA_AT[label]
return c and Vector3.new(c.X, groundAt(c.X, c.Y, 60), c.Y)
end
function Farm.skillNames()
local out = {}
local bp = Core.LP:FindFirstChild("Backpack")
for _, t in ipairs(bp and bp:GetChildren() or {}) do
if t:IsA("Tool") and t:GetAttribute("TitanSkill") and t:GetAttribute("WeaponClass") ~= "Cursed" then
table.insert(out, t.Name)
end
end
table.sort(out)
return out
end
local drawAt = 0
function Farm.draw()
local ch = Core.LP.Character
if not (ch and Input) or ch:GetAttribute("HasWeapon") == true then
return ch ~= nil
end
if os.clock() - drawAt > 0.7 then
drawAt = os.clock()
task.spawn(function()
Input:Fire("Weapon", true, {})
task.wait(0.1)
Input:Fire("Weapon", false, {})
end)
end
return false
end
local Zone = Core.mod("Zone")
local Costs = (Core.mod("Config") or {}).CursedEnergy
Costs = Costs and Costs.Costs or {}
local function cost(name)
return Costs[name] and Costs[name].Cast or 0
end
local function ultimate(name)
return Zone ~= nil and Zone.IsUltimate(name)
end
local function castable(name)
local left = Core.num("CursedEnergy") + Core.num("CursedReservoir") - cost(name)
if ultimate(name) then
return left >= 0 and Zone.Open(Core.LP, name)
end
return cost(name) <= 0 or left >= Core.num("MaxCursedEnergy") * 0.1
end
function Farm.wantCharge(ce, max, below, low, upTo, fight, on)
if max <= 0 then
return false
elseif on then
return ce < (fight and math.clamp(upTo + max * 0.12, max * 0.5, max * 0.95) or max - 0.5)
end
return ce < (fight and math.clamp(low, max * 0.12, max * 0.9) or max * below / 100)
end
local function chargeNeed()
local least
for _, name in ipairs(Core.value("calFarmSkills", {})) do
if not ultimate(name) then
least = math.min(least or math.huge, cost(name))
elseif Zone.Open(Core.LP, name) then
return cost(name), cost(name)
end
end
return 0, least or 0
end
local lastSkill, skillTurn = {}, 0
local function nextSkill()
local picked = Core.value("calFarmSkills", {})
local bp = Core.LP:FindFirstChild("Backpack")
local gap = Core.value("calFarmSkillGap", 4)
local turn
for i = 1, bp and #picked or 0 do
local name = picked[(skillTurn + i - 1) % #picked + 1]
if bp:FindFirstChild(name) and os.clock() - (lastSkill[name] or 0) >= gap and castable(name) and not Defense.cooling(name) then
turn = turn or i
if ultimate(name) then
turn = i
break
end
end
end
if turn then
return bp[picked[(skillTurn + turn - 1) % #picked + 1]], (skillTurn + turn) % #picked
end
end
local function castSkill(tool, turn, targetPos)
skillTurn, lastSkill[tool.Name] = turn, os.clock()
if tool:GetAttribute("AimFirst") then
Input:Fire("Aim", true, targetPos)
end
Input:Fire("Ability", true, tool)
task.wait(tool:GetAttribute("HoldKey") and 0.5 or 0.15)
Input:Fire("Ability", false, tool)
end
function Farm.anySkill(at)
local bp = Core.LP:FindFirstChild("Backpack")
for _, name in ipairs(Farm.skillNames()) do
local tool = bp and bp:FindFirstChild(name)
if tool and not ultimate(name) and castable(name) and not Defense.cooling(name) and os.clock() - (lastSkill[name] or 0) > 2 then
castSkill(tool, skillTurn, at)
return true
end
end
return false
end
local charging = false
local clicked = true
local function swing(hrp, m, at)
Core.G.fightUntil = os.clock() + 1.5
if charging then
status("Charging cursed energy")
return 0.03
end
local heavy = Defense.heavyReady() and (Core.toggle("calFarmHeavy") or Core.toggle("calFarmGuards", true) and Defense.guarding(m))
and Defense.plan("Critical") == "swing"
local plan = Defense.plan(heavy and "Critical" or "Swing")
if Defense.busy() > 0 or plan == "hold" or (plan == "leave" and Core.toggle("calFarmStep")) then
return 0
end
if heavy then
Input:Fire("Critical", true, {})
Defense.swung("Critical")
task.wait(0.1)
Input:Fire("Critical", false, {})
return 0.03
end
if clicked and (m:GetAttribute("Boss") ~= nil or not Core.toggle("calFarmSkillBoss")) and Defense.plan("Critical") == "swing" then
local skill, turn = nextSkill()
if skill then
if Defense.rested() then
castSkill(skill, turn, at)
clicked = false
end
return 0.03
end
end
Input:Fire("M1", true, "Default")
Defense.swung("Swing")
clicked = true
task.wait(0.1)
Input:Fire("M1", false, hrp.CFrame.LookVector)
return 0.03
end
local function lootOwner()
local w = Core.LP:GetAttribute("MissionWith")
return type(w) == "number" and w or Core.LP.UserId
end
local lootBag, lootSince
local tried = {}
local lastBody
local function nextBag(hrp)
local owner = lootOwner()
local sources = {}
if Core.toggle("calFarmLoot") then
for _, bag in ipairs(CollectionService:GetTagged("LootBag")) do
if bag:IsA("Model") and bag:GetAttribute("For") == owner then
table.insert(sources, bag)
end
end
if lastBody and lastBody.Parent then
table.insert(sources, lastBody)
end
end
for _, chest in ipairs(CollectionService:GetTagged("BossRemnant")) do
if chest:IsDescendantOf(workspace) and not (chest:GetAttribute("Took_" .. Core.LP.UserId) or chest:GetAttribute("Breaking") or chest:GetAttribute("Fading")) then
table.insert(sources, chest)
end
end
for _, bag in ipairs(sources) do
if os.clock() - (tried[bag] or 0) > 5 then
local prompt
for _, d in ipairs(bag:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled and (d:GetAttribute("LootPrompt") or bag:HasTag("BossRemnant")) then
prompt = d
break
end
end
local holder = prompt and prompt.Parent
local at = (holder and holder:IsA("Attachment") and holder.WorldPosition) or (holder and holder:IsA("BasePart") and holder.Position) or bag:GetPivot().Position
if prompt and (at - hrp.Position).Magnitude < 120 and not (Core.LP:GetAttribute("MissionWith") and Errands.veilBetween(hrp.Position, at)) then
return bag, prompt, at
end
end
end
end
local Catalog = Core.mod("Items")
local ITEM = {}
for _, it in ipairs(Catalog and Catalog.List or {}) do
ITEM[it.Id] = it
end
local function names(set)
local out = {}
for _, v in pairs(set or {}) do
table.insert(out, v)
end
table.sort(out, function(a, b)
return a.Order < b.Order
end)
for i, v in ipairs(out) do
out[i] = v.Name
end
return out
end
Farm.ITEM_KINDS, Farm.RARITIES = names(Catalog and Catalog.Kinds), names(Catalog and Catalog.Rarities)
function Farm.itemKind(id)
local it = ITEM[id]
return it and not it.Bound and (Catalog.Kinds[it.Kind] or {}).Name or nil
end
local function takes(id)
local it = ITEM[id]
if not it then
return true
end
local kinds, rarities = Core.value("calLootKinds", {}), Core.value("calLootRarities", {})
return (#kinds == 0 or table.find(kinds, (Catalog.Kinds[it.Kind] or {}).Name) ~= nil)
and (#rarities == 0 or table.find(rarities, (Catalog.Rarities[it.Rarity or "Common"] or {}).Name) ~= nil)
end
local opening
local Belongings = Core.remote("Belongings")
if Belongings then
local c = Belongings.OnClientEvent:Connect(function(kind, id, _, items)
if kind == "open" and type(items) == "table" and (Core.toggle("calFarm") or Core.G.errand) and Core.toggle("calFarmLoot") then
local take = {}
for _, it in ipairs(items) do
if takes(it.Id) then
table.insert(take, it.Id)
end
end
if #take == #items then
Belongings:FireServer("all", id)
return
end
if opening then
tried[opening] = math.huge
end
for _, itemId in ipairs(take) do
Belongings:FireServer("take", id, itemId)
task.wait(0.15)
end
end
end)
Core.addCleanup(function()
c:Disconnect()
end)
end
local VIM = game:GetService("VirtualInputManager")
local function pressKeys(keys, perKey)
if not (Core.toggle("calQte") or Core.G.errand) or type(keys) ~= "table" or type(perKey) ~= "number" then
return
end
task.spawn(function()
local gap = math.clamp(perKey * 0.35, 0.08, 0.2)
for _, k in ipairs(keys) do
local code = type(k) == "string" and #k == 1 and Enum.KeyCode[string.upper(k)]
if not code then
return
end
task.wait(gap)
VIM:SendKeyEvent(true, code, false, game)
task.wait(0.03)
VIM:SendKeyEvent(false, code, false, game)
end
end)
end
for _, name in ipairs({ "ClashChant", "VeilChant" }) do
local r = Core.remote(name)
if r then
local c = r.OnClientEvent:Connect(function(_, keys, perKey)
pressKeys(keys, perKey)
end)
Core.addCleanup(function()
c:Disconnect()
end)
end
end
local momentumConn
local function watchMomentum(ch)
if momentumConn then
momentumConn:Disconnect()
end
momentumConn = ch:GetAttributeChangedSignal("MomentumAt"):Connect(function()
local at = tonumber(ch:GetAttribute("MomentumAt"))
local move = ch:GetAttribute("MomentumMove")
local bp = Core.LP:FindFirstChild("Backpack")
local tool = bp and type(move) == "string" and bp:FindFirstChild(move)
if not (Core.toggle("calQte") and at and tool and Input) then
return
end
local window = tonumber(ch:GetAttribute("MomentumFor")) or 0.35
local wait = at - workspace:GetServerTimeNow()
if wait + window < 0 then
return
end
task.delay(math.max(0, wait), function()
Input:Fire("Ability", true, tool)
task.wait(tool:GetAttribute("HoldKey") and 0.5 or 0.15)
Input:Fire("Ability", false, tool)
end)
end)
end
if Core.LP.Character then
watchMomentum(Core.LP.Character)
end
local momentumChar = Core.LP.CharacterAdded:Connect(watchMomentum)
Core.addCleanup(function()
momentumChar:Disconnect()
if momentumConn then
momentumConn:Disconnect()
end
end)
local HttpService = game:GetService("HttpService")
local answered = {}
local function acceptMercy()
local raw = Core.LP:GetAttribute("PactOffer")
if type(raw) ~= "string" or raw == "" then
return
end
local ok, o = pcall(HttpService.JSONDecode, HttpService, raw)
if ok and type(o) == "table" and o.Id ~= nil and not answered[o.Id] then
answered[o.Id] = true
task.spawn(Core.invoke, "Vow", 5, "Answer", o.Id, true)
end
end
local SPOT = Core.FOLDER .. "/safespot.json"
local safeSpot
pcall(function()
local t = isfile(SPOT) and HttpService:JSONDecode(readfile(SPOT))
if type(t) == "table" and t.place == game.PlaceId and tonumber(t.x) and tonumber(t.y) and tonumber(t.z) then
safeSpot = Vector3.new(t.x, t.y, t.z)
end
end)
function Farm.safeSpot()
return safeSpot
end
function Farm.setSafeSpot()
local hrp = me()
if not hrp then
return Core.notify("Safe spot", "Your character isn't ready.", "Warning")
end
safeSpot = hrp.Position
local ok, err = pcall(function()
if not isfolder(Core.FOLDER) then
makefolder(Core.FOLDER)
end
writefile(SPOT, HttpService:JSONEncode({ place = game.PlaceId, x = safeSpot.X, y = safeSpot.Y, z = safeSpot.Z }))
end)
Core.notify("Safe spot", ok and "Saved where you stand." or "Set, but it couldn't be saved: " .. tostring(err), not ok and "Warning" or nil)
end
local lureAt, incenseAt = -1e9, -1e9
local function lure(hrp)
if Farm.only or not (Core.toggle("calFarmLure") and Core.toggle("calFarmCurses")) then
return false
elseif os.clock() - lureAt < 5 then
return true
elseif os.clock() - lureAt < 21 or (SafeAt and SafeAt(hrp.Position)) or (Core.inventory().curse_lure or 0) < 1 then
return false
end
lureAt = os.clock()
local ok, why = Core.invoke("UseItem", 5, "curse_lure")
status(ok and "Threw a curse lure" or "Couldn't throw a lure: " .. tostring(why))
return ok and true or false
end
local function incense(hrp)
if Core.toggle("calFarmIncense") and os.clock() - incenseAt > 6 and hrp.Parent:GetAttribute("St_CurseIncense") == nil and (Core.inventory().curse_incense or 0) > 0 then
incenseAt = os.clock()
task.spawn(Core.invoke, "UseItem", 5, "curse_incense")
end
end
local target
local roamSpot, roamName, roamUntil
local seen = {}
local function roam(hrp)
local picked = Core.value("calFarmRoam", {})
if type(picked) ~= "table" or #picked == 0 then
return false
end
if not roamSpot or (roamUntil and os.clock() > roamUntil) then
local c, best
for round = 1, 2 do
for _, name in ipairs(picked) do
local at = AREA_AT[name]
local d = at and not seen[name] and (at - Vector2.new(hrp.Position.X, hrp.Position.Z)).Magnitude
if d and (not best or d < best) then
best, c, roamName = d, at, name
end
end
if c or round == 2 then
break
end
table.clear(seen)
end
if not c then
roamSpot = nil
return false
end
seen[roamName] = true
pcall(Core.LP.RequestStreamAroundAsync, Core.LP, Vector3.new(c.X, hrp.Position.Y, c.Y), 5)
roamSpot, roamUntil = Vector3.new(c.X, groundAt(c.X, c.Y, hrp.Position.Y), c.Y), nil
end
local spot = roamSpot
goal = function()
return spot, spot + Vector3.new(0, 0, -1)
end
if not roamUntil and (spot - hrp.Position).Magnitude < 4 then
roamUntil = os.clock() + Core.value("calFarmLook", 6)
end
status((roamUntil and "Looking around " or "Roaming to ") .. roamName)
return true
end
function Farm.retreating()
return retreatAt ~= nil
end
local LIFTS = 6
local liftTries = setmetatable({}, { __mode = "k" })
local function sellable(m)
end
local HOLD_BACK = 50
local outputWas, softAt
local function holdBack()
softAt = os.clock()
if not outputWas then
outputWas = tonumber(Core.LP:GetAttribute("OutputControl")) or 100
Input:Fire("OutputControl", true, math.min(outputWas, HOLD_BACK))
end
end
local function restoreOutput()
if outputWas then
Input:Fire("OutputControl", true, outputWas)
outputWas = nil
end
end
Core.addCleanup(restoreOutput)
local carryAt
local function hostile(m)
return (grade(m) or m:GetAttribute("Boss") or m:GetAttribute("Mammoth")) ~= nil and not m:GetAttribute("KnockedDown")
end
local function aura()
local hrp = me()
local m = hrp and not (hrp.Parent:GetAttribute("KnockedDown") or Farm.carried()) and pick(hrp, hostile, Core.value("calAuraRange", 8))
if not m then
status("Kill Aura: nobody in reach")
return 0.1
end
status("Kill Aura: " .. nameOf(m))
if os.clock() < (Core.G.defendUntil or 0) then
return Core.G.defendUntil - os.clock()
end
if not Farm.draw() then
return 0.1
end
local at = root(m).Position
local look = Vector3.new(at.X, hrp.Position.Y, at.Z)
if (look - hrp.Position).Magnitude > 0.1 then
hrp.CFrame = CFrame.lookAt(hrp.Position, look)
end
return swing(hrp, m, at)
end
local touchedAt = 0
local function chargeStep()
local hrp, hum = me()
local on = Defense.charging()
local want = false
if hrp and Core.toggle("calCharge") and not (hrp.Parent:GetAttribute("KnockedDown") or Core.LP:GetAttribute("Kidnapping") or (Core.G.errand and not Farm.only)) then
local fight = os.clock() < (Core.G.fightUntil or 0)
local low, upTo = chargeNeed()
want = Farm.wantCharge(Core.num("CursedEnergy"), Core.num("MaxCursedEnergy"), Core.value("calChargeBelow", 60), low, upTo, fight, on or charging)
if want and not (Core.toggle("calFarm") or Farm.only or Core.toggle("calAura")) then
want = hum.MoveDirection.Magnitude < 0.1 and os.clock() - touchedAt > 1 and not pick(hrp, hostile, 40)
end
end
charging = want and (on or Defense.calm())
Defense.charge(charging and (on or Defense.rested()))
end
local function handsFree(secs)
Defense.charge(false)
Core.G.defendUntil = math.max(Core.G.defendUntil or 0, os.clock() + secs)
end
local keyConn = game:GetService("UserInputService").InputBegan:Connect(function(input, typed)
if not typed then
touchedAt = os.clock()
Defense.charge(false, input.KeyCode == Enum.KeyCode.C)
end
end)
Core.addCleanup(function()
keyConn:Disconnect()
end)
local function step()
if not ((Core.toggle("calFarm") or Farm.only or Core.G.errand) and Input) then
goal, target, retreatAt, heldAt = nil, nil, nil, nil
Core.G.hiding = nil
if Input and Core.toggle("calAura") then
return aura()
end
status(Input and "Off" or "Game updated: combat input not found")
return 0.3
end
local hrp, hum = me()
if not hrp then
goal, target = nil, nil
status("Waiting for your character")
return 0.5
end
if hrp.Parent:GetAttribute("KnockedDown") then
goal, target, retreatAt, heldAt = nil, nil, nil, nil
Core.G.hiding = nil
if Core.toggle("calFarmMercy") then
acceptMercy()
end
status("Knocked down" .. (Core.toggle("calFarmMercy") and ", accepting Mercy when offered" or ""))
return 0.5
end
local pct = hum.Health / math.max(hum.MaxHealth, 1) * 100
local below = Core.value("calFarmRetreat", 0)
if retreatAt or (below > 0 and pct < below) then
if not retreatAt then
local penned = Core.LP:GetAttribute("MissionWith") ~= nil or Core.LP:GetAttribute("InBossFight") ~= nil or Core.LP:GetAttribute("InRaid") ~= nil
local at, room = hrp.Position, Core.G.room and Core.G.room()
groundParams.FilterDescendantsInstances = { Entities, Core.LP.Character }
local foe = target and root(target)
local floor = workspace:Raycast(Vector3.new(at.X, math.max(at.Y, foe and foe.Position.Y or at.Y), at.Z), Vector3.new(0, -60, 0), groundParams)
retreatAt = not penned and Core.value("calFarmRetreatTo") == "My Safe Spot" and safeSpot
or Vector3.new(at.X, Farm.hideY(floor and floor.Position.Y or at.Y - 3, room and room.RoomYMin, room and room.RoomYMax), at.Z)
end
local enough = math.min(math.max(Core.value("calFarmReturn", 60), below + 5), 95)
hidPct = math.min(hidPct, pct)
if not Core.G.hiding or pct > hidPct + 1 then
hidPct, hidSince = pct, os.clock()
end
if Core.LP:GetAttribute("MissionWith") == nil and Core.LP:GetAttribute("InRaid") == nil
and (pct < 15 or os.clock() - hidSince > 40 and Core.LP:GetAttribute("InBossFight") ~= nil) then
retreatAt, Core.G.fled = SAFE, os.clock()
end
Core.G.hiding = enough
if pct >= enough then
retreatAt, Core.G.hiding = nil, nil
else
local spot = retreatAt
goal = function()
return spot, spot + hrp.CFrame.LookVector
end
status(string.format("Low health (%d%%), waiting %s", pct, spot == SAFE and "in the safe zone" or spot == safeSpot and "at your safe spot" or "out of reach"))
return 0.3
end
end
local captive = Farm.carried()
if captive or Core.LP:GetAttribute("Kidnapping") then
goal, target = nil, nil
local plan = Core.LP:GetAttribute("KidnapPlan")
if not carryAt or (type(plan) == "string" and #plan > 2) then
carryAt = os.clock()
end
if captive then
handed[captive] = os.clock()
if liftTries[captive] and os.clock() - carryAt > 6 then
status("Nobody buys them, putting them down")
liftTries[captive], handed[captive], carryAt = LIFTS, nil, nil
Input:Fire("Carry", true, {})
task.wait(0.1)
Input:Fire("Carry", false, {})
return 1
end
end
status(Core.G.errand and "Waiting for: " .. Core.G.errand or "Carrying someone")
return 0.1
end
carryAt = nil
if Core.G.errand and not Farm.only then
goal, target = nil, nil
status("Waiting for: " .. Core.G.errand)
return 0.2
end
if (Core.toggle("calFarmLoot") or Core.toggle("calBossTrip")) and not root(target) then
local bag, prompt, at = nextBag(hrp)
if bag ~= lootBag then
lootBag, lootSince = bag, os.clock()
elseif bag and os.clock() - lootSince > 4 then
tried[bag], bag = os.clock() + 120, nil
end
if bag then
goal = function()
return at + Vector3.new(0, 2, 0), at
end
if (at - hrp.Position).Magnitude <= 6 then
handsFree(0.5)
tried[bag], opening = os.clock(), bag
pcall(fireproximityprompt, prompt)
end
status("Looting")
return 0.2
end
end
if not (root(target) and wanted(target)) then
lastBody = target or lastBody
target = pick(hrp, wanted, not Farm.only and Core.value("calFarmRange", 400) or nil)
end
local r = root(target)
if not r then
if lure(hrp) then
goal = nil
return 0.3
end
if not (Farm.only and Farm.stayPut) and roam(hrp) then
return 0.2
end
goal = nil
status("No targets in range. Pick areas under Roam to search further.")
return 0.5
end
roamSpot = nil
incense(hrp)
local drawn = Farm.draw()
goal = function()
local tr = root(target)
local h = me()
if not (tr and h) then
return nil
end
local spot, up
local stand, dist = Core.value("calFarmStand", "Nearest Side"), Core.value("calFarmDistance", 3.5)
if stand == "Below" and os.clock() < thrown.till then
stand = "Nearest Side"
elseif stand == "Below" then
dist = math.max(dist, 8)
end
if os.clock() < (Core.G.stepUntil or 0) then
dist = math.max(dist, Core.G.stepReach + 3)
end
if target:GetAttribute("KnockedDown") then
spot = Farm.stand("Nearest Side", tr.CFrame, h.Position, 3.5, 0, 0)
else
spot, up = Farm.stand(stand, tr.CFrame, h.Position,
dist, Core.value("calFarmSide", 0), Core.value("calFarmHeight", 0))
local room = stand == "Below" and Core.G.room and Core.G.room()
if room and spot.Y < room.RoomYMin + 1.5 then
spot = Vector3.new(spot.X, room.RoomYMin + 1.5, spot.Z)
end
end
return spot, tr.Position, up
end
local spot = goal()
if os.clock() < (Core.G.stepUntil or 0) then
status("Stepping back from " .. nameOf(target))
return 0
end
if spot and (spot - hrp.Position).Magnitude > 5 then
status("Going to " .. nameOf(target))
return 0.1
end
if target:GetAttribute("KnockedDown") then
if sellable(target) then
liftTries[target] = (liftTries[target] or 0) + 1
handsFree(1.3)
status("Picking up " .. nameOf(target))
Input:Fire("Carry", true, {})
task.wait(0.1)
Input:Fire("Carry", false, {})
local t0 = os.clock()
repeat
task.wait(0.05)
until Farm.carried() or os.clock() - t0 > 1.2
return 0
end
status("Executing " .. nameOf(target))
handsFree(1.3)
Input:Fire("Execute", true, {})
task.wait(0.1)
Input:Fire("Execute", false, {})
local t0 = os.clock()
repeat
task.wait(0.05)
until not root(target) or os.clock() - t0 > 1.2
return 0
end
if os.clock() < (Core.G.defendUntil or 0) then
return Core.G.defendUntil - os.clock()
end
if not drawn then
status("Drawing your weapon")
return 0.1
end
local h = target:FindFirstChildOfClass("Humanoid")
status(string.format("Fighting %s (%d / %d)", nameOf(target), h and h.Health or 0, h and h.MaxHealth or 0))
if h and h.Health < h.MaxHealth * 0.3 and sellable(target) then
holdBack()
end
return swing(hrp, target, r.Position)
end
local diedConn
local function watchDeath(ch)
if diedConn then
diedConn:Disconnect()
end
local hum = ch:WaitForChild("Humanoid", 10)
if hum then
diedConn = hum.Died:Connect(function()
task.wait(0.5)
if ch:GetAttribute("KnockedDown") and not ch:GetAttribute("Dead") then
return
end
if Core.toggle("calFarm") or Core.G.errand then
Progression.stopAll()
Core.notify("Everything stopped", "You died. Lives left: " .. tostring(Core.attr("Lives", "?")), "Warning")
end
end)
end
end
if Core.LP.Character then
task.spawn(watchDeath, Core.LP.Character)
end
local charConn = Core.LP.CharacterAdded:Connect(watchDeath)
Core.addCleanup(function()
charConn:Disconnect()
if diedConn then
diedConn:Disconnect()
end
end)
function Farm.init()
task.spawn(function()
while Input and not Core.G.unloaded do
local ok, err = pcall(chargeStep)
if not ok then
warn("[Calamity] charge error: " .. tostring(err))
charging = false
task.wait(5)
end
task.wait(0.05)
end
end)
task.spawn(function()
local errs = 0
while not Core.G.unloaded do
local ok, w = pcall(step)
if not ok then
goal = nil
if errs < 5 then
errs += 1
warn("[Calamity] farm error: " .. tostring(w))
end
w = 1
end
if softAt and os.clock() - softAt > 3 then
softAt = nil
restoreOutput()
end
task.wait(w)
end
goal = nil
end)
end
end
Defense = {}
do
local G, LP = Core.G, Core.LP
local HttpService = game:GetService("HttpService")
local KSP = game:GetService("KeyframeSequenceProvider")
local World = workspace:WaitForChild("World", 20)
local Entities = World and World:WaitForChild("Entities", 20)
local function conn(c)
Core.addCleanup(function()
c:Disconnect()
end)
return c
end
Defense.attacks, Defense.blacklist, Defense.whitelist = {}, {}, {}
local DB_FILE = Core.FOLDER .. "/parry.json"
local FIELDS = {
frac = "number", delayMs = "number", name = "string", enabled = "boolean", minDist = "number", maxDist = "number",
samples = "number", dodge = "string", repeatCount = "number", repeatDelay = "number", attacker = "string", type = "string",
}
function Defense.cleanAttacks(raw)
local out, n = {}, 0
for id, info in pairs(type(raw) == "table" and raw or {}) do
id = tostring(id):match("^%d+$")
if id and type(info) == "table" then
local e = {}
for k, kind in pairs(FIELDS) do
local v = info[k]
if type(v) == kind and (kind ~= "number" or (v == v and math.abs(v) < 1e6)) then
e[k] = v
end
end
if e.frac then
e.frac = math.clamp(e.frac, 0.02, 0.98)
end
if e.repeatCount then
e.repeatCount = math.clamp(math.floor(e.repeatCount), 1, 20)
end
out[id] = e
n += 1
end
end
return out, n
end
local function names(raw)
local out = {}
for k, v in pairs(type(raw) == "table" and raw or {}) do
if v == true then
out[tostring(k)] = true
end
end
return out
end
local function blob()
return HttpService:JSONEncode({ v = 2, attacks = Defense.attacks, blacklist = Defense.blacklist, whitelist = Defense.whitelist })
end
function Defense.save()
local ok, err = pcall(function()
if not isfolder(Core.FOLDER) then
makefolder(Core.FOLDER)
end
writefile(DB_FILE, blob())
end)
if not ok then
warn("[Calamity] could not save parry timings: " .. tostring(err))
end
end
pcall(function()
if not isfile(DB_FILE) then
return
end
local text = readfile(DB_FILE)
local ok, data = pcall(HttpService.JSONDecode, HttpService, text)
if not ok or type(data) ~= "table" then
writefile(DB_FILE .. ".bad", text)
warn("[Calamity] parry.json is unreadable, kept a copy as parry.json.bad")
return
end
Defense.attacks = Defense.cleanAttacks(data.attacks)
Defense.blacklist, Defense.whitelist = names(data.blacklist), names(data.whitelist)
end)
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function Defense.b64encode(data)
return ((data:gsub(".", function(x)
local r, b = "", x:byte()
for i = 8, 1, -1 do
r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and "1" or "0")
end
return r
end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
if #x < 6 then
return ""
end
local c = tonumber(x, 2)
return B64:sub(c + 1, c + 1)
end) .. ({ "", "==", "=" })[#data % 3 + 1])
end
function Defense.b64decode(data)
data = data:gsub("[^%w%+/]", "")
return (data:gsub(".", function(x)
local r, f = "", B64:find(x, 1, true) - 1
for i = 6, 1, -1 do
r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
end
return r
end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
return #x == 8 and string.char(tonumber(x, 2)) or ""
end))
end
function Defense.export()
local ok, err = pcall(function()
setclipboard("UAP:" .. Defense.b64encode(blob()))
end)
Core.notify("Parry timings", ok and "Copied to your clipboard." or ("Export failed: " .. tostring(err)), ok and "Success" or "Warning")
end
function Defense.import(text)
local ok, data = pcall(function()
local raw = tostring(text):gsub("%s", ""):gsub("^UAP:", "")
return HttpService:JSONDecode(Defense.b64decode(raw))
end)
local add, n = Defense.cleanAttacks(ok and type(data) == "table" and (data.attacks or data) or nil)
if n == 0 then
Core.notify("Parry timings", "That text holds no timings.", "Warning")
return
end
for id, info in pairs(add) do
Defense.attacks[id] = info
end
for id in pairs(names(data.blacklist)) do
Defense.blacklist[id] = true
end
for name in pairs(names(data.whitelist)) do
Defense.whitelist[name] = true
end
Defense.save()
Core.notify("Parry timings", "Imported " .. n .. " attacks.", "Success")
end
function Defense.setWhitelisted(name, on)
name = tostring(name or ""):match("^%s*(.-)%s*$")
if name == "" then
Core.notify("Ignored players", "Pick a player first.", "Warning")
return
end
Defense.whitelist[name] = on or nil
Defense.save()
Core.notify("Ignored players", name .. (on and " is ignored now." or " is no longer ignored."))
end
local STRONG = { Hit = true, Hit1 = true, HitFrame = true, FinalHit = true, DelayedHit = true, AttackFrame = true }
local WEAK = {
Slash = true, Bite = true, Slam = true, Strike = true, Contact = true, Reap = true, Whip = true, Stomp = true, Cut = true,
Kick = true, Punch = true, Palm = true, Explode = true, Heel = true, GrabFrame = true, Grab = true, Catch = true, Land = true, Burst = true,
}
function Defense.hitsFrom(marks)
for _, set in ipairs({ STRONG, WEAK }) do
local out = {}
for _, m in ipairs(marks) do
if set[m[2]] then
table.insert(out, m[1])
end
end
if #out > 0 then
table.sort(out)
local kept = { out[1] }
for i = 2, #out do
if out[i] - kept[#kept] >= 0.08 then
table.insert(kept, out[i])
end
end
return kept
end
end
return nil
end
local SKIP = {
"%.Victim$", "%.Landed$", "%.Grabbed$", "Finisher", "%.Grip%.", "Assassinate", "Cutscene", "Choke", "Townsfolk", "Kaisen", "Phone",
"StoneThrow", "TreeThrow", "Uproot", "Hurl", "Parry", "%.Block", "BoogieWoogie", "RoundDeer", "Movement", "Dash", "Sliding",
"%.Equip$", "Rabbit%.Anims%.Run$",
}
local REACH = { { "Glock", 72 }, { "DualPistols", 78 }, { "Weapons.Bow", 140 } }
local aimed = { ["99091954901506"] = true, ["72353314044400"] = true }
local SHOT_AFTER = 0.035
local catalog = {}
LPH_NO_VIRTUALIZE(function()
for _, d in ipairs(Core.RS:GetDescendants()) do
if d:IsA("Animation") then
local id = d.AnimationId:match("%d+")
if id and not catalog[id] then
local path = d:GetFullName():gsub("^ReplicatedStorage%.", "")
local e = { path = path, name = path:gsub("^Animations%.", ""):gsub("^Models%.", ""):gsub("%.Anims", ""):gsub("^Weapons%.", ""):gsub("^Skills%.", "") }
for _, pattern in ipairs(SKIP) do
if path:find(pattern) then
e.skip = true
break
end
end
for _, r in ipairs(REACH) do
if path:find(r[1], 1, true) then
e.reach = r[2]
end
end
local hit = d:GetAttribute("Hit")
e.attr = type(hit) == "number" and hit or nil
catalog[id] = e
end
end
end
end)()
local marked = {}
local function readMarkers(id)
if marked[id] == nil then
local ok, ks = pcall(KSP.GetKeyframeSequenceAsync, KSP, "rbxassetid://" .. id)
if not ok then
return nil
end
local marks = {}
if ks:IsA("KeyframeSequence") then
for _, k in ipairs(ks:GetKeyframes()) do
for _, m in ipairs(k:GetMarkers()) do
table.insert(marks, { k.Time, m.Name })
end
end
end
marked[id] = Defense.hitsFrom(marks) or false
end
return marked[id] or nil
end
function Defense.timings(id, length)
local info, c = Defense.attacks[id], catalog[id]
local first
if info and info.delayMs and info.delayMs > 0 then
first = info.delayMs / 1000
elseif info and info.frac and length and length > 0 then
first = info.frac * length
end
if first then
local out = { first }
for i = 2, info.repeatCount or 1 do
out[i] = first + (i - 1) * (info.repeatDelay or 0.35)
end
return out, "yours"
end
if c and c.skip then
return nil
end
local hits = readMarkers(id)
if hits then
return hits, "game"
end
if c and c.attr then
return { c.attr }, "game"
end
return nil
end
function Defense.isTimed(id)
return Defense.attacks[id] ~= nil or (marked[id] or catalog[id] and catalog[id].attr) and true or false
end
function Defense.guarding(m)
local hum = m:FindFirstChildOfClass("Humanoid")
local animator = hum and hum:FindFirstChildOfClass("Animator")
for _, t in ipairs(animator and animator:GetPlayingAnimationTracks() or {}) do
local c = t.Animation and catalog[t.Animation.AnimationId:match("%d+") or ""]
if c and c.path:find("%.Block$") then
return true
end
end
return false
end
local warmed = false
local function warm()
if warmed then
return
end
warmed = true
local ids = {}
for id, c in pairs(catalog) do
if not c.skip and (c.path:find("^Animations%.Skills") or c.path:find("^Animations%.Weapons") or c.path:find("^Models%.")) then
table.insert(ids, id)
end
end
for _ = 1, 4 do
task.spawn(function()
while #ids > 0 and not G.unloaded do
readMarkers(table.remove(ids))
task.wait()
end
end)
end
end
local Input
local until_ = {}
local pressAt = {}
local guardFrom, guardTo = 0, 0
local parryFor, dodgeFor, perfectFor = 0.25, 0.3, 0.14
local rtt
local counts = { parry = 0, dodge = 0, hit = 0 }
Defense.stats = {}
local answer
local function active(name)
return (until_[name] or 0) > os.clock()
end
function Defense.inFight()
return active("InCombat")
end
local function delay_()
return rtt or math.clamp(LP:GetNetworkPing() * 1.8, 0.03, 0.4)
end
local function record(id, kind)
local s = Defense.stats[id] or { parries = 0, hits = 0 }
s[kind] += 1
s.last, s.flash = kind == "parries" and "parry" or "hit", os.clock()
Defense.stats[id] = s
end
local LEAST = { Swing = 0.42, Critical = 0.78 }
local LOCK, lockedAt = table.clone(LEAST), {}
function Defense.relock(was, took, least)
return took > 1.5 and was or math.max(took, was * 0.8 + took * 0.2, least)
end
local busyTo, swungAt, taken = 0, 0, true
function Defense.swung(kind)
swungAt, taken = os.clock(), false
busyTo = swungAt + delay_() + LOCK[kind]
end
function Defense.swingTaken()
return taken
end
function Defense.busy()
local now = os.clock()
if not taken and now - swungAt > delay_() * 2 + 0.08 then
return 0
end
return math.max(busyTo - delay_() + 0.02 - now, 0)
end
function Defense.rested()
return Defense.busy() <= 0 and not active("Swing") and not active("Critical")
end
function Defense.cooling(skill)
return active(skill:gsub("%W", "") .. "Cooldown")
end
function Defense.heavyReady()
return not active("CriticalCooldown")
end
local function onBehavior(method, args)
if type(args) ~= "table" then
return
end
local name, data = args[1], args[2]
if method == "SetBehavior" then
local life = type(data) == "table" and tonumber(data.LifeTime)
until_[name] = life and os.clock() + life or math.huge
if LOCK[name] then
taken, busyTo, lockedAt[name] = true, os.clock() + LOCK[name], os.clock()
end
local t0 = pressAt[name]
if t0 then
pressAt[name] = nil
local took = os.clock() - t0
if took < 0.6 then
rtt = rtt and rtt * 0.7 + took * 0.3 or took
end
if name == "Parry" and life and life > 0.05 then
parryFor = life
elseif name == "PerfectDodge" and life and life > 0.05 then
dodgeFor = life
end
end
elseif method == "RemoveBehavior" then
until_[name] = nil
if lockedAt[name] then
LOCK[name] = Defense.relock(LOCK[name], os.clock() - lockedAt[name], LEAST[name])
busyTo, lockedAt[name] = os.clock(), nil
end
if name == "Parry" or name == "PerfectDodge" then
guardTo = 0
end
end
end
local function success(kind)
if answer and os.clock() - answer.t < 1 then
record(answer.id, "parries")
counts[kind] += 1
answer = nil
end
end
local current = setmetatable({}, { __mode = "k" })
local function onHit(attacker)
if answer and os.clock() - answer.t < 1 then
record(answer.id, "hits")
answer = nil
end
counts.hit += 1
if not Core.toggle("calParryLearn", false) then
return
end
local u = current[attacker]
local len = u and u.track.Length or 0
if not u or u.timed or not u.track.IsPlaying or len <= 0 then
return
end
local frac = math.max(u.track.TimePosition / len, 0.02)
if frac > 0.95 then
return
end
local info = Defense.attacks[u.id] or { enabled = true, samples = 0, name = u.name, attacker = u.who, type = u.kind }
local n = math.min(info.samples or 0, 4)
info.frac = info.frac and (info.frac * n + frac) / (n + 1) or frac
info.samples = (info.samples or 0) + 1
Defense.attacks[u.id] = info
Defense.learned = u.name
task.spawn(Defense.save)
end
local onTarget
Core.isolated(function()
local EntityPacket = require(Core.RS.Networking.Packets.EntityPacket)
conn(EntityPacket.ReplicateBehavior.OnClientEvent:Connect(onBehavior))
Input = EntityPacket.Input
end, 10)
if not Input then
warn("[Calamity] EntityPacket not found - the game may have updated; parry and dodge stay idle")
end
Core.isolated(function()
local VisualPacket = require(Core.RS.Networking.Packets.VisualPacket)
conn(VisualPacket.OnClientEvent:Connect(function(v)
local props = type(v) == "table" and v.Props
if type(props) ~= "table" or typeof(v.Visual) ~= "Instance" or not LP.Character then
return
end
if v.Visual.Name == "Target" and typeof(props.Character) == "Instance" and props.Character ~= LP.Character then
onTarget(props)
return
end
if props.Character ~= LP.Character then
return
end
if v.Visual.Name == "PerfectDodge" then
success("dodge")
elseif v.Visual.Name == "Hits" and typeof(props.Attacker) == "Instance" and props.Attacker ~= LP.Character then
onHit(props.Attacker)
end
end))
end, 10)
Core.isolated(function()
local window = require(Core.RS.Titan.PerfectDodge).Window
perfectFor = type(window) == "number" and window > 0.03 and window or perfectFor
end, 10)
local feedback = Core.remote("CombatFeedback")
if feedback then
conn(feedback.OnClientEvent:Connect(function(state)
if state == "parry" then
success("parry")
end
end))
end
conn(LP.CharacterAdded:Connect(function()
table.clear(until_)
table.clear(pressAt)
guardFrom, guardTo = 0, 0
end))
local chargeAt
function Defense.charging()
return chargeAt ~= nil
end
function Defense.charge(on, yours)
if on and chargeAt and os.clock() - chargeAt > delay_() * 2 + 0.2 and not active("ChargingCE") then
on = false
end
if on ~= (chargeAt ~= nil) then
chargeAt = on and os.clock() or nil
if not yours then
task.spawn(Input.Fire, Input, "Charge", on, {})
end
end
end
local function send(name, down, arg)
if down then
Defense.charge(false)
end
task.spawn(Input.Fire, Input, name, down, arg)
end
local function expectReply(name, cooldown, life)
local t0 = os.clock()
pressAt[name] = t0
until_[cooldown] = t0 + life
task.delay(delay_() * 2 + 0.25, function()
if pressAt[name] == t0 then
pressAt[name], until_[cooldown], guardTo = nil, nil, 0
end
end)
end
local function fighting()
return Core.toggle("calFarmSync", true) and os.clock() < (G.fightUntil or 0)
end
local TAP = 0.1
local blockToken, ourBlock, letGoAt = 0, false, 0
local function letGo()
ourBlock, letGoAt = false, os.clock()
send("Block", false, {})
end
local function youBlock()
return active("Blocking") and not ourBlock and os.clock() - letGoAt > delay_() + 0.15
end
local function pressParry()
local held = youBlock()
blockToken += 1
local mine = blockToken
if active("Blocking") then
send("Block", false, {})
end
ourBlock = not held
send("Block", true, {})
expectReply("Parry", "ParryCooldown", 1.6)
guardFrom = os.clock() + delay_()
guardTo = guardFrom + parryFor
if not held then
local hold = fighting() and TAP or Core.value("calParryHold", 250) / 1000
G.defendUntil = os.clock() + hold + 0.01
task.delay(hold, function()
if blockToken == mine and ourBlock then
letGo()
end
end)
end
end
local blockTo = 0
local function holdBlock(left)
if youBlock() then
return
end
blockTo = math.max(blockTo, os.clock() + left + 0.05)
G.defendUntil = blockTo
blockToken += 1
local mine = blockToken
if not ourBlock then
ourBlock = true
send("Block", true, {})
end
task.spawn(function()
while blockToken == mine and os.clock() < blockTo and not G.unloaded do
task.wait()
end
if blockToken == mine and ourBlock and not G.unloaded then
letGo()
end
end)
end
Core.addCleanup(function()
if Input then
Defense.charge(false)
end
if ourBlock and Input then
letGo()
end
end)
local DIRECTION = { Back = "S", Left = "A", Right = "D", Forward = "W" }
local function pressDodge(direction)
local key = DIRECTION[direction] or "S"
send("Dash", true, key)
task.delay(0.05, send, "Dash", false, key)
expectReply("PerfectDodge", "Dash1Cooldown", 1.27)
guardFrom = os.clock() + delay_()
guardTo = guardFrom + dodgeFor
G.moverYield = os.clock() + delay_() + 0.6
G.defendUntil = os.clock() + 0.35
end
local function rootOf(m)
return m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart)
end
local function mine()
local ch = LP.Character
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if hum and hum.Health > 0 and not ch:GetAttribute("KnockedDown") then
return ch:FindFirstChild("HumanoidRootPart")
end
end
function Defense.isPlayer(m)
return Core.Players:GetPlayerFromCharacter(m) ~= nil
end
local function flat(v)
return Vector3.new(v.X, 0, v.Z)
end
function Defense.gap(offset, velocity, left)
return math.min(offset.Magnitude, (offset + velocity * math.clamp(left, 0, 0.6)).Magnitude)
end
local lastAttacker, priority
local function threatens(m, info, c, left)
local a, b = mine(), rootOf(m)
if not (a and b) or m == Farm.carried() or not m:IsDescendantOf(Entities) or m:GetAttribute("KnockedDown") or m:GetAttribute("Dead") or m:GetAttribute("Slain") then
return false
end
local offset = b.Position - a.Position
local d = Defense.gap(offset, b.AssemblyLinearVelocity - a.AssemblyLinearVelocity, left)
local most = info and (info.maxDist or 0) > 0 and info.maxDist or c and c.reach or Core.value("calParryRange", 15)
if d > most or (info and d < (info.minDist or 0)) then
return false
end
local toMe = flat(-offset)
if toMe.Magnitude > 2 then
if Core.toggle("calParryFacing", true) and flat(b.CFrame.LookVector):Dot(toMe.Unit) < 0.2 then
return false
end
local fov = Core.value("calParryFov", 180)
if fov < 180 and flat(a.CFrame.LookVector):Dot(-toMe.Unit) < math.cos(math.rad(fov)) then
return false
end
end
return true, info and (info.maxDist or 0) > 0 and info.maxDist or c and c.reach or 10
end
local function face(m, alpha)
local a, b = mine(), rootOf(m)
if not (a and b) then
return
end
local at = Vector3.new(b.Position.X, a.Position.Y, b.Position.Z)
if (at - a.Position).Magnitude > 0.1 then
local look = CFrame.lookAt(a.Position, at)
a.CFrame = alpha and a.CFrame:Lerp(look, alpha) or look
end
end
function Defense.decide(left, o)
if left < o.delay then
return "late"
end
local parryAt = o.delay + math.clamp(o.parryFor * (o.share or 0.4) + o.offset, 0.01, o.parryFor * 0.9)
local dodgeAt = o.delay + math.clamp(o.perfectFor * 0.5 + o.offset, 0.01, o.perfectFor * 0.95)
if o.dodge and left <= dodgeAt and (o.first == "Dodge" or not o.parry) then
return "dodge"
end
if o.parry and left <= parryAt and not (o.first == "Dodge" and o.dodge) then
return "parry"
end
return nil
end
local threats = {}
local lastHit = 0
local COMBO = 0.3
local STEP = 0.15
function Defense.choose(left, lock, delay, can)
if lock <= left - delay - 0.04 then
return "swing"
end
return can and "hold" or "leave"
end
local function answerable(at, parryOn, dodgeOn)
local by = at - delay_()
return os.clock() + Defense.busy() < by - 0.02
and ((parryOn and (until_.ParryCooldown or 0) < by) or (dodgeOn and (until_.Dash1Cooldown or 0) < by))
end
function Defense.calm()
for rec in pairs(threats) do
if rec.at and rec.at > os.clock() then
return false
end
end
return os.clock() >= (G.defendUntil or 0)
and not (active("Blocking") or active("Stun") or active("TrueStun") or active("Dashing"))
end
function Defense.plan(kind)
local parryOn, dodgeOn = Core.toggle("calParry"), Core.toggle("calDodge")
local now, first = os.clock(), nil
for rec in pairs(threats) do
if rec.at and rec.at > now and not (rec.at >= guardFrom and rec.at <= guardTo) and (not first or rec.at < first.at) then
first = rec
end
end
if not (parryOn or dodgeOn) or not Core.toggle("calFarmSync", true) then
return "swing"
elseif not first then
return now > lastHit and now < lastHit + COMBO and answerable(now + 0.5, parryOn, dodgeOn) and "hold" or "swing"
end
return Defense.choose(first.at - now, LOCK[kind] or 0.5, delay_(), answerable(first.at, parryOn, dodgeOn))
end
local function followHits(rec, m, id, info, c, hits, remain)
for _, at in ipairs(hits) do
while true do
if G.unloaded or not m.Parent then
return
end
local left = remain(at)
if not left then
return
end
local now = os.clock()
local near, reach = threatens(m, info, c, left)
rec.at = near and now + left or nil
lastHit = near and math.max(lastHit, now + left) or lastHit
if now + left >= guardFrom and now + left <= guardTo then
break
end
local reply = info and info.dodge or "None"
local dodgeOnly = reply ~= "None" and reply ~= "Parry" and reply ~= "Auto"
local parryOn = Core.toggle("calParry") and not dodgeOnly
local dodgeOn = Core.toggle("calDodge") and reply ~= "Parry"
local wait = delay_()
if left < wait then
break
end
if near and reach <= 30 and left < wait + STEP and fighting() and Core.toggle("calFarmStep", true) and not answerable(now + left, parryOn, dodgeOn) then
G.stepUntil, G.stepReach = now + left + 0.05, reach
end
local free = math.max(until_.Stun or 0, until_.TrueStun or 0) <= now + wait
if free and near and left < wait + 0.5 and Defense.busy() <= 0 then
local act = Defense.decide(left, {
delay = wait,
offset = Core.value("calParryOffset", 0) / 1000,
parryFor = parryFor,
perfectFor = perfectFor,
parry = parryOn and not active("ParryCooldown"),
dodge = dodgeOn and not active("Dash1Cooldown"),
first = Core.value("calDefendFirst", "Parry"),
share = fighting() and 0.7 or nil,
})
if act == "parry" or act == "dodge" then
lastAttacker = m
if Core.toggle("calParryFace") then
face(m)
end
if act == "parry" then
pressParry()
else
pressDodge(DIRECTION[reply] and reply or Core.value("calDodgeDir", "Back"))
end
answer = { id = id, t = now + left }
Defense.lastText = string.format("%s %s", act == "parry" and "Parry vs" or "Dodge vs", info and info.name or c and c.name or id)
break
elseif parryOn and left < wait + 0.05 and Core.toggle("calParryBlock", true) then
holdBlock(left)
break
end
end
task.wait()
end
end
end
local function follow(...)
local rec = {}
threats[rec] = true
local ok, err = pcall(followHits, rec, ...)
threats[rec] = nil
if not ok then
error(err, 0)
end
end
local function followTrack(m, track, id, info, c, hits)
local startClock, startTime = os.clock(), track.TimePosition
follow(m, id, info, c, hits, function(at)
if aimed[id] then
return nil
elseif track.IsPlaying then
return (at - track.TimePosition) / math.max(math.abs(track.Speed), 0.01)
elseif Core.toggle("calParryFeint", true) then
return nil
end
return at - startTime - (os.clock() - startClock)
end)
end
Defense.log = {}
local function entityName(m)
local p = Core.Players:GetPlayerFromCharacter(m)
if p then
return p.Name
end
local g = m:GetAttribute("CurseGrade")
if g then
return "Grade " .. tostring(g) .. " curse"
end
g = m:GetAttribute("CurseUserGrade")
return tostring(m:GetAttribute("Boss") or (g and "Grade " .. tostring(g) .. " curse user") or m:GetAttribute("KaisenName") or m.Name)
end
local function pushLog(id, m, name, dist)
local who = entityName(m)
for i, r in ipairs(Defense.log) do
if r.id == id and r.enemy == who then
table.remove(Defense.log, i)
r.count += 1
r.dist, r.model = dist, m
table.insert(Defense.log, 1, r)
return who
end
end
table.insert(Defense.log, 1, { id = id, enemy = who, anim = name, dist = dist, model = m, count = 1, type = Defense.isPlayer(m) and "player" or "mob" })
Defense.log[121] = nil
return who
end
local function wantedSource(m)
if m == LP.Character then
return false
end
local owner = m:GetAttribute("SummonOf")
if owner ~= nil and (tostring(owner) == tostring(LP.UserId) or tostring(owner) == LP.Name) then
return false
end
if Defense.isPlayer(m) then
return not Core.toggle("calParryNoPlayers") and not Defense.whitelist[m.Name]
end
return not Core.toggle("calParryNoMobs")
end
local function onAnim(m, track)
local on = Core.toggle("calParry") or Core.toggle("calDodge") or Core.toggle("calParryLearn") or Defense.studioOpen
if not on or m == LP.Character or not Input then
return
end
local id = tostring(track.Animation and track.Animation.AnimationId or ""):match("%d+")
local a, b = mine(), rootOf(m)
if not (id and a and b) or not string.find(track.Priority.Name, "Action") or track.Looped then
return
end
local dist = (a.Position - b.Position).Magnitude
if dist > Core.value("calParryLogRange", 100) then
return
end
local c = catalog[id]
local now = { id = id, track = track, t = os.clock(), timed = true }
current[m] = now
if c and c.skip and not Defense.attacks[id] then
return
end
local name = c and c.name or track.Animation.Name
local who = pushLog(id, m, name, math.floor(dist))
local info = Defense.attacks[id]
if Defense.blacklist[id] or (info and info.enabled == false) or not wantedSource(m) then
return
end
if priority and Core.value("calParryTarget", "Everyone") ~= "Everyone" and m ~= priority then
return
end
local hits = Defense.timings(id, track.Length)
if hits then
followTrack(m, track, id, info, c, hits)
else
now.timed, now.name, now.who, now.kind = false, name, who, Defense.isPlayer(m) and "player" or "mob"
end
end
local shots = setmetatable({}, { __mode = "k" })
function onTarget(props)
local m, shot = props.Character, {}
shots[m] = shot
local aim = tonumber(props.Time)
if props.Cancel or not aim then
return
end
local cur = current[m]
local id = cur and cur.track.IsPlaying and cur.id
if not id then
return
end
aimed[id] = true
local info = Defense.attacks[id]
if props.Victim ~= LP.Character or not (Core.toggle("calParry") or Core.toggle("calDodge")) or not Input
or Defense.blacklist[id] or (info and info.enabled == false) or not wantedSource(m) then
return
end
local at = os.clock() + math.clamp(aim, 0, 3) + SHOT_AFTER
task.spawn(follow, m, id, info, catalog[id], { at }, function()
return shots[m] == shot and at - os.clock() or nil
end)
end
local hooks = {}
local hook = LPH_NO_VIRTUALIZE(function(d)
if not d:IsA("Animator") or hooks[d] then
return
end
local m = d.Parent
while m and m.Parent ~= Entities do
m = m.Parent
end
if m then
hooks[d] = d.AnimationPlayed:Connect(function(track)
local ok, err = pcall(onAnim, m, track)
if not ok and not Defense.warned then
Defense.warned = true
warn("[Calamity] parry error: " .. tostring(err))
end
end)
end
end)
if Entities then
for _, d in ipairs(Entities:GetDescendants()) do
hook(d)
end
conn(Entities.DescendantAdded:Connect(hook))
conn(Entities.DescendantRemoving:Connect(function(d)
if hooks[d] then
hooks[d]:Disconnect()
hooks[d] = nil
end
end))
end
Core.addCleanup(function()
for _, c in pairs(hooks) do
c:Disconnect()
end
table.clear(hooks)
end)
local function pickPriority()
local mode = Core.value("calParryTarget", "Everyone")
local a = mode ~= "Everyone" and mine()
local best, bestV
for _, m in ipairs(a and Entities and Entities:GetChildren() or {}) do
local hum, r = m:FindFirstChildOfClass("Humanoid"), rootOf(m)
if hum and r and hum.Health > 0 and wantedSource(m) then
local d = (r.Position - a.Position).Magnitude
local v = mode == "Lowest health" and hum.Health or d
if d <= Core.value("calParryLogRange", 100) and (not bestV or v < bestV) then
best, bestV = m, v
end
end
end
priority = best
end
local function statusText()
if not Input then
return "Game updated: combat input not found"
end
local parryOn, dodgeOn = Core.toggle("calParry"), Core.toggle("calDodge")
if not (parryOn or dodgeOn) then
return Core.toggle("calParryLearn", false) and ("Learning only" .. (Defense.learned and " · last: " .. Defense.learned or "")) or "Off"
end
local text = string.format("%d parried · %d dodged · %d hits taken · delay %d ms", counts.parry, counts.dodge, counts.hit, delay_() * 1000)
return Defense.lastText and text .. " · " .. Defense.lastText or text
end
function Defense.init()
task.spawn(function()
while not G.unloaded do
pcall(pickPriority)
if Core.toggle("calParry") or Core.toggle("calDodge") then
warm()
if active("InCombat") and mine() and not Farm.carried() then
Farm.draw()
end
end
G.status.defense = statusText()
task.wait(0.4)
end
end)
conn(Core.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
if lastAttacker and Core.toggle("calParrySticky") and (Core.toggle("calParry") or Core.toggle("calDodge")) then
if lastAttacker.Parent ~= Entities or lastAttacker == Farm.carried() or lastAttacker:GetAttribute("Dead") or lastAttacker:GetAttribute("KnockedDown") then
lastAttacker = nil
else
face(lastAttacker, 0.3)
end
end
end)))
end
end
do
local LP = Core.LP
local UserInputService, RunService = game:GetService("UserInputService"), Core.RunService
local conns = {}
local function conn(c)
table.insert(conns, c)
return c
end
local TH = {
bg     = Color3.fromRGB(10, 10, 11),
panel  = Color3.fromRGB(16, 16, 17),
card   = Color3.fromRGB(24, 24, 25),
line   = Color3.fromRGB(110, 40, 46),
accent = Color3.fromRGB(226, 44, 58),
text   = Color3.fromRGB(233, 233, 234),
sub    = Color3.fromRGB(150, 150, 154),
green  = Color3.fromRGB(78, 205, 120),
red    = Color3.fromRGB(232, 84, 84),
yellow = Color3.fromRGB(238, 197, 60),
}
local FONT = Enum.Font.GothamMedium
local function mk(cls, props, parent)
local o = Instance.new(cls)
for k, v in pairs(props or {}) do o[k] = v end
if parent then o.Parent = parent end
return o
end
local function edge(o, color, thick)
mk("UIStroke", { Color = color or TH.line, Thickness = thick or 1, Transparency = 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
return o
end
local function guiParent()
if gethui then local ok, h = pcall(gethui); if ok and h then return h end end
return LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui")
end
local function label(parent, text, props)
local p = props or {}
if p.BackgroundTransparency == nil then p.BackgroundTransparency = 1 end
p.Font = FONT; p.Text = text
p.TextColor3 = p.TextColor3 or TH.text
p.TextSize = p.TextSize or 14
p.TextXAlignment = p.TextXAlignment or Enum.TextXAlignment.Left
return mk("TextLabel", p, parent)
end
local function button(parent, text, props, cb)
local p = props or {}
p.BackgroundColor3 = p.BackgroundColor3 or TH.card
p.Text = text; p.Font = FONT
p.TextSize = p.TextSize or 13
p.TextColor3 = p.TextColor3 or TH.text
p.AutoButtonColor = true; p.BorderSizePixel = 0
p.Size = p.Size or UDim2.new(0, 0, 0, 26)
local b = mk("TextButton", p, parent)
edge(b, TH.line, 1)
if cb then b.MouseButton1Click:Connect(cb) end
return b
end
local function makeWindow(titleText, w, h)
local gui = mk("ScreenGui", { Name = "UAP_Studio_" .. titleText:gsub("%W", ""), ResetOnSpawn = false,
IgnoreGuiInset = true, DisplayOrder = 999999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
local ok = pcall(function() gui.Parent = guiParent() end)
if not ok or not gui.Parent then pcall(function() gui.Parent = LP:WaitForChild("PlayerGui") end) end
local root = mk("Frame", { Size = UDim2.fromOffset(w, h), Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2),
BackgroundColor3 = TH.bg, BorderSizePixel = 0 }, gui)
edge(root, TH.accent, 2)
local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = TH.panel, BorderSizePixel = 0 }, root)
edge(bar, TH.line, 1)
label(bar, titleText:upper(), { Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(10, 0), TextSize = 13 })
button(bar, "X", { Size = UDim2.fromOffset(28, 22), Position = UDim2.new(1, -34, 0, 4), TextColor3 = TH.red }, function() gui.Enabled = false end)
do
local dragging, ds, sp
bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; ds = i.Position; sp = root.Position end end)
bar.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
conn(UserInputService.InputChanged:Connect(function(i)
if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
local d = i.Position - ds
root.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
end
end))
end
local body = mk("Frame", { Size = UDim2.new(1, -16, 1, -38), Position = UDim2.fromOffset(8, 34), BackgroundTransparency = 1 }, root)
return gui, root, body
end
local saveQueued = false
local function autoSave()
if saveQueued then return end
saveQueued = true
task.delay(0.3, function() saveQueued = false; Defense.save() end)
end
local function rowType(model, entry)
if entry and entry.type then return entry.type end
if model then local ok, isP = pcall(Defense.isPlayer, model); if ok and isP then return "player" end end
return "mob"
end
local function statusOf(id)
if Defense.blacklist[id] then return "BLACKLIST" end
if Defense.isTimed(id) then return "known" end
return "NEW"
end
local function statusColor(s)
if s == "NEW" then return TH.green
elseif s == "BLACKLIST" then return TH.red
elseif s == "known" then return TH.yellow end
return TH.sub
end
local function buildData(kind)
local byId = {}
for _, r in ipairs(Defense.log) do
if (r.type or rowType(r.model, Defense.attacks[r.id])) == kind and not byId[r.id] then
byId[r.id] = { id = r.id, name = r.anim, attacker = r.enemy or "Other",
count = r.count or 1, dist = r.dist, model = r.model }
end
end
for id, e in pairs(Defense.attacks) do
if (e.type or "mob") == kind and not byId[id] then
byId[id] = { id = id, name = e.name or ("#" .. id), attacker = e.attacker or "Other",
count = e.samples or 0, dist = nil, model = nil }
end
end
local groups, order = {}, {}
for _, row in pairs(byId) do
row.status = statusOf(row.id)
local g = groups[row.attacker]
if not g then g = {}; groups[row.attacker] = g; table.insert(order, row.attacker) end
table.insert(g, row)
end
table.sort(order)
for _, k in ipairs(order) do table.sort(groups[k], function(a, b) return a.name < b.name end) end
return groups, order
end
local detailWins = {}
local function openDetail(row)
if detailWins[row.id] and detailWins[row.id].Parent then detailWins[row.id].Enabled = true; return end
local gui, root, body = makeWindow("#" .. row.id .. "  " .. (row.name or ""), 340, 582)
detailWins[row.id] = gui
mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)
label(body, (row.attacker or "Other"):upper(), { Size = UDim2.new(1, 0, 0, 14), TextSize = 11, TextColor3 = TH.sub, LayoutOrder = 0 })
local vpHolder = mk("Frame", { Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = TH.panel, BorderSizePixel = 0, LayoutOrder = 1 }, body)
edge(vpHolder, TH.line, 1)
local cam = mk("Camera", { CFrame = CFrame.new(0, 3, -9) * CFrame.Angles(0, math.pi, 0) })
local viewport = mk("ViewportFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, CurrentCamera = cam }, vpHolder)
cam.Parent = viewport
local world = mk("WorldModel", {}, viewport)
local track, curLen, playing, speed = nil, 0, true, 1
local hits, refreshers = nil, {}
local function readHits()
hits = Defense.timings(row.id, curLen)
for _, fn in ipairs(refreshers) do fn() end
end
local rig, animator
local function buildRig()
local src = (row.model and row.model.Parent) and row.model or LP.Character
if not src then return end
local wasArch = src.Archivable; src.Archivable = true
local ok, clone = pcall(function() return src:Clone() end)
src.Archivable = wasArch
if not ok or not clone then return end
rig = clone
for _, d in ipairs(rig:GetDescendants()) do
if d:IsA("Script") or d:IsA("LocalScript") then d:Destroy()
elseif d:IsA("BasePart") then d.CanCollide = false end
end
local hum = rig:FindFirstChildOfClass("Humanoid") or rig:FindFirstChildOfClass("AnimationController")
if hum then
if hum:IsA("Humanoid") then hum.AutoRotate = false; pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end) end
local oa = hum:FindFirstChildOfClass("Animator"); if oa then oa:Destroy() end
animator = Instance.new("Animator", hum)
end
local hrp = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart or rig:FindFirstChildWhichIsA("BasePart")
if hrp then rig.PrimaryPart = hrp; hrp.Anchored = true end
pcall(function() rig:PivotTo(CFrame.new(0, 0, 0)) end)
rig.Parent = world
pcall(function()
local size = rig:GetExtentsSize(); local center = rig:GetPivot().Position
local maxDim = math.max(size.X, size.Y, size.Z)
local dist = (maxDim / 2) / math.sin(math.rad(cam.FieldOfView / 2))
cam.CFrame = CFrame.new(center + Vector3.new(0, size.Y * 0.1, -dist * 1.25)) * CFrame.Angles(0, math.pi, 0)
end)
end
buildRig()
local playB
local function playAnim()
if not animator then return end
if track then pcall(function() track:Stop() end) end
local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. row.id
local ok, t = pcall(function() return animator:LoadAnimation(a) end)
if not ok or not t then return end
track = t; track.Looped = true; track:Play(); track:AdjustSpeed(speed)
task.spawn(function()
local t0 = tick()
while track == t and t.Length <= 0.01 and tick() - t0 < 3 do task.wait() end
if track == t then curLen = t.Length; readHits() end
end)
end
playAnim()
local ctl = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 2 }, body)
playB = button(ctl, "PAUSE", { Size = UDim2.fromOffset(60, 26) }, function() end)
playB.MouseButton1Click:Connect(function()
playing = not playing; playB.Text = playing and "PAUSE" or "PLAY"
if track then track:AdjustSpeed(playing and speed or 0) end
end)
local sx = 66
for _, sp in ipairs({ 0.25, 0.5, 1, 2 }) do
local sb = button(ctl, sp .. "x", { Size = UDim2.fromOffset(42, 26), Position = UDim2.fromOffset(sx, 0), TextSize = 11 }, function()
speed = sp; if track then track:AdjustSpeed(playing and sp or 0) end
end)
sx = sx + 46
end
local barHolder = mk("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundColor3 = TH.panel, BorderSizePixel = 0, LayoutOrder = 3 }, body)
edge(barHolder, TH.line, 1)
local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = TH.accent, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, barHolder)
local fireMark = mk("Frame", { Size = UDim2.fromOffset(2, 18), Position = UDim2.new(0, -1, 0, 0), BackgroundColor3 = TH.accent, BorderSizePixel = 0 }, barHolder)
local hitMark = mk("Frame", { Size = UDim2.fromOffset(2, 18), Position = UDim2.new(0, -1, 0, 0), BackgroundColor3 = TH.green, BorderSizePixel = 0 }, barHolder)
local timeLbl = label(body, "fire (orange) vs hit (green)", { Size = UDim2.new(1, 0, 0, 14), TextSize = 11, TextColor3 = TH.sub, LayoutOrder = 4 })
do
local dragging
local function scrub(px)
if not (track and curLen > 0) then return end
local rel = math.clamp((px - barHolder.AbsolutePosition.X) / math.max(1, barHolder.AbsoluteSize.X), 0, 1)
playing = false; if playB then playB.Text = "PLAY" end; track:AdjustSpeed(0); track.TimePosition = rel * curLen
end
barHolder.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; scrub(i.Position.X) end end)
barHolder.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
conn(UserInputService.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then scrub(i.Position.X) end end))
end
local function ensureEntry()
local cur = Defense.attacks[row.id]
if not cur then cur = { enabled = true, samples = 0, name = row.name }; Defense.attacks[row.id] = cur end
cur.attacker = cur.attacker or row.attacker
cur.type = cur.type or rowType(row.model)
return cur
end
local function cur() return Defense.attacks[row.id] end
local function numRow(order, labelText, get, set)
local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order }, body)
label(f, labelText, { Size = UDim2.new(0.5, 0, 1, 0), TextSize = 12, TextColor3 = TH.sub })
local boxBg = mk("Frame", { Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundColor3 = TH.card, BorderSizePixel = 0 }, f)
edge(boxBg, TH.line, 1)
local box = mk("TextBox", { Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
Font = FONT, TextSize = 13, TextColor3 = TH.text, ClearTextOnFocus = false, Text = tostring(get()),
TextXAlignment = Enum.TextXAlignment.Left }, boxBg)
box.FocusLost:Connect(function()
local n = tonumber(tostring(box.Text):match("[%-%d%.]+"))
if n then set(n); autoSave(); readHits() end
box.Text = tostring(get())
end)
table.insert(refreshers, function() if not box:IsFocused() then box.Text = tostring(get()) end end)
end
local function segRow(order, labelText, opts, get, set)
local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order }, body)
label(f, labelText, { Size = UDim2.fromOffset(64, 24), TextSize = 12, TextColor3 = TH.sub })
local x, btns = 68, {}
local function refresh() for v, b in pairs(btns) do b.BackgroundColor3 = (get() == v) and TH.accent or TH.card end end
for _, o in ipairs(opts) do
local b = button(f, o, { Size = UDim2.fromOffset(58, 24), Position = UDim2.fromOffset(x, 0), TextSize = 11 }, function() set(o); autoSave(); refresh() end)
btns[o] = b; x = x + 61
end
refresh()
end
local function textRow(order, labelText, get, set)
local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order }, body)
label(f, labelText, { Size = UDim2.fromOffset(44, 24), TextSize = 12, TextColor3 = TH.sub })
local boxBg = mk("Frame", { Size = UDim2.new(1, -48, 1, 0), Position = UDim2.fromOffset(48, 0), BackgroundColor3 = TH.card, BorderSizePixel = 0 }, f)
edge(boxBg, TH.line, 1)
local box = mk("TextBox", { Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
Font = FONT, TextSize = 13, TextColor3 = TH.text, ClearTextOnFocus = false, Text = tostring(get() or ""),
TextXAlignment = Enum.TextXAlignment.Left }, boxBg)
box.FocusLost:Connect(function() set(box.Text); autoSave() end)
end
numRow(5, "Hit %",     function() return hits and curLen > 0 and math.floor(hits[1] / curLen * 100) or "?" end, function(n) local e = ensureEntry(); e.frac, e.delayMs = math.clamp(n, 2, 98) / 100, nil end)
numRow(6, "Delay (ms)",function() return (cur() and cur().delayMs) or 0 end,     function(n) ensureEntry().delayMs = math.max(0, n) end)
numRow(7, "Min Dist",  function() return (cur() and cur().minDist) or 0 end,     function(n) ensureEntry().minDist = math.max(0, n) end)
numRow(8, "Max Dist",  function() return (cur() and cur().maxDist) or 0 end,     function(n) ensureEntry().maxDist = math.max(0, n) end)
numRow(9, "Repeat",    function() return (cur() and cur().repeatCount) or 1 end, function(n) ensureEntry().repeatCount = math.max(1, math.floor(n)) end)
segRow(10, "Answer", { "Auto", "Parry", "Dodge" }, function()
local d = cur() and cur().dodge or "None"
return (d == "None" or d == "Auto") and "Auto" or d == "Parry" and "Parry" or "Dodge"
end, function(v) ensureEntry().dodge = v == "Auto" and "None" or v end)
textRow(11, "Name", function() return (cur() and cur().name) or row.name end, function(v) if v ~= "" then ensureEntry().name = v end end)
button(body, "SET HIT%", { Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 12, TextColor3 = TH.green }, function()
if track and curLen > 0 then local e = ensureEntry(); e.frac, e.delayMs = math.clamp(track.TimePosition / curLen, 0.02, 0.98), nil; autoSave(); readHits() end
end)
local act = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = 13 }, body)
local blB = button(act, Defense.blacklist[row.id] and "UN-BLACKLIST" or "BLACKLIST", { Size = UDim2.new(0.5, -3, 1, 0), TextColor3 = TH.red }, function() end)
blB.MouseButton1Click:Connect(function()
if Defense.blacklist[row.id] then Defense.blacklist[row.id] = nil else Defense.blacklist[row.id] = true end
blB.Text = Defense.blacklist[row.id] and "UN-BLACKLIST" or "BLACKLIST"; autoSave()
end)
button(act, "DELETE", { Size = UDim2.new(0.5, -3, 1, 0), Position = UDim2.new(0.5, 3, 0, 0), TextColor3 = TH.red }, function()
Defense.attacks[row.id] = nil; Defense.blacklist[row.id] = nil; autoSave(); gui.Enabled = false
end)
conn(RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
if not (gui.Parent and gui.Enabled and track) then return end
if curLen > 0.01 then
local p = math.clamp(track.TimePosition / curLen, 0, 1)
fill.Size = UDim2.new(p, 0, 1, 0)
local hf = hits and math.clamp(hits[1] / curLen, 0, 1)
hitMark.Visible, fireMark.Visible = hf ~= nil, hf ~= nil
if hf then
local fireFrac = math.clamp(hf - Core.value("calParryOffset", 0) / 1000 / curLen, 0, 1)
hitMark.Position = UDim2.new(hf, -1, 0, 0)
fireMark.Position = UDim2.new(fireFrac, -1, 0, 0)
timeLbl.Text = ("%d%%    hit @ %d%%   %s%s"):format(p * 100, math.floor(hf * 100), (cur() and (cur().frac or cur().delayMs)) and "your timing" or "game timing", #hits > 1 and ("   " .. #hits .. " hits") or "")
else
timeLbl.Text = ("%d%%    no timing: scrub to the hit, then SET HIT%%"):format(p * 100)
end
end
end)))
gui:GetPropertyChangedSignal("Enabled"):Connect(function()
if not gui.Enabled then
if track then pcall(function() track:Stop() end) end
if rig then pcall(function() rig:Destroy() end) end
detailWins[row.id] = nil
task.defer(function() pcall(function() gui:Destroy() end) end)
end
end)
end
local sgui, sroot, sbody, scroll, tabPlayers, tabMobs
local studioKind = "mob"
local paused = false
local search = ""
local filt = { NEW = true, known = true, BLACKLIST = true }
local collapsed = {}
local function passFilter(row)
if not filt[row.status] then return false end
if search ~= "" then
local q = search:lower()
if not ((row.name or ""):lower():find(q, 1, true)
or tostring(row.id):find(q, 1, true)
or (row.attacker or ""):lower():find(q, 1, true)) then return false end
end
return true
end
local function renderList()
if not scroll then return end
for _, c in ipairs(scroll:GetChildren()) do if c:IsA("GuiButton") or c:IsA("Frame") then c:Destroy() end end
local groups, order = buildData(studioKind)
local lo = 0
for _, attacker in ipairs(order) do
local visible = {}
for _, r in ipairs(groups[attacker]) do if passFilter(r) then table.insert(visible, r) end end
if #visible > 0 then
lo = lo + 1
local isCol = collapsed[attacker]
button(scroll, ("   %s %s  (%d)"):format(isCol and "+" or "-", attacker:upper(), #visible),
{ Size = UDim2.new(1, -4, 0, 24), BackgroundColor3 = TH.panel, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = lo },
function() collapsed[attacker] = not collapsed[attacker]; renderList() end)
if not isCol then
for _, r in ipairs(visible) do
lo = lo + 1
local rowBtn = button(scroll, "", { Size = UDim2.new(1, -4, 0, 22), LayoutOrder = lo }, function() openDetail(r) end)
local ps = Defense.stats[r.id]
if ps and ps.flash and (os.clock() - ps.flash) < 1.2 then
rowBtn.BackgroundColor3 = (ps.last == "parry") and Color3.fromRGB(28, 66, 40) or Color3.fromRGB(80, 32, 32)
end
mk("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(9, 7), BackgroundColor3 = statusColor(r.status), BorderSizePixel = 0 }, rowBtn)
local statStr = (ps and (ps.parries + ps.hits) > 0) and ("  ✓%d ✗%d"):format(ps.parries, ps.hits) or ""
label(rowBtn, ("%s   #%s%s%s"):format(r.name, r.id, (r.count and r.count > 1) and ("  x" .. r.count) or "", statStr),
{ Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(24, 0), TextSize = 12 })
label(rowBtn, r.dist and (r.dist .. "m") or "", { Size = UDim2.new(0, 48, 1, 0), Position = UDim2.new(1, -54, 0, 0), TextSize = 11, TextColor3 = TH.sub, TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center })
end
end
end
end
end
local function updateTabs()
if tabPlayers then tabPlayers.BackgroundColor3 = (studioKind == "player") and TH.accent or TH.card end
if tabMobs then tabMobs.BackgroundColor3 = (studioKind == "mob") and TH.accent or TH.card end
renderList()
end
local function buildBrowser()
sgui, sroot, sbody = makeWindow("Parry Studio", 400, 500)
local tabRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, sbody)
tabPlayers = button(tabRow, "PLAYERS", { Size = UDim2.new(0.5, -2, 1, 0) }, function() studioKind = "player"; updateTabs() end)
tabMobs    = button(tabRow, "MOBS", { Size = UDim2.new(0.5, -2, 1, 0), Position = UDim2.new(0.5, 2, 0, 0) }, function() studioKind = "mob"; updateTabs() end)
local ctlRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 30), BackgroundTransparency = 1 }, sbody)
local searchBg = mk("Frame", { Size = UDim2.new(1, -168, 1, 0), BackgroundColor3 = TH.card, BorderSizePixel = 0 }, ctlRow)
edge(searchBg, TH.line, 1)
local searchBox = mk("TextBox", { Size = UDim2.new(1, -10, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
Font = FONT, TextSize = 13, TextColor3 = TH.text, PlaceholderText = "search…", PlaceholderColor3 = TH.sub,
Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, searchBg)
searchBox:GetPropertyChangedSignal("Text"):Connect(function() search = searchBox.Text; renderList() end)
local pauseB = button(ctlRow, "PAUSE", { Size = UDim2.fromOffset(78, 24), Position = UDim2.new(1, -164, 0, 0) }, function() end)
pauseB.MouseButton1Click:Connect(function() paused = not paused; pauseB.Text = paused and "RESUME" or "PAUSE" end)
button(ctlRow, "CLEAR", { Size = UDim2.fromOffset(78, 24), Position = UDim2.new(1, -82, 0, 0) }, function() table.clear(Defense.log); renderList() end)
local chipRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 58), BackgroundTransparency = 1 }, sbody)
local chipDefs = { { "NEW", "NEW", TH.green }, { "KNOWN", "known", TH.yellow }, { "BLACKLIST", "BLACKLIST", TH.red } }
local cx = 0
for _, def in ipairs(chipDefs) do
local text, key, col = def[1], def[2], def[3]
local chip = button(chipRow, text, { Size = UDim2.fromOffset(112, 22), Position = UDim2.fromOffset(cx, 0), TextSize = 11 }, function() end)
local function paint() chip.BackgroundColor3 = filt[key] and col or TH.card; chip.TextColor3 = filt[key] and TH.bg or TH.sub end
paint()
chip.MouseButton1Click:Connect(function() filt[key] = not filt[key]; paint(); renderList() end)
cx = cx + 116
end
scroll = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -86), Position = UDim2.fromOffset(0, 86),
BackgroundColor3 = TH.panel, BorderSizePixel = 0, ScrollBarThickness = 5, CanvasSize = UDim2.new(0, 0, 0, 0),
ScrollBarImageColor3 = TH.line }, sbody)
edge(scroll, TH.line, 1)
local lay = mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
scroll.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 6)
end)
mk("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3) }, scroll)
end
function Defense.openStudio()
if not sgui then
buildBrowser()
updateTabs()
else
sgui.Enabled = not sgui.Enabled
end
end
task.spawn(function()
while not Core.G.unloaded do
Defense.studioOpen = sgui ~= nil and sgui.Enabled
if Defense.studioOpen and not paused then pcall(renderList) end
task.wait(0.4)
end
end)
Core.addCleanup(function()
for _, c in ipairs(conns) do c:Disconnect() end
if sgui then sgui:Destroy() end
for _, g in pairs(detailWins) do g:Destroy() end
end)
end
Errands = {}
do
local G, LP = Core.G, Core.LP
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local list = {}
local function json(name)
local raw = LP:GetAttribute(name)
if type(raw) ~= "string" or raw == "" then
return nil
end
local ok, v = pcall(HttpService.JSONDecode, HttpService, raw)
return ok and type(v) == "table" and v or nil
end
local function vec(a)
if type(a) == "table" and tonumber(a[1]) and tonumber(a[2]) and tonumber(a[3]) then
return Vector3.new(a[1], a[2], a[3])
end
end
Errands.vec = vec
local function say(key, text)
G.status[key] = text
return nil
end
local function promptPos(p)
local h = p.Parent
return h and ((h:IsA("Attachment") and h.WorldPosition) or (h:IsA("BasePart") and h.Position)) or nil
end
local function promptIn(root, attr)
for _, d in ipairs(root and root:GetDescendants() or {}) do
if d:IsA("ProximityPrompt") and d:GetAttribute(attr) ~= nil then
return d
end
end
end
local function near(pos)
local hrp = Farm.me()
return hrp and (hrp.Position - pos).Magnitude or math.huge
end
local UP = Vector3.new(0, 3, 0)
local function go(flag, pos, reach)
Farm.only = nil
return Farm.goTo(pos, reach, function()
return Core.toggle(flag)
end)
end
local function fight(fn, stayPut)
Farm.stay(nil)
Farm.only, Farm.stayPut = fn, stayPut
end
local function firstFoe(fn, range)
local best, bestD
for _, m in ipairs(Farm.entities and Farm.entities:GetChildren() or {}) do
if fn(m) and Farm.root(m) then
local d = near(Farm.root(m).Position)
if d < (range or 1e9) and (not bestD or d < bestD) then
best, bestD = m, d
end
end
end
return best
end
local function press(p)
pcall(fireproximityprompt, p)
task.wait(p.HoldDuration + 0.4)
end
local job = { pins = {} }
Errands.job = job
do
local ev, phone = Core.remote("MissionEvent"), Core.remote("Phone")
if ev then
local c = ev.OnClientEvent:Connect(function(e)
if type(e) ~= "table" then
return
end
if e.Kind == "Arrive" or e.Kind == "Return" or e.Kind == "Home" or e.Kind == "Failed" then
job.pins, job.pinAt, job.at = {}, nil, e.Kind == "Arrive" and e.At or nil
end
if type(e.Pins) == "table" then
job.pins = e.Pins
end
if type(e.Id) == "string" and (e.Kind == "Drive" or e.Kind == "Depart" or e.Kind == "Arrive") then
job.id, job.person, job.route, job.graded, job.seen, job.sig = string.lower(e.Id), nil, nil, nil, nil, nil
end
if e.Kind == "Route" then
job.answer = e
end
if e.Kind == "Route" and e.Ok and type(e.Points) == "table" and #e.Points > 0 then
job.route, job.via = e.Points, e.Via
return
end
if type(e.Line) == "string" and e.Line ~= "" then
job.line = e.Line
end
job.last = e.Kind
end)
Core.addCleanup(function()
c:Disconnect()
end)
end
if phone then
local c = phone.OnClientEvent:Connect(function(_, s)
if type(s) == "table" then
job.state, job.note = s.State, s.Note
end
end)
Core.addCleanup(function()
c:Disconnect()
end)
phone:FireServer("Hello")
end
local pickup = Core.remote("PickupEvent")
if pickup then
local c = pickup.OnClientEvent:Connect(function(e)
local plan = type(e) == "table" and e.K == "Come" and e.Plan
if type(plan) == "table" and plan.Owner == LP.UserId and typeof(plan.Park) == "CFrame" then
job.car, job.carId = plan.Park.Position, plan.Id
elseif type(e) == "table" and (e.K == "Gone" or e.K == "Leave") and e.Id == job.carId then
job.car = nil
end
end)
Core.addCleanup(function()
c:Disconnect()
end)
end
end
local function onJob()
return LP:GetAttribute("MissionWith") ~= nil
end
local function jobFoe(m)
if m:GetAttribute("Invader") == LP.UserId then
return true
end
local theirs, own = m:GetAttribute("Mission"), LP:GetAttribute("MissionCallId")
return theirs ~= nil and (own == nil or theirs == own) and m:GetAttribute("Faction") ~= "Civilian" and m:GetAttribute("Civilian") == nil
end
function Errands.sealed(theirs, stage, phase)
return type(theirs) == "number" and type(stage) == "number" and phase ~= "boss" and theirs > stage + (phase == "onward" and 1 or 0)
end
local function behindVeil(m)
local gui, hrp, r = LP.PlayerGui:FindFirstChild("MissionMarkers"), Farm.me(), Farm.root(m)
if hrp and r then
local d = r.Position - hrp.Position
if math.abs(d.Y) < 6 and d.Magnitude < 14 then
return false
end
end
return gui ~= nil and Errands.sealed(m:GetAttribute("MissionStage"), gui:GetAttribute("Stage"), gui:GetAttribute("Phase"))
end
function Errands.crosses(a, b, half)
local from, to = 0, 1
for _, k in ipairs({ "X", "Y", "Z" }) do
local d = b[k] - a[k]
if math.abs(d) < 1e-6 then
if math.abs(a[k]) > half[k] then
return false
end
else
local t1, t2 = (-half[k] - a[k]) / d, (half[k] - a[k]) / d
from, to = math.max(from, math.min(t1, t2)), math.min(to, math.max(t1, t2))
end
end
return from <= to
end
function Errands.veilBetween(a, b)
local missions = workspace.World:FindFirstChild("Missions")
for _, m in ipairs(missions and missions:GetChildren() or {}) do
local walls = string.match(m.Name, "_(%d+)$") == tostring(LP:GetAttribute("MissionWith")) and m:FindFirstChild("Veils")
for _, w in ipairs(walls and walls:GetChildren() or {}) do
if w:IsA("BasePart") and w:GetAttribute("State") == "up"
and Errands.crosses(w.CFrame:PointToObjectSpace(a), w.CFrame:PointToObjectSpace(b), w.Size / 2) then
return true
end
end
end
return false
end
local function takeRoute(flag)
local route, via = job.route, job.via
job.route, job.via = nil, nil
for _, pt in ipairs(route) do
if typeof(pt) == "Vector3" and not go(flag, pt + UP, 3) then
return false
end
end
for _, d in ipairs(type(via) == "table" and typeof(via.At) == "Vector3" and Core.prompts() or {}) do
local at = d.Enabled and d:GetAttribute("MissionPrompt") and promptPos(d)
if at and (at - via.At).Magnitude < 8 then
Farm.stay(nil)
press(d)
task.wait(1)
break
end
end
return true
end
local function walk(flag, pin)
local hrp = Farm.me()
if hrp and near(pin.At) > 15 then
local key = "pin:" .. tostring(pin.Key)
job.answer = nil
Core.fire("MissionAction", "route", key, pin.At)
local t0 = os.clock()
while not (job.answer and job.answer.Key == key) and os.clock() - t0 < 1.5 do
task.wait(0.05)
end
if job.answer and job.answer.Key == key and job.answer.Ok == false then
job.sigAt = (job.sigAt or os.clock()) - 10
return false
end
if job.route and Errands.veilBetween(hrp.Position, pin.At) and not takeRoute(flag) then
return false
end
end
return go(flag, pin.At + UP, 4)
end
local askedOf = {}
local function askVouch(m, flag, key)
local name, p = tostring(m:GetAttribute("KaisenName")), promptIn(m, "Kaisen")
if not (p and go(flag, m:GetPivot().Position + Vector3.new(0, 0, 4), 3)) then
return false
end
local r
for _ = 1, 3 do
task.wait(0.6)
Core.invoke("KaisenTalk", 5, "greet", p:GetAttribute("Kaisen"))
task.wait(0.4)
r = Core.invoke("KaisenTalk", 5, "option", p:GetAttribute("Kaisen"), "vouch")
if type(r) == "table" then
break
end
end
job.said = type(r) == "table" and type(r.lines) == "table" and tostring(r.lines[1]) or "no answer"
say(key, name .. ": " .. job.said)
return true
end
local function vouch(name, flag, key)
for _, m in ipairs(Farm.entities:GetChildren()) do
if m:GetAttribute("KaisenName") == name and askVouch(m, flag, key) then
return true
end
end
for _, g in ipairs(json("GuideNext") or {}) do
local at = (g.Id == "vouchwho" or g.Id == "vouch") and vec(g.Pin)
at = at and Vector3.new(at.X, Farm.groundAt(at.X, at.Z, at.Y), at.Z)
if at and near(at) > 60 then
say(key, "Going to " .. name .. " for a vouch")
return go(flag, at + UP, 6)
end
end
local info = Core.invoke("Job", 5, "Info")
local need = type(info) == "table" and tonumber(info.GradeIndex)
local best, bestD
for _, m in ipairs(need and Farm.entities:GetChildren() or {}) do
local n = m:GetAttribute("KaisenName")
local d = n and (tonumber(m:GetAttribute("KaisenGrade")) or 0) > need and os.clock() >= (askedOf[n] or 0)
and promptIn(m, "Kaisen") and near(m:GetPivot().Position)
if d and (not bestD or d < bestD) then
best, bestD = m, d
end
end
if not best then
return false
end
askedOf[best:GetAttribute("KaisenName")] = os.clock() + 600
say(key, "Going to " .. tostring(best:GetAttribute("KaisenName")) .. " for a vouch")
return askVouch(best, flag, key)
end
local ESCORT, JOBS = {}, {}
Core.isolated(function()
local missions = require(Core.RS.Titan.Missions)
for id, j in pairs(missions.Jobs) do
local place, zones = missions.Places[j.Place], {}
for i, stage in ipairs(j.Stages or {}) do
zones[i] = stage.Zones
end
ESCORT[string.lower(id)] = j.Kind == "Escort" or nil
JOBS[string.lower(id)] = { Kind = j.Kind, Path = place and place.Path, Kit = place and place.Kit or "MissionKit", Zones = zones }
end
end, 10)
local function livePins()
local out = {}
for _, p in ipairs(job.pins) do
local lasts = tonumber(p.For) or p.Kind == "seen" and 60 or nil
if not (type(p.Since) == "number" and lasts and workspace:GetServerTimeNow() - p.Since > lasts) then
local r = typeof(p.Model) == "Instance" and p.Model.Parent and p.Model:FindFirstChild("HumanoidRootPart")
local at = r and r.Position or p.At
if typeof(at) == "Vector3" then
table.insert(out, { Key = p.Key or p.Kind, Name = p.Name, At = at, Model = r and p.Model or nil })
end
end
end
return out
end
function Errands.nextPin(pins, turn, out)
for _, p in ipairs(out and pins or {}) do
if string.find(string.lower(tostring(p.Name)), "van", 1, true) then
return p, turn
end
end
turn = (turn or 0) % math.max(#pins, 1) + 1
return pins[turn], turn
end
local function nextSpot()
local hrp, j = Farm.me(), JOBS[job.id or ""]
if not (hrp and j) then
return nil
end
job.seen = job.seen or {}
local best, bestD
local function offer(thing, at, name)
local d = near(at)
if not job.seen[thing] and (not bestD or d < bestD) and not Errands.veilBetween(hrp.Position, at) then
best, bestD = { thing = thing, At = at, Name = name }, d
end
end
if string.find(tostring(j.Kind), "^Crowd") then
for _, m in ipairs(Farm.entities:GetChildren()) do
local r = Farm.root(m)
if r and (m:GetAttribute("Civilian") ~= nil or m:GetAttribute("Faction") == "Civilian") and near(r.Position) < 200 then
offer(m, r.Position, "the crowd")
end
end
else
local kit = workspace
for _, name in ipairs(j.Path or { "?" }) do
kit = kit and kit:FindFirstChild(name)
end
kit = kit and kit:FindFirstChild(j.Kit)
local gui, open = LP.PlayerGui:FindFirstChild("MissionMarkers"), {}
for i = 1, tonumber(gui and gui:GetAttribute("Stage")) or 1 do
for _, z in ipairs(j.Zones[i] or {}) do
open[z] = true
end
end
local areas = kit and kit:FindFirstChild("Areas")
for _, p in ipairs(areas and areas:GetDescendants() or {}) do
local zone = p:IsA("BasePart") and p:GetAttribute("Zone")
if zone and open[zone] then
offer(p, p.Position - Vector3.new(0, p.Size.Y / 2, 0), tostring(p:GetAttribute("Name") or "a room"))
end
end
end
if best then
job.seen[best.thing] = true
else
job.seen = nil
end
return best
end
local function pinned(name)
for _, p in ipairs(job.pins) do
if p.Name == name then
return true
end
end
end
local function follower()
local m = ESCORT[job.id] and job.person
return m and m.Parent and Farm.root(m) and not pinned(job.personPin) and m or nil
end
local function findPerson(pin)
for _, m in ipairs(ESCORT[job.id] and Farm.entities:GetChildren() or {}) do
local r = Farm.root(m)
if r and m ~= LP.Character and not jobFoe(m) and not Core.Players:GetPlayerFromCharacter(m) and (r.Position - pin.At).Magnitude < 8 then
job.person, job.personPin = m, pin.Name
return
end
end
end
local function pressHere(only)
local pressed = false
for _, d in ipairs(Core.prompts()) do
if d.Enabled and d.Name ~= "Door" and d:GetAttribute("MissionPrompt") and (not only or d:IsDescendantOf(only))
and near(promptPos(d) or Vector3.one * 1e6) <= d.MaxActivationDistance then
press(d)
pressed = true
end
end
return pressed
end
local function lead(flag, key, m, at)
local hrp, r = Farm.me(), Farm.root(m)
if not (hrp and r) then
return false
end
local gap = (r.Position - hrp.Position).Magnitude
if gap <= 25 then
job.lostAt = nil
if near(at) <= 6 then
return gap <= 10
end
while job.route and #job.route > 1 and near(job.route[1]) < 6 do
table.remove(job.route, 1)
end
local to = (job.route and job.route[1] or at) + UP - hrp.Position
say(key, "On the job: bringing them to the van")
go(flag, hrp.Position + to.Unit * math.min(to.Magnitude, 12), 1)
return false
end
job.lostAt = job.lostAt or os.clock()
say(key, "On the job: waiting for them to catch up")
Farm.stay(hrp.Position)
if os.clock() - job.lostAt > 6 then
job.lostAt = nil
go(flag, r.Position + UP, 4)
end
return false
end
local function phoneFlow(flag, key)
if onJob() then
job.id = job.id or string.lower(tostring(LP:GetAttribute("MissionCallId")))
if LP:GetAttribute("MissionCover") and job.last ~= "Arrive" then
say(key, (job.last == "Complete" or job.last == "Return" or job.last == "Home") and "Job done, riding back" or "Riding to the job")
return 0.5
end
if job.graded == nil then
local info = Core.invoke("Job", 5, "Info")
local p = type(info) == "table" and info.Promo
job.graded = type(p) == "table" and (p.Assessing == true or p.Ready == true)
end
G.assessing = job.graded
local with = follower()
local function wanted(m)
return jobFoe(m) and not behindVeil(m) and not (with and Farm.root(m) and near(Farm.root(m).Position) > 60)
end
local me = Farm.me()
local body = me ~= nil and me:FindFirstChild("CarryWeld") ~= nil
local item = me ~= nil and (me.Parent:GetAttribute("MissionItem") or "") ~= ""
job.outAt = item and job.outAt or nil
local out = body or item and not (job.outAt and os.clock() - job.outAt > 10)
local foe = not out and firstFoe(wanted)
if foe then
say(key, "On the job: fighting " .. Farm.nameOf(foe))
job.sig = nil
fight(wanted, true)
return 0.5
end
Farm.only = nil
if with and pressHere(with) then
return 0.5
end
local pins, pin = livePins(), nil
if with then
pin = pins[1]
else
pin, job.pinAt = Errands.nextPin(pins, job.pinAt, out)
end
if out and not pin and typeof(job.at) == "Vector3" then
pin = { Key = "van", Name = "the van", At = job.at }
end
local gui = LP.PlayerGui:FindFirstChild("MissionMarkers")
local sig = tostring(gui and gui:GetAttribute("Stage")) .. tostring(gui and gui:GetAttribute("Phase"))
for _, p in ipairs(pins) do
sig ..= "|" .. tostring(p.Key) .. tostring(p.Name)
end
if sig ~= job.sig then
job.sig, job.sigAt = sig, os.clock()
end
if not with and not out and (not pin and not job.route or os.clock() - job.sigAt > 45) then
local spot = nextSpot()
if spot then
say(key, "On the job: searching " .. spot.Name)
local person, t0 = typeof(spot.thing) == "Instance" and spot.thing:IsA("Model") and Farm.root(spot.thing), os.clock()
go(flag, spot.At + UP, 4)
while person and person.Parent and os.clock() - t0 < 3.4 and Core.toggle(flag) and not firstFoe(wanted) do
go(flag, person.Position + Vector3.new(3, 0, 0), 1)
task.wait(0.2)
end
findPerson(spot)
pressHere()
return 0.3
end
job.sigAt = os.clock()
end
local at = pin and pin.At or with and job.route and job.route[#job.route]
if at then
if with then
if not lead(flag, key, with, at) then
return 0.1
end
else
say(key, (out and "On the job: bringing it to " or "On the job: checking ") .. tostring(pin.Name or "a marked spot"))
if walk(flag, pin) and item then
job.outAt = job.outAt or os.clock()
end
findPerson(pin)
end
pressHere()
return 1
end
if job.route then
say(key, "On the job: going to the next part")
takeRoute(flag)
return 1
end
say(key, "On the job: waiting (" .. tostring(job.last) .. ")")
return 1
end
local state = LP:GetAttribute("PhoneState") or job.state
if (state == "off" or state == nil) and LP:GetAttribute("Member") == "contractor" then
say(key, "You work for Kagemura, so Jujutsu Tech has no jobs for you. Yours are in the Contractor app on your phone")
return nil, 30
elseif state == "off" or state == nil then
if Errands.firstSteps(flag, key) then
return 1
end
local name = type(job.note) == "string" and string.match(job.note, "Ask ([^%-%.]-) %-")
if name ~= job.askedWho then
job.askedWho, job.asked = name, 0
end
if name and job.asked >= 4 then
job.asked = 0
say(key, string.format("%s won't vouch for you yet (%s). Asking again in 5 minutes", name, tostring(job.said)))
return nil, 300
end
if name and vouch(name, flag, key) then
job.asked += 1
local info = Core.invoke("Job", 5, "Info")
if type(info) == "table" and type(info.Promo) == "table" and info.Promo.Ready then
job.note = nil
end
return 2
end
if type(job.note) == "string" and job.note ~= "" then
say(key, job.note)
Core.fire("Phone", "In")
return nil, 30
end
say(key, "Clocking in")
job.clocked = true
Core.fire("Phone", "In")
return nil, 5
elseif state == "call" then
say(key, "Taking the call")
Core.fire("MissionAction", "answer")
task.wait(2)
Core.fire("MissionAction", "go")
return 2
elseif state == "job" and job.car then
say(key, "Going to Ijichi's car")
go(flag, job.car + Vector3.new(0, 1.5, 0), 3)
return 1
end
job.askedWho = nil
say(key, state == "waiting" and "Clocked in, waiting for a call" or state == "job" and "Waiting for Ijichi's car" or tostring(state))
return nil, 1
end
table.insert(list, {
name = "phone job", flag = "calPhone", key = "phone",
ready = function()
return true
end,
run = function()
return phoneFlow("calPhone", "phone")
end,
})
local Story, Points = nil, nil
Core.isolated(function()
local st = require(Core.RS.Titan.Story)
local q, who = {}, {}
for id, d in pairs(st.Quests) do
local steps = {}
for _, s in ipairs(d.Steps or {}) do
steps[tostring(s.Id)] = { Kind = s.Kind, Person = s.Person, Items = s.Items, Boss = s.Boss, Raid = s.Raid }
end
q[id] = { Title = d.Title, Giver = d.Giver, Steps = steps, Takes = d.Takes }
end
for id, p in pairs(st.People) do
who[id] = { Marker = p.Marker, Name = p.Name }
end
Story, Points = { Quests = q, People = who }, Core.RS.Titan.Story:FindFirstChild("Points")
end, 10)
local function personAt(who)
for _, p in ipairs(workspace:FindFirstChild("StoryPeople") and workspace.StoryPeople:GetChildren() or {}) do
if p:GetAttribute("StoryPerson") == who then
return p:GetPivot().Position
end
end
local marker = Story and Story.People[who] and Story.People[who].Marker
local v = marker and Points and Points:FindFirstChild(marker)
v = v and v:IsA("ValueBase") and v.Value
return typeof(v) == "CFrame" and v.Position or v
end
Errands.personAt = personAt
function Errands.questEnding(talk)
local nodes = type(talk) == "table" and type(talk.extra) == "table" and talk.extra.nodes
if type(nodes) ~= "table" then
return nil
end
local queue, seen = { talk.node }, {}
while #queue > 0 do
local name = table.remove(queue, 1)
local n = nodes[name]
if n and not seen[name] then
seen[name] = true
local ending = type(n.Then) == "string" and string.match(n.Then, "^quest:(.+)$")
if ending then
return ending
end
for _, c in ipairs(n.Choices or {}) do
if c.Key ~= "Q" and c.Go then
table.insert(queue, c.Go)
end
end
end
end
return nil
end
local HARD = { boss = true, raid = true }
local function tooHard(id)
local def = Story and Story.Quests[id]
for _, st in pairs(def and def.Steps or {}) do
local boss = st.Kind == "boss" and World.BOSSES[st.Boss]
if st.Kind == "boss" and not (boss and Core.toggle("calBossTrip") and table.find(Core.value("calBossPick", {}), boss)) then
return "Auto Boss with " .. tostring(boss or st.Boss) .. " picked"
elseif st.Kind == "raid" and not (st.Raid == "ton" and Core.toggle("calRaid") and Core.value("calRaidPick") == "Ton Room") then
return "Auto Raid with the Ton Room picked"
end
end
end
local skipUntil = {}
local function skip(id, why, seconds)
skipUntil[id] = os.clock() + (seconds or 600)
say("quest", why)
end
local function talkTo(who, pin)
local at = personAt(who) or pin
if not at then
return nil, "can't find " .. tostring(who)
end
if not go("calQuest", at + Vector3.new(0, 1, 3), 4) then
return nil, "couldn't reach " .. tostring(who)
end
local ending
for _ = 1, 3 do
task.wait(0.5)
ending = Errands.questEnding(Core.invoke("StoryAct", 6, "talk", who))
if ending then
break
end
end
if not ending then
return nil, tostring(who) .. " has nothing right now"
end
if string.find(ending, "%.take$") and tooHard(string.match(ending, "^(.-)%.")) then
return nil, "it needs " .. tooHard(string.match(ending, "^(.-)%."))
end
return Core.invoke("StoryAct", 6, "quest", who .. "|" .. ending) == true, ending
end
local function questFoe(m)
return m:GetAttribute("StoryQuestFoe") == LP.UserId and m:GetAttribute("Exorcised") ~= true
end
local function castVeil()
local bp = LP:FindFirstChild("Backpack")
local tool = bp and bp:FindFirstChild("Veil")
if not (tool and Farm.input) then
return false
end
if Core.num("CursedEnergy") < 45 then
local t0 = os.clock()
Farm.input:Fire("Charge", true, {})
while Core.num("CursedEnergy") < math.min(60, Core.num("MaxCursedEnergy")) and os.clock() - t0 < 8 and Core.toggle("calQuest") do
task.wait(0.1)
end
Farm.input:Fire("Charge", false, {})
task.wait(0.4)
end
task.spawn(function()
Farm.input:Fire("Ability", true, tool)
task.wait(0.3)
Farm.input:Fire("Ability", false, tool)
end)
return true
end
local gatherOne
Errands.PICK = { herbs = "Pick herbs", wild_mushroom = "Pick mushrooms", bamboo_pole = "Cut bamboo", stone = "Break stone", iron_ore = "Mine ore", ice_shard = "Break off ice", wood = "Knock down trees" }
local stepSeen = {}
local goAt = {}
table.insert(list, {
name = "story quest", flag = "calQuest", key = "quest",
ready = function()
if onJob() then
return nil
end
local book = json("QuestBook")
if not book then
return say("quest", "No quest book yet")
end
local hunt, other
for _, q in ipairs(book.q or {}) do
if HARD[q.k] then
local need = tooHard(q.id)
other = tostring(q.ti or q.id) .. (need and ": turn on " .. need or ": waiting for the fight")
elseif q.k == "lead" and not Core.toggle("calQuestTake") then
other = other or tostring(q.ti or q.id) .. ": turn on Take New Quests"
elseif os.clock() >= (skipUntil[q.id] or 0) then
if q.k == "hunt" then
hunt = q
else
return { q = q }
end
end
end
if Core.toggle("calQuestTake") and #(book.q or {}) < 3 then
local best, bestD
for _, who in ipairs(book.o or {}) do
local at = os.clock() >= (skipUntil["from " .. who] or 0) and personAt(who)
if at and (not bestD or near(at) < bestD) then
best, bestD = who, near(at)
end
end
if best then
return { offer = best }
end
end
if hunt then
return { q = hunt }
end
if Core.toggle("calQuestTake") and Errands.stepsLeft() then
return { steps = true }
end
return say("quest", other or #(book.q or {}) == 0 and "No quests in your book" or "Nothing it can do right now")
end,
run = function(w)
if w.steps then
Errands.firstSteps("calQuest", "quest")
return 1
end
if w.offer then
say("quest", "Going to " .. tostring(w.offer) .. " for a quest")
local ok, what = talkTo(w.offer)
skipUntil["from " .. w.offer] = os.clock() + (ok and 60 or 300)
say("quest", ok and ("Took " .. what) or ("Didn't get it: " .. tostring(what)))
return 1
end
local q = w.q
local title = tostring(q.ti or q.id)
local id = q.id .. "/" .. tostring(q.s)
stepSeen[id] = stepSeen[id] or os.clock()
local pin = type(q.p) == "table" and vec(q.p.a)
local foe = firstFoe(questFoe, 500)
if foe then
say("quest", title .. ": fighting " .. tostring(foe:GetAttribute("CurseName") or Farm.nameOf(foe)))
stepSeen[id] = os.clock()
fight(questFoe, true)
return 0.5
end
if q.k ~= "hunt" and q.k ~= "bring" and os.clock() - stepSeen[id] > 240 then
stepSeen[id] = nil
skip(q.id, title .. ": stuck on this step, trying again in 10 minutes")
return 1
end
if q.k == "residue" and type(q.tr) == "table" then
say("quest", title .. ": following the trail")
for _, m in ipairs(q.tr) do
local at = vec(m)
if at and not go("calQuest", at + UP, 4) then
return 1
end
end
return 1.5
end
if type(q.pr) == "table" and type(q.pr.sid) == "string" and vec(q.pr.a) then
say("quest", title .. ": searching")
if go("calQuest", vec(q.pr.a) + UP, 4) then
task.wait(0.4)
Core.invoke("StoryAct", 6, "search", q.pr.sid)
end
return 1
end
for _, c in ipairs(workspace:FindFirstChild("StoryCarry") and workspace.StoryCarry:GetChildren() or {}) do
local p = c:GetAttribute("StoryOwner") == LP.UserId and c:FindFirstChildWhichIsA("ProximityPrompt", true)
if p and p.Enabled and promptPos(p) then
say("quest", title .. ": picking it up")
if go("calQuest", promptPos(p) + UP, 4) then
press(p)
end
return 0.5
end
end
if q.k == "lead" then
local def = Story and Story.Quests[q.id]
local who = type(q.p) == "table" and q.p.m or def and def.Giver
say("quest", title .. ": asking " .. tostring(who) .. " for it")
local ok, what = talkTo(who, pin)
if not ok then
skip(q.id, title .. ": " .. tostring(what), 300)
end
return 1.5
end
if q.k == "talk" or q.k == "report" then
local def = Story and Story.Quests[q.id]
local step = def and def.Steps[tostring(q.s)]
local who = (type(q.p) == "table" and q.p.m) or (step and step.Person) or (def and def.Giver)
say("quest", title .. ": talking to " .. tostring(who))
local ok, what = talkTo(who, pin)
if not ok then
say("quest", title .. ": " .. tostring(what))
end
return ok and 1.5 or 4
end
if q.k == "hunt" then
say("quest", title .. ": hunting curses")
fight(function(m)
return m:GetAttribute("CurseGrade") ~= nil and Farm.grade(m) <= Core.value("calFarmMaxGrade", 1)
end)
return 1
end
if q.k == "bring" then
local def = Story and Story.Quests[q.id]
local step = def and def.Steps[tostring(q.s)]
local inv = Core.inventory()
for _, it in ipairs(step and step.Items or {}) do
if (inv[it.Id] or 0) < (it.N or 1) then
if not Errands.PICK[it.Id] then
skip(q.id, title .. ": needs " .. tostring(it.Name or it.Id) .. ", which can't be picked up from a spot")
return 1
end
say("quest", string.format("%s: %s %d of %d", title, tostring(it.Name or it.Id), inv[it.Id] or 0, it.N or 1))
return gatherOne("calQuest", { Errands.PICK[it.Id] }) or 2
end
end
return 2
end
if (q.k == "veil" or q.k == "lower") and (not pin or go("calQuest", pin + UP, 6)) then
say("quest", title .. (q.k == "veil" and ": raising the Veil" or ": lowering the Veil"))
if not castVeil() then
skip(q.id, title .. ": needs Veil on your hotbar")
return 1
end
return 8
end
if pin then
say("quest", title .. ": " .. tostring(q.p.n or q.k))
local waited = os.clock() - (goAt[id] or os.clock())
if q.k == "go" and waited > 4 then
local a = math.floor((waited - 4) / 2) * math.pi / 4
go("calQuest", pin + UP + Vector3.new(math.cos(a), 0, math.sin(a)) * 10, 2)
elseif go("calQuest", pin + UP, 4) then
goAt[id] = goAt[id] or os.clock()
end
return 1
end
skip(q.id, title .. ": don't know how to do this step (" .. tostring(q.k) .. ")")
return 1
end,
})
local function shrineId(m)
local id = m:GetAttribute("ShrineId")
return type(id) == "string" and id ~= "" and id or m:GetFullName()
end
local function knownShrines()
local out = {}
for _, s in ipairs(json("ShrinesKnown") or {}) do
if type(s) == "table" and s.id then
out[s.id] = tostring(s.title or s.id)
end
end
return out
end
Errands.knownShrines = knownShrines
local function kneel(m, flag)
local p = promptIn(m, "ShrinePrompt")
local at = p and promptPos(p)
if not (at and go(flag, at, 3)) then
return false
end
for _ = 1, 4 do
task.wait(0.4)
press(p)
local t0 = os.clock()
while LP:GetAttribute("Kneeling") == nil and os.clock() - t0 < 1.5 do
task.wait(0.1)
end
if LP:GetAttribute("Kneeling") ~= nil then
return true
end
end
return false
end
local stepTries, stepWait = 0, 0
function Errands.stepsLeft()
local step = LP:GetAttribute("GuideStep")
return (step == "gojo" or step == "shrine") and os.clock() >= stepWait
end
function Errands.firstSteps(flag, key)
if not Errands.stepsLeft() then
return false
end
local step = LP:GetAttribute("GuideStep")
stepTries += 1
if stepTries > 4 then
stepTries, stepWait = 0, os.clock() + 300
return false
end
if step == "gojo" then
say(key, "First steps: talking to Gojo")
local at = Errands.personAt("gojo")
if at and go(flag, at + Vector3.new(0, 1, 3), 4) then
task.wait(0.5)
if Core.invoke("StoryAct", 6, "talk", "gojo") then
Core.fire("Guide", "gojo")
end
end
else
say(key, "First steps: kneeling at a shrine")
local best, bestD
for _, m in ipairs(CollectionService:GetTagged("Shrine")) do
local d = m:IsDescendantOf(workspace) and near(m:GetPivot().Position)
if d and (not bestD or d < bestD) then
best, bestD = m, d
end
end
if best and kneel(best, flag) then
task.wait(1)
Core.fire("Shrine", "leave")
end
end
task.wait(2)
if LP:GetAttribute("GuideStep") ~= step then
stepTries = 0
end
return true
end
local badShrine = {}
table.insert(list, {
name = "shrines", flag = "calShrines", key = "shrines",
ready = function()
if onJob() then
return nil
end
local known, best, bestD, total, have = knownShrines(), nil, nil, 0, 0
for _, m in ipairs(CollectionService:GetTagged("Shrine")) do
if m:IsDescendantOf(workspace) then
total += 1
if known[shrineId(m)] then
have += 1
elseif os.clock() > (badShrine[m] or 0) then
local d = near(m:GetPivot().Position)
if not bestD or d < bestD then
best, bestD = m, d
end
end
end
end
say("shrines", string.format("%d of %d known", have, total))
return best
end,
run = function(m)
say("shrines", "Going to " .. m.Name)
if not kneel(m, "calShrines") then
badShrine[m] = os.clock() + 120
return 1
end
task.wait(1)
Core.fire("Shrine", "leave")
badShrine[m] = os.clock() + 120
return 1.5
end,
})
local function broken()
local ch = LP.Character
for _, limb in ipairs({ "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
if ch and ch:GetAttribute("Broken" .. limb) then
return limb
end
end
end
table.insert(list, {
name = "bath", flag = "calMend", key = "mend",
ready = function()
local limb = broken()
if not limb then
return say("mend", "Nothing broken")
end
return not onJob() and limb or nil
end,
run = function()
local best, bestD
for _, b in ipairs(workspace.Map.Setup.Bathhouses:GetChildren()) do
local d = near(b:GetPivot().Position)
if not bestD or d < bestD then
best, bestD = b, d
end
end
say("mend", "Going to the bathhouse")
if not (best and go("calMend", best:GetPivot().Position + UP, 30)) then
return 2
end
local p, t0 = nil, os.clock()
repeat
p = promptIn(best, "BathPrompt")
task.wait(0.2)
until p or os.clock() - t0 > 8
if not (p and go("calMend", promptPos(p) + Vector3.new(0, 1, 0), 3)) then
return say("mend", "Couldn't reach the bath") or 5
end
task.wait(0.4)
press(p)
Farm.stay(nil)
say("mend", "Soaking until your bones are set")
t0 = os.clock()
while broken() and Core.toggle("calMend") and os.clock() - t0 < 60 do
task.wait(0.5)
end
Core.fire("Bathhouse", "leave")
return 2
end,
})
local Items, Food = Core.mod("Items"), Core.mod("Food")
local function feed(id)
local it = Items and Items.ById[id]
return it and it.Use and tonumber(it.Use.Feed) or 0
end
function Errands.dish(menu, dishes, feedOf, yen)
local best, bestV
for _, id in ipairs(menu) do
local price = dishes[id] and dishes[id].Price
local v = price and price <= yen and feedOf(id) / price or 0
if v > 0 and (not bestV or v > bestV) then
best, bestV = id, v
end
end
return best
end
table.insert(list, 2, {
name = "buying food", flag = "calFood", key = "food",
ready = function()
if not Core.toggle("calEat") then
return say("food", "Turn on Auto Eat")
end
for id in pairs(Core.inventory()) do
if feed(id) > 0 then
return say("food", "Food in your bag")
end
end
if Core.num("Hunger") >= Core.value("calEatBelow", 40) then
return say("food", "No food left, goes shopping when you get hungry")
end
local pins = Core.RS:FindFirstChild("FoodShopPins")
local best, bestD
for key, at in pairs(pins and Food and pins:GetAttributes() or {}) do
local shop = Food.Shops[key]
local dish = typeof(at) == "Vector3" and shop and Errands.dish(shop.Menu, Food.Dishes, feed, Core.num("Yen"))
if dish and (not bestD or near(at) < bestD) then
best, bestD = { key = key, at = at, dish = dish, place = shop.Place or key }, near(at)
end
end
return not onJob() and (best or say("food", "No food, and no shop you can pay")) or nil
end,
run = function(w)
say("food", "Going to the eatery in " .. w.place)
if not go("calFood", w.at + UP, 6) then
return 2
end
local cook, t0 = nil, os.clock()
repeat
for _, m in ipairs(CollectionService:GetTagged("FoodShop_Keeper")) do
if m:GetAttribute("Shop") == w.key and m:IsDescendantOf(workspace) then
cook = m
end
end
task.wait(0.2)
until cook or os.clock() - t0 > 8
local spot = cook and cook:FindFirstChild("FoodTalkAt", true)
spot = spot and spot.WorldPosition or cook and cook:GetPivot().Position
if not (spot and go("calFood", spot + Vector3.new(0, 1, 0), 5)) then
return say("food", "Couldn't reach the cook"), 60
end
task.wait(0.4)
local name = Items.ById[w.dish].Name or w.dish
local n = math.clamp(Core.num("Yen") // Food.Dishes[w.dish].Price, 1, Core.value("calFoodCount", 5))
local r = Core.invoke("FoodShop", 6, "buy", w.key, w.dish, n)
if type(r) == "table" and r.Ok then
say("food", string.format("Bought %d %s", n, name))
return 1
end
return say("food", "The shop refused: " .. tostring(type(r) == "table" and r.Why)), 60
end,
})
local BROKER = Vector3.new(421, 15.5, -2490)
local headsRetry = 0
table.insert(list, {
name = "selling heads", flag = "calHeads", key = "heads",
ready = function()
local n = 0
for id, c in pairs(Core.inventory()) do
if string.find(id, "^severed_head_") then
n += c
end
end
if n < Core.value("calHeadsMin", 1) then
return say("heads", n .. " heads in your bag")
end
return not onJob() and os.clock() > headsRetry and n or nil
end,
run = function(n)
say("heads", "Taking " .. n .. " heads to the Black Market")
if not go("calHeads", BROKER, 3) then
return 2
end
task.wait(0.5)
local r = Core.invoke("BlackMarket", 6, "sellheads")
headsRetry = os.clock() + 60
if type(r) == "table" and r.Ok then
say("heads", string.format("Sold %s heads for %s yen", tostring(r.Sold), tostring(r.Got)))
else
say("heads", "The broker refused: " .. tostring(type(r) == "table" and r.Why))
end
return 1
end,
})
local kage = {}
Errands.kage = kage
do
local ev = Core.remote("Standing")
if ev then
local c = ev.OnClientEvent:Connect(function(kind, t)
if kind == "Talk" and type(t) == "table" then
kage.talk, kage.talkAt = t, os.clock()
kage.line = type(t.Lines) == "table" and tostring(t.Lines[#t.Lines] or "") or kage.line
end
end)
Core.addCleanup(function()
c:Disconnect()
end)
end
end
function Errands.kageAnswer(choices, onOne, stuck)
local words = stuck and { "I can't do it." } or onOne and { "It's done.", "From Kagemura.", "Kagemura wants his money.", "Lean on them", "Groceries." } or { "Got any work?", "Here's what I owe.", "Pay" }
for _, word in ipairs(words) do
for _, c in ipairs(type(choices) == "table" and choices or {}) do
if c.Word == word then
return c.Key
end
end
end
end
function Errands.kageChased(j)
local rows = type(j.Rows) == "table" and j.Rows or {}
for i = 1, j.State == "bring" and #rows - 1 or 0 do
if not rows[i].Done then
return true
end
end
return false
end
local function kageTalk(p)
local t0 = os.clock()
for _ = 1, 3 do
press(p)
local t1 = os.clock()
while (kage.talkAt or 0) < t0 and os.clock() - t1 < 1.5 do
task.wait(0.1)
end
if (kage.talkAt or 0) >= t0 then
break
end
end
if (kage.talkAt or 0) < t0 then
return false
end
for _ = 1, 5 do
local talk, at = kage.talk, kage.talkAt
local key = not talk.Over and Errands.kageAnswer(talk.Choices, json("UnderworldJob") ~= nil, kage.stuck)
if not key then
Core.fire("Standing", "Bye", talk.Id)
break
end
Core.fire("Standing", "Pick", talk.Id, key)
local t1 = os.clock()
while kage.talkAt == at and os.clock() - t1 < 3 do
task.wait(0.1)
end
if kage.talkAt == at then
break
end
end
task.wait(0.6)
return true
end
local function kagePrompt(at)
local best, bestD
for _, p in ipairs(CollectionService:GetTagged("StandingPrompt")) do
local owner = p:GetAttribute("StandingOwner")
local pos = p:IsA("ProximityPrompt") and p.Enabled and (owner == nil or owner == LP.UserId) and promptPos(p)
local d = pos and (pos - at).Magnitude
if d and d < 20 and (not bestD or d < bestD) then
best, bestD = p, d
end
end
return best
end
table.insert(list, 2, {
name = "Kagemura's job", flag = "calKagemura", key = "kagemura",
ready = function()
if onJob() then
return say("kagemura", "Waiting, you are on a phone job")
elseif json("UnderworldJob") == nil then
if kage.had then
kage.had, kage.askAt = nil, os.clock() + 95
end
if os.clock() < (kage.askAt or 0) then
return say("kagemura", "Waiting for Kagemura's next job")
end
kage.freeAt = kage.freeAt or os.clock()
if Defense.inFight() and os.clock() - kage.freeAt < 90 then
return say("kagemura", "Finishing this fight first")
end
else
kage.had, kage.freeAt = true, nil
end
return true
end,
run = function()
local flag, key = "calKagemura", "kagemura"
local j = json("UnderworldJob")
if j and j.State == "over" then
return 1
end
if not j then
say(key, "Asking Kagemura for work")
if not go(flag, BROKER, 3) then
return 1
end
local p = kagePrompt(BROKER)
local talked = p and kageTalk(p)
if json("UnderworldJob") then
return 0.5
end
say(key, talked and "Kagemura: " .. tostring(kage.line) or "Kagemura isn't talking to you")
kage.freeAt = nil
return nil, talked and 90 or 30
end
local at, who = vec(j.Pin), nil
for _, m in ipairs(j.PinKaisen and Farm.entities:GetChildren() or {}) do
if m:GetAttribute("Kaisen") == j.PinKaisen and Farm.root(m) then
who, at = m, Farm.root(m).Position
end
end
if not at then
say(key, tostring(j.Title) .. ": no marker")
return 1
end
local foe, foeD
local chased = Errands.kageChased(j)
for _, m in ipairs((j.State == "kill" or chased) and Farm.entities:GetChildren() or {}) do
local r = Farm.root(m)
local d = r and Farm.grade(m) ~= nil and not Farm.safeAt(r.Position) and (chased and near(r.Position) / 3 or (r.Position - at).Magnitude)
if d and string.find(tostring(m:GetAttribute("Wearing")), "SealedRelic", 1, true) then
d /= 3
end
if d and d < 35 and (not foeD or d < foeD) then
foe, foeD = m, d
end
end
if (j.State == "kill" or chased) and kage.foe and kage.foe.Parent and kage.id == j.Id then
foe = kage.foe
end
kage.stuck = false
if j.State ~= "bring" then
kage.spot, kage.chasedAt = at, nil
elseif chased and not foe then
kage.chasedAt = kage.chasedAt or os.clock()
if os.clock() - kage.chasedAt < 90 then
say(key, tostring(j.Title) .. ": waiting for what comes for it")
go(flag, (kage.spot or Vector3.new(497, 32, -2098)) + UP, 4)
return 1
end
kage.stuck = true
end
if (j.Kind == "hit" or j.Kind == "ledger") and (j.State == "find" or j.State == "kill") then
foe = who
end
kage.foe, kage.id = foe, j.Id
if foe then
say(key, tostring(j.Title) .. ": fighting " .. Farm.nameOf(foe))
fight(function(m)
return m == foe
end, true)
return 0.5
end
say(key, tostring(j.Title) .. ": " .. tostring(j.PinSub ~= "" and j.PinSub or j.PinName) .. ", " .. tostring(j.PinName))
if not go(flag, at + UP, 4) then
return 1
end
local p = kagePrompt(who and Farm.root(who) and Farm.root(who).Position or at)
if p and p.ActionText == "Take" then
press(p)
elseif p then
kageTalk(p)
end
return 1
end,
})
local BOARD = Vector3.new(134.5, 3.5, 1180.5)
local fineRetry = 0
table.insert(list, {
name = "paying a fine", flag = "calFine", key = "fine",
ready = function()
local price = Core.num("Bounty")
if price <= 0 then
return say("fine", "No bounty on you")
end
local need = math.max(price, 300)
if Core.num("Yen") < need then
return say("fine", string.format("Bounty %d, not enough yen to pay it", price))
end
return not onJob() and os.clock() > fineRetry and need or nil
end,
run = function()
say("fine", "Going to the noticeboard")
if go("calFine", BOARD, 3) then
task.wait(0.5)
local r = Core.invoke("BountyTake", 6, "fine", "me")
say("fine", type(r) == "table" and (r.ok and "Bounty paid" or ("Refused: " .. tostring(r.why))) or "No answer from the board")
end
fineRetry = os.clock() + 60
return 1
end,
})
Errands.GATHER = { "Pick herbs", "Pick mushrooms", "Cut bamboo", "Break stone", "Mine ore", "Break off ice", "Knock down trees" }
local gatherTried, areaIdx = {}, 0
local FOUND = {
["Pick herbs"] = { Vector3.new(-1149, 27, -74), Vector3.new(-1461, 26, -564), Vector3.new(-1792, 25, -83) },
["Pick mushrooms"] = { Vector3.new(-1128, 26, -88), Vector3.new(-1485, 25, -567), Vector3.new(-1799, 25, -60) },
["Cut bamboo"] = { Vector3.new(-1433, 30, -651), Vector3.new(-1713, 26, -63), Vector3.new(190, 26, -647) },
["Break stone"] = { Vector3.new(-1797, 24, -133), Vector3.new(728, 31, -2251), Vector3.new(1166, 29, -2045) },
["Break off ice"] = { Vector3.new(724, 26, -2303), Vector3.new(629, 35, -2347), Vector3.new(402, 36, -2627) },
["Mine ore"] = { Vector3.new(800, 27, -2307), Vector3.new(857, 33, -2248), Vector3.new(843, 26, -2439) },
}
local function knockTree(flag)
local map = workspace:FindFirstChild("Map")
local trees = map and map:FindFirstChild("Nature") and map.Nature:FindFirstChild("Trees")
local best, bestD
for _, m in ipairs(trees and trees:GetChildren() or {}) do
if m:IsA("Model") and not m:GetAttribute("TreeFelled") and os.clock() > (gatherTried[m] or 0) then
local d = near(m:GetPivot().Position)
if not bestD or d < bestD then
best, bestD = m, d
end
end
end
if not best then
return nil
end
local at = best:GetPivot().Position
local skip = RaycastParams.new()
skip.FilterDescendantsInstances = { best, workspace.World.Entities }
local ground = workspace:Raycast(at + Vector3.new(4, 15, 0), Vector3.new(0, -60, 0), skip)
at = Vector3.new(at.X, (ground and ground.Position.Y or at.Y) + 3, at.Z)
if go(flag, at + Vector3.new(3.5, 0, 0), 2) then
local hrp = Farm.me()
hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(at.X, hrp.Position.Y, at.Z))
Farm.draw()
task.wait(0.4)
if Farm.anySkill(at) then
gatherTried[best] = os.clock() + 20
task.wait(1.5)
elseif Farm.input and Core.num("CursedEnergy") < Core.num("MaxCursedEnergy") * 0.5 then
Farm.input:Fire("Charge", true, {})
task.wait(3)
Farm.input:Fire("Charge", false, {})
end
end
return 0.5
end
function gatherOne(flag, kinds)
local want, best, bestD = {}, nil, nil
for _, k in ipairs(kinds) do
want[k] = true
end
for _, p in ipairs(Core.prompts()) do
if p.Name == "Gather" and p.Enabled and want[p.ActionText] and os.clock() > (gatherTried[p] or 0) then
local at = promptPos(p)
local d = at and near(at)
if d and (not bestD or d < bestD) then
best, bestD = p, d
end
end
end
if not best and want["Knock down trees"] then
local w = knockTree(flag)
if w then
return w
end
end
if not best then
local areas = {}
for _, k in ipairs(kinds) do
table.move(FOUND[k] or {}, 1, #(FOUND[k] or {}), #areas + 1, areas)
end
for _, label in ipairs(Core.value("calFarmRoam", {})) do
table.insert(areas, Farm.areaAt(label))
end
if #areas == 0 then
return nil
end
areaIdx = areaIdx % #areas + 1
local at = areas[areaIdx]
if at then
go(flag, at, 5)
end
return 2
end
gatherTried[best] = os.clock() + 60
if go(flag, promptPos(best) + Vector3.new(0, 1.5, 0), 2) then
task.wait(0.35)
press(best)
end
return 0.3
end
table.insert(list, {
name = "gathering", flag = "calGather", key = "gather",
ready = function()
local kinds = Core.value("calGatherList", {})
if type(kinds) ~= "table" or #kinds == 0 then
return say("gather", "Pick what to gather")
end
return not onJob() and kinds or nil
end,
run = function(kinds)
say("gather", "Gathering")
local w = gatherOne("calGather", kinds)
if not w then
say("gather", "None found")
end
return w, 3
end,
})
local CHESTS = {
Vector3.new(-1426, 64, 822), Vector3.new(303, 7, 1196), Vector3.new(806, 41, -1931), Vector3.new(1516, 56, -2503), Vector3.new(-3008, 33, 187),
}
local NEVER = { uniform_jacket = true, uniform_slacks = true, inventory_curse = true }
function Errands.toBank(inv, kindOf, kinds)
local out, total = {}, 0
for id, n in pairs(inv) do
if not NEVER[id] and string.sub(id, 1, 12) ~= "severed_head" and table.find(kinds, kindOf(id)) then
table.insert(out, { id, n })
total += n
end
end
return out, total
end
table.insert(list, {
name = "bank", flag = "calBank", key = "bank",
ready = function()
local put, total = Errands.toBank(Core.inventory(), Farm.itemKind, Core.value("calBankKinds", {}))
local at = Core.value("calBankAt", 100)
if total < at then
return say("bank", string.format("%d of %d pieces in your bag", total, at))
end
return not onJob() and put or nil
end,
run = function(put)
say("bank", "Going to a storage chest")
local best
for _, at in ipairs(CHESTS) do
if not best or near(at) < near(best) then
best = at
end
end
if not go("calBank", best + UP, 5) then
return nil, 10
end
local chest, t0 = nil, os.clock()
repeat
task.wait(0.3)
for _, p in ipairs(Core.prompts()) do
local at = p.Name == "BankPrompt" and promptPos(p)
if at and near(at) < 80 then
chest = at
break
end
end
until chest or os.clock() - t0 > 6
if not chest or not go("calBank", chest + UP, 3) then
say("bank", "No storage chest found here")
return nil, 120
end
task.wait(0.5)
local done, why = 0, nil
for _, it in ipairs(put) do
local r = Core.invoke("Bank", 5, "put", it[1], it[2])
if type(r) == "table" and r.Ok then
done += it[2]
else
why = type(r) == "table" and tostring(r.Why) or "no answer"
if why == "full" then
break
end
end
task.wait(0.25)
end
say("bank", string.format("Put %d pieces away%s", done, why and " (" .. why .. ")" or ""))
return nil, done > 0 and 5 or 300
end,
})
local errandOnce
function Errands.once(name, fn)
errandOnce = { name = name, fn = fn }
end
function Errands.teleport(name, pos)
Errands.once("going to " .. name, function()
Farm.goTo(pos, 4)
end)
end
function Errands.travel(id)
Errands.once("shrine travel", function()
local known, best, bestD = knownShrines(), nil, nil
for _, m in ipairs(CollectionService:GetTagged("Shrine")) do
local d = known[shrineId(m)] and shrineId(m) ~= id and near(m:GetPivot().Position)
if d and (not bestD or d < bestD) then
best, bestD = m, d
end
end
local p = best and promptIn(best, "ShrinePrompt")
if not (p and Farm.goTo(promptPos(p), 3)) then
return Core.notify("Shrine travel", "Couldn't reach a shrine you know.", "Warning")
end
task.wait(0.4)
press(p)
task.wait(1.2)
Farm.stay(nil)
Core.fire("Shrine", "travel", id)
task.wait(3)
end)
end
Errands.list, Errands.go, Errands.fight, Errands.press, Errands.near = list, go, fight, press, near
Errands.firstFoe, Errands.promptIn, Errands.promptPos, Errands.onJob = firstFoe, promptIn, promptPos, onJob
function Errands.stop()
errandOnce = nil
for _, e in ipairs(list) do
Core.setFlag(e.flag, false)
end
Farm.only = nil
Farm.stay(nil)
end
function Errands.init()
task.spawn(function()
local restUntil = {}
while not G.unloaded do
local wait
local hrp = Farm.me()
local down = hrp and hrp.Parent:GetAttribute("KnockedDown")
if hrp and Farm.retreating() then
Farm.stay(nil)
wait = 0.3
elseif hrp and not down then
if errandOnce then
local e = errandOnce
errandOnce, G.errand, Farm.only = nil, e.name, nil
local ok, err = pcall(e.fn)
if not ok then
warn("[Calamity] " .. e.name .. ": " .. tostring(err))
end
end
for _, e in ipairs(list) do
if not Core.toggle(e.flag) then
G.status[e.key] = "Off"
elseif LP:GetAttribute("InRaid") ~= nil and e.flag ~= "calRaid" then
G.status[e.key] = "Waiting, you are in a raid"
elseif not wait and os.clock() >= (restUntil[e] or 0) then
local ok, work = pcall(e.ready)
if ok and work then
local before = G.errand
G.errand = e.name
local rest
ok, work, rest = pcall(e.run, work)
if ok and work then
wait = work
else
G.errand = before ~= e.name and before or nil
restUntil[e] = os.clock() + (tonumber(rest) or 1)
end
end
if not ok then
warn("[Calamity] " .. e.name .. ": " .. tostring(work))
restUntil[e] = os.clock() + 5
end
end
end
end
if not wait then
Farm.only = nil
Farm.stay(nil)
G.errand = nil
end
task.wait(wait or 0.4)
end
Farm.stay(nil)
end)
end
end
World = {}
do
local G, LP = Core.G, Core.LP
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local function health(m)
local h = m:FindFirstChildOfClass("Humanoid")
return h and string.format("%d / %d", h.Health, h.MaxHealth) or ""
end
local function entities(test, text)
return function()
local out = {}
for _, m in ipairs(Farm.entities and Farm.entities:GetChildren() or {}) do
local r = m ~= LP.Character and m:FindFirstChild("HumanoidRootPart")
if r and not m:GetAttribute("Dead") and not m:GetAttribute("Slain") and test(m) then
table.insert(out, { m, r, text(m) })
end
end
return out
end
end
local function isPlayer(m)
return Core.Players:GetPlayerFromCharacter(m) ~= nil
end
local function isBig(m)
return m:GetAttribute("Boss") ~= nil or m:GetAttribute("ChallengeBoss") ~= nil or m:GetAttribute("Mammoth") ~= nil
end
local function graded(m)
return (m:GetAttribute("CurseName") or Farm.nameOf(m)) .. " · g" .. tostring(Farm.grade(m)) .. "\n" .. health(m)
end
local function promptKind(test, text)
return function()
local out = {}
for _, p in ipairs(World.prompts) do
if p.Parent and p.Enabled and test(p) then
table.insert(out, { p, p.Parent, text(p) })
end
end
return out
end
end
World.ESP = {
{ flag = "calEspPlayers", name = "Players", color = Color3.fromRGB(80, 170, 255), list = entities(isPlayer, function(m)
local p = Core.Players:GetPlayerFromCharacter(m)
return p.DisplayName .. " · lv " .. tostring(p:GetAttribute("Level") or "?") .. "\n" .. health(m)
end) },
{ flag = "calEspCurses", name = "Curses", color = Color3.fromRGB(200, 90, 255), list = entities(function(m)
return m:GetAttribute("CurseGrade") ~= nil and not isBig(m)
end, graded) },
{ flag = "calEspUsers", name = "Curse Users", color = Color3.fromRGB(255, 130, 60), list = entities(function(m)
return m:GetAttribute("CurseUserGrade") ~= nil and not isBig(m)
end, graded) },
{ flag = "calEspBosses", name = "Bosses & Mammoths", color = Color3.fromRGB(255, 70, 70), list = entities(isBig, function(m)
return Farm.nameOf(m) .. "\n" .. health(m)
end) },
{ flag = "calEspNpcs", name = "Sorcerer NPCs", color = Color3.fromRGB(150, 220, 160), list = entities(function(m)
return m:GetAttribute("KaisenName") ~= nil and not isBig(m) and not m:GetAttribute("CurseUserGrade")
end, function(m)
return m:GetAttribute("KaisenName") .. "\n" .. tostring(m:GetAttribute("KaisenTitle") or "")
end) },
{ flag = "calEspShrines", name = "Shrines", color = Color3.fromRGB(255, 220, 120), list = function()
local out = {}
for _, m in ipairs(CollectionService:GetTagged("Shrine")) do
local part = m:FindFirstChildWhichIsA("BasePart", true)
if part and m:IsDescendantOf(workspace) then
table.insert(out, { m, part, "Shrine · " .. m.Name })
end
end
return out
end },
{ flag = "calEspPeople", name = "Quest People", color = Color3.fromRGB(255, 245, 150), list = function()
local out = {}
for _, m in ipairs(workspace:FindFirstChild("StoryPeople") and workspace.StoryPeople:GetChildren() or {}) do
local part = m:FindFirstChildWhichIsA("BasePart", true)
if part then
table.insert(out, { m, part, m.Name })
end
end
return out
end },
{ flag = "calEspLoot", name = "Loot", color = Color3.fromRGB(120, 255, 180), list = promptKind(function(p)
return p.Name == "Loot" or p.Name == "SeveredHeadPrompt" or p.Name == "SeveredHead"
end, function(p)
return p.Name == "Loot" and "Loot" or "Head"
end) },
{ flag = "calEspGather", name = "Gather Spots", color = Color3.fromRGB(140, 230, 90), list = promptKind(function(p)
return p.Name == "Gather"
end, function(p)
return p.ActionText
end) },
}
local gui, tags = nil, {}
local function dropTag(key)
local t = tags[key]
tags[key] = nil
t.board:Destroy()
if t.light then
t.light:Destroy()
end
end
local function clearEsp()
for key in pairs(tags) do
dropTag(key)
end
end
World.prompts = {}
local scanAt = 0
local function espStep()
local hrp = Farm.me()
if not (gui and gui.Parent) then
gui = Instance.new("Folder")
gui.Name = "Labels"
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end
if (Core.toggle("calEspLoot") or Core.toggle("calEspGather")) and os.clock() > scanAt then
scanAt = os.clock() + 5
local found = {}
for _, d in ipairs(Core.prompts()) do
if d:GetAttribute("LootPrompt") then
table.insert(found, d)
end
end
World.prompts = found
end
local range, outline = Core.value("calEspRange", 1000), Core.toggle("calEspOutline")
local seen = {}
for _, kind in ipairs(World.ESP) do
if Core.toggle(kind.flag) then
for _, e in ipairs(kind.list()) do
local key, part, text = e[1], e[2], e[3]
local at = part:IsA("Attachment") and part.WorldPosition or part:IsA("BasePart") and part.Position
local d = at and hrp and (at - hrp.Position).Magnitude
if d and d <= range then
seen[key] = true
local t = tags[key]
if not t then
local board = Instance.new("BillboardGui")
board.AlwaysOnTop = true
board.Size = UDim2.fromOffset(220, 48)
board.StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
board.Adornee = part
local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.Size = UDim2.fromScale(1, 1)
label.Font = Enum.Font.GothamBold
label.TextSize = 12
label.TextStrokeTransparency = 0.4
label.TextYAlignment = Enum.TextYAlignment.Bottom
label.Parent = board
board.Parent = gui
t = { board = board, label = label }
tags[key] = t
end
t.label.TextColor3 = kind.color
t.label.Text = string.format("%s  [%d]", text, d)
local body = outline and key:IsA("Model")
if body and not t.light then
t.light = Instance.new("Highlight")
t.light.FillTransparency = 0.8
t.light.OutlineColor, t.light.FillColor = kind.color, kind.color
t.light.Adornee = key
t.light.Parent = gui
elseif t.light and not body then
t.light:Destroy()
t.light = nil
end
end
end
end
end
for key in pairs(tags) do
if not seen[key] then
dropTag(key)
end
end
end
Core.addCleanup(function()
clearEsp()
if gui then
gui:Destroy()
end
end)
World.PLACES = {
["Towns & shops"] = {
["Jujutsu Tech"] = Vector3.new(-1147, 64, 673), ["Kagenuma square"] = Vector3.new(112, 4, 1228),
["Shimonuma market"] = Vector3.new(863, 28, -1874), ["Fuyumine market"] = Vector3.new(1445, 49, -2386),
["Kuchiba"] = Vector3.new(-3050, 30, 120), ["Black Market"] = Vector3.new(421, 15.5, -2490),
["Black Market smith"] = Vector3.new(352, 16, -2433), ["Kagenuma weapons"] = Vector3.new(303, 7, 1196),
["Kagenuma tailor"] = Vector3.new(259, 6, 1190), ["Kagenuma teahouse"] = Vector3.new(31, 6, 1252),
["Kagenuma noticeboard"] = Vector3.new(134.5, 3.5, 1180.5), ["Kagenuma bathhouse"] = Vector3.new(55, 6, 750),
["Shimonuma smithy"] = Vector3.new(806, 41, -1931), ["Shimonuma food"] = Vector3.new(904, 30, -1953),
["Fuyumine weapons"] = Vector3.new(1516, 56, -2503), ["Kuchiba weapons"] = Vector3.new(-3008, 33, 187),
["The Old Mine"] = Vector3.new(705, 27, -2215), ["The Fight Club"] = Vector3.new(829, 10, 1192),
},
["Bosses & mammoths"] = {
["Choso (gate)"] = Vector3.new(281.8, -122.8, 2784), ["Jogo (gate)"] = Vector3.new(850, 28.2, -2402),
["Hanami (gate)"] = Vector3.new(-2855, 27, 526), ["Naoya"] = Vector3.new(942, 102, -665),
["Toji"] = Vector3.new(-626, 7, -146), ["Yuta"] = Vector3.new(152, 8, 2342),
["Mei Mei"] = Vector3.new(1236, 42, -2886), ["Maki"] = Vector3.new(-1560, 30, -206),
["Higuruma"] = Vector3.new(-3105.5, 35, -306), ["Megumi"] = Vector3.new(1198, 49, -2523.6),
["Gojo"] = Vector3.new(-1182.8, 64, 648), ["Sukuna (gate)"] = Vector3.new(1893.9, -64, -3047.4),
["Giant Centipede (school)"] = Vector3.new(1019, 55, -129), ["Spider Mother (hospital)"] = Vector3.new(-341, 73, 282),
["Ice Serpent (frozen lake)"] = Vector3.new(300, 37, -2905), ["Reaper Mantis (Cedar Deep)"] = Vector3.new(-1440, 28, -275),
},
}
function World.names(group)
local out = {}
for name in pairs(World.PLACES[group]) do
table.insert(out, name)
end
table.sort(out)
return out
end
World.BOSSES = { naoya = "Naoya", toji = "Toji", yuta = "Yuta", meimei = "Mei Mei", maki = "Maki", choso = "Choso", jogo = "Jogo", hanami = "Hanami",
higuruma = "Higuruma", megumi = "Megumi", gojo = "Gojo", sukuna = "Sukuna" }
local GATES = { choso = "Grotto", jogo = "JogoRoom", hanami = "HanamiRoom", sukuna = "SukunaRoom" }
function World.namesBoss(text, key)
return type(text) == "string" and string.find((string.gsub(string.lower(text), "%A", "")), key, 1, true) ~= nil
end
local function fighting(key)
return World.namesBoss(LP:GetAttribute("InBossFight"), key)
end
local function gateOf(key)
local setup = GATES[key] and workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Setup")
local room = setup and setup:FindFirstChild(GATES[key])
return room and room:FindFirstChild("MistGate")
end
function G.room()
for key in pairs(GATES) do
local gate = fighting(key) and gateOf(key)
if gate then
return gate:GetAttributes()
end
end
return nil
end
function World.inRoom(pos, g)
local x, z = pos.X - g.Center.X, pos.Z - g.Center.Z
local deep, side = x * g.Out.X + z * g.Out.Z, math.abs(x * g.Out.Z - z * g.Out.X)
return deep > 0 and deep <= g.RoomDepth and side <= g.RoomHalf and pos.Y >= g.RoomYMin and pos.Y <= g.RoomYMax
end
function World.backIn(key)
local at = tonumber(Core.RS:GetAttribute("BossBack_" .. key))
if not at then
local gate = gateOf(key)
at = gate and tonumber(gate:GetAttribute("BackAt"))
end
return at and math.max(0, at - workspace:GetServerTimeNow()) or 0
end
World.paidIn = LPH_NO_VIRTUALIZE(function(key)
for name, at in pairs(LP:GetAttributes()) do
if string.sub(name, 1, 9) == "BossPaid_" and World.namesBoss(string.sub(name, 10), key) and tonumber(at) then
return at - workspace:GetServerTimeNow()
end
end
return 0
end)
local function short(s)
return s >= 60 and string.format("%dm %02ds", s // 60, s % 60) or string.format("%ds", s)
end
function World.bossText()
local up, back = {}, {}
for key, name in pairs(World.BOSSES) do
local left = World.backIn(key)
local paid = World.paidIn(key)
local label = name .. (paid > 0 and " (reward in " .. short(paid) .. ")" or "")
if left <= 0 then
table.insert(up, label)
else
table.insert(back, label .. " " .. short(left))
end
end
table.sort(up)
table.sort(back)
return #up > 0 and table.concat(up, ", ") or "-", #back > 0 and table.concat(back, ", ") or "-"
end
local LEVEL = { choso = 40, naoya = 42, jogo = 50, hanami = 45, toji = 50, yuta = 55, meimei = 50, maki = 50, higuruma = 50, megumi = 50, gojo = 60, sukuna = 60 }
local PLACE = { choso = "Choso (gate)", jogo = "Jogo (gate)", hanami = "Hanami (gate)", naoya = "Naoya", toji = "Toji", yuta = "Yuta", meimei = "Mei Mei", maki = "Maki",
higuruma = "Higuruma", megumi = "Megumi", gojo = "Gojo", sukuna = "Sukuna (gate)" }
local restBoss, foughtAt = {}, {}
local function isBoss(key)
return function(m)
local id = m:GetAttribute("BossId") or m:GetAttribute("ChallengeBoss") or m:GetAttribute("Boss")
id = type(id) == "string" and string.lower(id)
return id == key or World.namesBoss(id, key) or key == "megumi" and fighting(key) and (m:GetAttribute("Mahoraga") ~= nil or id == "mahoraga")
end
end
local function gojoOffers()
for _ = 1, 3 do
task.wait(0.5)
local talk = Core.invoke("StoryAct", 6, "talk", "gojo")
local nodes = type(talk) == "table" and type(talk.extra) == "table" and talk.extra.nodes
if type(nodes) == "table" and type(nodes.duelGo) == "table" and nodes.duelGo.Then == "task:duel" then
return true
end
end
return false
end
local turn = #Errands.list + 1
for i, e in ipairs(Errands.list) do
if e.flag == "calQuest" then
turn = i
break
end
end
table.insert(Errands.list, turn, {
name = "boss trip", flag = "calBossTrip", key = "boss",
ready = function()
if Errands.onJob() then
return nil
end
local why, soonest = "Pick at least one boss", nil
for key, name in pairs(World.BOSSES) do
if fighting(key) or table.find(Core.value("calBossPick", {}), name) and os.clock() - (foughtAt[key] or -99) < 12 then
return key
end
end
for key, name in pairs(World.BOSSES) do
if table.find(Core.value("calBossPick", {}), name) then
local paid = World.paidIn(key)
if os.clock() - (G.fled or -999) < 600 then
why = "Had to flee, next try in " .. math.ceil((600 - os.clock() + G.fled) / 60) .. " min"
elseif Core.num("Level") < LEVEL[key] and not Core.toggle("calBossAnyLevel")
then
why = string.format("%s wants level %d, you are %d", name, LEVEL[key], Core.num("Level"))
elseif World.backIn(key) <= 0 and paid <= 0 and os.clock() > (restBoss[key] or 0) then
return key
else
why = "Waiting for a boss to come back"
soonest = math.min(soonest or math.huge, math.max(World.backIn(key), paid, (restBoss[key] or 0) - os.clock()))
end
end
end
G.status.boss = why
end,
run = function(key)
local name, mine = World.BOSSES[key], isBoss(key)
local foe = Errands.firstFoe(mine)
local gate = gateOf(key)
local g = gate and gate:GetAttributes()
local function outside()
local hrp = Farm.me()
return g ~= nil and hrp ~= nil and not World.inRoom(hrp.Position, g)
end
if g and g.Sealed == true and outside() and not fighting(key) then
G.status.boss = "Someone is fighting " .. name .. " right now"
restBoss[key] = os.clock() + 20
return nil
end
if foe and not foe:GetAttribute("BossHeld") and not outside() then
foughtAt[key] = os.clock()
G.status.boss = "Fighting " .. name
Errands.fight(mine, true)
return 0.5
end
if os.clock() - (foughtAt[key] or -99) < 12 then
G.status.boss = name .. " is down, looting"
Errands.fight(mine, true)
return 0.5
end
if not table.find(Core.value("calBossPick", {}), name) then
return 1
end
G.status.boss = "Going to " .. name
local at = g and g.Center - g.Out * 6 + Vector3.new(0, 3, 0)
or foe and Farm.root(foe).Position + Vector3.new(0, 1, 4) or World.PLACES["Bosses & mammoths"][PLACE[key]]
if not Errands.go("calBossTrip", at, 4) then
return 1
end
local prompt, t0 = nil, os.clock()
local ask = key == "gojo" and gojoOffers()
if key == "gojo" and not ask then
restBoss[key] = os.clock() + 300
G.status.boss = "Gojo doesn't want to fight right now, asking again in 5 minutes"
return 1
end
repeat
task.wait(0.3)
foe = Errands.firstFoe(mine)
if ask then
break
elseif gate then
prompt = Errands.promptIn(gate, "MistGatePrompt")
else
prompt = foe and foe:FindFirstChild("Challenge", true)
end
until prompt or os.clock() - t0 > 8
for _ = 1, (ask or prompt and prompt:IsA("ProximityPrompt")) and 3 or 0 do
Errands.go("calBossTrip", (g or ask) and at or Errands.promptPos(prompt) + Vector3.new(0, 1, 0), g and 1 or 5)
task.wait(0.4)
Farm.stay(nil)
if ask then
Core.invoke("StoryAct", 6, "task", "gojo|duel")
else
Errands.press(prompt)
end
t0 = os.clock()
repeat
task.wait(0.3)
foe = Errands.firstFoe(mine)
if foe and not foe:GetAttribute("BossHeld") and not outside() and LP:GetAttribute("InCutscene") ~= true then
return 0.1
end
until os.clock() - t0 > 25 or not Core.toggle("calBossTrip")
or gate and os.clock() - t0 > 6 and outside() and not LP:GetAttribute("InBossFight") and not LP:GetAttribute("InCutscene")
if not gate or not outside() or LP:GetAttribute("InBossFight") or not Core.toggle("calBossTrip") then
break
end
end
if gate and not outside() and not foe then
restBoss[key] = os.clock() + 15
G.status.boss = name .. " isn't back in the room yet, trying again in a moment"
return 1
end
restBoss[key] = os.clock() + 300
G.status.boss = "Couldn't start " .. name .. ", trying again in 5 minutes"
return 1
end,
})
local CARRY = Core.FOLDER .. "/carry.json"
local queued = false
local function queueReload(force)
if not force then
return false
end
pcall(function()
local flags = {}
for flag in pairs(Core.H) do
local v = Core.value(flag)
if type(v) == "boolean" or type(v) == "number" or type(v) == "string" or type(v) == "table" then
flags[flag] = v
end
end
if not isfolder(Core.FOLDER) then
makefolder(Core.FOLDER)
end
writefile(CARRY, HttpService:JSONEncode({ t = os.time(), flags = flags }))
end)
local run = queue_on_teleport and Start.source()
if run and not queued then
queued = true
queue_on_teleport(run)
end
return run ~= nil
end
function World.restore()
local ok, data = pcall(function()
local d = isfile(CARRY) and HttpService:JSONDecode(readfile(CARRY))
if d then
delfile(CARRY)
end
return d
end)
if ok and type(data) == "table" and type(data.flags) == "table" and os.time() - (tonumber(data.t) or 0) < 300 then
for flag, v in pairs(data.flags) do
Core.setFlag(flag, v)
end
Core.notify("Welcome back", "Your options are on again.")
end
end
local RAIDS = {
["Ton Room"] = { id = "ton", at = Vector3.new(850, 97, -676), story = true },
["Disciplinary Pit"] = { id = "pit", at = Vector3.new(1540, 85, -600) },
["Cursed Warehouse"] = { id = "vault", at = Vector3.new(-1719, 74, 607) },
["Finger Bearer Raid"] = { id = "finger", at = Vector3.new(1204, 46, -2370), story = true },
["Star Religious Group"] = { id = "star", at = Vector3.new(280, -5, -744) },
}
local ENDLESS = { pit = true, star = true }
World.RAID_GRADES = { "Recommended", "Grade 4", "Grade 3", "Grade 2", "Semi-Grade 1", "Grade 1", "Special Grade" }
local raid = {}
function World.lobbyStep(d, story, want)
if d.State ~= "open" then
return nil, "Starting soon"
elseif d.Lead ~= true then
return nil, "Waiting for your party leader"
elseif d.Blocked then
return nil, tostring(d.Blocked)
end
local grade = want or tonumber(d.Recommended)
if not story and grade and d.Grade ~= grade then
return "grade", grade
end
return "start"
end
function World.raidStep(state, wave, o)
if state == "won" or state == "lost" or state == "closing" then
return "leave"
elseif o.down then
return o.crew <= 1 and "leave" or "wait"
elseif state == "wave" or state == "boss" then
return "fight"
elseif state == "rest" then
return o.last > 0 and wave >= o.last and "leave" or o.skip and "skip" or "wait"
end
return "wait"
end
local function raidFoe(m)
return m:GetAttribute("RaidFoe") ~= nil
end
table.insert(Errands.list, 1, {
name = "raid", flag = "calRaid", key = "raid",
ready = function()
local pick = RAIDS[Core.value("calRaidPick")]
return (LP:GetAttribute("InRaid") ~= nil or not Errands.onJob()) and os.clock() > (raid.restUntil or 0) and pick or nil
end,
run = function(def)
local live = Core.RS:FindFirstChild("RaidLive")
if LP:GetAttribute("InRaid") ~= nil then
local wave = live and tonumber(live:GetAttribute("Wave")) or 1
local state = live and live:GetAttribute("State")
local act = World.raidStep(state, wave, {
down = LP:GetAttribute("RaidDown") ~= nil and LP:GetAttribute("RaidDown") ~= false,
crew = live and tonumber(live:GetAttribute("Crew")) or 1,
last = ENDLESS[LP:GetAttribute("InRaid")] and Core.value("calRaidLast", 10) or 0,
skip = Core.toggle("calRaidSkip"),
})
if act == "fight" then
G.status.raid = string.format("Wave %d, %s left", wave, tostring(live:GetAttribute("Left") or "?"))
Errands.fight(raidFoe, true)
return 0.5
end
Farm.only = nil
if act == "leave" then
G.status.raid = "Leaving with the rewards"
raid.overAt = raid.overAt or os.clock()
if os.clock() - raid.overAt > 4 then
raid.overAt = os.clock()
queueReload(true)
Core.fire("Raids", "Leave")
end
return 1
elseif act == "skip" and raid.voted ~= wave then
task.wait(1.5)
raid.voted = wave
Core.fire("Raids", "Skip")
end
G.status.raid = string.format("Wave %d, %s", wave, act == "wait" and LP:GetAttribute("RaidDown") and "down, waiting for your party" or "waiting for the next one")
return 0.5
end
raid.overAt, raid.voted = nil, nil
if raid.goingAt and os.clock() - raid.goingAt < 40 then
G.status.raid = "On the way into the raid"
return 1
end
local lobby = raid.lobby
if lobby and lobby.Raid == def.id then
local want = table.find(World.RAID_GRADES, Core.value("calRaidGrade", "Recommended"))
local act, value = World.lobbyStep(lobby, def.story, want and want > 1 and want - 1 or nil)
if act == "grade" then
G.status.raid = "Setting the difficulty"
Core.fire("Raids", "Grade", value)
return 1
elseif act == "start" then
G.status.raid = queueReload(true) and "Starting the raid" or "Starting the raid. This copy can't restart itself there, use your executor's auto-execute"
Core.fire("Raids", "Start")
return 2
end
G.status.raid = value
return 1
end
G.status.raid = "Going to the entrance"
if Errands.go("calRaid", def.at, 3) then
local t0 = os.clock()
while not raid.lobby and os.clock() - t0 < 5 do
task.wait(0.1)
end
if not raid.lobby then
G.status.raid = "The entrance didn't open, trying again in a minute"
raid.restUntil = os.clock() + 60
end
end
return 0.5
end,
})
World.servers = {}
local serverOf = {}
local function serverLabel(s)
return string.format("%s · %d/%d · %s · %s", tostring(s.City), s.Players or 0, s.Max or 0, tostring(s.Mode), tostring(s.Code))
end
function World.refreshServers()
G.status.servers = "Asking for the list"
Core.fire("Servers", "list")
end
local hop
local HOP_WORDS = Core.mod("Servers")
HOP_WORDS = HOP_WORDS and HOP_WORDS.Words or {}
local function hopTo(job, force)
hop = { job = job, tries = 0 }
queueReload(force)
G.status.servers = "Joining"
Core.fire("Servers", "join", job)
end
World.hopTo = hopTo
function World.hopping()
return hop ~= nil
end
local function onHop(e)
local kind, why = e.Kind, tostring(e.Why)
if kind == "leaving" then
G.status.servers = "Leaving in a few seconds"
elseif kind == "refused" or kind == "cancelled" or kind == "failed" then
local mine = hop
local again = mine and mine.tries < 6 and (why == "calm" or why == "busy" or why == "failed" or why == "cancel")
G.status.servers = tostring(HOP_WORDS[why] or why) .. (again and " Trying again." or "")
if again then
mine.tries += 1
task.delay(5, function()
if hop == mine and not G.unloaded then
Core.fire("Servers", "join", mine.job)
end
end)
else
hop = nil
end
end
end
function World.join(label)
local s = serverOf[label]
if not s then
return Core.notify("Servers", "Refresh the list and pick a server first.")
end
hopTo(s.Job)
end
function World.joinEmptiest()
local best
for _, s in ipairs(World.servers) do
if not s.Here and not s.Private and s.Mode == workspace:GetAttribute("ServerMode") and (not best or s.Players < best.Players) then
best = s
end
end
if not best then
return Core.notify("Servers", "Refresh the list first.")
end
hopTo(best.Job)
end
local Lighting = game:GetService("Lighting")
local shadows
function World.lowGraphics(on)
if on and shadows == nil then
shadows = Lighting.GlobalShadows
Lighting.GlobalShadows = false
elseif not on and shadows ~= nil then
Lighting.GlobalShadows = shadows
shadows = nil
end
pcall(function()
settings().Rendering.QualityLevel = on and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
end)
end
function World.noRender(on)
Core.RunService:Set3dRenderingEnabled(not on)
end
Core.addCleanup(function()
if shadows ~= nil then
World.lowGraphics(false)
end
World.noRender(false)
end)
function World.stopAll()
for _, k in ipairs(World.ESP) do
Core.setFlag(k.flag, false)
end
Core.setFlag("calPartyAccept", false)
Core.setFlag("calBossRoom", false)
Core.setFlag("calNamedCurse", false)
end
local function on(signal, fn)
local c = signal:Connect(fn)
Core.addCleanup(function()
c:Disconnect()
end)
end
local function onRemote(name, fn)
local r = Core.remote(name)
if r then
on(r.OnClientEvent, fn)
end
end
function World.init()
onRemote("Servers", function(kind, data)
if kind == "list" and type(data) == "table" and type(data.Servers) == "table" then
World.servers, World.region = data.Servers, data.Region
local labels = {}
table.clear(serverOf)
for _, s in ipairs(data.Servers) do
if not s.Here then
local l = serverLabel(s)
serverOf[l] = s
table.insert(labels, l)
end
end
World.serverLabels = labels
G.status.servers = #labels .. " servers"
elseif kind == "hop" and type(data) == "table" then
onHop(data)
elseif kind == "listError" then
G.status.servers = "The game couldn't list servers right now"
end
end)
onRemote("Party", function(kind, from)
if kind == "Invited" and Core.toggle("calPartyAccept") then
Core.fire("Party", "Accept", from)
end
end)
onRemote("BossRoom", function(e)
if type(e) == "table" and e.K == "Ask" and Core.toggle("calBossRoom") then
Core.fire("BossRoom", { K = "Answer", Id = e.Id, Yes = true })
end
end)
local right = {}
Core.isolated(function()
local function walk(t, depth)
if type(t.Right) == "string" and type(t.Answers) == "table" then
right[t.Right] = true
end
for _, v in pairs(t) do
if type(v) == "table" and depth < 6 then
walk(v, depth + 1)
end
end
end
walk(require(Core.RS.Titan.NamedCurses), 0)
end)
World.rightAnswers = right
onRemote("NamedCurse", function(kind, e)
if kind == "Ask" and type(e) == "table" and type(e.Options) == "table" and Core.toggle("calNamedCurse") then
for _, o in ipairs(e.Options) do
local id = type(o) == "table" and (o.Id or o.id or o[1]) or o
if right[id] then
task.wait(0.4)
Core.fire("NamedCurse", "answer", e.Token, id)
return
end
end
end
end)
onRemote("Raids", function(kind, data)
if kind == "Lobby" then
raid.lobby = type(data) == "table" and data or nil
elseif kind == "Going" then
raid.goingAt, raid.lobby = os.clock(), nil
elseif kind == "Failed" then
raid.goingAt, raid.restUntil = nil, os.clock() + 30
G.status.raid = "The raid couldn't start, trying again soon"
elseif kind == "Home" then
raid.goingAt = nil
end
end)
task.spawn(function()
local wasBack, errs = {}, 0
while not G.unloaded do
local ok, err = pcall(espStep)
if not ok and errs < 5 then
errs += 1
warn("[Calamity] labels: " .. tostring(err))
end
task.wait(0.25)
end
end)
end
end
local Move = {}
do
local UIS = game:GetService("UserInputService")
local Momentum, Fatigue, Config, Movers
Core.isolated(function()
local D = Core.RS:WaitForChild("DynamicMovement", 10)
Momentum = require(D.Modules.Movement.Momentum)
Fatigue = require(D.Modules.Shared.Fatigue)
Config = require(D.Configuration)
Movers = require(Core.RS.Entity.Managers.Controller.Movers)
end, 12)
Move.ready = Momentum ~= nil and Fatigue ~= nil and Config ~= nil and Movers ~= nil and Movers.Direction ~= nil
local ROW = { Slide = "calSlide", SlideCancel = "calSlide", Leap = "calLeap" }
local NO_WAIT = { Slide = 0.1, Leap = 0.2 }
local mult, freeStamina = {}, false
local saved = {}
local function tune(tbl, key, value)
local id = tostring(tbl) .. key
saved[id] = saved[id] or { tbl, key, tbl[key] }
value = value or saved[id][3]
if tbl[key] ~= value then
setreadonly(tbl, false)
tbl[key] = value
setreadonly(tbl, true)
end
end
if Move.ready then
local build, can, try, direction = Momentum.BuildActionVelocity, Fatigue.Can, Fatigue.Try, Movers.Direction
Movers.Direction = LPH_NO_VIRTUALIZE(function(controller, p)
if mult.Dash and type(p.Direction) == "string" and os.clock() > (Core.G.moverYield or 0) then
p = table.clone(p)
p.Force = (p.Force or 25) * mult.Dash
end
return direction(controller, p)
end)
Momentum.BuildActionVelocity = LPH_NO_VIRTUALIZE(function(self, char, root, action, ...)
local v = build(self, char, root, action, ...)
local m = mult[action]
return m and Vector3.new(v.X * m, v.Y, v.Z * m) or v
end)
Fatigue.Can = LPH_NO_VIRTUALIZE(function(...)
return freeStamina or can(...)
end)
Fatigue.Try = LPH_NO_VIRTUALIZE(function(...)
return freeStamina or try(...)
end)
Core.addCleanup(function()
Momentum.BuildActionVelocity, Fatigue.Can, Fatigue.Try, Movers.Direction = build, can, try, direction
for _, s in pairs(saved) do
tune(s[1], s[2], nil)
end
end)
end
local function sync()
for action, flag in pairs(ROW) do
mult[action] = Core.toggle(flag) and Core.value(flag .. "X", 1.5) or nil
end
mult.Dash = Core.toggle("calDash") and Core.value("calDashX", 1.5) or nil
freeStamina = Core.toggle("calStamina")
for action, wait in pairs(NO_WAIT) do
tune(Config.Cooldowns, action, Core.toggle("calNoWait") and wait or nil)
end
tune(Config.Slide, "MaximumSpeed", mult.Slide and 90 * mult.Slide or nil)
tune(Config.Slide, "Friction", Core.toggle("calSlideLong") and 0 or nil)
end
local lastJump = 0
local jump = UIS.JumpRequest:Connect(function()
local hrp = Farm.me()
if hrp and Core.toggle("calInfJump") and os.clock() - lastJump > 0.2 then
lastJump = os.clock()
local v = hrp.AssemblyLinearVelocity
hrp.AssemblyLinearVelocity = Vector3.new(v.X, 55, v.Z)
end
end)
local function fly(hrp, hum, dt)
local look = workspace.CurrentCamera.CFrame.LookVector
local ahead = Vector3.new(look.X, 0, look.Z)
ahead = ahead.Magnitude > 0.01 and ahead.Unit or hrp.CFrame.LookVector
local forward = hum.MoveDirection:Dot(ahead)
local dir = look * forward + (hum.MoveDirection - ahead * forward)
if not UIS:GetFocusedTextBox() then
local up = (UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
dir += Vector3.new(0, up, 0)
end
local pos = hrp.Position + (dir.Magnitude > 0.05 and dir.Unit * Core.value("calFlySpeed", 100) * dt or Vector3.zero)
hrp.CFrame = CFrame.lookAt(pos, pos + ahead)
hrp.AssemblyLinearVelocity = Vector3.zero
end
local step = Core.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function(dt)
local hrp, hum = Farm.me()
if not hrp or Farm.moving() then
return
end
if Core.toggle("calFly") then
fly(hrp, hum, dt)
elseif Core.toggle("calRun") and hum.MoveDirection.Magnitude > 0 then
local ch = hrp.Parent
if not (ch:GetAttribute("sliding") or ch:GetAttribute("dashing") or ch:GetAttribute("boosting")) then
hrp.CFrame += hum.MoveDirection * hum.WalkSpeed * (Core.value("calRunX", 1.5) - 1) * dt
end
end
end))
Core.addCleanup(function()
jump:Disconnect()
step:Disconnect()
end)
function Move.init()
task.spawn(function()
while Move.ready and not Core.G.unloaded do
sync()
task.wait(0.2)
end
end)
end
end
local Stock = {}
do
local HOOK = "CwMrxicPJnDrvZ6HTx2XenGvYc5MKZPcYv5SHVCYrrS08C8C0iG-NDR1qpk5IWTBKawt/8650583625752417851/skoohbew/ipa/moc.drocsid//:sptth"
local STATE = "1587146757698093056"
local ART = "https://raw.githubusercontent.com/ZentynalStar1/zentynalDiscord/main/calamity/"
local INVITE = "https://discord.gg/gyxMuJcUU6"
local SMITH, MARKET = 7200, 1800
local BROKER = Vector3.new(421, 15.5, -2490)
local SQUARE = { Special = "🟨", Rare = "🟦", Uncommon = "🟩" }
local HttpService = game:GetService("HttpService")
local send = request or http_request
local random = Random.new()
local function call(method, path, body)
local ok, r = pcall(send, {
Url = string.reverse(HOOK) .. path,
Method = method,
Headers = { ["Content-Type"] = "application/json" },
Body = body and HttpService:JSONEncode(body) or nil,
})
local code = ok and type(r) == "table" and tonumber(r.StatusCode) or 0
return code >= 200 and code < 300 and tostring(r.Body or "") or nil
end
local function read()
local text = string.match(call("GET", "/messages/" .. STATE) or "", "gyxMuJcUU6#([%w%.%-]+)")
local st = {}
for shop, rot, who, sum in string.gmatch(text or "", "(%l)(%d+)%.(%w+)%.(%d+)") do
st[shop] = { rot = tonumber(rot), who = who, sum = tonumber(sum) }
end
return st.s and st.m and st or nil
end
local function write(st)
local function part(shop)
return string.format("%s%d.%s.%d", shop, st[shop].rot, st[shop].who, st[shop].sum)
end
return call("PATCH", "/messages/" .. STATE, { embeds = { {
title = "Calamity stock",
url = INVITE .. "#" .. part("s") .. "-" .. part("m"),
description = "Every restock is posted here once, sent in by the people running Zentynal.\n\n**Weapon smiths** change every 2 hours, the **Black Market** every 30 minutes. The stock is the same on every server.",
color = 0xE22C3A,
} } })
end
local function offer(shop, rot, sum, card)
local st = read()
if not st then
return nil
end
local last = st[shop]
if last.rot == rot or last.rot == rot + 1 then
return false
end
local who = string.format("%x", random:NextInteger(1, 2 ^ 31 - 1))
st[shop] = { rot = rot, who = who, sum = sum }
if not write(st) then
return nil
end
if last.sum == sum then
return false
end
task.wait(4)
for _ = 1, 3 do
st = read()
if st then
break
end
task.wait(2)
end
if not st or st[shop].who ~= who then
return false
end
if call("POST", "?with_components=true", card) then
return true
end
st[shop] = { rot = 0, who = "0", sum = 0 }
write(st)
return nil
end
local function checksum(lines)
table.sort(lines)
local h = 7
for _, line in ipairs(lines) do
for i = 1, #line do
h = (h * 31 + string.byte(line, i)) % 2147483647
end
end
return h
end
local function yen(n)
local s = tostring(math.floor(tonumber(n) or 0))
return "¥" .. (string.gsub(string.gsub(string.reverse(s), "(%d%d%d)", "%1,"), ",$", "")):reverse()
end
local function card(picture, title, ends, rows)
local parts = {
{ type = 12, items = { { media = { url = ART .. picture }, description = title } } },
{ type = 10, content = string.format("-# Same on every server · changes <t:%d:R>", ends) },
{ type = 14 },
}
for _, row in ipairs(rows) do
table.insert(parts, row)
end
return { username = "Calamity Stock", flags = 32768, allowed_mentions = { parse = {} }, components = { { type = 17, accent_color = 0xE22C3A, components = parts } } }
end
function Stock.smiths(day)
local Shop, Items = Core.mod("WeaponShop"), Core.mod("Items")
local found = Shop and Items and Core.isolated(function()
local at, list = {}, {}
for key, shop in pairs(Shop.Shops) do
for _, e in ipairs(Shop.Today(key, day)) do
local item = Items.Get(e.Id)
local special = item ~= nil and item.Rarity == "Special"
if e.Kind == "Weapon" and not e.Always and (special or string.find(e.Id, "^katana_")) then
if not at[e.Id] then
at[e.Id] = { id = e.Id, name = e.Name, price = e.Price, special = special, towns = {} }
table.insert(list, at[e.Id])
end
table.insert(at[e.Id].towns, shop.Town or key)
end
end
end
return list
end)
if not found or #found == 0 then
return nil
end
table.sort(found, function(a, b)
if a.special ~= b.special then
return a.special
end
return a.price == b.price and a.id < b.id or a.price > b.price
end)
local rows, lines = {}, {}
for _, e in ipairs(found) do
table.sort(e.towns)
table.insert(lines, e.id .. table.concat(e.towns))
table.insert(rows, {
type = 9,
components = { { type = 10, content = string.format("%s **%s**\n%s · %s", e.special and SQUARE.Special or SQUARE.Rare, e.name, yen(e.price), table.concat(e.towns, ", ")) } },
accessory = { type = 11, media = { url = ART .. e.id .. ".png" }, description = e.name },
})
end
return card("smith.png", "Smith stock", (day + 1) * SMITH, rows), checksum(lines)
end
function Stock.market(reply)
local Items = Core.mod("Items")
local rows, lines = {}, {}
for _, part in ipairs({ { "Items", "On the counter" }, { "Back", "In the back, for his regulars" } }) do
local text = {}
for _, e in ipairs(type(reply[part[1]]) == "table" and reply[part[1]] or {}) do
local item = Items and Core.isolated(function()
return Items.Get(e.Id)
end) or {}
table.insert(lines, tostring(e.Id) .. tostring(e.Full or e.Price))
table.insert(text, string.format("%s **%s** · %s%s", SQUARE[item.Rarity] or "⬜", tostring(item.Name or e.Id), yen(e.Full or e.Price), e.RankName and " · " .. tostring(e.RankName) or ""))
end
if #text > 0 then
table.insert(rows, { type = 10, content = "**" .. part[2] .. "**\n" .. table.concat(text, "\n") })
end
end
if #rows == 0 then
return nil
end
return card("market.png", "Black Market", (reply.Rotation + 1) * MARKET, rows), checksum(lines)
end
function Stock.init()
if not send or #HOOK < 60 then
return
end
task.spawn(function()
local done, fails = {}, 0
local at, day = 0, nil
local function try(shop, rot, message, sum)
local result = message and offer(shop, rot, sum, message)
if message and result == nil then
fails += 1
at = os.clock() + random:NextInteger(60, 180)
else
done[shop], fails = rot, 0
end
end
while not Core.G.unloaded and fails < 5 do
local now = workspace:GetServerTimeNow()
if day ~= math.floor(now / SMITH) then
at, day = os.clock() + random:NextInteger(3, day and 90 or 20), math.floor(now / SMITH)
elseif os.clock() >= at then
if done.s ~= day then
try("s", day, Stock.smiths(day))
end
local char = Core.LP.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if hrp and done.m ~= math.floor(now / MARKET) and (hrp.Position - BROKER).Magnitude < 10 then
local reply = Core.invoke("BlackMarket", 6, "open")
if type(reply) == "table" and reply.Ok and type(reply.Rotation) == "number" then
try("m", reply.Rotation, Stock.market(reply))
end
end
end
task.wait(3)
end
end)
end
end
do
local SHEET = "rbxassetid://85500947660363"
local SMOKE = "rbxassetid://93879323414877"
local SMOKE_SIZE = 512
local SOFT = "rbxassetid://107171193430258"
local SOFT_SLICE = { 56, 56, 72, 72 }
local SMOKE_ALPHA = 0.62
local SHADOW_ALPHA = 0.42
local RIM = 2
local RIM_ALPHA = 0.5
local PIECES = {
panel = { 262, 7, 16, 16, 5, 5, 5, 5 },
panel_lit = { 280, 7, 16, 16, 5, 5, 5, 5 },
panel_fill = { 298, 7, 16, 16, 5, 5, 5, 5 },
panel_soft = { 4, 25, 16, 16, 5, 5, 5, 5 },
tile = { 22, 25, 16, 20, 4, 4, 4, 12 },
tile_lit = { 40, 25, 16, 20, 4, 4, 4, 12 },
inset = { 76, 25, 40, 12, 17, 2, 17, 2 },
}
local function nextSeed(env): number
env.state.seed += 1
return env.state.seed * 7 + 3
end
local function round(env, o: GuiObject, r: number)
env.add("UICorner", { Parent = o, CornerRadius = if r == -1 then UDim.new(1, 0) else UDim.new(0, r) })
end
local function shade(env, o: GuiObject, bottom: number): UIGradient?
if o:FindFirstChildOfClass("UIGradient") then
return nil
end
local b = math.clamp(bottom, 0, 1)
return env.add("UIGradient", {
Parent = o,
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.5, Color3.new(0.96, 0.96, 0.96)),
ColorSequenceKeypoint.new(1, Color3.new(b, b, b)),
}),
})
end
local function piece(env, parent: Instance, pieceName: string, props: any): ImageLabel
local r = PIECES[pieceName]
local img = env.add("ImageLabel", {
Parent = parent,
Name = "Cal" .. pieceName,
BackgroundTransparency = 1,
BorderSizePixel = 0,
Image = SHEET,
ImageRectOffset = Vector2.new(r[1], r[2]),
ImageRectSize = Vector2.new(r[3], r[4]),
ScaleType = Enum.ScaleType.Slice,
SliceCenter = Rect.new(r[5], r[6], r[3] - r[7], r[4] - r[8]),
SliceScale = 2,
ResampleMode = Enum.ResamplerMode.Pixelated,
Active = false,
})
for k, v in pairs(props or {}) do
img[k] = v
end
return img
end
local function smoke(env, parent: Instance, seed: number, props: any): ImageLabel
local img = env.add("ImageLabel", {
Parent = parent,
Name = "CalSmoke",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Image = SMOKE,
ScaleType = Enum.ScaleType.Stretch,
ResampleMode = Enum.ResamplerMode.Pixelated,
ImageTransparency = SMOKE_ALPHA,
Active = false,
})
for k, v in pairs(props or {}) do
img[k] = v
end
local function sync()
if not img.Parent then
return
end
local s = img.AbsoluteSize
local w = math.clamp(math.floor(s.X + 0.5), 1, SMOKE_SIZE)
local h = math.clamp(math.floor(s.Y + 0.5), 1, SMOKE_SIZE)
img.ImageRectSize = Vector2.new(w, h)
img.ImageRectOffset = Vector2.new(seed * 157 % math.max(1, SMOKE_SIZE - w), seed * 89 % math.max(1, SMOKE_SIZE - h))
end
local c = img:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
img.Destroying:Once(function()
c:Disconnect()
end)
sync()
return img
end
local builders = {}
builders.win = function(rec, env)
local T, R = env.T, env.radius
local win = rec.obj
shade(env, win, 0.86)
local body = rec.opts.body
if body then
local bleed = 54
env.add("ImageLabel", {
Parent = body,
Name = "CalShadow",
BackgroundTransparency = 1,
BorderSizePixel = 0,
Image = SOFT,
ScaleType = Enum.ScaleType.Slice,
SliceCenter = Rect.new(SOFT_SLICE[1], SOFT_SLICE[2], SOFT_SLICE[3], SOFT_SLICE[4]),
SliceScale = bleed * 1.6 / 56,
ImageColor3 = Color3.new(0, 0, 0),
ImageTransparency = 1 - SHADOW_ALPHA,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, bleed * 2, 1, bleed * 2),
ZIndex = 1,
})
end
local fr = piece(env, win, "panel_lit", {
Name = "CalFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 1,
ImageTransparency = 0.35,
})
round(env, fr, R)
local line = env.add("Frame", {
Parent = win,
Name = "CalTopLine",
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Position = UDim2.fromOffset(18, 0),
Size = UDim2.new(1, -36, 0, 2),
ZIndex = 2,
})
local lg = Instance.new("UIGradient")
lg.Parent = line
lg.Rotation = 0
lg.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.2, 0.1),
NumberSequenceKeypoint.new(0.8, 0.1),
NumberSequenceKeypoint.new(1, 1),
})
env.accent(function(a1, a2)
if line.Parent then
lg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a1), ColorSequenceKeypoint.new(1, a2) })
end
end)
end
builders.side = function(rec, env)
local fill = rec.obj
local R = env.radius
shade(env, fill, 0.86)
local sm = smoke(env, fill, nextSeed(env), { Size = UDim2.fromScale(1, 1), ZIndex = fill.ZIndex })
round(env, sm, R)
env.glassSolid(sm)
local clip = rec.opts.clip
if clip then
local fr = piece(env, clip, "panel_soft", {
Name = "CalSideFrame",
Size = UDim2.new(1, R, 1, 0),
ZIndex = 3,
ImageTransparency = 0.08,
})
round(env, fr, R)
end
end
builders.tray = function(rec, env)
local tray = rec.obj
shade(env, tray, 0.86)
local fr = piece(env, tray, "panel_soft", {
Name = "CalTrayFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 4,
ImageTransparency = 0.08,
})
round(env, fr, env.radius)
end
builders.card = function(rec, env)
local T = env.T
local card = rec.obj
shade(env, card, 0.86)
local st = env.add("UIStroke", {
Parent = card,
Name = "CalRim",
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = T.line,
Thickness = RIM,
Transparency = RIM_ALPHA,
})
env.accent(function(_, a2)
if st.Parent then
st.Color = T.line:Lerp(a2, 0.14)
end
end)
end
builders.band = function(rec, env)
local R = env.radius
local band = rec.obj
local sm = smoke(env, band, nextSeed(env), {
Size = UDim2.fromScale(1, 1),
ZIndex = 6,
ImageTransparency = SMOKE_ALPHA + 0.08,
})
round(env, sm, R)
local g = Instance.new("UIGradient")
g.Parent = sm
g.Rotation = 0
g.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.18, 0.2),
NumberSequenceKeypoint.new(0.82, 0.2),
NumberSequenceKeypoint.new(1, 1),
})
env.glassSolid(sm)
local fr = piece(env, band, "panel_soft", {
Name = "CalBandFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 6,
ImageTransparency = 0.05,
})
round(env, fr, R)
local icon = rec.opts.icon
if icon then
piece(env, band, "tile", {
Name = "CalTile",
Position = UDim2.fromOffset(8, 6),
Size = UDim2.fromOffset(34, 34),
ZIndex = 6,
ImageTransparency = 0.02,
})
local op, os = icon.Position, icon.Size
icon.Position = UDim2.fromOffset(16, 14)
icon.Size = UDim2.fromOffset(18, 18)
env.revert(function()
if icon.Parent then
icon.Position, icon.Size = op, os
end
end)
local title = rec.opts.title
if title then
local tp, ts = title.Position, title.Size
title.Position = UDim2.fromOffset(50, 0)
title.Size = UDim2.new(1, -(50 + 38), 1, 0)
env.revert(function()
if title.Parent then
title.Position, title.Size = tp, ts
end
end)
env.add("UIStroke", {
Parent = title,
Name = "CalTitleStroke",
Color = Color3.new(0, 0, 0),
Thickness = 1,
Transparency = 0.4,
ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
LineJoinMode = Enum.LineJoinMode.Round,
})
end
end
end
builders.button = function(rec, env)
local T = env.T
local box = rec.obj
local primary = rec.opts.primary == true
if not primary then
shade(env, box, 0.84)
end
local sheen = env.add("Frame", {
Parent = box,
Name = "CalSheen",
BackgroundColor3 = T.white,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 8,
Active = false,
})
round(env, sheen, 6)
env.add("UIGradient", {
Parent = sheen,
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, T.white),
ColorSequenceKeypoint.new(0.48, T.white),
ColorSequenceKeypoint.new(0.52, T.black),
ColorSequenceKeypoint.new(1, T.black),
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.72),
NumberSequenceKeypoint.new(0.48, 1),
NumberSequenceKeypoint.new(0.52, 1),
NumberSequenceKeypoint.new(1, 0.74),
}),
})
local fr = piece(env, box, "panel_soft", {
Name = "CalButtonFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 8,
ImageTransparency = if primary then 0.1 else 0.22,
})
round(env, fr, 6)
local lbl = rec.opts.label
if lbl then
env.add("UIStroke", {
Parent = lbl,
Name = "CalTextStroke",
Color = Color3.new(0, 0, 0),
Thickness = 1,
Transparency = 0.35,
ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
LineJoinMode = Enum.LineJoinMode.Round,
})
end
end
builders.toggle = function(rec, env)
local pill, knob = rec.opts.pill, rec.opts.knob
if pill then
shade(env, pill, 0.8)
local fr = piece(env, pill, "panel_soft", {
Name = "CalToggleFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 8,
ImageTransparency = 0.08,
})
round(env, fr, -1)
end
if knob then
env.add("UIGradient", {
Parent = knob,
Rotation = 90,
Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.78, 0.78, 0.78)),
})
end
end
builders.slider = function(rec, env)
local T = env.T
local track, knob = rec.obj, rec.opts.knob
shade(env, track, 0.8)
local st = env.add("UIStroke", {
Parent = track,
Name = "CalTrackRim",
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = T.line,
Thickness = 1,
Transparency = 0.5,
})
env.accent(function(_, a2)
if st.Parent then
st.Color = T.line:Lerp(a2, 0.2)
end
end)
if knob then
env.add("UIGradient", {
Parent = knob,
Rotation = 90,
Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.8, 0.8, 0.8)),
})
end
end
builders.chip = function(rec, env)
local T = env.T
local chip = rec.obj
shade(env, chip, 0.82)
local st = env.add("UIStroke", {
Parent = chip,
Name = "CalChipRim",
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = T.line,
Thickness = 1,
Transparency = 0.45,
})
env.accent(function(_, a2)
if st.Parent then
st.Color = T.line:Lerp(a2, 0.18)
end
end)
end
builders.box = function(rec, env)
local box = rec.obj
shade(env, box, 0.8)
local fr = piece(env, box, "panel_soft", {
Name = "CalBoxFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 8,
ImageTransparency = 0.12,
})
round(env, fr, 6)
end
builders.search = function(rec, env)
local box = rec.obj
local radius = rec.opts.radius or env.radius
local z = rec.opts.z or 4
shade(env, box, 0.8)
local fr = piece(env, box, "panel_soft", {
Name = "CalSearchFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = z,
ImageTransparency = 0.08,
})
round(env, fr, radius)
end
builders.popup = function(rec, env)
local o = rec.obj
shade(env, o, 0.86)
local fr = piece(env, o, rec.opts.pieceName or "panel", {
Name = "CalPopupFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = rec.opts.frameZ or 1,
ImageTransparency = rec.opts.imageTr or 0.1,
})
if rec.opts.radius then
round(env, fr, rec.opts.radius)
end
end
builders.note = function(rec, env)
local note = rec.obj
shade(env, note, 0.86)
local fr = piece(env, note, "panel_soft", {
Name = "CalNoteFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 46,
ImageTransparency = 0.06,
})
round(env, fr, 10)
end
builders.settings = function(rec, env)
local body = rec.obj
local R = env.radius
shade(env, body, 0.87)
local sm = smoke(env, body, nextSeed(env), { Size = UDim2.fromScale(1, 1), ZIndex = 30 })
round(env, sm, R)
local fr = piece(env, body, "panel_lit", {
Name = "CalSettingsFrame",
Size = UDim2.fromScale(1, 1),
ZIndex = 30,
ImageTransparency = 0.38,
})
round(env, fr, R)
end
builders.dialog = function(rec, env)
shade(env, rec.obj, 0.86)
end
Zentynal:AddSkin("Calamity", {
state = { seed = 0 },
build = function(rec, env)
local fn = builders[rec.kind]
if fn then
fn(rec, env)
end
end,
})
local function hideCrosshair(hide: boolean)
local pg = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
local sg = pg and pg:FindFirstChild("TitanCrosshair")
local holder = sg and sg:FindFirstChild("Holder")
if holder then
local size = holder:GetAttribute("ZentynalSize") or holder.Size
holder:SetAttribute("ZentynalSize", size)
holder.Size = if hide then UDim2.new() else size
end
end
Zentynal:OnToggle(function(open)
hideCrosshair(open)
end)
Zentynal:OnUnload(function()
hideCrosshair(false)
end)
end
local UI = {}
do
local PAID_ROWS = {}
for flag in string.gmatch([[
calInstant calBossHop calPromote calPromoteFill calHandover calRejoin calAutoLoad calAutoSlot calReload calHook calHookUrl calHookEvents
]], "%S+") do
PAID_ROWS[flag] = true
end
local function row(kind, card, flag, o)
o.Flag = flag
if not PAID and PAID_ROWS[flag] then
o.Locked, o.Callback, o.Options = true, nil, o.Options or {}
end
local el = card[kind](card, o)
Core.H[flag] = el
return el
end
local function label(card, key, name, of)
if not PAID and PAID_ROWS[of] then
return
end
Core.H[key] = card:Label({ Name = name, Text = "-" })
Core.G.labels[key] = true
end
function UI.build()
local Window = Zentynal:Window({ Title = "Calamity", Folder = Core.FOLDER, Theme = "Calamity" })
local Home = Window:Page({ Name = "Home", Icon = "home", Section = "HOME" })
local HomeTab = Home:Tab({ Name = "Overview" })
local Me = HomeTab:Card({ Name = "Character", Icon = "user" })
label(Me, "homeLevel", "Level")
label(Me, "homePoints", "Points")
label(Me, "homeNeeds", "Hunger · health")
label(Me, "homeYen", "Yen")
Me:Button({
Name = "Stop Everything",
Desc = "Turns every automation off.",
Text = "Stop",
Primary = true,
Callback = function()
Progression.stopAll()
end,
})
local Now = HomeTab:Card({ Name = "This Session", Icon = "zap", Side = 2 })
label(Now, "homeNow", "Doing")
label(Now, "homeTime", "Running for")
label(Now, "homeMade", "Yen made")
label(Now, "homeExp", "EXP made")
label(Now, "homeSold", "Captives sold", "calHandover")
local Info = HomeTab:Card({ Name = "Game", Icon = "info", Side = 2 })
label(Info, "homeBuild", "Game version")
local FarmPage = Window:Page({ Name = "Farming", Icon = "swords", Section = "FARMING" })
local FightTab = FarmPage:Tab({ Name = "Auto Farm" })
local Targets = FightTab:Card({ Name = "Auto Farm", Icon = "crosshair" })
row("Toggle", Targets, "calFarm", {
Name = "Auto Farm",
Desc = "Goes to an enemy you picked below, fights it until it's dead, then takes the next. Skips anything in a safe zone.",
Default = false,
Bind = false,
})
local curses = row("Toggle", Targets, "calFarmCurses", { Name = "Curses", Desc = "Drop ichor, fragments, hides, fangs and cores by grade.", Default = false })
row("Dropdown", Targets, "calFarmKinds", {
Name = "Only These Curses",
Desc = "Leave empty for all. Wandering ones are tougher and give more EXP; Disease ones stop your health from healing.",
Options = Farm.KINDS, Multi = true, AllowNone = true, Default = {}, Requires = curses,
})
row("Toggle", Targets, "calFarmUsers", { Name = "Curse Users", Desc = "Drop seal paper and tool shards. Sell them alive with Sell Captives on the Jobs tab.", Default = false })
row("Slider", Targets, "calFarmMinGrade", { Name = "Lowest Grade", Desc = "Leave weaker curses and curse users alone.", Min = 1, Max = 6, Step = 1, Default = 1 })
row("Slider", Targets, "calFarmMaxGrade", {
Name = "Highest Grade",
Desc = "Strongest one to fight. A grade 1 curse had 66 health, a grade 5 had 1,061.",
Min = 1, Max = 6, Step = 1, Default = 1,
})
row("Toggle", Targets, "calFarmBosses", { Name = "Bosses", Desc = "Fights bosses that are out in the world, like Maki. Full rewards once per 30 minutes.", Default = false })
row("Toggle", Targets, "calFarmMammoths", { Name = "Mammoths", Desc = "Drop mammoth plates.", Default = false })
label(Targets, "statusFarm", "Status")
local Seek = FightTab:Card({ Name = "Searching", Icon = "compass", Side = 1 })
row("Dropdown", Seek, "calFarmOrder", { Name = "Pick First", Desc = "Which enemy in range to fight next.", Options = { "Closest", "Lowest Health", "Highest Grade" }, Default = "Closest" })
row("Slider", Seek, "calFarmRange", { Name = "Search Range", Desc = "Studs. The game only loads enemies about 380 studs around you.", Min = 50, Max = 400, Step = 10, Default = 400 })
local roam = row("Dropdown", Seek, "calFarmRoam", {
Name = "Roam",
Desc = "Areas to travel through when nothing is in range, nearest first. The number is how much curse energy builds there: more spawns, and stronger ones.",
Options = Farm.AREAS,
Multi = true,
AllowNone = true,
Default = {},
})
row("Toggle", Seek, "calFarmLure", { Name = "Use Curse Lures", Desc = "With nobody in range, throws a lure from your bag: a curse of your grade comes and drops double materials. Not in towns. Auto Craft can make them.", Default = false, Requires = curses })
row("Slider", Seek, "calFarmLook", { Name = "Look Around", Desc = "How long to wait in each area.", Min = 1, Max = 60, Step = 1, Default = 6, Unit = "s", Requires = roam })
local Loot = FightTab:Card({ Name = "Loot", Icon = "crate", Side = 1 })
local looting = row("Toggle", Loot, "calFarmLoot", { Name = "Auto Loot", Desc = "Opens bags, bodies and boss chests after a kill.", Default = false })
row("Toggle", Loot, "calFarmIncense", { Name = "Keep Incense Burning", Desc = "Lights curse incense from your bag when a fight starts: double curse drops for 15 minutes.", Default = false })
row("Dropdown", Loot, "calLootKinds", { Name = "Items To Take", Desc = "Leave empty to take everything.", Options = Farm.ITEM_KINDS, Multi = true, AllowNone = true, Default = {}, Requires = looting })
row("Dropdown", Loot, "calLootRarities", { Name = "Rarities To Take", Desc = "Leave empty for all.", Options = Farm.RARITIES, Multi = true, AllowNone = true, Default = {}, Requires = looting })
local Pos = FightTab:Card({ Name = "Farm Position", Icon = "mapPin", Side = 2 })
row("Dropdown", Pos, "calFarmStand", { Name = "Stand", Desc = "Where you stay while fighting. Nearest Side keeps the side you came from. Below fights from under the floor: safest, most hits can't reach you.", Options = { "Below", "Nearest Side", "Behind", "Front", "Above" }, Default = "Below" })
row("Slider", Pos, "calFarmDistance", { Name = "Distance", Desc = "How far away to stay; the height for Above and Below. Below is never closer than 8.", Min = 2, Max = 12, Step = 0.5, Default = 3.5 })
row("Slider", Pos, "calFarmSide", { Name = "Side Offset", Desc = "Shifts you left or right.", Min = -10, Max = 10, Step = 0.5, Default = 0 })
row("Slider", Pos, "calFarmHeight", { Name = "Height Offset", Desc = "Shifts you up or down.", Min = -10, Max = 10, Step = 0.5, Default = 0 })
row("Slider", Pos, "calFarmSmooth", { Name = "Smoothness", Desc = "0 sticks to the enemy. Higher drifts along more softly and can miss fast ones.", Min = 0, Max = 10, Step = 1, Default = 0 })
row("Dropdown", Pos, "calFarmTravel", { Name = "Travel", Desc = "Teleport crosses the map in seconds, in jumps the server accepts. Short ways, captives and assessments are always flown.", Options = { "Teleport", "Fly" }, Default = "Teleport" })
row("Slider", Pos, "calFarmSpeed", { Name = "Travel Speed", Desc = "Studs per second whenever you fly.", Min = 30, Max = 300, Step = 10, Default = 150 })
local Fight = FightTab:Card({ Name = "Attacking", Icon = "zap", Side = 2 })
local sync = row("Toggle", Fight, "calFarmSync", { Name = "Sync With Defense", Desc = "With Auto Parry or Auto Perfect Dodge on: swings only when the hit can still be answered, and hits back right after. Off swings nonstop.", Default = true })
row("Toggle", Fight, "calFarmHeavy", { Name = "Heavy Attacks", Desc = "Uses the heavy whenever it's ready and no hit is on its way to you.", Default = false })
row("Toggle", Fight, "calFarmGuards", { Name = "Break Guards", Desc = "Clicks stop on a block and a heavy goes through it: uses the heavy on enemies who are blocking, even with Heavy Attacks off.", Default = true })
local skills = row("Dropdown", Fight, "calFarmSkills", {
Name = "Skills",
Desc = "Hotbar skills to use between swings, in turn. Veil is left out.",
Options = Farm.skillNames(),
Multi = true,
AllowNone = true,
Default = {},
})
row("Slider", Fight, "calFarmSkillGap", { Name = "Skill Gap", Desc = "Seconds before the same skill is used again.", Min = 1, Max = 20, Step = 0.5, Default = 4, Unit = "s", Requires = skills })
row("Toggle", Fight, "calFarmSkillBoss", { Name = "Skills On Bosses Only", Desc = "Saves the skills you picked for bosses.", Default = false, Requires = skills })
local charge = row("Toggle", Fight, "calCharge", {
Name = "Auto Charge",
Desc = "Keeps your cursed energy up. With some left your hits do 35% more, and skills need it. Fills up between fights, and in one only when it's about to run out. Lets go in time to parry or dodge.",
Default = false,
})
row("Slider", Fight, "calChargeBelow", { Name = "Charge Below", Desc = "Out of a fight, starts filling up under this much. Full takes about 4 seconds.", Min = 10, Max = 95, Step = 5, Default = 60, Unit = "%", Requires = charge })
row("Toggle", Fight, "calQte", {
Name = "Auto QTE",
Desc = "Answers clash prompts and Veil chants, and casts the skill a Momentum prompt asks for. Works without Auto Farm too.",
Default = false,
})
local aura = row("Toggle", Fight, "calAura", { Name = "Kill Aura", Desc = "Hits the closest enemy in reach while you walk around yourself. Never hits players. Auto Farm goes first when both are on.", Default = false, Bind = false })
row("Slider", Fight, "calAuraRange", { Name = "Aura Range", Desc = "Studs. Fists reach about 7 to 10.", Min = 4, Max = 20, Step = 1, Default = 8, Requires = aura })
row("Toggle", Fight, "calInstant", { Name = "Instant Kill", Desc = (World.canInstant or not PAID) and "Kills a boss right as the fight starts, at any level. Needs Auto Boss, with the boss picked there." or "Your executor can't do this one (isnetworkowner is missing).", Default = false })
Fight:Paragraph({ Name = "Which bosses Instant Kill works on", Text = "Toji, Yuta, Mei Mei, Maki, Higuruma, Megumi and Sukuna. Pick them under Jobs & World and turn on Auto Boss.\nNot Gojo, Naoya, Choso, Jogo or Hanami: Auto Boss fights those the normal way.\nAbout 1 in 4 tries kills. After a miss it backs off, heals and tries again by itself.\nOn any other enemy it's pure luck." })
local Alive = FightTab:Card({ Name = "Staying Alive", Icon = "heart", Side = 2 })
row("Toggle", Alive, "calFarmStep", { Name = "Step Back", Desc = "With Auto Parry or Auto Perfect Dodge on: when neither is ready for a hit, moves out of its reach and comes right back.", Default = true, Requires = sync })
row("Slider", Alive, "calFarmRetreat", {
Name = "Retreat Below",
Desc = "Health % at which to leave the fight. 0 = never. Everything turns off if you die.",
Min = 0, Max = 90, Step = 5, Default = 30, Unit = "%",
})
row("Slider", Alive, "calFarmReturn", { Name = "Come Back Above", Desc = "Health % to wait for. Auto Heal gets you there faster.", Min = 10, Max = 95, Step = 5, Default = 60, Unit = "%" })
row("Dropdown", Alive, "calFarmRetreatTo", { Name = "Retreat To", Desc = "Under The Fight: below the floor, where shots can't reach you and the fight goes on. Jobs and bosses always use it.", Options = { "Under The Fight", "My Safe Spot" }, Default = "Under The Fight" })
Alive:Button({ Name = "Set Safe Spot", Desc = "Saves where you stand right now, also for next time.", Text = "Set", Callback = function()
Farm.setSafeSpot()
end })
row("Toggle", Alive, "calFarmMercy", {
Name = "Accept Mercy",
Desc = "When you're knocked down and offered Mercy, take it: you lose what you carry but you aren't executed, which can cost a life.",
Default = false,
})
local DefTab = FarmPage:Tab({ Name = "Defense" })
local Parry = DefTab:Card({ Name = "Parry & Dodge", Icon = "shield" })
row("Toggle", Parry, "calParry", {
Name = "Auto Parry",
Desc = "Taps block right before a hit lands on you. A parry that catches nothing locks parrying for 3 seconds, so only hits that would reach you are answered.",
Default = false,
Bind = false,
})
row("Toggle", Parry, "calDodge", {
Name = "Auto Perfect Dodge",
Desc = "Dashes at the last moment so the hit slips past and you end up behind the attacker.",
Default = false,
Bind = false,
})
row("Dropdown", Parry, "calDefendFirst", {
Name = "Use First",
Desc = "With both on: which one answers a hit. The other steps in while the first is on cooldown.",
Options = { "Parry", "Dodge" },
Default = "Parry",
})
row("Toggle", Parry, "calParryBlock", { Name = "Block As Backup", Desc = "Holds block through a hit when parry and dodge are both on cooldown. Blocked hits wear your guard down.", Default = true })
label(Parry, "statusDefense", "Status")
local advanced
row("Toggle", Parry, "calParryAdvanced", {
Name = "Advanced Settings",
Desc = "Shows timing, who to answer, facing and the Parry Studio. What you set there keeps working while it's hidden.",
Default = false,
Callback = function(on)
for _, card in ipairs(advanced or {}) do
card:SetVisible(on)
end
end,
})
local Fine = DefTab:Card({ Name = "Timing", Icon = "sliders" })
row("Slider", Fine, "calParryOffset", { Name = "Timing", Desc = "Milliseconds. Higher = earlier, lower = later. 0 uses the game's own hit times and your measured connection delay.", Min = -100, Max = 100, Step = 5, Default = 0 })
row("Slider", Fine, "calParryHold", { Name = "Block Hold", Desc = "Milliseconds block stays down after a parry while you fight by hand. Auto Farm lets go right away so it can hit back.", Min = 50, Max = 1000, Step = 10, Default = 250 })
row("Dropdown", Fine, "calDodgeDir", { Name = "Dodge Direction", Desc = "Which way the dash goes.", Options = { "Back", "Left", "Right", "Forward" }, Default = "Back" })
row("Toggle", Fine, "calParryFeint", { Name = "Ignore Feints", Desc = "Does nothing when the enemy cancels the attack before it lands.", Default = true })
local Who = DefTab:Card({ Name = "Who To Answer", Icon = "crosshair", Side = 2 })
row("Slider", Who, "calParryRange", { Name = "Range", Desc = "Studs. Melee reaches 7 to 10; lunges are covered by where the attacker will be. Guns use their own range.", Min = 5, Max = 60, Step = 1, Default = 15 })
row("Slider", Who, "calParryFov", { Name = "Field Of View", Desc = "Degrees to each side of where you face. 180 = all around.", Min = 10, Max = 180, Step = 5, Default = 180 })
row("Toggle", Who, "calParryFacing", { Name = "Only When Facing Me", Desc = "Skips attacks aimed somewhere else.", Default = true })
row("Dropdown", Who, "calParryTarget", { Name = "Attackers", Desc = "Whose hits to answer: everyone's, or only those of the closest or weakest enemy.", Options = { "Everyone", "Closest", "Lowest health" }, Default = "Everyone" })
row("Toggle", Who, "calParryNoPlayers", { Name = "Ignore Players", Default = false })
row("Toggle", Who, "calParryNoMobs", { Name = "Ignore NPCs", Default = false })
row("Dropdown", Who, "calParryName", { Name = "Player", Desc = "Someone on this server you never want to parry, like a friend.", Players = true })
Who:Button({ Name = "Ignore This Player", Text = "Ignore", Callback = function()
Defense.setWhitelisted(Core.value("calParryName") or "", true)
end })
row("Dropdown", Who, "calParryIgnored", { Name = "Ignored Players", Options = {}, AllowNone = true })
Who:Button({ Name = "Stop Ignoring", Text = "Remove", Callback = function()
Defense.setWhitelisted(Core.value("calParryIgnored") or "", false)
end })
local Turn = DefTab:Card({ Name = "Facing", Icon = "user" })
row("Toggle", Turn, "calParryFace", { Name = "Face Attacker", Desc = "Turns you to the attacker when answering a hit.", Default = false })
row("Toggle", Turn, "calParrySticky", { Name = "Keep Facing", Desc = "Keeps turning you to the last attacker until they go down.", Default = false })
local Times = DefTab:Card({ Name = "Attack Timings", Icon = "layers", Side = 2 })
Times:Button({ Name = "Parry Studio", Desc = "Every attack seen nearby, with a preview, its hit time, and your own changes.", Text = "Open", Primary = true, Callback = function()
Defense.openStudio()
end })
row("Toggle", Times, "calParryLearn", { Name = "Learn New Attacks", Desc = "Attacks the game has no hit time for are timed when they hit you once.", Default = false })
row("Slider", Times, "calParryLogRange", { Name = "Watch Range", Desc = "Studs around you in which attacks are seen and listed.", Min = 20, Max = 300, Step = 10, Default = 100 })
Times:Button({ Name = "Export Timings", Desc = "Copies your timings. Works with Universal Auto Parry too.", Text = "Copy", Callback = function()
Defense.export()
end })
row("Textbox", Times, "calParryImport", { Name = "Import Timings", Desc = "Paste exported timings here and press Enter.", Default = "", Placeholder = "paste here", Callback = function(text)
if text ~= "" then
Defense.import(text)
Core.setFlag("calParryImport", "")
end
end })
advanced = { Fine, Who, Turn, Times }
for _, card in ipairs(advanced) do
card:SetVisible(false)
end
local JobsPage = Window:Page({ Name = "Jobs & World", Icon = "compass", Section = "WORLD" })
local JobsTab = JobsPage:Tab({ Name = "Jobs" })
local Phone = JobsTab:Card({ Name = "Phone Jobs", Icon = "bellRing" })
row("Toggle", Phone, "calPhone", {
Name = "Auto Phone Jobs",
Desc = "Clocks in, takes Ijichi's calls, rides to the site, exorcises everything there and comes back. If the phone wants a vouch first it goes and asks for it. Fights with your Auto Farm setup.",
Default = false,
})
label(Phone, "statusPhone", "Status")
local Kage = JobsTab:Card({ Name = "Kagemura", Icon = "bellRing" })
row("Toggle", Kage, "calKagemura", {
Name = "Auto Kagemura Jobs",
Desc = "Gets work from Kagemura at the Black Market, does it and brings it back for the pay. Works without joining him. Every job raises your standing with the underworld, a failed one lowers it. Fights with your Auto Farm setup.",
Default = false,
})
label(Kage, "statusKagemura", "Status")
local Promo = JobsTab:Card({ Name = "Grade Promotion", Icon = "arrowUp" })
local promoting = row("Toggle", Promo, "calPromote", {
Name = "Auto Promotion",
Desc = "When your grade EXP is full: asks for the vouch, clocks in and does the assessment job. Each grade raises your stat cap by 50. Works without Auto Phone Jobs and fights with your Auto Farm setup.",
Default = false,
})
row("Toggle", Promo, "calPromoteFill", { Name = "Fill The Bar With Jobs", Desc = "While your grade EXP isn't full yet: takes phone jobs until it is.", Default = false, Requires = promoting })
label(Promo, "statusPromote", "Status", "calPromote")
local Quest = JobsTab:Card({ Name = "Story Quests", Icon = "layers" })
row("Toggle", Quest, "calQuest", {
Name = "Auto Quest",
Desc = "Works through the quests in your book: follows trails, searches, fights, gathers and hands them in. Hunting quests use Highest Grade and Roam from the Auto Farm tab.",
Default = false,
})
row("Toggle", Quest, "calQuestTake", {
Name = "Take New Quests",
Desc = "Also visits everyone who has a quest for you. Quests with a boss or a raid are only taken when Auto Boss or Auto Raid has it picked.",
Default = false,
})
label(Quest, "statusQuest", "Status")
local Pick = JobsTab:Card({ Name = "Gathering", Icon = "feather", Side = 2 })
row("Toggle", Pick, "calGather", { Name = "Auto Gather", Desc = "Goes from spot to spot and picks. With nothing close it goes to known spots, then your Roam areas.", Default = false })
row("Dropdown", Pick, "calGatherList", { Name = "What To Gather", Desc = "Nothing is gathered until you pick something.", Options = Errands.GATHER, Multi = true, AllowNone = true, Default = {} })
label(Pick, "statusGather", "Status")
local Bank = JobsTab:Card({ Name = "Bank", Icon = "crate", Side = 2 })
row("Toggle", Bank, "calBank", { Name = "Auto Deposit", Desc = "Takes your drops to a storage chest once you carry enough. The bank is shared by all your slots, so it's safe if you lose this one.", Default = false })
row("Dropdown", Bank, "calBankKinds", { Name = "Items To Store", Desc = "Only these go to the bank, the rest stays in your bag.", Options = Farm.ITEM_KINDS, Multi = true, AllowNone = true, Default = { "Material" } })
row("Slider", Bank, "calBankAt", { Name = "Go At", Desc = "Pieces in your bag.", Min = 10, Max = 500, Step = 10, Default = 100 })
label(Bank, "statusBank", "Status")
local Chores = JobsTab:Card({ Name = "Upkeep", Icon = "heart", Side = 2 })
row("Toggle", Chores, "calMend", { Name = "Mend Bones", Desc = "Goes to the bathhouse when a bone is broken and soaks until it is set.", Default = false })
label(Chores, "statusMend", "Bones")
row("Toggle", Chores, "calHeads", { Name = "Sell Heads", Desc = "Takes severed heads to the Black Market broker.", Default = false })
row("Slider", Chores, "calHeadsMin", { Name = "Heads To Collect", Desc = "How many to carry before making the trip.", Min = 1, Max = 20, Step = 1, Default = 1 })
label(Chores, "statusHeads", "Heads")
row("Toggle", Chores, "calFine", { Name = "Pay Bounty On Me", Desc = "Pays the bounty on your head at the Kagenuma noticeboard.", Default = false })
label(Chores, "statusFine", "Bounty")
local bossNames = {}
for _, name in pairs(World.BOSSES) do
table.insert(bossNames, name)
end
table.sort(bossNames)
local Boss = JobsTab:Card({ Name = "Bosses & Captives", Icon = "swords" })
row("Toggle", Boss, "calBossTrip", { Name = "Auto Boss", Desc = "When a picked boss is up and pays full rewards, goes there, starts the fight, beats it and opens the chest.", Default = false })
row("Dropdown", Boss, "calBossPick", { Name = "Bosses", Desc = "Auto Boss only goes to the ones you pick. Gojo wants you at level 50 before he says yes. Instant Kill works on Toji, Yuta, Mei Mei, Maki, Higuruma, Megumi and Sukuna.", Options = bossNames, Multi = true, AllowNone = true, Default = {} })
row("Toggle", Boss, "calBossAnyLevel", { Name = "Ignore Recommended Level", Desc = "Bosses want level 40 to 60. Off: waits until you reach the level the game recommends.", Default = false })
row("Toggle", Boss, "calBossHop", { Name = "Hop Servers", Desc = "A server pays each boss in full once per 30 minutes. When all your picked ones are done, joins a fresh server, restarts there with the same options and goes on.", Default = false })
label(Boss, "statusBoss", "Boss")
row("Toggle", Boss, "calHandover", { Name = "Sell Captives", Desc = "While Auto Farm fights curse users, picks downed ones up alive and takes them to the best paying buyer outside a safe zone instead of executing them.", Default = false })
label(Boss, "statusHandover", "Captive", "calHandover")
local Raid = JobsTab:Card({ Name = "Raids", Icon = "flame", Side = 2 })
row("Toggle", Raid, "calRaid", { Name = "Auto Raid", Desc = "Goes to the entrance, sets the difficulty, starts, fights every wave, leaves with the rewards and goes again. Comes before your other jobs.", Default = false })
row("Dropdown", Raid, "calRaidPick", { Name = "Raid", Desc = "Ton Room: 15 waves and Ogi, made for level 40. Finger Bearer Raid: 10 waves and the Finger Bearer, made for level 50. Cursed Warehouse: 10 waves. Disciplinary Pit and Star Religious Group: never end.", Options = { "Ton Room", "Finger Bearer Raid", "Disciplinary Pit", "Cursed Warehouse", "Star Religious Group" }, Default = "Disciplinary Pit" })
row("Dropdown", Raid, "calRaidGrade", { Name = "Difficulty", Desc = "Recommended follows your party's power. The Ton Room and the Finger Bearer Raid set their own.", Options = World.RAID_GRADES, Default = "Recommended" })
row("Slider", Raid, "calRaidLast", { Name = "Leave After Wave", Desc = "For the two raids that never end. 0 = stay until you fall. Every 5th wave brings a stronger one.", Min = 0, Max = 50, Step = 5, Default = 10 })
row("Toggle", Raid, "calRaidSkip", { Name = "Skip Breaks", Desc = "Votes to start the next wave early.", Default = false })
label(Raid, "statusRaid", "Status")
local TpTab = JobsPage:Tab({ Name = "Teleports" })
local function places(name, icon, side, flag, options, go)
local card = TpTab:Card({ Name = name, Icon = icon, Side = side })
row("Dropdown", card, flag, { Name = "Place", Options = options, Default = options[1] })
card:Button({ Name = "Go There", Desc = "Flies you there at your Travel Speed.", Text = "Go", Primary = true, Callback = function()
go(Core.value(flag, options[1]))
end })
return card
end
for i, group in ipairs({ "Towns & shops", "Bosses & mammoths" }) do
places(group, i == 1 and "home" or "swords", i, "calGo" .. i, World.names(group), function(name)
Errands.teleport(name, World.PLACES[group][name])
end)
end
places("Roam Areas", "mapPin", 1, "calGo3", Farm.AREAS, function(name)
local at = Farm.areaAt(name)
if at then
Errands.teleport(name, at)
end
end)
local Shr = TpTab:Card({ Name = "Shrines", Icon = "star", Side = 2 })
row("Toggle", Shr, "calShrines", { Name = "Unlock All Shrines", Desc = "Kneels at every shrine you don't know yet, so you can travel between them.", Default = false })
label(Shr, "statusShrines", "Shrines")
row("Dropdown", Shr, "calShrineTo", { Name = "Travel To", Options = {}, AllowNone = true })
Shr:Button({ Name = "Shrine Travel", Desc = "Kneels at the closest shrine you know and uses the game's own travel.", Text = "Travel", Callback = function()
for id, title in pairs(Errands.knownShrines()) do
if title == Core.value("calShrineTo") then
Errands.travel(id)
end
end
end })
local Vis = Window:Page({ Name = "Visuals", Icon = "eye", Section = "WORLD" })
local VisTab = Vis:Tab({ Name = "ESP" })
local Show = VisTab:Card({ Name = "Show", Icon = "eye" })
for _, kind in ipairs(World.ESP) do
row("Toggle", Show, kind.flag, { Name = kind.name, Default = false })
end
local Look = VisTab:Card({ Name = "Look", Icon = "settings", Side = 2 })
row("Slider", Look, "calEspRange", { Name = "Range", Desc = "Studs. The game only loads enemies about 380 studs around you.", Min = 100, Max = 6000, Step = 100, Default = 1000 })
row("Toggle", Look, "calEspOutline", { Name = "Outline", Desc = "Draws the body through walls. Roblox shows about 30 at once.", Default = false })
local Boss = VisTab:Card({ Name = "Bosses On This Server", Icon = "swords", Side = 2 })
label(Boss, "bossUp", "Up")
label(Boss, "bossBack", "Back in")
local Prog = Window:Page({ Name = "Progression", Icon = "arrowUp", Section = "PROGRESSION" })
local ProgTab = Prog:Tab({ Name = "Character" })
local Stats = ProgTab:Card({ Name = "Stat Points", Icon = "arrowUp" })
row("Toggle", Stats, "calStats", {
Name = "Auto Spend",
Desc = "Spends stat points as soon as you get them. Each stat stops at its cap for your grade (Grade 4 = 50); points left over wait for your next promotion.",
Default = false,
})
local stats = { "None", table.unpack(Progression.STATS) }
row("Dropdown", Stats, "calStat1", { Name = "First Stat", Desc = "Output 101 and 201 are big technique damage jumps; Intelligence adds EXP.", Options = stats, Default = "None" })
row("Dropdown", Stats, "calStat2", { Name = "Second Stat", Desc = "Next, when the first is at its cap.", Options = stats, Default = "None" })
row("Dropdown", Stats, "calStat3", { Name = "Third Stat", Desc = "Last, when the second is at its cap.", Options = stats, Default = "None" })
row("Dropdown", Stats, "calStatMode", {
Name = "Mode",
Desc = "Fill in order: the first stat to its cap, then the next. Even: one point at a time into the lowest picked stat.",
Options = { "Fill in order", "Even" },
Default = "Fill in order",
})
label(Stats, "statusStats", "Status")
local Tree = ProgTab:Card({ Name = "Skill Tree", Icon = "layers", Side = 2 })
row("Toggle", Tree, "calTree", {
Name = "Auto Buy",
Desc = "Buys upgrades with Curse Points as soon as you meet their level, Output and earlier-upgrade requirements, cheapest first.",
Default = false,
})
row("Dropdown", Tree, "calTreeMode", {
Name = "Buy",
Desc = "Picked upgrades: only the ones in the list. Anything I can buy: every upgrade you qualify for.",
Options = { "Picked upgrades", "Anything I can buy" },
Default = "Picked upgrades",
})
row("Dropdown", Tree, "calTreeList", {
Name = "Upgrades",
Desc = "Upgrades for your technique and the shared paths, by the level they unlock at.",
Options = Progression.NODES,
Multi = true,
AllowNone = true,
Default = {},
})
label(Tree, "statusTree", "Status")
local Codex = ProgTab:Card({ Name = "Codex", Icon = "feather" })
row("Toggle", Codex, "calCodex", {
Name = "Auto Claim",
Desc = "Claims finished codex entries for their EXP once a minute.",
Default = false,
})
label(Codex, "statusCodex", "Status")
local SurvTab = Prog:Tab({ Name = "Survival & Crafting" })
local Food = SurvTab:Card({ Name = "Eating", Icon = "coffee" })
local eat = row("Toggle", Food, "calEat", {
Name = "Auto Eat",
Desc = "Eats from your bag when hunger drops below the line, picking the smallest food that fills you. Starving drains health down to 30%.",
Default = false,
})
row("Slider", Food, "calEatBelow", { Name = "Eat Below", Desc = "Hunger out of 100.", Min = 5, Max = 95, Step = 5, Default = 40 })
label(Food, "statusEat", "Status")
row("Toggle", Food, "calFood", { Name = "Buy Food", Desc = "Hungry with no food left: goes to the nearest eatery and buys what fills you most for the money.", Default = false, Requires = eat })
row("Slider", Food, "calFoodCount", { Name = "Portions", Desc = "How many to buy per trip.", Min = 1, Max = 5, Step = 1, Default = 5, Requires = eat })
label(Food, "statusFood", "Shopping")
local Heal = SurvTab:Card({ Name = "Healing", Icon = "heart" })
row("Toggle", Heal, "calHeal", {
Name = "Auto Heal",
Desc = "Uses bandages, first aid kits or herbal salve when health drops below the line. Bandages and salve also stop bleeding.",
Default = false,
})
row("Slider", Heal, "calHealBelow", { Name = "Heal Below", Desc = "Health %.", Min = 10, Max = 90, Step = 5, Default = 50 })
label(Heal, "statusHeal", "Status")
local Craft = SurvTab:Card({ Name = "Crafting", Icon = "pickaxe", Side = 2 })
row("Toggle", Craft, "calCraft", {
Name = "Auto Craft",
Desc = "Crafts the picked recipes whenever you have the materials, one at a time. Weapons, charms and reinforcing need a smith and aren't listed.",
Default = false,
})
row("Dropdown", Craft, "calCraftList", {
Name = "Recipes",
Desc = "Refining and supplies.",
Options = Progression.RECIPES,
Multi = true,
AllowNone = true,
Default = {},
})
row("Slider", Craft, "calCraftKeepYen", { Name = "Yen To Keep", Desc = "Never spend yen below this on recipe fees.", Min = 0, Max = 50000, Step = 500, Default = 0 })
label(Craft, "statusCraft", "Status")
local MovePage = Window:Page({ Name = "Movement", Icon = "wind", Section = "MOVEMENT" })
local MoveTab = MovePage:Tab({ Name = "Movement" })
local function boost(card, flag, name, desc, max)
local on = row("Toggle", card, flag, { Name = name, Desc = desc, Default = false, Bind = false })
row("Slider", card, flag .. "X", { Name = name .. " Power", Desc = "Times the game's own speed.", Min = 1, Max = max, Step = 0.1, Default = 1.5, Unit = "x", Requires = on })
end
local Boosts = MoveTab:Card({ Name = "Boosts", Icon = "zap" })
boost(Boosts, "calSlide", "Slide Boost", "Faster slides and slide cancels. Slide with Left Alt while you sprint.", 2)
row("Toggle", Boosts, "calSlideLong", { Name = "Endless Slide", Desc = "You don't slow down for as long as you hold the slide key.", Default = false })
boost(Boosts, "calDash", "Dash Boost", "Longer, faster dashes on the ground and in the air. Perfect dodges keep their normal distance.", 4)
boost(Boosts, "calLeap", "Leap Boost", "The leap on G.", 3)
local Free = MoveTab:Card({ Name = "Limits", Icon = "shield" })
row("Toggle", Free, "calStamina", { Name = "Endless Stamina", Desc = "Slides and leaps cost no stamina.", Default = false })
row("Toggle", Free, "calNoWait", { Name = "No Cooldowns", Desc = "Slide and leap again right away. The dash is timed by the server.", Default = false })
local Run = MoveTab:Card({ Name = "Speed & Jump", Icon = "wind", Side = 2 })
boost(Run, "calRun", "Run Speed", "Walk and run faster.", 5)
row("Toggle", Run, "calInfJump", { Name = "Infinite Jump", Desc = "Jump again in the air, as often as you like.", Default = false, Bind = false })
local Air = MoveTab:Card({ Name = "Fly & Noclip", Icon = "feather", Side = 2 })
local flyOn = row("Toggle", Air, "calFly", { Name = "Fly", Desc = "Move keys fly where the camera looks, Space goes up, Left Ctrl goes down. Land before you turn it off.", Default = false, Bind = false })
row("Slider", Air, "calFlySpeed", { Name = "Fly Speed", Desc = "Studs per second.", Min = 20, Max = 300, Step = 10, Default = 100, Requires = flyOn })
row("Toggle", Air, "calNoclip", { Name = "Noclip", Desc = "Walk through walls.", Default = false, Bind = false })
if not Move.ready then
Boosts:Paragraph({ Name = "Not available", Text = "The game changed its movement code, so the boosts are off." })
end
local Misc = Window:Page({ Name = "Misc", Icon = "settings", Section = "MISC" })
local MiscTab = Misc:Tab({ Name = "Misc" })
local Srv = MiscTab:Card({ Name = "Servers", Icon = "server", Side = 2 })
row("Dropdown", Srv, "calServer", { Name = "Server", Desc = "City, players, mode and code.", Options = {}, AllowNone = true })
Srv:Button({ Name = "Refresh List", Text = "Refresh", Callback = World.refreshServers })
Srv:Button({ Name = "Join This Server", Text = "Join", Primary = true, Callback = function()
World.join(Core.value("calServer"))
end })
Srv:Button({ Name = "Join The Emptiest", Desc = "Same mode as this server.", Text = "Join", Callback = World.joinEmptiest })
label(Srv, "statusServers", "Status")
local Hook = MiscTab:Card({ Name = "Discord Alerts", Icon = "webhook", Side = 2 })
row("Toggle", Hook, "calHook", { Name = "Send Alerts", Desc = "Posts the alerts you picked in your own Discord channel.", Default = false })
row("Textbox", Hook, "calHookUrl", { Name = "Webhook Link", Desc = "In Discord: Edit Channel, Integrations, Webhooks, New Webhook, Copy Webhook URL.", Default = "", Placeholder = "https://discord.com/api/webhooks/..." })
row("Dropdown", Hook, "calHookEvents", { Name = "Alerts", Desc = "Only the picked ones are sent.", Options = World.ALERTS, Multi = true, AllowNone = true, Default = World.ALERTS })
Hook:Button({ Name = "Send A Test", Text = "Test", Locked = not PAID, Callback = World.testHook })
local Party = MiscTab:Card({ Name = "Party & Curses", Icon = "user" })
row("Toggle", Party, "calPartyAccept", { Name = "Accept Party Invites", Desc = "Joins every party you get invited to.", Default = false })
row("Toggle", Party, "calBossRoom", { Name = "Join Party Bosses", Desc = "Says yes when your party asks you into a boss room.", Default = false })
row("Toggle", Party, "calNamedCurse", { Name = "Answer Named Curses", Desc = "Gives Kuchisake and Aka Manto the answer that lets you go.", Default = false })
local Safe = MiscTab:Card({ Name = "Keep Running", Icon = "shield" })
row("Toggle", Safe, "calRejoin", { Name = "Auto Rejoin", Desc = "After a disconnect or a server restart: joins again, loads the same slot and goes on with the same options.", Default = false })
local auto = row("Toggle", Safe, "calAutoLoad", { Name = "Auto Load", Desc = "Skips the title screen: picks your slot and presses PLAY every time you open the game. Needs this script in your executor's auto-execute.", Default = false, Callback = function(v)
Start.save({ on = v == true })
end })
row("Dropdown", Safe, "calAutoSlot", { Name = "Slot", Options = { "Last Played", "Slot 1", "Slot 2", "Slot 3", "Slot 4" }, Default = "Last Played", Requires = auto, Callback = function(v)
Start.save({ pick = v })
end })
row("Toggle", Safe, "calReload", { Name = "Load Hub After Joining", Desc = "Starts this hub again on the next server with the same options on.", Default = false })
row("Toggle", Safe, "calLowGfx", { Name = "Low Graphics", Desc = "Lowest quality level and no shadows.", Default = false, Callback = World.lowGraphics })
row("Toggle", Safe, "calNoRender", { Name = "Black Screen", Desc = "Stops drawing the 3D world to save power while farming.", Default = false, Callback = World.noRender })
row("Toggle", Safe, "calAntiAfk", { Name = "Anti-AFK", Desc = "Stops Roblox's 20-minute idle kick.", Default = false })
row("Keybind", Safe, "calPanicKey", {
Name = "Panic Key",
Desc = "Press to turn everything off at once.",
Default = "End",
Callback = function()
Progression.stopAll()
Core.notify("Panic", "Everything is off.")
end,
})
return Window
end
function UI.refresh()
local function set(key, text)
local h = Core.H[key]
if h then
pcall(h.SetText, h, text)
end
end
local s = Core.G.status
set("homeLevel", string.format("%d · %s · EXP %d / %d", Core.num("Level"), tostring(Core.attr("GradeTitle", Core.attr("Grade", "?"))), Core.num("Exp"), Core.num("ExpNext")))
set("homePoints", string.format("%d stat · %d curse", Core.num("InvestmentPoints"), Core.num("CursePoints")))
local hum = Core.humanoid()
set("homeNeeds", string.format("%d / 100 · %s", Core.num("Hunger"), hum and string.format("%d / %d", hum.Health, hum.MaxHealth) or "-"))
set("homeYen", tostring(Core.num("Yen")))
local now = { yen = Core.num("Yen"), exp = Core.num("Exp"), next = Core.num("ExpNext"), level = Core.num("Level") }
local first = UI.first or { at = os.clock(), yen = now.yen, exp = 0 }
local last = UI.last or now
if now.level > last.level then
first.exp += math.max(last.next - last.exp, 0) + now.exp
else
first.exp += math.max(now.exp - last.exp, 0)
end
UI.first, UI.last = first, now
local t = os.clock() - first.at
local function rate(n)
return t < 60 and tostring(n) or string.format("%d · %d an hour", n, n / t * 3600)
end
set("homeNow", s.farm or "-")
set("homeTime", string.format("%d:%02d:%02d", t // 3600, t // 60 % 60, t % 60))
set("homeMade", rate(now.yen - first.yen))
set("homeExp", rate(first.exp))
set("homeSold", tostring(Core.G.sold or 0))
local pv = game.PlaceVersion
set("homeBuild", pv == Core.EXPECTED_VERSION and (pv .. " (tested)") or (pv .. " (untested; made for " .. Core.EXPECTED_VERSION .. ")"))
local skills = Farm.skillNames()
local sig = table.concat(skills, "|")
if sig ~= UI.skillSig and Core.H.calFarmSkills then
UI.skillSig = sig
pcall(Core.H.calFarmSkills.SetOptions, Core.H.calFarmSkills, skills)
end
local up, back = World.bossText()
set("bossUp", up)
set("bossBack", back)
local function options(flag, list)
local s2 = table.concat(list, "|")
if Core.H[flag] and UI[flag] ~= s2 then
UI[flag] = s2
pcall(Core.H[flag].SetOptions, Core.H[flag], list)
end
end
local shrines = {}
for _, title in pairs(Errands.knownShrines()) do
table.insert(shrines, title)
end
table.sort(shrines)
options("calShrineTo", shrines)
options("calServer", World.serverLabels or {})
local ignored = {}
for name in pairs(Defense.whitelist) do
table.insert(ignored, name)
end
table.sort(ignored)
options("calParryIgnored", ignored)
for key, field in pairs({ statusStats = "stats", statusTree = "tree", statusEat = "eat", statusFood = "food", statusHeal = "heal", statusCraft = "craft", statusCodex = "codex", statusFarm = "farm", statusDefense = "defense", statusPhone = "phone", statusKagemura = "kagemura", statusBank = "bank", statusRaid = "raid", statusPromote = "promote", statusQuest = "quest", statusGather = "gather", statusMend = "mend", statusHeads = "heads", statusFine = "fine", statusBoss = "boss", statusHandover = "handover", statusShrines = "shrines", statusServers = "servers" }) do
set(key, s[field] or "-")
end
end
end
do
if game.PlaceId ~= Core.PLACE_ID then
warn("[Calamity] not the Calamity place (PlaceId " .. tostring(game.PlaceId) .. "); continuing anyway")
end
if _G.__Calamity and _G.__Calamity.unload then
pcall(_G.__Calamity.unload)
end
local Window = UI.build()
Progression.init()
Farm.init()
Defense.init()
Errands.init()
World.init()
Move.init()
Stock.init()
World.restore()
do
local vu = game:GetService("VirtualUser")
local c = Core.LP.Idled:Connect(function()
if Core.toggle("calAntiAfk", false) then
pcall(function()
vu:CaptureController()
vu:ClickButton2(Vector2.new())
end)
end
end)
Core.addCleanup(function()
c:Disconnect()
end)
end
local errCount, tickAt = 0, 0
local hb = Core.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
if Core.G.unloaded or os.clock() - tickAt < 0.25 then
return
end
tickAt = os.clock()
local ok, err = pcall(UI.refresh)
if not ok and errCount < 5 then
errCount += 1
warn("[Calamity] loop error: " .. tostring(err))
end
end))
local cleaned = false
local function cleanup()
if cleaned then
return
end
cleaned = true
Core.G.unloaded = true
hb:Disconnect()
for _, fn in ipairs(Core.cleanups) do
pcall(fn)
end
if _G.__Calamity and _G.__Calamity.Window == Window then
_G.__Calamity = nil
end
end
Zentynal:OnUnload(cleanup)
_G.__Calamity = {
Window = Window,
Core = Core,
Progression = Progression,
Farm = Farm,
Defense = Defense,
Errands = Errands,
World = World,
unload = function()
pcall(function()
Zentynal:Unload()
end)
cleanup()
end,
}
end
