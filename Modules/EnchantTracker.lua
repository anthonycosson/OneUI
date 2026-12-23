-- =========================================================================
--  OneUI — Modules/EnchantTracker.lua
--  Suivi des enchantements : sur la fiche de personnage, ce que chaque pièce
--  porte, comparé à ce que le joueur a choisi de suivre.
--
--  *Forever* seulement (sa ligne du `.toc` l'écarte de retail) : la table des
--  enchantements est celle de ce client — formules d'enchanteur, arcanes,
--  signes, mantelets, inscriptions, nécessaires d'armure, lunettes, pointes
--  et éperons.
--
--  ## Ce qui s'affiche
--
--  Une petite icône d'enchantement sous la colonne du module « Fiche de
--  personnage » (au-dessus pour les armes), sur chaque pièce où un
--  enchantement est suivi : **en couleur** dès que la pièce est enchantée,
--  quel qu'en soit le rang ou l'enchantement ; **grise** si elle ne l'est pas.
--  Son infobulle donne le nom de l'enchantement et son effet tel que le client
--  l'écrit — ou, quand il manque, celui qu'on attend. Une pièce enchantée sans
--  rien de suivi a aussi son icône ; une pièce nue et non suivie, rien.
--
--  La case « Détails des enchantements », dans le coin bas gauche de la fiche,
--  remplace les icônes par le détail écrit : nom et effet, en vert, jaune ou
--  rouge.
--
--  L'affichage s'allume dans la page « Fiche de personnage » (« Afficher les
--  enchantements manquants ») ; ce module dit seulement quoi suivre.
--
--  ## Les familles
--
--  Un choix par **famille** (« Force » des bracelets, de la mineure à
--  l'excellente) : n'importe quel rang compte, seul le dernier est vert. Les
--  familles d'un métier (récolte sur les gants) sont grisées pour qui ne l'a
--  pas. Les épaules n'ont aucun enchantement sur ce client pour l'instant.
--
--  Les identifiants d'enchantement viennent de la liste des formules de
--  *Forever* et de la table `EnchantId` de warcraft.wiki.gg (détail dans
--  `dev/docs/API_NOTES.md`). Un enchantement absent de la table s'affiche
--  quand même, sous le texte du client.
--
--  Réversibilité (règle 6) : les bandeaux se cachent, rien du jeu n'est
--  modifié.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local U    = OUI.Util
local W    = OUI.Widgets
local L    = ns.L

local MODULE = "EnchantTracker"

--- Le module dont on prolonge la colonne, case par case.
local CHARACTER = "Character"

-- =========================================================================
--  Données
-- =========================================================================

--- Une famille : une clé, puis ses rangs du plus bas au plus haut, par
--- couples (identifiant d'enchantement, clé de locale du nom).
---@param key string
---@return table
local function F(key, ...)
    local ranks = {}
    for i = 1, select("#", ...), 2 do
        local id, name = select(i, ...)
        ranks[#ranks + 1] = { id = id, name = "Ench " .. name }
    end
    return { key = key, ranks = ranks }
end

--- La même famille, réservée à un métier (identifiant de ligne de compétence).
---@param skill integer
---@param family table
---@return table
local function P(skill, family)
    family.skill = skill
    return family
end

--- Lignes de compétence des métiers qui réservent une famille.
local HERBALISM, MINING, SKINNING, FISHING = 182, 186, 393, 356

--- Les nécessaires d'armure du travail du cuir : la ligne d'origine (qui
--- donne aussi de l'Endurance sur *Forever*), puis ses deux variantes,
--- mystique (puissance des sorts) et puissant (puissance d'attaque).
local ARMOR_KITS = {
    F("Kit", 15, "Light Armor Kit", 8481, "Medium Armor Kit", 8484, "Heavy Armor Kit",
          8487, "Thick Armor Kit", 8490, "Rugged Armor Kit"),
    F("Mystic", 8482, "Mystic Medium Armor Kit", 8485, "Mystic Heavy Armor Kit",
          8489, "Mystic Thick Armor Kit", 8492, "Mystic Rugged Armor Kit"),
    F("Forceful", 8483, "Forceful Medium Armor Kit", 8486, "Forceful Heavy Armor Kit",
          8488, "Forceful Thick Armor Kit", 8491, "Forceful Rugged Armor Kit"),
    F("Core", 2503, "Core Armor Kit"),
}

--- Les arcanes de Hache-Tripes. Celles de Zul'Gurub et de Naxxramas
--- n'existent pas sur *Forever*.
local HEAD_LEGS = {
    F("Focus", 2544, "Arcanum of Focus"),
    F("Protection", 2545, "Arcanum of Protection"),
    F("Rapidity", 2543, "Arcanum of Rapidity"),
    F("Constitution", 1503, "Lesser Arcanum of Constitution"),
    F("Resilience", 1505, "Lesser Arcanum of Resilience"),
    F("Rumination", 1483, "Lesser Arcanum of Rumination"),
    F("Tenacity", 1504, "Lesser Arcanum of Tenacity"),
    F("VoracityStr", 1506, "Lesser Arcanum of Voracity (Strength)"),
    F("VoracitySta", 1507, "Lesser Arcanum of Voracity (Stamina)"),
    F("VoracityAgi", 1508, "Lesser Arcanum of Voracity (Agility)"),
    F("VoracityInt", 1509, "Lesser Arcanum of Voracity (Intellect)"),
    F("VoracitySpi", 1510, "Lesser Arcanum of Voracity (Spirit)"),
    F("Binding", 8726, "Luminarian's Binding"),
}

local WEAPON = {
    F("Striking", 250, "Minor Striking", 241, "Lesser Striking", 943, "Striking",
          805, "Greater Striking", 1897, "Superior Striking"),
    F("Agility", 2564, "Agility"),
    F("Strength", 2563, "Strength"),
    F("Intellect", 2568, "Mighty Intellect"),
    F("Spirit", 2567, "Mighty Spirit"),
    F("SpellPower", 2504, "Spell Power"),
    F("Healing", 2505, "Healing Power"),
    F("Crusader", 1900, "Crusader"),
    F("Fiery", 803, "Fiery Weapon"),
    F("IcyChill", 1894, "Icy Chill"),
    F("Lifestealing", 1898, "Lifestealing"),
    F("Unholy", 1899, "Unholy Weapon"),
    F("Demonslaying", 912, "Demonslaying"),
    F("Beastslayer", 249, "Minor Beastslayer", 853, "Lesser Beastslayer"),
    F("Elemental", 854, "Lesser Elemental Slayer"),
    F("WintersMight", 2443, "Winter's Might"),
    F("GrandSorcerer", 7942, "Grand Sorcerer"),
    F("GrandCrusader", 7940, "Grand Crusader"),
    F("Insight", 8216, "Insight"),
    F("Recovery", 8721, "Recovery"),
    F("Revelation", 8217, "Revelation"),
}

local TWO_HAND = {
    F("Impact", 805, "Minor Impact", 1897, "Lesser Impact", 8205, "Impact",
          963, "Greater Impact", 1896, "Superior Impact"),
    F("Agility", 2618, "Lesser Agility", 2646, "Agility"),
    F("Strength", 2563, "Lesser Strength", 8215, "Strength"),
    F("Intellect", 723, "Lesser Intellect", 1904, "Major Intellect"),
    F("Spirit", 851, "Lesser Spirit", 1903, "Major Spirit"),
    F("Spellblasting", 7662, "Spellblasting"),
    F("GrandInquisitor", 7943, "Grand Inquisitor"),
    F("GrandArcanist", 7941, "Grand Arcanist"),
    F("SpellPower", 8211, "Mighty Spell Power"),
    F("Healing", 8212, "Mighty Healing Power"),
    F("Counterweight", 34, "Iron Counterweight"),
}

local SHIELD = {
    F("Stamina", 66, "Minor Stamina", 852, "Lesser Stamina", 929, "Stamina",
          1886, "Greater Stamina", 7663, "Excellent Stamina"),
    F("Spirit", 255, "Lesser Spirit", 851, "Spirit", 907, "Greater Spirit",
          1890, "Superior Spirit"),
    F("Crit", 7664, "Critical Strike"),
    F("LawOfNature", 7603, "Law of Nature"),
    F("Block", 863, "Lesser Block"),
    F("Protection", 848, "Lesser Protection"),
    F("FrostRes", 926, "Frost Resistance"),
    F("Spike", 43, "Iron Shield Spike", 463, "Mithril Shield Spike",
          1704, "Thorium Shield Spike"),
}

local HELD = {
    F("Spirit", 7660, "Excellent Spirit"),
    F("Intellect", 7659, "Superior Intellect"),
    F("Wisdom", 7661, "Wisdom"),
}

--- Les emplacements, dans l'ordre de la fiche. `fits` réserve un groupe à
--- un type de pièce : la main droite porte une arme à une ou à deux mains,
--- la main gauche une arme, un bouclier ou un objet tenu — et un même
--- identifiant n'y veut pas dire la même chose (805 est « Frappe supérieure »
--- sur une arme à une main, « Impact mineur » sur une arme à deux mains).
local SLOTS = {
    { slot = "HeadSlot", key = "Head", groups = { { families = HEAD_LEGS } } },
    { slot = "NeckSlot", key = "Neck", groups = { { families = {
        F("Agility", 904, "Agility"),
        F("Strength", 856, "Strength"),
        F("Deflection", 925, "Deflection"),
        F("SpellPower", 8218, "Spell Power"),
        F("Healing", 8219, "Healing Power"),
    } } } },
    -- Aucun enchantement d'épaules sur *Forever* pour l'instant : la page
    -- le dit, et la fiche ne réclame rien.
    { slot = "ShoulderSlot", key = "Shoulder", note = "Enchant shoulder none", groups = {} },
    { slot = "BackSlot", key = "Back", groups = { { families = {
        F("Agility", 247, "Minor Agility", 849, "Lesser Agility", 7667, "Agility"),
        F("Defense", 783, "Minor Protection", 744, "Lesser Protection", 848, "Defense",
              884, "Greater Defense", 1889, "Superior Defense"),
        F("Resistance", 65, "Minor Resistance", 903, "Resistance", 1888, "Greater Resistance"),
        F("FireRes", 256, "Lesser Fire Resistance", 2463, "Fire Resistance",
              2619, "Greater Fire Resistance"),
        F("NatureRes", 2620, "Greater Nature Resistance"),
        F("ShadowRes", 804, "Lesser Shadow Resistance"),
        F("Dodge", 2622, "Dodge"),
        F("Stealth", 910, "Stealth"),
        F("Subtlety", 2621, "Subtlety"),
    } } } },
    { slot = "ChestSlot", key = "Chest", groups = {
        { families = {
            F("Stats", 847, "Minor Stats", 866, "Lesser Stats", 928, "Stats", 1891, "Greater Stats"),
            F("Health", 41, "Inferior Stamina", 242, "Lesser Stamina", 254, "Stamina",
                  850, "Greater Stamina", 908, "Superior Stamina", 1892, "Major Stamina"),
            F("Mana", 24, "Minor Intellect", 246, "Lesser Intellect", 843, "Intellect",
                  857, "Greater Intellect", 913, "Superior Intellect", 1893, "Major Intellect"),
            F("Absorption", 44, "Minor Absorption", 63, "Lesser Absorption", 8220, "Absorption"),
            F("LivingStats", 7645, "Living Stats"),
        } },
        { label = "Enchant group Armor kits", families = ARMOR_KITS },
    } },
    { slot = "WristSlot", key = "Wrist", groups = { { families = {
        F("Strength", 248, "Minor Strength", 823, "Lesser Strength", 856, "Strength",
              927, "Greater Strength", 1885, "Superior Strength"),
        F("Agility", 247, "Minor Agility", 8204, "Lesser Agility", 904, "Agility",
              1887, "Greater Agility", 7656, "Superior Agility"),
        F("Stamina", 41, "Inferior Stamina", 66, "Minor Stamina", 254, "Lesser Stamina",
              852, "Stamina", 929, "Greater Stamina", 1886, "Superior Stamina"),
        F("Intellect", 246, "Minor Intellect", 8734, "Lesser Intellect", 905, "Intellect",
              1883, "Greater Intellect", 1901, "Superior Intellect"),
        F("Spirit", 243, "Minor Spirit", 8203, "Lesser Spirit", 851, "Spirit",
              907, "Greater Spirit", 1884, "Superior Spirit"),
        F("Deflection", 924, "Minor Deflection", 925, "Lesser Deflection", 923, "Deflection",
              8214, "Superior Deflection"),
        F("SpellPower", 7655, "Spell Power", 7665, "Greater Spellpower"),
        F("Healing", 8208, "Minor Healing Power", 8209, "Lesser Healing Power",
              2566, "Healing Power"),
        F("Mana", 2565, "Mana Regeneration"),
    } } } },
    { slot = "HandsSlot", key = "Hands", groups = {
        { families = {
            F("Agility", 1887, "Agility", 8206, "Greater Agility", 2564, "Superior Agility"),
            F("Strength", 927, "Strength", 8207, "Greater Strength", 2563, "Superior Strength"),
            F("Haste", 931, "Minor Haste"),
            F("Threat", 2613, "Threat"),
            F("Healing", 2617, "Healing Power"),
            F("Fire", 2616, "Fire Power"),
            F("Frost", 2615, "Frost Power"),
            F("Shadow", 2614, "Shadow Power"),
            F("Arcane", 7647, "Arcane Power"),
            F("Holy", 7646, "Holy Power"),
            F("Nature", 8213, "Natural Power"),
            F("LotusClaw", 8695, "Lotus Claw"),
            F("Riding", 930, "Riding Skill"),
            P(HERBALISM, F("Herbalism", 845, "Herbalism", 909, "Advanced Herbalism")),
            P(MINING, F("Mining", 844, "Mining", 906, "Advanced Mining")),
            P(SKINNING, F("Skinning", 865, "Skinning", 8210, "Advanced Skinning")),
            P(FISHING, F("Fishing", 846, "Fishing")),
        } },
        { label = "Enchant group Armor kits", families = ARMOR_KITS },
    } },
    { slot = "LegsSlot", key = "Legs", groups = {
        { families = HEAD_LEGS },
        { label = "Enchant group Armor kits", families = ARMOR_KITS },
    } },
    { slot = "FeetSlot", key = "Feet", groups = {
        { families = {
            F("Agility", 247, "Minor Agility", 8204, "Lesser Agility", 904, "Agility",
                  1887, "Greater Agility"),
            F("Stamina", 66, "Minor Stamina", 254, "Lesser Stamina", 852, "Stamina",
                  929, "Greater Stamina"),
            F("Spirit", 8203, "Lesser Spirit", 851, "Spirit"),
            F("Speed", 911, "Minor Speed", 8737, "Speed"),
            F("Spurs", 464, "Mithril Spurs"),
        } },
        { label = "Enchant group Armor kits", families = ARMOR_KITS },
    } },
    { slot = "MainHandSlot", key = "MainHand", groups = {
        { label = "Enchant group One-hand", fits = "1H", families = WEAPON },
        { label = "Enchant group Two-hand", fits = "2H", families = TWO_HAND },
    } },
    { slot = "SecondaryHandSlot", key = "OffHand", groups = {
        { label = "Enchant group One-hand", fits = "1H", families = WEAPON },
        { label = "Enchant group Shield", fits = "shield", families = SHIELD },
        { label = "Enchant group Held", fits = "held", families = HELD },
    } },
    { slot = "RangedSlot", key = "Ranged", groups = { { families = {
        F("Scope", 30, "Crude Scope", 32, "Standard Scope", 33, "Accurate Scope",
              663, "Deadly Scope", 664, "Sniper Scope"),
        F("Accurascope", 2523, "Biznicks 247x128 Accurascope"),
    } } } },
}

--- Effet de chaque enchantement, par identifiant : des jetons « Clé n n »
--- séparés par des virgules, chacun rendu par la locale `Ench fx Clé`.
---
--- Valeurs de *Forever* (rankedboost, patch 1.60.1) : un même identifiant y
--- donne le même effet sur toutes les pièces. Absents : ceux que la source
--- marque « pas définitif », et quelques nouveautés sans valeur publiée.
local EFFECTS = {
    -- Poignets
    [41] = "Sta 2", [66] = "Sta 3", [254] = "Sta 4", [852] = "Sta 5", [929] = "Sta 7",
    [1886] = "Sta 9", [248] = "Str 3", [823] = "Str 4", [856] = "Str 5", [927] = "Str 7",
    [1885] = "Str 9", [247] = "Agi 3", [8204] = "Agi 4", [904] = "Agi 5", [1887] = "Agi 7",
    [7656] = "Agi 9", [246] = "Int 3", [8734] = "Int 3", [905] = "Int 5", [1883] = "Int 7",
    [1901] = "Int 9", [243] = "Spi 3", [8203] = "Spi 4", [851] = "Spi 5", [907] = "Spi 7",
    [1884] = "Spi 9", [924] = "Def 3", [923] = "Def 7", [8214] = "Def 9", [7655] = "SP 12",
    [7665] = "SP 16", [8208] = "Heal 8,SDmg 3", [8209] = "Heal 16,SDmg 6",
    [2566] = "Heal 24,SDmg 8", [2565] = "Regen 4",
    -- Arme
    [250] = "Wpn 1", [241] = "Wpn 2", [943] = "Wpn 3", [805] = "Wpn 4", [1897] = "Wpn 5",
    [2564] = "Agi 15", [2563] = "Str 15", [2568] = "Int 22", [2567] = "Spi 22", [2504] = "SP 30",
    [2505] = "Heal 55,SDmg 19", [1900] = "Crusader", [803] = "Fiery 40", [1894] = "IcyChill",
    [1898] = "Lifestealing", [1899] = "Unholy", [912] = "Demonslaying", [249] = "Beast 2",
    [853] = "Beast 6", [854] = "Elemental 6", [2443] = "FrostDmg 15", [8216] = "Insight",
    [8721] = "Recovery", [8217] = "Revelation",
    -- Arme à deux mains
    [8205] = "Wpn 6", [963] = "Wpn 7", [1896] = "Wpn 9", [2646] = "Agi 25", [8215] = "Str 25",
    [723] = "Int 5", [1904] = "Int 9", [1903] = "Spi 9", [7662] = "SP 65", [8211] = "SP 55",
    [8212] = "Heal 100,SDmg 34", [34] = "AtkSpeed 3",
    -- Gants
    [8206] = "Agi 10", [8207] = "Str 10", [931] = "Haste 1", [2613] = "Threat 2",
    [2617] = "Heal 35,SDmg 12", [2616] = "FireDmg 20", [2615] = "FrostDmg 20",
    [2614] = "ShadowDmg 20", [7647] = "ArcaneDmg 20", [7646] = "HolyDmg 20",
    [8213] = "NatureDmg 20", [8695] = "LotusClaw", [930] = "Riding", [845] = "Herb 2",
    [909] = "Herb 5", [844] = "Mining 2", [906] = "Mining 5", [865] = "Skinning 5",
    [8210] = "Skinning 10", [846] = "Fishing 2",
    -- Cou, main gauche
    [8218] = "SP 6", [8219] = "Heal 11,SDmg 4", [7660] = "Spi 12", [7659] = "Int 9",
    [7661] = "Int 6,Spi 5",
    -- Torse
    [847] = "Stats 1", [866] = "Stats 2", [928] = "Stats 3", [1891] = "Stats 4",
    [242] = "Sta 3", [850] = "Sta 6", [908] = "Sta 8", [1892] = "Sta 10", [24] = "Int 2",
    [843] = "Int 4", [857] = "Int 6", [913] = "Int 8", [1893] = "Int 10",
    [44] = "Absorb 2 10", [63] = "Absorb 5 25", [8220] = "Absorb 25 50",
    -- Dos
    [849] = "Agi 3", [7667] = "Agi 5", [783] = "Armor 10", [744] = "Armor 20", [848] = "Armor 30",
    [884] = "Armor 60", [1889] = "Armor 70", [65] = "AllRes 2", [903] = "AllRes 3",
    [1888] = "AllRes 5", [256] = "FireRes 10", [2463] = "FireRes 12", [2619] = "FireRes 15",
    [2620] = "NatureRes 15", [804] = "ShadowRes 10", [2622] = "Dodge 1", [910] = "Stealth",
    [2621] = "LessThreat 2",
    -- Bouclier, pieds
    [7663] = "Sta 12", [255] = "Spi 3", [1890] = "Spi 9", [7664] = "Crit 1",
    [863] = "BlockPct 2", [926] = "FrostRes 8", [43] = "Spike 8 12", [463] = "Spike 16 20",
    [1704] = "Spike 20 30", [911] = "Speed 4", [8737] = "Speed 8", [464] = "MountSpeed 3",
    -- Tête et jambes
    [2544] = "SP 8", [2545] = "Dodge 1", [2543] = "Haste 1", [1503] = "HP 150",
    [1505] = "FireRes 20", [1483] = "Mana 150", [1504] = "Armor 125", [1506] = "Str 8",
    [1507] = "Sta 8", [1508] = "Agi 8", [1509] = "Int 8", [1510] = "Spi 8",
    -- Nécessaires d'armure (Wowhead Forever ; les puissants se déduisent de la
    -- suite des identifiants, leurs valeurs viennent de rankedboost), lunettes
    [15] = "Sta 1,Armor 8", [8481] = "Sta 2,Armor 16", [8484] = "Sta 3,Armor 24",
    [8487] = "Sta 4,Armor 32", [8490] = "Sta 5,Armor 40", [8482] = "SP 2,Armor 16",
    [8485] = "SP 4,Armor 24", [8489] = "SP 5,Armor 32", [8492] = "SP 6,Armor 40",
    [8483] = "AP 4,Armor 16", [8486] = "AP 6,Armor 24", [8488] = "AP 8,Armor 32",
    [8491] = "AP 10,Armor 40", [2503] = "Def 3",
    [30] = "ScopeDmg 2", [32] = "ScopeDmg 3", [664] = "ScopeDmg 7", [2523] = "Hit 3",
}

--- L'effet d'un enchantement, dans la langue du joueur, ou `nil`.
---@param id integer
---@return string|nil
local function effectOf(id)
    local spec = EFFECTS[id]
    if not spec then return nil end

    local parts = {}
    for token in spec:gmatch("[^,]+") do
        local key, a, b = token:match("^(%a+)%s*(%d*)%s*(%d*)$")
        parts[#parts + 1] = L["Ench fx " .. key]:format(tonumber(a), tonumber(b))
    end
    return table.concat(parts, ", ")
end


--- Clé du réglage d'une famille sur un emplacement.
---@param entry table
---@param group table
---@param family table
---@return string
local function optionKey(entry, group, family)
    return "ench" .. entry.key .. (group.fits or "") .. family.key
end

-- =========================================================================
--  Lecture
-- =========================================================================

--- Type de ligne d'infobulle qui porte un enchantement permanent (voir
--- `Modules/Character.lua`).
local ENCHANT_LINE = (Enum and Enum.TooltipDataLineType
                      and Enum.TooltipDataLineType.ItemEnchantmentPermanent) or 15

--- Le texte d'une ligne d'infobulle, sans ses échappements ni le « Enchanté : »
--- que le client met devant.
---@param value string
---@return string
local function plain(value)
    value = value:gsub("|cn.-:(.-)|r", "%1")
    value = value:gsub("|c%x%x%x%x%x%x%x%x", "")
    value = value:gsub("|A.-|a", "")
    value = value:gsub("|T.-|t", "")
    value = value:gsub("|r", "")

    local prefix = type(ENCHANTED_TOOLTIP_LINE) == "string"
                   and ENCHANTED_TOOLTIP_LINE:match("^(.-)%%s")
    if prefix and prefix ~= "" and value:sub(1, #prefix) == prefix then
        value = value:sub(#prefix + 1)
    end
    return value
end

--- L'effet de l'enchantement porté, tel que l'infobulle du client l'écrit.
---@param slotID integer
---@return string|nil
local function effectText(slotID)
    if not (C_TooltipInfo and C_TooltipInfo.GetInventoryItem) then return nil end

    local data = C_TooltipInfo.GetInventoryItem("player", slotID)
    if not data then return nil end
    if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(data) end

    for _, line in ipairs(data.lines or {}) do
        if line.type == ENCHANT_LINE then
            local text = line.leftText
            if type(text) ~= "string" or U.IsSecret(text) then return nil end
            return plain(text)
        end
    end
    return nil
end

--- L'identifiant d'enchantement d'un lien d'objet ; 0 sans enchantement.
---@param link string
---@return integer
local function enchantOf(link)
    return tonumber(link:match("item:%-?%d+:(%-?%d*)") or "") or 0
end

--- Le type d'équipement d'un objet (`INVTYPE_…`) et sa classe.
---@param link string
---@return string|nil equipLoc
---@return integer|nil classID
local function itemKind(link)
    local read = C_Item and C_Item.GetItemInfoInstant
    if not read then return nil, nil end
    local _, _, _, equipLoc, _, classID = read(link)
    return equipLoc, classID
end

--- Le groupe convient-il à la pièce portée ?
---@param fits string|nil
---@param link string
---@return boolean
local function groupFits(fits, link)
    if not fits then return true end
    local equipLoc, classID = itemKind(link)
    if fits == "2H"     then return equipLoc == "INVTYPE_2HWEAPON" end
    if fits == "shield" then return equipLoc == "INVTYPE_SHIELD" end
    if fits == "held"   then return equipLoc == "INVTYPE_HOLDABLE" end
    local weapon = Enum and Enum.ItemClass and Enum.ItemClass.Weapon or 2
    return classID == weapon and equipLoc ~= "INVTYPE_2HWEAPON"
end

--- Le personnage a-t-il ce métier ? Même lecture que l'ingénierie du module
--- « Fiche de personnage » : par l'identifiant, puis par la liste des métiers.
---@param skill integer
---@return boolean
local function hasSkill(skill)
    if C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID then
        local ok, info = pcall(C_SkillInfo.GetSkillLineInfoByID, skill)
        if ok and type(info) == "table" then
            return type(info.rank) == "number" and info.rank > 0
        end
    end

    if GetProfessions and GetProfessionInfo then
        local known = { GetProfessions() }
        for i = 1, #known do
            if known[i] and select(7, GetProfessionInfo(known[i])) == skill then return true end
        end
    end
    return false
end

--- La famille est-elle à la portée du personnage ?
---@param family table
---@return boolean
local function available(family)
    if family.skill and not hasSkill(family.skill) then return false end
    return true
end

-- =========================================================================
--  Fiche
-- =========================================================================

--- Placement des colonnes : celui du module « Fiche de personnage ».
local PLACEMENT = {
    HeadSlot = "RIGHT", NeckSlot = "RIGHT", ShoulderSlot = "RIGHT",
    BackSlot = "RIGHT", ChestSlot = "RIGHT", WristSlot = "RIGHT",
    HandsSlot = "LEFT", LegsSlot = "LEFT", FeetSlot = "LEFT",
}

--- Le côté libre des armes, pour leur colonne posée au-dessus.
local WEAPON_SIDE = { MainHandSlot = "LEFT", SecondaryHandSlot = "RIGHT", RangedSlot = "RIGHT" }

--- Un bandeau par emplacement, construit à la première ouverture de la fiche.
local built = {}

--- La case « Détails des enchantements », coin bas gauche : icônes ou texte.
local textToggle

---@return boolean
local function buildSlots()
    if #built > 0 then return true end
    if not (CharacterFrame and GetInventorySlotInfo) then return false end

    for i = 1, #SLOTS do
        local entry  = SLOTS[i]
        local button = _G["Character" .. entry.slot]
        local ok, slotID = pcall(GetInventorySlotInfo, entry.slot)
        local info = button and ok and slotID and W.SlotInfo(button, MODULE)
        if info then
            built[#built + 1] = { entry = entry, id = slotID, button = button, info = info }
        end
    end

    -- En bas à gauche de la fiche : contre son bord gauche, à la hauteur du
    -- bas des armes. Cocher passe des icônes au détail écrit.
    local mainHand = _G["CharacterMainHandSlot"] or CharacterFrame
    textToggle = W.SheetCheck(PaperDollFrame or CharacterFrame, CharacterFrame, mainHand,
        L["Enchant sheet text"], L["Enchant sheet text tip"],
        function()
            local mod = OUI.Modules:Get(MODULE)
            return mod ~= nil and mod:Get("sheetText") == true
        end,
        function(value)
            local mod = OUI.Modules:Get(MODULE)
            if mod then mod:Set("sheetText", value) end
        end)
    textToggle:Hide()
    return #built > 0
end

--- Pose la colonne sous celle du module « Fiche de personnage » quand il est
--- allumé, à sa place sinon.
---@param slot table
local function place(slot)
    local name = slot.entry.slot
    local character = OUI.Modules:Get(CHARACTER)
    local after = character and character:IsEnabled()
                  and W.SlotInfoOf(slot.button, CHARACTER) or nil

    if WEAPON_SIDE[name] then
        slot.info:SetPlacement("ABOVE", true, WEAPON_SIDE[name], after)
    else
        slot.info:SetPlacement(PLACEMENT[name] or "RIGHT", true, nil, after)
    end
end

--- Ce que porte la pièce, jugé contre ce que le joueur suit.
---@param mod table
---@param entry table
---@param link string
---@return string|nil name    clé de locale du nom, `nil` hors table
---@return string state       "good", "low" ou "none"
---@return string|nil wanted  clé de locale du premier enchantement suivi
---@return boolean tracked    au moins une famille suivie
local function judge(mod, entry, link)
    local id = enchantOf(link)
    local name, good, wanted

    for g = 1, #entry.groups do
        local group = entry.groups[g]
        if groupFits(group.fits, link) then
            for f = 1, #group.families do
                local family = group.families[f]
                local ranks  = family.ranks
                local chosen = mod:Get(optionKey(entry, group, family)) and available(family)

                if chosen and not wanted then wanted = ranks[#ranks].name end
                for r = 1, #ranks do
                    if id ~= 0 and ranks[r].id == id then
                        name = ranks[r].name
                        good = good or (chosen and r == #ranks)
                    end
                end
            end
        end
    end

    if id == 0 then return nil, "none", wanted, wanted ~= nil end
    return name, good and "good" or "low", wanted, wanted ~= nil
end

--- L'affichage est-il demandé ? Il s'allume dans la page du module « Fiche de
--- personnage », sous nos réglages qui, eux, disent quoi suivre.
---@return boolean
local function wanted()
    local character = OUI.Modules:Get(CHARACTER)
    return character ~= nil and character:IsEnabled() and character:Get("showTrackedEnchants") == true
end

--- Relit un emplacement : son icône, ou son détail écrit si la case de la
--- fiche le demande.
---@param mod table
---@param slot table
local function updateSlot(mod, slot)
    local info = slot.info
    place(slot)
    info:BeginBadges()
    info:BeginIcons()

    local link = wanted() and GetInventoryItemLink("player", slot.id)
    if link then
        local name, state, expected, tracked = judge(mod, slot.entry, link)
        local effect = state ~= "none" and (effectText(slot.id) or effectOf(enchantOf(link))) or nil
        local title  = state ~= "none" and (name and L[name] or effect) or nil

        if mod:Get("sheetText") then
            -- Le détail écrit : nom et effet, colorés par l'état ; le nom
            -- attendu en rouge quand rien n'est posé.
            local color = not tracked and T.COLOR.WHITE
                          or (state == "good" and T.COLOR.GREEN)
                          or (state == "low" and T.COLOR.YELLOW) or T.COLOR.RED
            local r, g, b = color:GetRGB()
            if state == "none" then
                if tracked then info:AddBadge(L[expected], r, g, b) end
            else
                if title then info:AddBadge(title, r, g, b) end
                if effect and effect ~= title then info:AddBadge(effect, r, g, b) end
            end
        elseif state == "none" then
            -- Une icône : grise quand rien n'est posé sur une pièce suivie.
            if tracked then
                info:AddIcon({
                    texture     = T.TEXTURE.ENCHANT_NONE,
                    desaturated = true,
                    title       = L["Enchant badge"],
                    hint        = L["Enchant expected"]:format(L[expected]),
                })
            end
        else
            -- En couleur dès qu'il y a un enchantement, quel qu'en soit le
            -- rang ; nom et effet dans l'infobulle.
            info:AddIcon({
                texture = T.TEXTURE.ENCHANT_NONE,
                title   = title or L["Enchant badge"],
                hint    = effect ~= title and effect or nil,
            })
        end
    end

    info:EndBadges()
    info:EndIcons()
end

local function repaint()
    local mod = OUI.Modules:Get(MODULE)
    if not (mod and mod:IsEnabled()) then return end
    if not (CharacterFrame and CharacterFrame:IsShown()) then return end
    if not buildSlots() then return end

    if textToggle then
        textToggle:SetShown(wanted())
        textToggle:Refresh()
    end
    for i = 1, #built do
        OUI.safecall(updateSlot, mod, built[i])
    end
end

local refresh = U.Debounce(T.TIMING.SLOT_INFO, repaint)

---@param shown boolean
local function setShown(shown)
    for i = 1, #built do
        built[i].info:SetShown(shown)
    end
    -- La case ne revient qu'avec la repeinte, qui sait si l'affichage est
    -- demandé.
    if textToggle and not shown then textToggle:Hide() end
end

-- =========================================================================
--  Réglages
-- =========================================================================

--- Grise une famille hors de portée, et dit pourquoi.
---@param family table
---@return fun(): boolean
local function familyDisabled(family)
    return function() return not available(family) end
end

---@param family table
---@return fun(): string|nil
local function familyReason(family)
    return function()
        if available(family) then return nil end
        return L["Enchant needs profession " .. family.skill]
    end
end

--- L'infobulle d'une famille : l'effet de chaque rang, du plus bas au plus
--- haut. Une famille d'un seul rang ne donne que son effet.
---@param family table
---@return string|nil
local function familyTooltip(family)
    local ranks = family.ranks
    if #ranks == 1 then return effectOf(ranks[1].id) end

    local lines = { L["Enchant ranks tip"] }
    for i = 1, #ranks do
        local effect = effectOf(ranks[i].id)
        lines[#lines + 1] = effect and L["Enchant rank line"]:format(L[ranks[i].name], effect)
                            or L[ranks[i].name]
    end
    return table.concat(lines, "\n")
end

local OPTIONS = {
    { type = "header", text = L["Enchant tracker slots"] },
}
local DEFAULTS = {
    -- Le détail écrit à la place des icônes : la case de la fiche.
    sheetText = false,
}

for i = 1, #SLOTS do
    local entry = SLOTS[i]
    OPTIONS[#OPTIONS + 1] = { type = "label", text = L["Enchant slot " .. entry.key] }
    if entry.note then
        OPTIONS[#OPTIONS + 1] = { type = "label", text = L[entry.note], indent = 1 }
    end

    for g = 1, #entry.groups do
        local group  = entry.groups[g]
        local indent = 1
        if group.label then
            OPTIONS[#OPTIONS + 1] = { type = "label", text = L[group.label], indent = 1 }
            indent = 2
        end

        for f = 1, #group.families do
            local family = group.families[f]
            local key    = optionKey(entry, group, family)
            DEFAULTS[key] = false
            -- Le métier exigé dit entre parenthèses, toujours : la ligne est
            -- grisée pour qui ne l'a pas, et le libellé dit pourquoi.
            local text = L[family.ranks[#family.ranks].name]
            if family.skill then text = text .. " " .. L["Enchant profession " .. family.skill] end
            OPTIONS[#OPTIONS + 1] = {
                type           = "toggle",
                key            = key,
                text           = text,
                tooltip        = familyTooltip(family),
                indent         = indent,
                disabled       = familyDisabled(family),
                disabledReason = familyReason(family),
            }
        end
    end
end

-- =========================================================================
--  Déclaration du module
-- =========================================================================

OUI:RegisterModule(MODULE, {
    title    = L["Enchant tracker"],
    category = "MythicRaid",
    order    = 31,

    defaults = DEFAULTS,

    -- Ce qu'on suit est propre à chaque personnage, comme le suivi des buffs.
    perCharacter = function(key)
        return key:find("^ench") ~= nil
    end,

    options = OPTIONS,

    OnEnable = function(self)
        local guard = function() return self:IsEnabled() end

        buildSlots()
        -- **Le panneau d'équipement, pas la fenêtre.** `U.GuardedScript` ne
        -- pose qu'un hook par cadre et par script pour tout l'addon, et celui
        -- de `CharacterFrame` est déjà pris par le module « Fiche de
        -- personnage » : le nôtre y était ignoré sans un mot, et la fiche ne
        -- se repeignait jamais. `PaperDollFrame` s'ouvre avec elle, et aussi
        -- au retour depuis l'onglet de réputation ou de compétences.
        U.GuardedScript(PaperDollFrame or CharacterFrame, "OnShow", refresh, guard)
        setShown(true)

        self:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", refresh)
        self:RegisterEvent("PLAYER_ENTERING_WORLD",    refresh)
        self:RegisterEvent("GET_ITEM_INFO_RECEIVED",   refresh)
        self:RegisterEvent("SKILL_LINES_CHANGED",      refresh)
        -- L'affichage s'allume dans la page du module « Fiche de personnage » :
        -- on apprend ses changements par le message du core.
        local characterChanged = function(_, name)
            if name == CHARACTER then refresh() end
        end
        self:RegisterMessage(OUI.MESSAGES.SETTING_CHANGED, characterChanged)
        self:RegisterMessage(OUI.MESSAGES.MODULE_STATE,    characterChanged)
        self:RegisterEvent("UNIT_INVENTORY_CHANGED", function(_, unit)
            if unit == "player" then refresh() end
        end)

        refresh()
    end,

    OnDisable = function()
        setShown(false)
    end,

    OnSettingChanged = function()
        refresh()
    end,
})
