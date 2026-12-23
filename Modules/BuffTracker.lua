-- =========================================================================
--  OneUI — Modules/BuffTracker.lua
--  Suivi des buffs perso : ce qui manque, dit par des icônes.
--
--  *Forever* seulement (sa ligne du `.toc` l'écarte de retail) : les
--  consommables et les buffs de camp listés ici sont ceux de ce client.
--
--  ## Les buffs de classe : une case, un buff à la fois
--
--  Une seule case pour tous les buffs de classe que le personnage sait se
--  mettre. Elle montre le premier qui manque, dans l'ordre de `CLASS_BUFFS` —
--  du plus long au plus court : l'intelligence avant l'armure du mage, la
--  marque avant les épines du druide. Le buff posé, la case passe au suivant,
--  et disparaît quand tout est là. Un clic lance le buff montré sur soi.
--
--  ## L'arme du chaman et du voleur
--
--  Leur buff de classe est sur l'arme. Le joueur choisit, **par spé**
--  (principale ou secondaire) et par main, l'enchantement ou le poison
--  attendu ; « n'importe lequel » se contente de celui de la classe. La case
--  montre la main droite d'abord, puis la gauche. Le clic lance l'arme du
--  chaman, ou applique le poison des sacs sur la bonne main.
--
--  ## Le reste
--
--  Une case par catégorie : camp, enchantement d'arme (huile, pierre),
--  nourriture, flacon. Le suivi des buffs de groupe a été retiré en 3.12
--  (palier 24 de `Core/DB.lua`).
--
--  ## Les élixirs
--
--  Une case par élixir coché, parmi les élixirs de *Forever* (3.17).
--  Seul le dernier rang se choisit, mais n'importe quel rang le couvre.
--
--  Flacon et élixirs ne disparaissent pas quand leur buff tient : leur case
--  reste, grisée avec le temps restant, et porte dans son coin le nombre que
--  les sacs en tiennent. Elle ne bouge donc plus, et le stock se lit sans
--  ouvrir les sacs. Le clic boit le rang le plus fort des sacs.
--
--  Détail et sources des identifiants : `dev/docs/API_NOTES.md`.
--
--  Réversibilité (règle 6) : le cadre se cache, les abonnements tombent.
--  Rien n'est modifié dans le jeu, les auras ne sont que lues.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local U    = OUI.Util
local W    = OUI.Widgets
local L    = ns.L

local MODULE = "BuffTracker"

-- =========================================================================
--  Les buffs, par famille
-- =========================================================================

--- Fait un ensemble d'une liste d'identifiants.
---@param ids number[]
---@return table<number, boolean>
local function set(ids)
    local out = {}
    for i = 1, #ids do out[ids[i]] = true end
    return out
end

--- Réunit plusieurs listes d'identifiants en une seule.
---@return number[]
local function merge(...)
    local out = {}
    for i = 1, select("#", ...) do
        local list = select(i, ...)
        for j = 1, #list do out[#out + 1] = list[j] end
    end
    return out
end

-- Chaque liste va du meilleur rang au moins bon : le premier sort connu est
-- celui que le clic lance. Les versions de groupe viennent après.
local INTELLECT    = { 10157, 10156, 1461, 1460, 1459, 23028 }
local MAGE_ARMOR   = { 22783, 22782, 6117, 10220, 10219, 7320, 7302, 7301, 7300, 168 }
local FORTITUDE    = { 10938, 10937, 2791, 1245, 1244, 1243, 21564, 21562 }
local INNER_FIRE   = { 10952, 10951, 1006, 602, 7128, 588 }
local SPIRIT       = { 27841, 14819, 14818, 14752, 27681 }
local SHADOW_PROT  = { 10958, 10957, 976, 27683 }
local WILD         = { 9885, 9884, 8907, 5234, 6756, 5232, 1126, 21850, 21849 }
local THORNS       = { 9910, 9756, 8914, 1075, 782, 467 }
local DEMON_ARMOR  = { 11735, 11734, 11733, 1086, 706, 696, 687, 403619 }
local BATTLE_SHOUT = { 25289, 11551, 11550, 11549, 6192, 5242, 6673 }
local ASPECTS      = {
    25296, 14322, 14321, 14320, 14319, 14318, 13165, 13163, 5118, 13159,
    1299447, 1299446, 1299445, 13161, 20190, 20043,
}
local TRUESHOT     = { 20906, 20905, 19506, 1299348, 1299346 }

local KINGS     = { 20217, 25898 }
local MIGHT     = { 25291, 19838, 19837, 19836, 19835, 19834, 19740, 25916, 25782 }
local WISDOM    = { 25290, 19854, 19853, 19852, 19850, 19742, 25918, 25894 }
local SALVATION = { 1038, 25895 }
local LIGHT     = { 19979, 19978, 19977, 25890 }
local SANCTUARY = { 20914, 20913, 20912, 20911, 25899 }

local DEVOTION      = { 10293, 10292, 10291, 1032, 643, 10290, 465 }
local RETRIBUTION   = { 10301, 10300, 10299, 10298, 7294 }
local CONCENTRATION = { 19746 }
local SANCTITY      = { 20218 }
local SHADOW_AURA   = { 19896, 19895, 19876 }
local FROST_AURA    = { 19898, 19897, 19888 }
local FIRE_AURA     = { 19900, 19899, 19891 }

--- Une liste qui réunit plusieurs sorts différents porte son propre libellé :
--- le nom de son premier sort ne parlerait que de lui.
---@param list table
---@param title string
---@return table
local function titled(list, title)
    list.title = title
    return list
end

--- Les buffs de classe, **du plus long au plus court** : la case montre le
--- premier qui manque. N'importe quel rang, lancé par n'importe qui, en
--- valide un. Une aura de paladin ou un aspect ne s'arrête jamais : ils
--- passent devant.
local CLASS_BUFFS = {
    MAGE    = { INTELLECT, titled(MAGE_ARMOR, "Buff tracker armor") },
    PRIEST  = { FORTITUDE, SPIRIT, SHADOW_PROT, INNER_FIRE },
    DRUID   = { WILD, THORNS },
    PALADIN = {
        titled(merge(DEVOTION, RETRIBUTION, CONCENTRATION, SANCTITY, SHADOW_AURA, FROST_AURA, FIRE_AURA),
               "Buff tracker aura"),
        titled(merge(KINGS, MIGHT, WISDOM, LIGHT, SALVATION, SANCTUARY), "Buff tracker blessing"),
    },
    WARLOCK = { DEMON_ARMOR },
    WARRIOR = { BATTLE_SHOUT },
    HUNTER  = { titled(ASPECTS, "Buff tracker aspect"), TRUESHOT },
}

--- Les classes dont le buff est **sur l'arme**. Chaque famille porte ses
--- enchantements (pour la reconnaître) et ses sorts ou ses objets (pour la
--- poser). `cast` : le clic lance le sort du chaman ; le voleur applique un
--- poison des sacs. `known` dit si le personnage sait faire.
local CLASS_WEAPON = {
    SHAMAN = {
        key      = "shaman",
        cast     = true,
        families = {
            { key = "rockbiter",   label = "Weapon rockbiter",
              spells   = { 16316, 16315, 16314, 10399, 8019, 8018, 8017 },
              enchants = set({ 29, 6, 1, 503, 1663, 683, 1664, 7568 }) },
            { key = "flametongue", label = "Weapon flametongue",
              spells   = { 16342, 16341, 16339, 8030, 8027, 8024 },
              enchants = set({ 5, 4, 3, 523, 1665, 1666, 7567 }) },
            { key = "frostbrand",  label = "Weapon frostbrand",
              spells   = { 16356, 16355, 10456, 8038, 8033 },
              enchants = set({ 2, 12, 524, 1667, 1668, 7566 }) },
            { key = "windfury",    label = "Weapon windfury",
              spells   = { 16362, 10486, 8235, 8232 },
              enchants = set({ 283, 284, 525, 1669, 7569 }) },
        },
    },
    ROGUE = {
        key      = "rogue",
        cast     = false,
        known    = { 2842 },
        families = {
            { key = "instant",   label = "Poison instant",
              items    = { 8928, 8927, 8926, 6950, 6949, 6947 },
              enchants = set({ 323, 324, 325, 623, 624, 625 }) },
            { key = "deadly",    label = "Poison deadly",
              items    = { 20844, 8985, 8984, 2893, 2892 },
              enchants = set({ 7, 8, 626, 627, 2630 }) },
            { key = "crippling", label = "Poison crippling",
              items    = { 3776, 3775 },
              enchants = set({ 22, 603 }) },
            { key = "mind",      label = "Poison mind",
              items    = { 9186, 6951, 5237 },
              enchants = set({ 35, 23, 643 }) },
            { key = "wound",     label = "Poison wound",
              items    = { 10922, 10921, 10920, 10918 },
              enchants = set({ 703, 704, 705, 706 }) },
        },
        -- Poisons propres à Forever, de famille inconnue : ils valident
        -- « n'importe lequel ».
        extra = set({ 7254, 7255, 7256, 7542, 7651 }),
    },
}

--- Pour chaque classe à arme : tous ses enchantements, et ses sorts.
for _, weapon in pairs(CLASS_WEAPON) do
    weapon.all = {}
    local spells = {}
    for i = 1, #weapon.families do
        local family = weapon.families[i]
        for id in pairs(family.enchants) do weapon.all[id] = true end
        if family.spells then
            for j = 1, #family.spells do spells[#spells + 1] = family.spells[j] end
        end
    end
    for id in pairs(weapon.extra or {}) do weapon.all[id] = true end
    weapon.known = weapon.known or spells
end

-- =========================================================================
--  Camp, armes et consommables
-- =========================================================================

--- Les auras du camp : son récapitulatif, et celle de chaque objet. Une seule
--- suffit.
local CAMP_AURAS = set({
    1229741,
    1230124, 1230098, 1230587, 1230172, 1230164, 1230653, 1229513, 1229519,
    1229718, 1230552,
})

local EARTH    = { 25362, 10441, 8163, 8162, 8076 }   -- Force de la Terre (totem)
local CRITICAL = { 24907, 24932 }                      -- Sélénien, Chef de la meute

--- Chaque objet de camp, dans l'ordre où on le cherche dans les sacs, et le
--- buff de classe qui fait le même effet. N'importe quel rang de ce buff couvre
--- l'objet, qu'il soit plus fort ou plus faible.
local CAMP_OBJECTS = {
    { items = { 279968 },         spells = FORTITUDE },   -- trousse
    { items = { 279967 },         spells = KINGS },       -- bocal
    { items = { 279956 },         spells = WISDOM },      -- puits de mana
    { items = { 279944 },         spells = EARTH },       -- meule
    { items = { 279960 },         spells = MIGHT },       -- magnétite
    { items = { 279976 },         spells = WILD },        -- luth
    { items = { 279962 },         spells = INTELLECT },   -- bougie
    { items = { 279979 },         spells = CRITICAL },    -- chaise
    { items = { 279972, 279973 }, spells = SPIRIT },      -- bannière
}

--- Les objets de camp, pour l'icône et le clic, dans l'ordre où on les cherche.
local CAMP_ITEMS = {}
for i = 1, #CAMP_OBJECTS do
    local items = CAMP_OBJECTS[i].items
    for j = 1, #items do CAMP_ITEMS[#CAMP_ITEMS + 1] = items[j] end
end

--- Huiles d'enchanteur et pierres de forgeron : seules à valider la catégorie
--- Enchantement d'arme. Ni poison, ni arme de chaman, ni huile d'alchimiste.
local WEAPON_ENCHANTS = set({
    2623, 2624, 2625, 2626, 2627, 2628, 2629, 2685,         -- huiles
    40, 13, 14, 483, 1643, 2506, 2684, 7098,                -- à aiguiser
    19, 20, 21, 484, 1703,                                  -- à lester
})

--- Huiles d'enchanteur, puis pierres de forgeron, du meilleur au moins bon.
--- Les versions bénie et consacrée, réservées aux morts-vivants, passent après.
local OILS       = { 20749, 20748, 20750, 20747, 20746, 20745, 20744, 23123 }
local SHARPENING = { 18262, 12404, 7964, 2871, 2863, 2862, 23122 }
local WEIGHT     = { 12643, 7965, 3241, 3240, 3239 }

--- Sous-classes d'arme que chaque pierre accepte. Pour les armes de pugilat,
--- les deux.
local TAKES_SHARPENING = set({ 0, 1, 6, 7, 8, 13, 15 })  -- haches, armes d'hast, épées, dagues
local TAKES_WEIGHT     = set({ 4, 5, 10, 13 })           -- masses, bâtons

local MAIN_HAND = 16
local OFF_HAND  = 17

--- « Bien nourri », dans toutes ses variantes de ce client.
local FOOD_AURAS = set({
    1248406, 1248420, 1248421, 1248422, 1248688, 1249519, 1249520, 1249521,
    1249523, 1225779, 1294007, 1319310,
    19705, 19706, 19708, 19709, 19710, 19711, 24799, 24870, 25694, 25941,
    25661, 18125,
})

--- Les plats qui donnent « Bien nourri », du plus nourrissant au moins
--- nourrissant.
local FOOD_ITEMS = {
    21023, 238638, 13935, 250067, 250070, 250069, 13933, 13934, 13932, 250075,
    250068, 20452, 250066, 250071, 250072, 13810, 16971, 13927, 12212, 12218,
    13931, 250076, 18254, 250065, 17222, 6887, 18045, 287973, 4457, 250074,
    274971, 6038, 250078, 20074, 12215, 13851, 8364, 274976, 250073, 12216,
    3728, 3664, 3665, 5527, 3666, 3727, 5480, 12209, 4592, 12214, 12210, 21217,
    1017, 3729, 2685, 3726, 3220, 250080, 12213, 2684, 2683, 5479, 3662, 2687,
    268912, 268913, 724, 1082, 787, 21072, 250077, 2888, 6290, 11584, 7807,
    7808, 2682, 12224, 17198, 17197, 6888, 5472, 7806, 3663, 263512, 5095,
    2681, 5474, 263509, 6890, 2680, 5477, 250079,
}

--- L'aura qui donne son nom à toutes les autres : son nom, dans la langue du
--- client, reconnaît un plat que la liste ci-dessus n'aurait pas.
local WELL_FED = 19705

--- Les flacons, un réglage chacun (`"flask" .. key`). Un seul flacon tient à
--- la fois : une seule case, couverte par n'importe lequel des flacons cochés.
local FLASKS = {
    { key = "Titans",            items = { 13510 } },
    { key = "SupremePower",      items = { 13512 } },
    { key = "DistilledWisdom",   items = { 13511 } },
    { key = "Chromatic",         items = { 13513 } },
    { key = "Petrification",     items = { 13506 } },
    { key = "NaturalAccuracy",   items = { 274273 } },
    { key = "NaturalAggression", items = { 274274 } },
    { key = "NaturalPrecision",  items = { 274275 } },
    { key = "NaturalSwiftness",  items = { 274276 } },
}
for i = 1, #FLASKS do FLASKS[i].label = "Flask " .. FLASKS[i].key end

--- Les flacons résolus : sort ou nom de l'aura -> clé du flacon.
local flasks = { ids = {}, names = {}, pending = {} }
for i = 1, #FLASKS do flasks.pending[FLASKS[i].items[1]] = FLASKS[i].key end

--- Les élixirs de *Forever* de niveau 40 ou plus, un réglage chacun
--- (`"elixir" .. key`), rangés par groupe d'options : en dessous, leurs
--- valeurs ne comptent plus en fin de jeu. Sur *Forever*, la caractéristique
--- d'un élixir ne se cumule pas avec le buff de classe du même nom (guide
--- Wowhead du chaman élémentaire) : Esprit et Robustesse supérieurs, doublons
--- d'Esprit divin et de Robustesse, ne sont pas proposés. Seul ce dernier rang se choisit ;
--- `items` va de lui aux rangs inférieurs, et n'importe lequel valide la
--- case. Le clic boit le meilleur des sacs.
local ELIXIRS = {
    { group = "physical", key = "Mongoose",     items = { 13452 }, crit = true },
    { group = "physical", key = "Cunning",      items = { 250328 } },
    { group = "physical", key = "Strength",     items = { 9206, 250349, 3391, 2454 } },
    { group = "physical", key = "BruteForce",   items = { 13453 } },
    { group = "physical", key = "Grizzly",      items = { 250351 }, crit = true },
    { group = "physical", key = "Ferocity",     items = { 250350 } },
    { group = "physical", key = "Demonslaying", items = { 9224 } },

    { group = "spell",    key = "Arcane",       items = { 13454, 9155, 250342, 247754 } },
    { group = "spell",    key = "Fire",         items = { 21546, 6373 } },
    { group = "spell",    key = "Shadow",       items = { 9264 } },
    { group = "spell",    key = "Nature",       items = { 250343 } },
    { group = "spell",    key = "Owl",          items = { 250337 }, crit = true },

    { group = "heal",     key = "Cleric",       items = { 250333, 250332, 250331, 250330 } },
    { group = "heal",     key = "Mageblood",    items = { 250341, 20007, 250340, 250339 } },
    { group = "heal",     key = "Whale",        items = { 250348 }, crit = true },
    { group = "heal",     key = "Sages",        items = { 250338 }, crit = true },

    { group = "defense",  key = "Defense",      items = { 13445, 8951, 3389, 5997 } },
    { group = "defense",  key = "TrollsBlood",  items = { 20004, 3826, 3388, 3382 } },
    { group = "defense",  key = "Phalanx",      items = { 250329 } },
    { group = "defense",  key = "WickedRegen",  items = { 250336 } },
}
for i = 1, #ELIXIRS do ELIXIRS[i].label = "Elixir " .. ELIXIRS[i].key end

--- Les élixirs résolus : sort ou nom de l'aura -> clé de l'élixir.
local elixirs = { ids = {}, names = {}, pending = {} }
for i = 1, #ELIXIRS do
    local items = ELIXIRS[i].items
    for j = 1, #items do elixirs.pending[items[j]] = ELIXIRS[i].key end
end

--- Les potions de *Forever* (niveau 40 ou plus, plus Action libre et
--- Restauration, qui servent en raid quel que soit leur niveau), un réglage
--- chacune (`"potion" .. key`). Même règle de rangs que les élixirs. Une potion
--- à buff se grise le temps du buff ; toutes se grisent aussi pendant la
--- recharge commune des potions. Identifiants : `dev/docs/API_NOTES.md`.
local POTIONS = {
    { group = "combat",     key = "Spellblasting", items = { 250937, 250936, 250935 } },
    { group = "combat",     key = "Frenzy",        items = { 250943, 250942, 250941 } },
    { group = "combat",     key = "Menders",       items = { 250949, 250948, 250947 } },
    { group = "combat",     key = "MightyRage",    items = { 13442 } },
    { group = "combat",     key = "ElementalPurging", items = { 250954 } },
    { group = "combat",     key = "BeastSlaying",  items = { 250955 } },

    { group = "protection", key = "Stoneshield",   items = { 13455, 4623 } },
    { group = "protection", key = "FireProt",      items = { 13457 } },
    { group = "protection", key = "FrostProt",     items = { 13456 } },
    { group = "protection", key = "NatureProt",    items = { 13458 } },
    { group = "protection", key = "ShadowProt",    items = { 13459 } },
    { group = "protection", key = "ArcaneProt",    items = { 13461 } },
    { group = "protection", key = "HolyProt",      items = { 13460 } },

    { group = "restore",    key = "Healing",       items = { 13446, 3928 } },
    { group = "restore",    key = "DiscoloredHealing", items = { 241650, 247242 } },
    { group = "restore",    key = "Mana",          items = { 13444, 13443, 6149 } },
    { group = "restore",    key = "Rejuvenation",  items = { 18253 } },
    { group = "restore",    key = "DreamlessSleep", items = { 20002, 12190 } },

    { group = "utility",    key = "FreeAction",    items = { 5634 } },
    { group = "utility",    key = "LivingAction",  items = { 20008 } },
    { group = "utility",    key = "Invulnerability", items = { 3387 } },
    { group = "utility",    key = "Restorative",   items = { 9030 } },
    { group = "utility",    key = "Purification",  items = { 13462 } },
}
for i = 1, #POTIONS do POTIONS[i].label = "Potion " .. POTIONS[i].key end

--- Les potions résolues : sort ou nom de l'aura -> clé de la potion.
local potions = { ids = {}, names = {}, pending = {} }
for i = 1, #POTIONS do
    local items = POTIONS[i].items
    for j = 1, #items do potions.pending[items[j]] = POTIONS[i].key end
end

--- Résout les objets d'une liste dont le client ne connaissait pas encore le
--- sort : chaque sort et chaque nom reçoit la valeur de son objet.
---@param entry table
local function resolveInto(entry)
    for item, value in pairs(entry.pending) do
        local name, spellID = C_Item.GetItemSpell(item)
        if name and spellID then
            entry.names[name] = value
            entry.ids[spellID] = value
            entry.pending[item] = nil
        elseif C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(item)
        end
    end
end

--- Résout flacons et élixirs. Un objet absent du cache se demande, et revient
--- par `GET_ITEM_INFO_RECEIVED`.
local function resolveItems()
    if not (C_Item and C_Item.GetItemSpell) then return end
    resolveInto(flasks)
    resolveInto(elixirs)
    resolveInto(potions)
end

-- =========================================================================
--  Ce que le personnage connaît et porte
-- =========================================================================

--- Liste -> premier sort connu, ou `false`. Mémorisé jusqu'au prochain
--- changement de sorts : certaines listes comptent une vingtaine de rangs.
local knownCache = {}

---@param spells number[]
---@return number|nil
local function firstKnown(spells)
    local cached = knownCache[spells]
    if cached ~= nil then return cached or nil end

    local known = IsPlayerSpell or IsSpellKnown
    ---@type number|false
    local spell = false
    if known then
        for i = 1, #spells do
            if known(spells[i]) then
                spell = spells[i]
                break
            end
        end
    end

    knownCache[spells] = spell
    return spell or nil
end

--- L'objet de cette liste présent dans les sacs, s'il y en a un.
---@param items number[]
---@return number|nil
local function firstOwned(items)
    if not (C_Item and C_Item.GetItemCount) then return nil end

    for i = 1, #items do
        if C_Item.GetItemCount(items[i]) > 0 then return items[i] end
    end
    return nil
end

--- La main gauche tient-elle une arme, et non un bouclier ou un objet ?
---@return boolean
local function offHandWeapon()
    local off = GetInventoryItemID("player", OFF_HAND)
    if not (off and C_Item and C_Item.GetItemInfoInstant) then return false end
    local weaponClass = Enum and Enum.ItemClass and Enum.ItemClass.Weapon or 2
    return select(6, C_Item.GetItemInfoInstant(off)) == weaponClass
end

--- La spé active : 1 pour la principale, 2 pour la secondaire. Un client
--- sans double spé n'a que la première.
---@return number
local function talentGroup()
    local group
    if GetActiveTalentGroup then
        group = GetActiveTalentGroup()
    elseif C_SpecializationInfo and C_SpecializationInfo.GetActiveSpecGroup then
        group = C_SpecializationInfo.GetActiveSpecGroup()
    end
    return group == 2 and 2 or 1
end

-- =========================================================================
--  Lecture
-- =========================================================================

--- Sorts actifs sur le joueur, de la lecture en cours (règle 7).
local active = {}

---@param spells number[]
---@return boolean
local function anyActive(spells)
    for i = 1, #spells do
        if active[spells[i]] then return true end
    end
    return false
end

--- Clé de case -> couverte. Conservé d'une lecture à l'autre : une lecture
--- que le client refuse ne doit rien changer à ce qui est affiché.
local covered = {}

--- Le buff de classe à montrer, et ce que l'arme attend : `{ hand, family }`
--- (`family` absent : n'importe lequel de la classe). Même conservation.
local classNext
local weaponNeed

--- Table de travail d'une lecture (règle 7).
local found = {}

--- Clé de case -> instant (`GetTime()`) où finit son buff, pour le décompte
--- des flacons et élixirs. Même conservation que `covered`.
local ends, endsFound = {}, {}

--- Sort actif -> instant où il finit, de la lecture en cours.
local activeEnds = {}

--- Le buff de classe qui tombera le premier quand rien ne manque : la case
--- le montre, grisé, avec son décompte. Même conservation que `classNext`.
local classHeld

--- Quand finit le premier rang actif de cette liste ?
---@param spells number[]
---@return number|nil
local function listEnd(spells)
    for i = 1, #spells do
        if activeEnds[spells[i]] then return activeEnds[spells[i]] end
    end
    return nil
end

--- Quand finit l'enchantement temporaire accepté qui tombera le premier, des
--- deux mains. L'ancienne `GetWeaponEnchantInfo()` donne le temps restant en
--- millisecondes, main par main ; sans elle, pas de décompte.
---@param wanted table  ensemble d'enchantements acceptés
---@return number|nil
local function weaponEnd(wanted)
    if not GetWeaponEnchantInfo then return nil end
    local hasMain, mainLeft, _, mainID, hasOff, offLeft, _, offID = GetWeaponEnchantInfo()
    if U.IsSecret(mainLeft) or U.IsSecret(offLeft) or U.IsSecret(mainID) or U.IsSecret(offID) then
        return nil
    end
    local left
    if U.IsTrue(hasMain) and mainID and wanted[mainID] and mainLeft then left = mainLeft end
    if U.IsTrue(hasOff) and offID and wanted[offID] and offLeft and (not left or offLeft < left) then
        left = offLeft
    end
    return left and left > 0 and GetTime() + left / 1000 or nil
end

--- Retient la fin d'un buff ; le plus long l'emporte quand deux comptent.
---@param key string
---@param aura table
local function noteEnd(key, aura)
    local time = aura.expirationTime
    if U.IsSecret(time) or not time or time <= 0 then return end
    if not endsFound[key] or time > endsFound[key] then endsFound[key] = time end
end

--- Enchantements temporaires de chaque main, de la lecture en cours.
local handMain, handOff = {}, {}

--- Un objet de camp des sacs est-il déjà couvert par son buff de classe ?
---@return boolean
local function campEquivalent()
    for i = 1, #CAMP_OBJECTS do
        local object = CAMP_OBJECTS[i]
        if firstOwned(object.items) and anyActive(object.spells) then return true end
    end
    return false
end

--- Range les enchantements d'un emplacement d'arme dans `into`.
---@param slot number
---@param into table
---@return boolean read  faux si le client a rendu une valeur secrète
local function slotEnchants(slot, into)
    for _, enchant in pairs(C_Item.GetWeaponEnchantInfo(slot) or {}) do
        local id = enchant.enchantID
        if U.IsSecret(id) then return false end
        if U.IsTrue(enchant.hasEnchant) and id then into[id] = true end
    end
    return true
end

--- Les emplacements d'arme du client, dans l'ordre de leurs valeurs : la
--- main droite d'abord.
---@return table
local function weaponSlots()
    local slots = {}
    for name, value in pairs(Enum.WeaponSlot) do slots[#slots + 1] = { name = name, value = value } end
    table.sort(slots, function(a, b) return a.value < b.value end)
    return slots
end

--- Relit les enchantements temporaires, main par main.
---
--- Sur *Forever*, `C_Item.GetWeaponEnchantInfo(slot)` les rend par
--- emplacement (`Enum.WeaponSlot`). La main se reconnaît au nom de
--- l'emplacement ; un nom qui ne dit rien laisse l'ordre décider — la
--- première valeur est la main droite. Sans cette API, l'ancienne
--- `GetWeaponEnchantInfo()` rend les deux mains d'un coup.
---@return boolean read
local function readHands()
    wipe(handMain)
    wipe(handOff)

    if C_Item and C_Item.GetWeaponEnchantInfo and Enum and Enum.WeaponSlot then
        local slots = weaponSlots()
        for i = 1, #slots do
            local name = slots[i].name
            local into = (name:find("Off") and handOff) or (name:find("Main") and handMain)
                or (i == 1 and handMain) or (i == 2 and handOff) or nil
            if into and not slotEnchants(slots[i].value, into) then return false end
        end
        return true
    end

    if GetWeaponEnchantInfo then
        local hasMain, _, _, mainID, hasOff, _, _, offID = GetWeaponEnchantInfo()
        if U.IsSecret(mainID) or U.IsSecret(offID) then return false end
        if U.IsTrue(hasMain) and mainID then handMain[mainID] = true end
        if U.IsTrue(hasOff) and offID then handOff[offID] = true end
    end
    return true
end

---@param enchants table
---@param wanted table  ensemble d'enchantements acceptés
---@return boolean
local function handHas(enchants, wanted)
    for id in pairs(enchants) do
        if wanted[id] then return true end
    end
    return false
end

--- La famille choisie pour cette main dans la spé active, ou `nil` pour
--- « n'importe laquelle ».
---@param mod table
---@param weapon table
---@param hand string  "Main" ou "Off"
---@return table|nil
local function chosenFamily(mod, weapon, hand)
    local choice = mod:Get(weapon.key .. hand .. talentGroup())
    for i = 1, #weapon.families do
        if weapon.families[i].key == choice then return weapon.families[i] end
    end
    return nil
end

--- Ce que l'arme de la classe attend encore : la main droite d'abord.
---@param mod table
---@param weapon table
---@return table|nil
local function readWeaponNeed(mod, weapon)
    local hands = {
        { slot = MAIN_HAND, key = "Main", enchants = handMain, worn = GetInventoryItemID("player", MAIN_HAND) },
        { slot = OFF_HAND,  key = "Off",  enchants = handOff,  worn = offHandWeapon() },
    }
    for i = 1, #hands do
        local hand = hands[i]
        if hand.worn then
            local family = chosenFamily(mod, weapon, hand.key)
            if not handHas(hand.enchants, family and family.enchants or weapon.all) then
                return { hand = hand.slot, family = family }
            end
        end
    end
    return nil
end

--- Le client accepte-t-il qu'on lise les buffs en ce moment ? Il les rend
--- secrets par moments (en combat notamment), et `GetBuffDataByIndex` lève
--- alors une erreur au lieu de répondre (relevé en jeu sur *Forever*). On
--- demande d'abord ; on ne lit pas.
---@return boolean
local function aurasReadable()
    if not (C_UnitAuras and C_UnitAuras.GetBuffDataByIndex) then return false end
    if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then
        return false
    end
    return true
end

--- Un buff du joueur, ou `nil`. Le second retour dit si la lecture a été
--- refusée : un refus n'est pas « plus de buffs », il interrompt la lecture.
---@param index number
---@return table|nil aura, boolean refused
local function buffAt(index)
    local ok, aura = pcall(C_UnitAuras.GetBuffDataByIndex, "player", index)
    if not ok then return nil, true end
    return aura, false
end

--- Relit les buffs du joueur. Une valeur secrète interrompt la lecture sans
--- rien publier : conclure sur une liste incomplète ferait clignoter les
--- icônes.
---@param mod table
---@return boolean read
local function scanPlayer(mod)
    if not aurasReadable() then return false end

    wipe(found)
    wipe(active)
    wipe(activeEnds)
    wipe(endsFound)
    local wellFed = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(WELL_FED)

    local index = 1
    local aura, refused = buffAt(index)
    if refused then return false end
    while aura do
        local spellID, name = aura.spellId, aura.name
        if U.IsSecret(spellID) or U.IsSecret(name) then return false end

        if spellID then
            active[spellID] = true
            local time = aura.expirationTime
            if not U.IsSecret(time) and time and time > 0 then activeEnds[spellID] = time end
        end
        if FOOD_AURAS[spellID] or (wellFed and name == wellFed) then
            found.food = true
            noteEnd("food", aura)
        end
        if CAMP_AURAS[spellID] then
            found.camp = true
            noteEnd("camp", aura)
        end
        if flasks.ids[spellID] or flasks.names[name] then
            found.flask = true
            noteEnd("flask", aura)
        end
        local elixir = elixirs.ids[spellID] or elixirs.names[name]
        if elixir then
            found["elixir" .. elixir] = true
            noteEnd("elixir" .. elixir, aura)
        end
        local potion = potions.ids[spellID] or potions.names[name]
        if potion then
            found["potion" .. potion] = true
            noteEnd("potion" .. potion, aura)
        end

        index = index + 1
        aura, refused = buffAt(index)
        if refused then return false end
    end

    if not readHands() then return false end

    found.weapon = handHas(handMain, WEAPON_ENCHANTS) or handHas(handOff, WEAPON_ENCHANTS)
    found.camp   = found.camp or campEquivalent()
    endsFound.weapon = weaponEnd(WEAPON_ENCHANTS)

    local class  = UnitClassBase("player")
    local weapon = CLASS_WEAPON[class]
    if weapon then
        weaponNeed = readWeaponNeed(mod, weapon)
        found.classWeapon = weaponNeed == nil
        endsFound.classWeapon = weaponEnd(weapon.all)
    end

    -- Le premier buff de classe connu qui manque, dans l'ordre de la liste ;
    -- quand rien ne manque, celui qui tombera le premier, pour son décompte.
    classNext, classHeld = nil, nil
    local lists = CLASS_BUFFS[class] or {}
    for i = 1, #lists do
        if firstKnown(lists[i]) and not anyActive(lists[i]) then
            classNext = lists[i]
            break
        end
    end
    if not classNext then
        for i = 1, #lists do
            local finish = firstKnown(lists[i]) and listEnd(lists[i])
            if finish and (not endsFound.classBuff or finish < endsFound.classBuff) then
                endsFound.classBuff = finish
                classHeld = lists[i]
            end
        end
    end
    found.classBuff = classNext == nil

    wipe(covered)
    for key, value in pairs(found) do covered[key] = value end
    wipe(ends)
    for key, value in pairs(endsFound) do ends[key] = value end
    return true
end

-- =========================================================================
--  Les clics
-- =========================================================================

---@param spells number[]
---@return table|nil
local function castAction(spells)
    local spell = firstKnown(spells)
    return spell and { type = "spell", spell = spell, unit = "player" } or nil
end

--- Le meilleur objet des sacs que l'arme en main accepte.
---@return number|nil
local function weaponEnchantItem()
    if not (C_Item and C_Item.GetItemCount and C_Item.GetItemInfoInstant) then return nil end

    local weapon = GetInventoryItemID("player", MAIN_HAND)
    if not weapon then return nil end

    local subclass = select(7, C_Item.GetItemInfoInstant(weapon))
    return firstOwned(OILS)
        or (TAKES_SHARPENING[subclass] and firstOwned(SHARPENING))
        or (TAKES_WEIGHT[subclass] and firstOwned(WEIGHT))
        or nil
end

--- Combien les sacs en tiennent, tous objets de la liste confondus.
---@param items number[]
---@return number
local function ownedCount(items)
    if not (C_Item and C_Item.GetItemCount) then return 0 end
    local total = 0
    for i = 1, #items do total = total + (C_Item.GetItemCount(items[i]) or 0) end
    return total
end

--- Combien les sacs tiennent d'huiles, de pierres et de lests que l'arme en
--- main accepte : ce que le clic peut encore poser.
---@return number
local function weaponEnchantCount()
    if not (C_Item and C_Item.GetItemInfoInstant) then return 0 end
    local weapon = GetInventoryItemID("player", MAIN_HAND)
    local subclass = weapon and select(7, C_Item.GetItemInfoInstant(weapon))
    local total = ownedCount(OILS)
    if TAKES_SHARPENING[subclass] then total = total + ownedCount(SHARPENING) end
    if TAKES_WEIGHT[subclass] then total = total + ownedCount(WEIGHT) end
    return total
end

--- Un objet des sacs, appliqué sur l'arme d'un emplacement.
---@param item number|nil
---@param slot number
---@return table|nil
local function applyItemAction(item, slot)
    if not item then return nil end
    return { type = "macro", macrotext = ("/use item:%d\n/use %d"):format(item, slot) }
end

--- Le clic sur le buff de camp : pose l'objet de camp des sacs.
---@return table|nil
local function campAction()
    local item = firstOwned(CAMP_ITEMS)
    return item and { type = "macro", macrotext = ("/use item:%d"):format(item) } or nil
end

--- Le meilleur plat des sacs que le personnage a le niveau de manger. Un plat
--- dont le client ne connaît pas encore le niveau est tenté quand même.
---@return number|nil
local function foodItem()
    if not (C_Item and C_Item.GetItemCount) then return nil end

    local level = UnitLevel("player")
    for i = 1, #FOOD_ITEMS do
        local item = FOOD_ITEMS[i]
        if C_Item.GetItemCount(item) > 0 then
            local minLevel = C_Item.GetItemInfo and select(5, C_Item.GetItemInfo(item))
            if not minLevel or minLevel <= level then return item end
        end
    end
    return nil
end

--- Le clic sur la nourriture : mange le plat choisi.
---@return table|nil
local function foodAction()
    local item = foodItem()
    return item and { type = "macro", macrotext = ("/use item:%d"):format(item) } or nil
end

-- =========================================================================
--  Les cases
-- =========================================================================

---@param spell number|nil
---@return any
local function spellIcon(spell)
    return spell and C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(spell)
end

---@param item number|nil
---@return any
local function itemIcon(item)
    return item and C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(item)
end

---@param spell number
---@param fallback string
---@return string
local function spellTitle(spell, fallback)
    local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spell)
    return name or fallback
end

--- Seuils du stock affiché dans le coin : vert à partir de ce nombre, jaune
--- en dessous, rouge à zéro. Une huile ou une pierre dure une demi-heure,
--- trois suffisent à une soirée ; il faut dix potions ou plats pour la même.
local STOCK_WARN        = 10
local WEAPON_STOCK_WARN = 3

--- Les catégories après le buff de classe : leur clé, le réglage qui les
--- suit, leur libellé, leur image et leur clic.
local CATEGORIES = {
    { key = "camp",   setting = "trackCamp",   title = "Buff tracker camp",
      icon = function() return itemIcon(firstOwned(CAMP_ITEMS)) or spellIcon(818) end,
      item = function() return firstOwned(CAMP_ITEMS) end,
      count = function() return ownedCount(CAMP_ITEMS) end,
      action = campAction },
    { key = "weapon", setting = "trackWeapon", title = "Buff tracker weapon",
      icon = function() return itemIcon(weaponEnchantItem() or 12404) end,
      item = weaponEnchantItem,
      count = weaponEnchantCount,
      warn = WEAPON_STOCK_WARN,
      action = function() return applyItemAction(weaponEnchantItem(), MAIN_HAND) end },
    { key = "food",   setting = "trackFood",   title = "Buff tracker food",
      icon = function() return itemIcon(foodItem()) or spellIcon(WELL_FED) end,
      item = foodItem,
      count = function() return ownedCount(FOOD_ITEMS) end,
      action = foodAction },
}

--- Le premier buff de classe que le personnage connaît, pour l'aperçu.
---@param lists table
---@return table|nil
local function firstKnownList(lists)
    for i = 1, #lists do
        if firstKnown(lists[i]) then return lists[i] end
    end
    return nil
end

--- Le nom d'un buff de classe.
---@param list table
---@return string
local function listTitle(list)
    return list.title and L[list.title] or spellTitle(list[1], L["Buff tracker buff"])
end

--- La case des buffs de classe : le premier qui manque, un à la fois. Quand
--- rien ne manque, elle reste, grisée, sur celui qui tombera le premier.
---@param mod table
---@param lists table
---@return table
local function classBuffSlot(mod, lists)
    local function current()
        return classNext or classHeld or firstKnownList(lists)
    end
    local function expected() return mod:Get("trackBuff") == true and firstKnownList(lists) ~= nil end

    return {
        reserved = expected,
        shown    = function() return expected() and current() ~= nil end,
        dimmed   = function() return covered.classBuff == true and not mod:Get("preview") end,
        expires  = function() return ends.classBuff end,
        icon     = function()
            local list = current()
            return list and spellIcon(firstKnown(list) or list[1])
        end,
        title    = L["Buff tracker buff"],
        tip      = function()
            local list = current()
            if not list then return "" end
            local key = covered.classBuff and "Buff tracker held tip" or "Buff tracker next tip"
            return L[key]:format(listTitle(list))
        end,
        action   = function()
            local list = current()
            return list and castAction(list) or nil
        end,
    }
end

--- Ce que montre la case d'arme : la famille attendue, ou la première que
--- le personnage sait poser quand n'importe laquelle convient.
---@param weapon table
---@param need table|nil
---@return table
local function weaponFamily(weapon, need)
    if need and need.family then return need.family end
    for i = 1, #weapon.families do
        local family = weapon.families[i]
        if (family.spells and firstKnown(family.spells)) or (family.items and firstOwned(family.items)) then
            return family
        end
    end
    return weapon.families[1]
end

--- La case de l'arme du chaman ou du voleur.
---@param mod table
---@param weapon table
---@return table
local function classWeaponSlot(mod, weapon)
    local function expected() return mod:Get("trackBuff") == true and firstKnown(weapon.known) ~= nil end
    local function need() return weaponNeed or (mod:Get("preview") and { hand = MAIN_HAND }) or nil end

    return {
        reserved = expected,
        shown    = expected,
        dimmed   = function() return covered.classWeapon == true and not mod:Get("preview") end,
        expires  = function() return ends.classWeapon end,
        icon     = function()
            local family = weaponFamily(weapon, need())
            if family.spells then return spellIcon(firstKnown(family.spells) or family.spells[1]) end
            return itemIcon(firstOwned(family.items) or family.items[#family.items])
        end,
        -- Les poisons du voleur se comptent ; les armes du chaman sont des
        -- sorts, sans chiffre.
        count    = function()
            local family = weaponFamily(weapon, need())
            return family.items and ownedCount(family.items) or nil
        end,
        countFrom = 0,
        countWarn = STOCK_WARN,
        title    = L["Buff tracker buff"],
        tip      = function()
            local wanted = need()
            local family = weaponFamily(weapon, wanted)
            if not wanted then return L["Buff tracker weapon held tip"]:format(L[family.label]) end
            local hand = wanted.hand == OFF_HAND and L["Off hand"] or L["Main hand"]
            return L["Buff tracker weapon tip"]:format(L[family.label], hand)
        end,
        action   = function()
            local wanted = need()
            if not wanted then return nil end
            local family = weaponFamily(weapon, wanted)
            if weapon.cast then return castAction(family.spells) end
            return applyItemAction(firstOwned(family.items), wanted.hand)
        end,
    }
end

--- Le clic qui boit le premier objet de la liste présent dans les sacs : le
--- plus fort, les listes allant du meilleur rang au plus faible.
---@param items number[]
---@return table|nil
local function drinkAction(items)
    local item = firstOwned(items)
    return item and { type = "macro", macrotext = ("/use item:%d"):format(item) } or nil
end

--- La recharge commune des potions : l'instant où elle finit, ou `nil` quand
--- elle ne court pas. Le temps de recharge global (1,5 s) n'en est pas une.
---@param items number[]
---@return number|nil
local function cooldownEnd(items)
    local read = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
    if not (read and items[1]) then return nil end
    local start, duration = read(firstOwned(items) or items[1])
    if U.IsSecret(start) or U.IsSecret(duration) then return nil end
    if not (start and duration) or start <= 0 or duration <= T.TIMING.GCD_MAX then return nil end
    local finish = start + duration
    return finish > GetTime() and finish or nil
end

--- Une case de potion : toujours là tant qu'elle est cochée, le nombre des
--- sacs dans le coin, grisée avec le temps restant tant que le buff tient.
---@param mod table
---@param key string      clé de `covered` et de `ends`
---@param expected fun(): boolean
---@param items fun(): number[]
---@param title string
---@param cooldown? boolean  grisée aussi pendant la recharge de l'objet
---@return table
local function potionSlot(mod, key, expected, items, title, cooldown)
    local function recharge() return cooldown and cooldownEnd(items()) or nil end
    return {
        reserved  = expected,
        shown     = expected,
        dimmed    = function()
            if mod:Get("preview") then return false end
            return covered[key] == true or recharge() ~= nil
        end,
        expires   = function() return ends[key] or recharge() end,
        count     = function() return ownedCount(items()) end,
        countFrom = 0,
        countWarn = STOCK_WARN,
        onCooldown = function() return ends[key] == nil and recharge() ~= nil end,
        icon      = function()
            local list = items()
            return itemIcon(firstOwned(list) or list[1] or FLASKS[1].items[1])
        end,
        item      = function()
            local list = items()
            return firstOwned(list) or list[1]
        end,
        title     = title,
        tip       = L["Buff tracker elixir tip"],
        action    = function() return drinkAction(items()) end,
    }
end

--- La case d'un élixir : n'importe quel rang la couvre, le clic boit le
--- meilleur des sacs.
---@param mod table
---@param elixir table
---@return table
local function elixirSlot(mod, elixir)
    local setting = "elixir" .. elixir.key
    return potionSlot(mod, setting, function() return mod:Get(setting) == true end,
        function() return elixir.items end, L[elixir.label])
end

--- Les flacons cochés, du premier de la liste au dernier.
---@param mod table
---@return number[]
local function chosenFlasks(mod)
    local items = {}
    for i = 1, #FLASKS do
        if mod:Get("flask" .. FLASKS[i].key) then items[#items + 1] = FLASKS[i].items[1] end
    end
    return items
end

--- La case des flacons : là dès qu'un flacon est coché. N'importe quel flacon
--- la couvre, puisqu'un seul tient à la fois ; le clic boit le flacon coché.
---@param mod table
---@return table
local function flaskSlot(mod)
    return potionSlot(mod, "flask", function() return #chosenFlasks(mod) > 0 end,
        function() return chosenFlasks(mod) end, L["Buff tracker flask"])
end

---@param mod table
---@return table
local function personalSlots(mod)
    local slots = {}
    local class = UnitClassBase("player")

    if CLASS_WEAPON[class] then
        slots[#slots + 1] = classWeaponSlot(mod, CLASS_WEAPON[class])
    elseif CLASS_BUFFS[class] then
        slots[#slots + 1] = classBuffSlot(mod, CLASS_BUFFS[class])
    end
    if slots[1] then slots[1].id = "class" end

    for i = 1, #CATEGORIES do
        local category = CATEGORIES[i]
        slots[#slots + 1] = {
            id       = category.key,
            reserved = function() return mod:Get(category.setting) == true end,
            shown    = function() return mod:Get(category.setting) == true end,
            dimmed   = function() return covered[category.key] == true and not mod:Get("preview") end,
            expires  = function() return ends[category.key] end,
            icon     = category.icon,
            item     = category.item,
            count    = category.count,
            countFrom = category.count and 0 or nil,
            countWarn = category.count and (category.warn or STOCK_WARN) or nil,
            title    = L[category.title],
            tip      = L["Buff tracker category tip"],
            action   = category.action,
        }
    end

    slots[#slots + 1] = flaskSlot(mod)
    slots[#slots].id = "flask"
    for i = 1, #ELIXIRS do
        slots[#slots + 1] = elixirSlot(mod, ELIXIRS[i])
        slots[#slots].id = "elixir" .. ELIXIRS[i].key
    end
    for i = 1, #POTIONS do
        local potion, setting = POTIONS[i], "potion" .. POTIONS[i].key
        slots[#slots + 1] = potionSlot(mod, setting, function() return mod:Get(setting) == true end,
            function() return potion.items end, L[potion.label], true)
        slots[#slots].id = setting
        slots[#slots].tip = L["Buff tracker potion tip"]
    end
    return slots
end

-- =========================================================================
--  L'ordre des cases
-- =========================================================================
-- Le réglage `order` tient les identifiants des cases, séparés par des
-- virgules, dans l'ordre choisi. Vide : l'ordre de `personalSlots`. Une case
-- qu'il ne nomme pas (un élixir ajouté depuis) se range à la fin.

--- Les cases du personnage, construites une fois : la barre et la page des
--- réglages lisent les mêmes.
local allSlots

---@param mod table
---@return table
local function slotsFor(mod)
    if not allSlots then allSlots = personalSlots(mod) end
    return allSlots
end

--- Tous les identifiants, dans l'ordre choisi.
---@param mod table
---@return string[]
local function fullOrder(mod)
    local slots = slotsFor(mod)
    local known, order, seen = {}, {}, {}
    for i = 1, #slots do known[slots[i].id] = true end

    for id in tostring(mod:Get("order") or ""):gmatch("[^,]+") do
        if known[id] and not seen[id] then
            seen[id] = true
            order[#order + 1] = id
        end
    end
    for i = 1, #slots do
        if not seen[slots[i].id] then order[#order + 1] = slots[i].id end
    end
    return order
end

--- L'ordre, en indices de cases, pour la barre.
---@param mod table
---@return number[]
local function orderIndices(mod)
    local slots, index = slotsFor(mod), {}
    for i = 1, #slots do index[slots[i].id] = i end
    local order = fullOrder(mod)
    for i = 1, #order do order[i] = index[order[i]] end
    return order
end

--- Les cases suivies, dans l'ordre choisi, pour la liste des réglages.
---@return table[]
local function orderItems()
    local mod = OUI.Modules:Get(MODULE)
    if not mod then return {} end
    local byId, items = {}, {}
    local slots = slotsFor(mod)
    for i = 1, #slots do byId[slots[i].id] = slots[i] end

    local order = fullOrder(mod)
    for i = 1, #order do
        local slot = byId[order[i]]
        if slot.reserved == nil or slot.reserved() then
            items[#items + 1] = { id = order[i], text = slot.title, icon = slot.icon() }
        end
    end
    return items
end

--- Échange une case avec sa voisine **visible** dans la liste : les cases non
--- suivies ne comptent pas, sans quoi une flèche semblerait ne rien faire.
---@param id string
---@param delta number
local function moveSlot(id, delta)
    local mod = OUI.Modules:Get(MODULE)
    if not mod then return end
    local items = orderItems()
    local from
    for i = 1, #items do
        if items[i].id == id then from = i end
    end
    local neighbour = from and items[from + delta]
    if not neighbour then return end

    local order = fullOrder(mod)
    local a, b
    for i = 1, #order do
        if order[i] == id then a = i elseif order[i] == neighbour.id then b = i end
    end
    order[a], order[b] = order[b], order[a]
    mod:Set("order", table.concat(order, ","))
end

-- =========================================================================
--  Le cadre
-- =========================================================================

local badge

---@param mod table
local function apply(mod)
    -- Les cases cliquables sont protégées : tout attend la sortie de combat,
    -- sauf leur visage (nombre, grisé, décompte), qui ne l'est pas.
    if InCombatLockdown() then
        if badge and badge:IsShown() then badge:RefreshFaces() end
        return
    end

    if not mod:Get("show") then
        if badge then badge:Stop() end
        return
    end

    if not badge then
        badge = W.IconBadge({
            slots      = slotsFor(mod),
            fixedSlots = true,
            getOrder   = function() return orderIndices(mod) end,
            isLocked   = function() return mod:Get("locked") == true end,
            isCentered = function() return mod:Get("centered") == true end,
            getPos     = function() return mod:Get("x"), mod:Get("y") end,
            setPos     = function(x, y)
                mod:Set("x", x)
                mod:Set("y", y)
            end,
            getScale   = function() return mod:Get("scale") end,
            setScale   = function(scale) mod:Set("scale", scale) end,
            getLayout  = function() return mod:Get("iconsPerRow"), mod:Get("growth") end,
            -- L'œil, à droite du cadre. En combat, les cases sont protégées :
            -- le choix se range, et la barre suit à la sortie.
            isFolded   = function() return mod:Get("folded") == true end,
            onFold     = function() mod:Set("folded", not mod:Get("folded")) end,
            foldTitle  = L["Buff tracker"],
            foldTipTitle = L["Collapse note"],
            foldTip    = function()
                return L[mod:Get("folded") and "Expand buffs tip" or "Collapse buffs tip"]
            end,
            getTimerScale = function() return mod:Get("timerScale") end,
            getCountScale = function() return mod:Get("countScale") end,
        })
        if not badge then return end
    end

    badge:ApplyScale()
    badge:ApplyLock()
    badge:ApplyPosition()
    badge:Refresh()
end

--- Relecture groupée : les auras changent en rafale (règle 7).
local queueRefresh = U.Debounce(T.TIMING.TRACKING_SETTLE, function()
    local mod = OUI.Modules:Get(MODULE)
    if not (mod and mod:IsEnabled()) then return end
    scanPlayer(mod)
    apply(mod)
end)

--- Le cache d'objets se remplit : les noms attendus arrivent, on relit.
local queueItems = U.Debounce(T.TIMING.TRACKING_SETTLE, function()
    local mod = OUI.Modules:Get(MODULE)
    if not (mod and mod:IsEnabled()) then return end
    resolveItems()
    scanPlayer(mod)
    apply(mod)
end)

-- =========================================================================
--  Déclaration du module
-- =========================================================================

--- Grise une ligne tant que l'interrupteur qui la commande est éteint.
---@param key string
---@return fun(): boolean
local function requires(key)
    return function()
        local mod = OUI.Modules:Get(MODULE)
        return not (mod and mod:Get(key))
    end
end

---@param key string
---@param text string
---@return table
local function categoryOption(key, text)
    return { type = "toggle", key = key, text = L[text], disabled = requires("show") }
end

--- Les sens d'agrandissement, pour une liste déroulante.
local GROWTH_VALUES = {}
for i = 1, #W.ICON_BADGE_GROWTH do
    local value = W.ICON_BADGE_GROWTH[i]
    GROWTH_VALUES[i] = { value = value, label = L["Growth " .. value] }
end

--- Les choix d'arme d'une classe, pour une liste déroulante : « n'importe
--- lequel », puis chaque famille.
---@param weapon table
---@return table
local function weaponValues(weapon)
    local values = { { value = "any", label = L["Weapon any"] } }
    for i = 1, #weapon.families do
        local family = weapon.families[i]
        values[#values + 1] = { value = family.key, label = L[family.label] }
    end
    return values
end

--- La classe du personnage connecté : les choix d'arme ne se montrent qu'au
--- chaman et au voleur. Le profil est partagé, d'où une clé par classe.
---@param class string
---@return fun(): boolean
local function notClass(class)
    return function() return UnitClassBase("player") ~= class end
end

--- Les quatre listes d'une classe à arme : deux spés, deux mains.
---@param options table
---@param class string
local function addWeaponOptions(options, class)
    local weapon = CLASS_WEAPON[class]
    local values = weaponValues(weapon)
    options[#options + 1] = {
        type = "header", text = L["Buff tracker weapon choice"], indent = true, hidden = notClass(class),
    }
    local ROWS = {
        { group = 1, hand = "Main", text = "Weapon main spec main hand" },
        { group = 1, hand = "Off",  text = "Weapon main spec off hand" },
        { group = 2, hand = "Main", text = "Weapon second spec main hand" },
        { group = 2, hand = "Off",  text = "Weapon second spec off hand" },
    }
    for i = 1, #ROWS do
        local row = ROWS[i]
        options[#options + 1] = {
            type     = "dropdown",
            key      = weapon.key .. row.hand .. row.group,
            text     = L[row.text],
            tooltip  = L["Weapon choice tip"],
            values   = values,
            hidden   = notClass(class),
            disabled = requires("show"),
        }
    end
end

local OPTIONS = {
    { type = "header", text = L["Buff tracker frame"] },
    {
        type    = "toggle",
        key     = "show",
        text    = L["Buff tracker show"],
        tooltip = L["Buff tracker show tip"],
    },
    {
        type     = "toggle",
        key      = "preview",
        edit     = "preview",
        text     = L["Buff tracker preview"],
        tooltip  = L["Buff tracker preview tip"],
        disabled = requires("show"),
    },
    {
        type     = "toggle",
        key      = "locked",
        edit     = "lock",
        text     = L["Buff tracker lock"],
        tooltip  = L["Buff tracker lock tip"],
        disabled = requires("show"),
    },
    {
        type     = "toggle",
        key      = "centered",
        text     = L["Center on screen"],
        tooltip  = L["Center on screen tip"],
        disabled = requires("show"),
    },
    {
        type     = "slider",
        key      = "scale",
        text     = L["Frame scale"],
        tooltip  = L["Frame scale tip"],
        min      = T.SIZE.BADGE_SCALE_MIN,
        max      = T.SIZE.BADGE_SCALE_MAX,
        step     = T.SIZE.FRAME_SCALE_STEP,
        decimals = 2,
        disabled = requires("show"),
    },
    {
        type     = "slider",
        key      = "iconsPerRow",
        text     = L["Icons per row"],
        tooltip  = L["Icons per row tip"],
        min      = 0,
        max      = T.SIZE.BADGE_PER_ROW_MAX,
        step     = 1,
        disabled = requires("show"),
    },
    {
        type     = "dropdown",
        key      = "growth",
        text     = L["Growth direction"],
        tooltip  = L["Growth direction tip"],
        values   = GROWTH_VALUES,
        disabled = requires("show"),
    },
    {
        type     = "slider",
        key      = "timerScale",
        text     = L["Buff tracker timer size"],
        tooltip  = L["Buff tracker timer size tip"],
        min      = T.SIZE.BADGE_TIMER_SCALE_MIN,
        max      = T.SIZE.BADGE_TIMER_SCALE_MAX,
        step     = T.SIZE.FRAME_SCALE_STEP,
        decimals = 2,
        disabled = requires("show"),
    },
    {
        type     = "slider",
        key      = "countScale",
        text     = L["Buff tracker count size"],
        tooltip  = L["Buff tracker count size tip"],
        min      = T.SIZE.BADGE_TIMER_SCALE_MIN,
        max      = T.SIZE.BADGE_TIMER_SCALE_MAX,
        step     = T.SIZE.FRAME_SCALE_STEP,
        decimals = 2,
        disabled = requires("show"),
    },

    { type = "header", text = L["Buff tracker categories"], indent = true },
    categoryOption("trackBuff",   "Buff tracker buff"),
    categoryOption("trackCamp",   "Buff tracker camp"),
    categoryOption("trackWeapon", "Buff tracker weapon"),
    categoryOption("trackFood",   "Buff tracker food"),
}

--- Ce que fait un flacon ou un élixir, dans la langue du client : la
--- description du sort de son premier objet (le dernier rang). `nil` tant que
--- le client ne l'a pas en cache ; il est alors demandé, pour le survol suivant.
---
--- On lit d'abord la ligne « Utiliser : » de l'infobulle de l'objet, celle que
--- le joueur voit : la description du sort, seule, pouvait être la même pour
--- deux objets différents.
---@param entry table
---@return string|nil
local function itemEffect(entry)
    local item = entry.items[1]

    if C_TooltipInfo and C_TooltipInfo.GetItemByID and ITEM_SPELL_TRIGGER_ONUSE then
        local data = C_TooltipInfo.GetItemByID(item)
        local prefix = ITEM_SPELL_TRIGGER_ONUSE
        local use
        for _, line in ipairs(data and data.lines or {}) do
            local text = line.leftText
            if type(text) == "string" and not U.IsSecret(text) and text:sub(1, #prefix) == prefix then
                use = use and (use .. "\n" .. text) or text
            end
        end
        if use then return use end
    end

    if not (C_Item and C_Item.GetItemSpell) then return nil end
    local _, spellID = C_Item.GetItemSpell(item)
    if not spellID then
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(item) end
        return nil
    end

    local text = C_Spell and C_Spell.GetSpellDescription and C_Spell.GetSpellDescription(spellID)
    if text and text ~= "" then return text end
    if C_Spell and C_Spell.RequestLoadSpellData then C_Spell.RequestLoadSpellData(spellID) end
    return nil
end

--- L'infobulle d'un flacon ou d'un élixir : son effet, puis ce que fait la case.
---@param entry table
---@param noteKey string
---@return fun(): string
local function itemTooltip(entry, noteKey)
    return function()
        local effect = itemEffect(entry)
        local note = L[noteKey]
        return effect and (effect .. "\n\n" .. note) or note
    end
end

--- Un autre flacon est-il déjà coché ? Un seul flacon agit à la fois : les
--- autres se grisent. Un flacon déjà coché reste décochable.
---@param flask table
---@return boolean
local function otherFlaskChosen(flask)
    local mod = OUI.Modules:Get(MODULE)
    if not mod or mod:Get("flask" .. flask.key) then return false end
    for i = 1, #FLASKS do
        if FLASKS[i] ~= flask and mod:Get("flask" .. FLASKS[i].key) then return true end
    end
    return false
end

--- Les flacons à suivre : « Flacons », puis chacun un cran en retrait.
OPTIONS[#OPTIONS + 1] = { type = "label", text = L["Buff tracker flask"] }
for i = 1, #FLASKS do
    local flask, hidden = FLASKS[i], requires("show")
    OPTIONS[#OPTIONS + 1] = {
        type           = "toggle",
        key            = "flask" .. flask.key,
        text           = L[flask.label],
        indent         = 1,
        tooltip        = itemTooltip(flask, "Buff tracker flask option tip"),
        disabled       = function() return hidden() or otherFlaskChosen(flask) end,
        disabledReason = function() return otherFlaskChosen(flask) and L["Flask taken"] or nil end,
    }
end

--- Un autre élixir à +2 % de critique est-il déjà coché ? Un seul de ces
--- bonus compte sur *Forever* : les autres se grisent.
---@param elixir table
---@return boolean
local function otherCritChosen(elixir)
    local mod = OUI.Modules:Get(MODULE)
    -- Un élixir déjà coché ne se grise pas : il doit rester décochable.
    if not (mod and elixir.crit) or mod:Get("elixir" .. elixir.key) then return false end
    for i = 1, #ELIXIRS do
        local other = ELIXIRS[i]
        if other ~= elixir and other.crit and mod:Get("elixir" .. other.key) then return true end
    end
    return false
end

--- Grisé sans suivi, ou quand un autre élixir de critique est déjà coché.
---@param elixir table
---@return fun(): boolean
local function elixirDisabled(elixir)
    local hidden = requires("show")
    return function() return hidden() or otherCritChosen(elixir) end
end

--- Le motif du grisé quand un autre élixir de critique est pris ; rien
--- quand c'est le suivi qui est éteint, comme les autres lignes.
---@param elixir table
---@return fun(): string|nil
local function elixirDisabledReason(elixir)
    return function()
        return otherCritChosen(elixir) and L["Elixir crit taken"] or nil
    end
end

--- Les élixirs à suivre, sous les flacons : « Élixirs », puis chaque groupe
--- un cran en retrait, et ses élixirs un cran plus loin.
OPTIONS[#OPTIONS + 1] = { type = "label", text = L["Buff tracker elixirs"] }
for i = 1, #ELIXIRS do
    local group = ELIXIRS[i].group
    if i == 1 or ELIXIRS[i - 1].group ~= group then
        OPTIONS[#OPTIONS + 1] = { type = "label", text = L["Elixir group " .. group], indent = 1 }
    end
    OPTIONS[#OPTIONS + 1] = {
        type           = "toggle",
        key            = "elixir" .. ELIXIRS[i].key,
        text           = L[ELIXIRS[i].label],
        indent         = 2,
        tooltip        = itemTooltip(ELIXIRS[i], "Buff tracker elixir option tip"),
        disabled       = elixirDisabled(ELIXIRS[i]),
        disabledReason = elixirDisabledReason(ELIXIRS[i]),
    }
end

--- Les potions, sous les élixirs, rangées de la même façon.
OPTIONS[#OPTIONS + 1] = { type = "label", text = L["Buff tracker potions"] }
for i = 1, #POTIONS do
    local group = POTIONS[i].group
    if i == 1 or POTIONS[i - 1].group ~= group then
        OPTIONS[#OPTIONS + 1] = { type = "label", text = L["Potion group " .. group], indent = 1 }
    end
    OPTIONS[#OPTIONS + 1] = {
        type     = "toggle",
        key      = "potion" .. POTIONS[i].key,
        text     = L[POTIONS[i].label],
        indent   = 2,
        tooltip  = itemTooltip(POTIONS[i], "Buff tracker potion option tip"),
        disabled = requires("show"),
    }
end

--- L'ordre des icônes : la liste des cases suivies, qu'on range à la flèche.
--- Elle se repeint dans le nouvel ordre, et la barre suit.
OPTIONS[#OPTIONS + 1] = { type = "header", text = L["Buff tracker order"], indent = true }
OPTIONS[#OPTIONS + 1] = {
    type     = "order",
    items    = orderItems,
    move     = moveSlot,
    indent   = 1,
    empty    = L["Buff tracker order empty"],
    upTip    = L["Move up"],
    downTip  = L["Move down"],
}

addWeaponOptions(OPTIONS, "SHAMAN")
addWeaponOptions(OPTIONS, "ROGUE")

local DEFAULTS = {
    show        = false,
    -- L'ordre des icônes, identifiants séparés par des virgules ; vide :
    -- l'ordre de la liste des réglages.
    order       = "",
    preview     = false,
    locked      = false,
    centered    = false,
    trackBuff   = false,
    trackCamp   = false,
    trackWeapon = false,
    trackFood   = false,
    -- Réduit à son nom par l'œil, sans contrôle dans la page non plus.
    folded      = false,
    -- Position et échelle du cadre : réglages sans contrôle dans la
    -- page, ils se changent en le faisant glisser ou en tirant son coin.
    x     = 0,
    y     = 0,
    scale = 1,
    -- Zéro : toutes les icônes sur une ligne. Depuis le centre : le cadre
    -- reste centré sur sa position, comme avant que le sens se choisisse.
    iconsPerRow = 0,
    growth      = "CENTER",
    -- Le décompte sur les icônes, un peu plus gros que sa police : il se lit
    -- d'un coup d'œil en combat.
    timerScale  = 1.3,
    -- Le chiffre du stock, dans le coin : la police telle quelle.
    countScale  = 1,

    -- L'arme attendue, par classe, main et spé : n'importe laquelle tant
    -- que le joueur n'a rien choisi.
    shamanMain1 = "any", shamanOff1 = "any", shamanMain2 = "any", shamanOff2 = "any",
    rogueMain1  = "any", rogueOff1  = "any", rogueMain2  = "any", rogueOff2  = "any",
}
for i = 1, #ELIXIRS do DEFAULTS["elixir" .. ELIXIRS[i].key] = false end
for i = 1, #FLASKS do DEFAULTS["flask" .. FLASKS[i].key] = false end
for i = 1, #POTIONS do DEFAULTS["potion" .. POTIONS[i].key] = false end

OUI:RegisterModule(MODULE, {
    title    = L["Buff tracker"],
    category = "MythicRaid",
    order    = 30,
    -- Ses cases cliquables sont protégées : ni allumage ni extinction en combat.
    secure   = true,

    defaults = DEFAULTS,

    -- Ce qu'on suit, et dans quel ordre, est propre à chaque personnage : un
    -- mage ne boit pas ce que boit un guerrier. Le cadre (affichage, place,
    -- taille, disposition) reste celui du profil.
    perCharacter = function(key)
        return key == "order" or key:find("^track") ~= nil or key:find("^elixir") ~= nil
            or key:find("^flask") ~= nil or key:find("^potion") ~= nil
            or key:find("^shaman") ~= nil or key:find("^rogue") ~= nil
    end,

    options = OPTIONS,

    OnEnable = function(self)
        resolveItems()
        scanPlayer(self)
        apply(self)

        self:RegisterEvent("UNIT_AURA", function(_, unit)
            if unit == "player" then queueRefresh() end
        end)
        -- Un enchantement d'arme temporaire n'est pas une aura : c'est
        -- l'inventaire qui annonce sa pose et sa fin.
        self:RegisterEvent("UNIT_INVENTORY_CHANGED", function(_, unit)
            if unit == "player" then queueRefresh() end
        end)
        self:RegisterEvent("PLAYER_ENTERING_WORLD", queueRefresh)
        self:RegisterEvent("GET_ITEM_INFO_RECEIVED", queueItems)
        -- Ce que le clic utilise dépend des sacs.
        self:RegisterEvent("BAG_UPDATE_DELAYED", queueRefresh)
        -- Une potion bue lance la recharge commune : ses cases se grisent.
        self:RegisterEvent("BAG_UPDATE_COOLDOWN", queueRefresh)
        -- Rattrape ce que le combat a gelé.
        self:RegisterEvent("PLAYER_REGEN_ENABLED", queueRefresh)
        -- Un sort appris, ou une spé changée : les deux changent les sorts.
        self:RegisterEvent("SPELLS_CHANGED", function()
            wipe(knownCache)
            queueRefresh()
        end)
    end,

    OnDisable = function()
        if badge then badge:Stop() end
    end,

    -- Un choix d'arme change ce qui est couvert : on relit avant de poser.
    -- Sans clé, c'est le profil entier qui a changé.
    OnSettingChanged = function(self, key)
        if key == nil and badge then badge:Adopt() end
        scanPlayer(self)
        apply(self)
    end,
})
