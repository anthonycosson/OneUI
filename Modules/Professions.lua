-- =========================================================================
--  OneUI — Modules/Professions.lua
--  Métiers : les suivis de récolte éteints, la pêche, et les niveaux à l'écran.
--
--  Sur les deux clients. Les trois parties ne tiennent qu'à des API que retail
--  et *Forever* publient pareil : la liste des suivis de minicarte, la liste
--  des métiers (`GetProfessions`), un bouton sécurisé et le ciblage doux.
--
--  La pêche avait sa propre page jusqu'en 3.1 ; elle vit ici depuis 3.2, et ses
--  réglages ont suivi (palier 21 de `Core/DB.lua`).
--
--  ## Les suivis de récolte
--
--  Un herboriste a « Recherche de plantes » dans le menu de suivi de la
--  minicarte, un mineur « Recherche de minerais ». Les deux s'éteignent sans
--  rien dire — au relogin, en cochant autre chose, en changeant de personnage —
--  et rien à l'écran ne le signale. On s'en aperçoit une zone plus loin, à la
--  quantité de nœuds qu'on n'a pas vus.
--
--  **Une case, un cadre, et ce cadre n'écrit rien.** Il montre l'icône du
--  suivi qui manque — celle-là même que le menu de la minicarte affiche —, les
--  deux côte à côte quand les deux manquent, et il disparaît quand il n'y a
--  rien à dire. Une phrase aurait dit deux fois ce que l'image dit une : ce
--  qu'il y a à savoir de plus se lit au survol.
--
--  L'icône se clique et coche le suivi. C'est le geste du joueur, pas le
--  nôtre : l'addon ne coche **jamais** de lui-même — ce serait agir à sa place,
--  ce que la promesse interdit (règle 4), et un suivi éteint l'est parfois
--  exprès. On rapproche seulement la case de l'endroit qui dit qu'elle manque.
--
--  **Le joueur qui n'a pas le métier ne voit jamais son icône** : le sort
--  absent de la liste du client, il n'y a rien à lui dire.
--
--  **Le cadre ne se cache pas en combat**, et ce n'est pas un oubli. Il l'a
--  fait un temps : les deux bornes du combat le rangeaient et le rendaient. En
--  jeu, il restait affiché quand même, sans qu'aucune des deux questions
--  posées — `InCombatLockdown`, `UnitAffectingCombat` — n'explique pourquoi.
--  Retiré le 27 septembre 2026 plutôt que laissé à moitié : un code qui promet
--  quelque chose qu'il ne tient pas est pire que pas de code du tout, et ce
--  cadre est une icône dans un coin, pas une fenêtre au milieu de l'écran.
--
--  ## La pêche : une touche, deux gestes
--
--  La touche choisie **lance** la ligne : elle clique un bouton sécurisé qui
--  porte le sort de pêche — le seul chemin par lequel un addon lance un sort.
--  Pendant la canalisation, la même touche est reliée à **Interagir avec la
--  cible** (`INTERACTTARGET`) : le ciblage doux vise le bouchon, la touche le
--  ferre. La canalisation finie, elle redevient le lancer.
--
--  Les deux liaisons sont **prioritaires et posées par l'addon**
--  (`SetOverrideBinding…`), jamais enregistrées chez le client : elles
--  s'effacent en un appel quand le module s'éteint, et la touche retrouve ce
--  qu'elle faisait avant. Le client refuse de les changer en combat ; un
--  changement demandé à ce moment-là attend la sortie.
--
--  Au second appui rapproché du bouton droit dans le monde, le bouton droit est
--  relié au lancer **le temps d'un clic** : le relâchement lance la ligne, puis
--  la liaison disparaît. Pas sur une unité survolée — on y cliquerait pour lui
--  parler —, ni pendant la canalisation, où le clic droit sert à ferrer.
--
--  Le temps de pêcher, les effets sonores montent au maximum, la musique et
--  l'ambiance se taisent : on entend le bouchon plonger. Le tout est emprunté
--  au prêteur commun (`Core/CVars.lua`), qui le rend même après un `/reload` en
--  pleine prise. Il est rendu un peu après la dernière prise, pas à chacune.
--
--  ## Les niveaux
--
--  Un bloc de texte à même l'écran, une ligne par métier appris : son nom et
--  le niveau atteint sur le niveau maximal du rang, tels que la fiche de
--  métiers du client les donne. Il se relit à l'annonce d'un changement de
--  compétence, jamais avec le temps (règle 7).
--
--  ## La fabrication
--
--  Le temps restant d'un lot de craft, dans un petit cadre. `UnitCastingInfo`
--  donne le début et la fin de chaque incantation, et `C_TradeSkillUI` la
--  taille du lot au moment du clic : le décompte est exact dès le premier
--  objet. Il avait sa page, « Suivi des temps restants », jusqu'en 3.6.
--
--  Les cadres sont posés par `UI/Widgets/IconBadge.lua`,
--  `UI/Widgets/TextBlock.lua` et `UI/Widgets/TimerBar.lua` : le module ne
--  dessine rien.
--
--  Réversibilité (règle 6) : les cadres se cachent, les liaisons s'effacent,
--  les CVars sont rendues, le hook du monde devient inerte et les abonnements
--  tombent. Le suivi du client n'est que lu, jusqu'au clic.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local U    = OUI.Util
local W    = OUI.Widgets
local L    = ns.L

local MODULE = "Professions"

--- Nom sous lequel la pêche emprunte ses CVars. Celui de son ancienne page, et
--- elle le garde : le prêteur range ses emprunts sur le disque par emprunteur,
--- et un emprunt laissé par une version d'avant — un `/reload` en pleine
--- prise — doit pouvoir être rendu par celle-ci.
local LENDER = "Fishing"

-- =========================================================================
--  Ce que le client publie
-- =========================================================================

--- Les sorts de suivi, par métier.
---
--- **Deux identifiants chacun, et c'est le client qui le dit** : sa table
--- `TRACKING_SPELL_OVERRIDE_ATLAS` (`Blizzard_Minimap/Mainline/Minimap.lua`)
--- nomme « Find Herbs 1 » et « Find Herbs 2 », « Find Minerals 1 » et
--- « Find Minerals 2 » — le second rang est celui d'un métier monté. Ne
--- chercher que le premier aurait fait disparaître l'icône au moment précis où
--- le joueur progresse, ce qui est la pire façon de se taire.
---
--- Un identifiant de sort n'est pas un test de version : il ne se périme pas
--- au patch suivant, et le module échoue proprement si le client en changeait —
--- le sort ne serait pas trouvé, donc aucune icône, jamais une fausse.
local TRACKING_SPELLS = {
    herb    = { [2383] = true, [8387] = true },
    mineral = { [2580] = true, [8388] = true },
}

--- L'état du suivi d'un métier, tel que le client le publie.
---
--- **L'indice est rendu et jamais retenu.** Oublier ou apprendre un sort
--- décale la liste : un indice gardé d'une passe sur l'autre finirait par
--- désigner le suivi d'à côté, et le clic cocherait autre chose.
---@param spells table<number, boolean>
---@return boolean known   le sort est dans la liste : le joueur a le métier
---@return boolean active
---@return number|nil index
---@return any texture     la vignette du client, telle que son menu la pose
local function trackingState(spells)
    if not (C_Minimap and C_Minimap.GetNumTrackingTypes
            and C_Minimap.GetTrackingInfo) then
        return false, false
    end

    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local info  = C_Minimap.GetTrackingInfo(index)
        local spell = info and info.spellID

        -- Un secret ne sert pas de clé : l'indexer lèverait, et conclure à
        -- partir de ce que le client refuse de dire serait plus faux que de
        -- passer son chemin (voir `U.IsSecret`).
        if type(spell) == "number" and not U.IsSecret(spell) and spells[spell] then
            return true, U.IsTrue(info.active), index, info.texture
        end
    end

    return false, false
end

--- Le type d'instance que le client donne à un champ de bataille.
local BATTLEGROUND_INSTANCE = "pvp"

--- Sommes-nous dans un champ de bataille ? Aucun nœud n'y compte : un suivi
--- éteint là-dedans n'est pas un oubli à signaler.
---
--- Le type arrive du client : il se teste après `U.IsSecret`, jamais avant.
---@return boolean
local function inBattleground()
    local _, instanceType = IsInInstance()
    if U.IsSecret(instanceType) then return false end
    return instanceType == BATTLEGROUND_INSTANCE
end

-- =========================================================================
--  Le cadre
-- =========================================================================

--- Un métier : la clé de sa liste de sorts, et les clés de locale de son
--- infobulle. Les deux entrées sont identiques à leurs noms près — c'est ce
--- qui garantit que les deux icônes se lisent et se cliquent pareil.
local JOBS = {
    { key = "herb",    title = "Herb tracking off" },
    { key = "mineral", title = "Mineral tracking off" },
}

local badge

---@param mod table
---@param job table
---@return boolean
local function jobShown(mod, job)
    -- L'aperçu passe devant : il sert à placer le cadre, où que l'on soit.
    if mod:Get("preview") then return true end
    if mod:Get("hideInBattleground") and inBattleground() then return false end
    -- Mort ou fantôme, on ne récolte rien : le rappel attend la résurrection.
    if mod:Get("hideWhenDead") and UnitIsDeadOrGhost("player") then return false end

    local known, active = trackingState(TRACKING_SPELLS[job.key])
    return known and not active
end

--- La vignette du suivi, prise **au client** : c'est celle que son menu
--- affiche pour cette ligne-là, donc exactement celle que le joueur cherchera
--- des yeux en allant cocher. Rien n'est embarqué de notre côté, et rien ne se
--- périme.
---
--- Sans métier, pas de vignette — et pas de case : le widget saute celle qui
--- n'a pas d'image. C'est ce qui fait que l'aperçu d'un personnage sans métier
--- ne montre rien plutôt qu'un carré vide.
---@param job table
---@return any
local function jobIcon(job)
    local _, _, _, texture = trackingState(TRACKING_SPELLS[job.key])
    return texture
end

--- Coche le suivi. **Le seul geste de la page qui touche au jeu**, et il part
--- d'un clic sur l'icône.
---
--- Rien à faire quand le suivi est déjà allumé : l'icône n'est alors pas à
--- l'écran, sauf en aperçu — d'où la relecture plutôt qu'un état retenu.
---@param job table
local function enableTracking(job)
    local known, active, index = trackingState(TRACKING_SPELLS[job.key])
    if not known or active or not index then return end
    if type(C_Minimap.SetTracking) ~= "function" then return end

    C_Minimap.SetTracking(index, true)
end

---@param mod table
local function apply(mod)
    if not mod:Get("showBadge") then
        if badge then badge:Stop() end
        return
    end

    if not badge then
        local slots = {}

        for i = 1, #JOBS do
            local job = JOBS[i]
            slots[i] = {
                shown   = function() return jobShown(mod, job) end,
                icon    = function() return jobIcon(job) end,
                title   = L[job.title],
                tip     = L["Turn tracking on tip"],
                onClick = function() enableTracking(job) end,
            }
        end

        badge = W.IconBadge({
            slots    = slots,
            isLocked = function() return mod:Get("lockBadge") == true end,
            isCentered = function() return mod:Get("centerBadge") == true end,
            getPos   = function() return mod:Get("badgeX"), mod:Get("badgeY") end,
            setPos   = function(x, y)
                mod:Set("badgeX", x)
                mod:Set("badgeY", y)
            end,
            getScale = function() return mod:Get("badgeScale") end,
            setScale = function(scale) mod:Set("badgeScale", scale) end,
        })
        if not badge then return end
    end

    badge:ApplyScale()
    badge:ApplyLock()
    badge:ApplyPosition()
    badge:Refresh()
end

--- La même passe, groupée. `SPELLS_CHANGED` arrive en rafale à la connexion :
--- relire la liste des suivis à chaque fois en ferait dix pour un seul état
--- (règle 7).
local queueRefresh = U.Debounce(T.TIMING.TRACKING_SETTLE, function()
    local mod = OUI.Modules:Get(MODULE)
    if mod and mod:IsEnabled() then apply(mod) end
end)

-- =========================================================================
--  La pêche
-- =========================================================================

--- Nom global du bouton de lancer : une liaison vise un bouton par son nom
--- (règle 3, exception des noms de frames).
local BUTTON_NAME = "OneUIFishingCast"

--- Ligne de compétence de la pêche. La même depuis le premier jour, sur tous
--- les clients : c'est elle qui reconnaît le métier, et non son rang dans la
--- liste — retail le range quatrième, *Forever* parmi ses secondaires.
local FISHING_SKILL_LINE = 356

--- Ce que le son emprunte le temps de pêcher.
local SOUND_CVARS = {
    { "Sound_EnableSFX",      "1" },
    { "Sound_SFXVolume",      "1" },
    { "Sound_MusicVolume",    "0" },
    { "Sound_AmbienceVolume", "0" },
}

--- Ce que la touche emprunte au ciblage doux le temps de pêcher : viser les
--- objets en permanence, tout autour du personnage, assez loin pour un bouchon.
local TARGET_CVARS = {
    { "SoftTargetInteract",      "3" },
    { "SoftTargetInteractArc",   "2" },
    { "SoftTargetInteractRange", "30" },
}

---@type table|nil
local caster
---@type string|nil  nom du sort de pêche, tel que ce personnage l'a appris
local spellName
local channeling = false
local armed      = false
local lastRight  = 0
local pending    = false
local hooked     = false
---@type table|nil
local linger

---@return table|nil
local function module()
    return OUI.Modules:Get(MODULE)
end

-- =========================================================================
--  Le métier
-- =========================================================================

--- Le nom du sort de pêche de ce personnage, ou `nil` s'il ne pêche pas.
---
--- Le nom et non un identifiant : retail n'a qu'un sort, *Forever* un rang par
--- palier de compétence, et lancer par le nom prend le plus haut des rangs
--- appris — ce que le joueur ferait lui-même.
---@return string|nil
local function findFishing()
    if not (GetProfessions and GetProfessionInfo) then return nil end

    local indices = { GetProfessions() }
    for i = 1, select("#", GetProfessions()) do
        local index = indices[i]
        if index then
            local name, _, _, _, _, _, skillLine = GetProfessionInfo(index)
            if skillLine == FISHING_SKILL_LINE and type(name) == "string"
               and not U.IsSecret(name) then
                return name
            end
        end
    end
    return nil
end

---@param spellID any
---@return boolean
local function isFishing(spellID)
    if not spellName or type(spellID) ~= "number" or U.IsSecret(spellID) then
        return false
    end

    local name
    if C_Spell and C_Spell.GetSpellName then
        name = C_Spell.GetSpellName(spellID)
    elseif GetSpellInfo then
        name = GetSpellInfo(spellID)
    end
    return name ~= nil and not U.IsSecret(name) and name == spellName
end

-- =========================================================================
--  Les liaisons
-- =========================================================================

local function disarm()
    if not (armed and caster) or InCombatLockdown() then return end
    SetOverrideBinding(caster, true, "BUTTON2", nil)
    armed = false
end

--- Relie la touche choisie à ce qu'elle doit faire maintenant. Tout est effacé
--- puis reposé : il n'y a jamais qu'une ou deux liaisons, et les reposer est
--- plus sûr que de suivre ce qui a changé.
---@param mod table
local function bind(mod)
    if not caster then return end
    if InCombatLockdown() then
        pending = true
        return
    end
    pending = false

    ClearOverrideBindings(caster)
    armed = false

    if not mod:IsEnabled() then return end

    caster:SetAttribute("type", spellName and "spell" or nil)
    caster:SetAttribute("spell", spellName)

    local key = mod:Get("fishKey")
    if not (spellName and type(key) == "string" and key ~= "") then return end

    if channeling then
        SetOverrideBinding(caster, true, key, "INTERACTTARGET")
    else
        SetOverrideBindingClick(caster, true, key, BUTTON_NAME)
    end
end

-- =========================================================================
--  Le double clic droit
-- =========================================================================

---@param mod table
local function onWorldMouseDown(mod, mouseButton)
    if mouseButton ~= "RightButton" or not mod:Get("fishDoubleClick") then return end

    local now = GetTime()
    local double = now - lastRight < T.TIMING.FISH_DOUBLE_CLICK
    lastRight = double and 0 or now
    if not double then return end

    if not (caster and spellName) or channeling or armed then return end
    if InCombatLockdown() or UnitExists("mouseover") then return end

    SetOverrideBindingClick(caster, true, "BUTTON2", BUTTON_NAME)
    armed = true
    C_Timer.After(T.TIMING.FISH_ARM, disarm)
end

-- =========================================================================
--  La canalisation
-- =========================================================================

---@param mod table
local function lend(mod)
    if mod:Get("fishSound") then
        for i = 1, #SOUND_CVARS do
            OUI.CVars:Lend(LENDER, SOUND_CVARS[i][1], SOUND_CVARS[i][2])
        end
    end

    local key = mod:Get("fishKey")
    if type(key) == "string" and key ~= "" then
        for i = 1, #TARGET_CVARS do
            OUI.CVars:Lend(LENDER, TARGET_CVARS[i][1], TARGET_CVARS[i][2])
        end
    end
end

local function giveBack()
    if linger then
        linger:Cancel()
        linger = nil
    end
    OUI.CVars:ReturnAll(LENDER)
end

---@param mod table
local function onChannelStart(mod)
    channeling = true
    if linger then
        linger:Cancel()
        linger = nil
    end
    lend(mod)
    bind(mod)
end

---@param mod table
local function onChannelStop(mod)
    channeling = false
    bind(mod)

    if linger then linger:Cancel() end
    linger = C_Timer.NewTimer(T.TIMING.FISH_LINGER, function()
        linger = nil
        if not channeling then OUI.CVars:ReturnAll(LENDER) end
    end)
end


-- =========================================================================
--  Allumage et extinction de la pêche
-- =========================================================================

---@param mod table
local function enableFishing(mod)
    -- Ce qu'une session précédente tenait encore — un `/reload` en pleine
    -- prise — est rendu d'abord : on n'emprunte que pendant la pêche.
    giveBack()
    channeling = false

    caster = caster or W.SecureCaster(BUTTON_NAME)
    if caster and not hooked then
        hooked = true
        -- Le clic armé a servi : le bouton droit redevient le sien.
        caster:HookScript("PostClick", disarm)
    end

    spellName = findFishing()
    bind(mod)

    U.GuardedScript(WorldFrame, "OnMouseDown", function(_, mouseButton)
        local current = module()
        if current then onWorldMouseDown(current, mouseButton) end
    end, function()
        local current = module()
        return current ~= nil and current:IsEnabled()
    end)

    local function relearn()
        local found = findFishing()
        if found ~= spellName then
            spellName = found
            bind(mod)
        end
    end
    mod:RegisterEvent("SKILL_LINES_CHANGED", relearn)
    mod:RegisterEvent("SPELLS_CHANGED", relearn)

    mod:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START", function(_, unit, _, spellID)
        if unit == "player" and isFishing(spellID) then onChannelStart(mod) end
    end)
    mod:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP", function(_, unit, _, spellID)
        if unit == "player" and channeling and isFishing(spellID) then
            onChannelStop(mod)
        end
    end)

    mod:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        if pending then bind(mod) end
        disarm()
    end)
end

local function disableFishing()
    giveBack()
    channeling = false
    armed = false
    if caster and not InCombatLockdown() then ClearOverrideBindings(caster) end
end

--- Une option retirée en pleine prise rend ce qu'elle tenait ; celles qui
--- restent reprennent aussitôt.
---@param mod table
local function fishingSettingChanged(mod)
    if channeling then
        OUI.CVars:ReturnAll(LENDER)
        lend(mod)
    end
    bind(mod)
end

-- =========================================================================
--  Les niveaux
-- =========================================================================

local levelsBlock

--- Les lignes du bloc, et les morceaux de chacune : refaites à chaque
--- relecture dans les mêmes tables, qui ne grandissent qu'avec le nombre de
--- métiers (règle 7).
local levelLines  = {}
local levelPieces = {}

--- Une ligne par métier appris, dans l'ordre de la fiche du client : les
--- principaux d'abord, les secondaires ensuite. Le nom en doré et le niveau,
--- puis la barre, puis le maximum du rang — trois morceaux, pour que le
--- widget règle au pixel le blanc autour de la barre (voir `W.TextBlock`).
---
--- Les retours de `GetProfessions()` ont des trous — un métier principal non
--- appris laisse sa place vide —, d'où le parcours par `select("#", …)` (voir
--- `dev/docs/API_NOTES.md`, la pêche).
---@return string[][]
local function collectLevels()
    wipe(levelLines)
    if not (GetProfessions and GetProfessionInfo) then return levelLines end

    local count   = select("#", GetProfessions())
    local indices = { GetProfessions() }

    for i = 1, count do
        local index = indices[i]
        if index then
            local name, _, rank, maxRank = GetProfessionInfo(index)
            if type(name) == "string" and not U.IsSecret(name)
               and type(rank) == "number" and not U.IsSecret(rank)
               and type(maxRank) == "number" and not U.IsSecret(maxRank) then
                local line   = #levelLines + 1
                local pieces = levelPieces[line] or {}
                levelPieces[line] = pieces

                pieces[1] = L["Profession level"]:format(
                    T.COLOR.NORMAL:WrapTextInColorCode(name), rank)
                pieces[2] = "/"
                pieces[3] = tostring(maxRank)
                levelLines[line] = pieces
            end
        end
    end

    return levelLines
end

---@param mod table
local function applyLevels(mod)
    if not mod:Get("showLevels") then
        if levelsBlock then levelsBlock:Stop() end
        return
    end

    if not levelsBlock then
        levelsBlock = W.TextBlock({
            lines      = collectLevels,
            isLocked   = function() return mod:Get("lockLevels") == true end,
            isCentered = function() return mod:Get("centerLevels") == true end,
            getPos     = function() return mod:Get("levelsX"), mod:Get("levelsY") end,
            setPos     = function(x, y)
                mod:Set("levelsX", x)
                mod:Set("levelsY", y)
            end,
            getScale   = function() return mod:Get("levelsScale") end,
            setScale   = function(scale) mod:Set("levelsScale", scale) end,
        })
        if not levelsBlock then return end
    end

    levelsBlock:ApplyScale()
    levelsBlock:ApplyLock()
    levelsBlock:ApplyPosition()
    levelsBlock:Refresh()
end

--- Une montée de compétence s'annonce en plusieurs événements à la fois : un
--- seul passage pour la rafale (règle 7).
local queueLevels = U.Debounce(T.TIMING.TRACKING_SETTLE, function()
    local mod = OUI.Modules:Get(MODULE)
    if mod and mod:IsEnabled() then applyLevels(mod) end
end)

-- =========================================================================
--  Le temps de fabrication
-- =========================================================================

--- Exemple d'aperçu : l'ordre de grandeur d'un lot ordinaire, quelques
--- dizaines d'objets à deux ou trois secondes pièce.
local CRAFT_PREVIEW = 95

--- Secondes restantes et durée pleine de l'incantation de métier en cours.
---
--- Rend `nil` dans trois cas qui ne se ressemblent pas mais se traitent
--- pareil : rien n'est incanté, ce qui l'est n'est pas un craft, ou le client
--- masque ses horaires (valeur secrète). On préfère ne rien afficher plutôt
--- qu'un nombre qu'on ne sait pas justifier.
---@return number|nil remaining, number|nil duration
local function readCraftCast()
    if not UnitCastingInfo then return nil, nil end

    local _, _, _, startMs, endMs, isTradeskill = UnitCastingInfo("player")
    if not isTradeskill then return nil, nil end
    if type(startMs) ~= "number" or type(endMs) ~= "number" then return nil, nil end
    if U.IsSecret(startMs) or U.IsSecret(endMs) then return nil, nil end

    local duration = (endMs - startMs) / 1000
    if duration <= 0 then return nil, nil end

    return (endMs / 1000) - GetTime(), duration
end

--- Taille du lot, relevée au lancement — avant que la première incantation ne
--- commence. C'est le seul moment où le client la dit.
local craftPending = {}

--- Le lot qui court, ou rien.
local batch = {}

local function stopBatch()
    batch.active, batch.left, batch.castEnd, batch.castDuration = false, nil, nil, nil
end

--- Le joueur vient de lancer un lot : on retient combien d'objets il a
--- demandés. La première incantation s'en saisira.
---@param numCasts any
local function onCraftLaunched(numCasts)
    craftPending.total = (type(numCasts) == "number" and numCasts > 0) and numCasts or nil
end

--- Une incantation de métier vient de commencer.
---
--- Deux lectures d'un même événement : elle **ouvre** le lot si aucun ne
--- court, et elle en **retranche un** sinon — une incantation qui commence
--- veut dire que la précédente est finie. Le client ne publie aucun compteur
--- de ce qui reste ; celui-ci se tient donc tout seul, à partir de la taille
--- demandée et du nombre d'incantations vues.
---@return boolean crafting  faux si ce n'était pas une incantation de métier
local function onCraftCastStart()
    local remaining, duration = readCraftCast()
    if not remaining then return false end

    if batch.active and batch.left then
        batch.left = batch.left - 1
    else
        batch.active = true
        batch.left   = craftPending.total or 1
    end
    craftPending.total = nil

    batch.castEnd      = GetTime() + remaining
    batch.castDuration = duration
    return true
end

local craftBar

---@param mod table
---@return number|nil remaining
local function craftSource(mod)
    if batch.active and batch.left and batch.castEnd then
        local current = batch.castEnd - GetTime()
        if current < 0 then current = 0 end

        local remaining = current + (batch.left - 1) * (batch.castDuration or 0)

        -- Le dernier objet est sorti : on referme soi-même, sans attendre
        -- l'événement de fin. Il arrive, mais s'en remettre à lui seul
        -- laisserait un lot fantôme le jour où il manquerait.
        if remaining <= 0 then
            stopBatch()
            return nil
        end

        return remaining
    end

    if mod:Get("previewCraftBar") then return CRAFT_PREVIEW end
end

---@param mod table
local function applyCraftBar(mod)
    if not mod:Get("showCraftBar") then
        if craftBar then craftBar:Stop() end
        return
    end

    if not craftBar then
        craftBar = W.TimerBar({
            title    = L["Time remaining"],
            source   = function() return craftSource(mod) end,
            isLocked = function() return mod:Get("lockCraftBar") == true end,
            isCentered = function() return mod:Get("centerCraftBar") == true end,
            getPos   = function() return mod:Get("craftBarX"), mod:Get("craftBarY") end,
            setPos   = function(x, y)
                mod:Set("craftBarX", x)
                mod:Set("craftBarY", y)
            end,
            getScale = function() return mod:Get("craftBarScale") end,
            setScale = function(scale) mod:Set("craftBarScale", scale) end,
        })
        if not craftBar then return end
    end

    craftBar:ApplyScale()
    craftBar:ApplyLock()
    craftBar:ApplyPosition()
    craftBar:Start()
end

--- Les trois portes d'entrée d'un lot de craft. Toutes portent `numCasts` en
--- deuxième argument, et le bouton « Tout créer » du client y arrive par
--- `ProfessionsRecipeTransactionMixin:CraftRecipe`, qui ne fait que les
--- appeler : coiffer les trois suffit à tout couvrir.
local CRAFT_CALLS = { "CraftRecipe", "CraftEnchant", "CraftSalvage" }

---@param mod table
local function enableCraft(mod)
    applyCraftBar(mod)

    local live = function() return mod:IsEnabled() end

    if C_TradeSkillUI then
        for i = 1, #CRAFT_CALLS do
            local name = CRAFT_CALLS[i]
            if type(C_TradeSkillUI[name]) == "function" then
                U.GuardedHook(C_TradeSkillUI, name, function(_, numCasts)
                    onCraftLaunched(numCasts)
                end, live)
            end
        end
    end

    -- L'événement arrive pour **tout** ce que le joueur incante ; seul un craft
    -- ouvre le cadre. Le rappel rouvre un cadre caché, qui ne reçoit plus
    -- d'`OnUpdate` (voir `W.TimerBar`).
    mod:RegisterEvent("UNIT_SPELLCAST_START", function(_, unit)
        if unit ~= "player" then return end
        if onCraftCastStart() then applyCraftBar(mod) end
    end)

    -- La fin du lot, par les trois chemins que le client emprunte : la
    -- séquence s'arrête, elle est interrompue, ou elle échoue.
    mod:RegisterEvent("UPDATE_TRADESKILL_CAST_STOPPED", stopBatch)

    local failed = function(_, unit)
        if unit ~= "player" then return end
        stopBatch()
    end
    mod:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED", failed)
    mod:RegisterEvent("UNIT_SPELLCAST_FAILED",      failed)
end

-- =========================================================================
--  Les recharges
-- =========================================================================

--- Les créations à recharge longue. Une icône par entrée, montrée seulement
--- si le personnage connaît le sort ou porte l'objet. Les transmutations
--- partagent une seule recharge : une icône pour toutes, celle de la
--- première connue. Identifiants de Classic Era, notés dans
--- `dev/docs/API_NOTES.md`.
local COOLDOWNS = {
    {
        title  = "Transmute cooldown",
        spells = {
            17187, -- Arcanite
            11479, -- Fer en or
            11480, -- Mithril en vrai-argent
            17559, 17560, 17561, 17562, -- Air, feu, terre, eau
            17563, 17564, 17565, 17566, -- Eau / non-mort, terre / vie
            25146, -- Feu élémentaire
        },
    },
    { title = "Mooncloth cooldown", spells = { 18560 } },
    { title = "Salt shaker cooldown", item = 15846 },
}

local cooldownBadge
---@type table|nil
local cooldownTicker

---@param id number
---@return boolean
local function knowsSpell(id)
    if IsPlayerSpell then return IsPlayerSpell(id) == true end
    return IsSpellKnown ~= nil and IsSpellKnown(id) == true
end

--- Le sort connu d'une entrée, ou `nil`.
---@param entry table
---@return number|nil
local function knownSpell(entry)
    if not entry.spells then return nil end
    for i = 1, #entry.spells do
        if knowsSpell(entry.spells[i]) then return entry.spells[i] end
    end
    return nil
end

---@return boolean
local function cooldownPreview()
    local mod = OUI.Modules:Get(MODULE)
    return mod ~= nil and mod:Get("previewCooldowns") == true
end

--- Le personnage a-t-il cette recharge : le sort appris, ou l'objet en sac ?
---@param entry table
---@return boolean
local function owned(entry)
    if entry.item then
        return C_Item ~= nil and C_Item.GetItemCount ~= nil and C_Item.GetItemCount(entry.item) > 0
    end
    return knownSpell(entry) ~= nil
end

---@param entry table
---@return boolean
local function cooldownShown(entry)
    if not cooldownPreview() then return owned(entry) end

    -- L'aperçu ne montre qu'une case, de quoi placer le cadre : la première
    -- recharge que le personnage a, sinon la première de la liste.
    for i = 1, #COOLDOWNS do
        if owned(COOLDOWNS[i]) then return COOLDOWNS[i] == entry end
    end
    return COOLDOWNS[1] == entry
end

---@param entry table
---@return any
local function cooldownIcon(entry)
    if entry.item then
        return C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(entry.item)
    end
    -- En aperçu, un sort inconnu prête quand même son image : le client la
    -- donne pour n'importe quel sort.
    local spell = knownSpell(entry) or (cooldownPreview() and entry.spells[1])
    if not spell then return nil end
    if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(spell) end
    return GetSpellTexture and GetSpellTexture(spell)
end

--- Début et durée de la recharge, quelle que soit la forme de l'API.
---@param entry table
---@return number|nil start
---@return number|nil duration
local function readCooldown(entry)
    if entry.item then
        local get = (C_Container and C_Container.GetItemCooldown) or GetItemCooldown
        if not get then return nil end
        return get(entry.item)
    end

    local spell = knownSpell(entry)
    if not spell then return nil end
    if C_Spell and C_Spell.GetSpellCooldown then
        local info = C_Spell.GetSpellCooldown(spell)
        if not info then return nil end
        return info.startTime, info.duration
    end
    if GetSpellCooldown then return GetSpellCooldown(spell) end
    return nil
end

---@param seconds number
---@return string
local function formatCooldown(seconds)
    local minutes = math.ceil(seconds / 60)
    if minutes < 60 then return L["Duration minutes"]:format(minutes) end
    local hours = math.floor(minutes / 60)
    if hours < 24 then return L["Duration hours"]:format(hours, minutes % 60) end
    return L["Duration days"]:format(math.floor(hours / 24), hours % 24)
end

--- Un tour complet du compteur du client, en secondes (2^32 ms).
local CLOCK_WRAP = 2 ^ 32 / 1000

--- « Disponible » en vert, ou le temps restant.
---@param entry table
---@return string|nil
local function cooldownLabel(entry)
    -- Une case d'aperçu que le personnage n'a pas : un exemple de chaque
    -- état, disponible pour la première, un temps restant pour les autres.
    if not owned(entry) then
        if entry == COOLDOWNS[1] then return T.COLOR.GREEN:WrapTextInColorCode(L["Cooldown ready"]) end
        return formatCooldown(T.TIMING.PROFESSION_CD_SAMPLE)
    end

    local start, duration = readCooldown(entry)
    if U.IsSecret(start) or U.IsSecret(duration) then return nil end

    -- Le temps global n'est pas une recharge : le sort est disponible.
    if not start or not duration or start <= 0 or duration <= T.TIMING.GCD_MAX then
        return T.COLOR.GREEN:WrapTextInColorCode(L["Cooldown ready"])
    end

    -- Une longue recharge lancée avant la connexion revient avec un départ
    -- **dans le futur** : le serveur l'a datée sur un compteur de 32 bits en
    -- millisecondes, qui a fait le tour. Relevé sur *Forever* : départ
    -- 4 227 623 s pour une heure de 10 047 s. Un tour en moins le remet en place.
    local now = GetTime()
    if start > now then start = start - CLOCK_WRAP end

    local remaining = start + duration - now
    if remaining <= 0 then
        return T.COLOR.GREEN:WrapTextInColorCode(L["Cooldown ready"])
    end
    return formatCooldown(remaining)
end

---@param mod table
local function applyCooldowns(mod)
    if not (mod:IsEnabled() and mod:Get("showCooldowns")) then
        if cooldownBadge then cooldownBadge:Stop() end
        if cooldownTicker then
            cooldownTicker:Cancel()
            cooldownTicker = nil
        end
        return
    end

    if not cooldownBadge then
        local slots = {}
        for i = 1, #COOLDOWNS do
            local entry = COOLDOWNS[i]
            slots[i] = {
                shown = function() return cooldownShown(entry) end,
                icon  = function() return cooldownIcon(entry) end,
                label = function() return cooldownLabel(entry) end,
                title = L[entry.title],
            }
        end

        cooldownBadge = W.IconBadge({
            slots      = slots,
            -- Les icônes seules, sans fond ni bordure : elles se lisent
            -- par-dessus le jeu comme le texte qu'elles portent.
            chrome     = "none",
            getGap     = function() return mod:Get("cooldownsGap") end,
            isLocked   = function() return mod:Get("lockCooldowns") == true end,
            isCentered = function() return mod:Get("centerCooldowns") == true end,
            getPos     = function() return mod:Get("cooldownsX"), mod:Get("cooldownsY") end,
            setPos     = function(x, y)
                mod:Set("cooldownsX", x)
                mod:Set("cooldownsY", y)
            end,
            getScale   = function() return mod:Get("cooldownsScale") end,
            setScale   = function(scale) mod:Set("cooldownsScale", scale) end,
        })
        if not cooldownBadge then return end
    end

    cooldownBadge:ApplyScale()
    cooldownBadge:ApplyLock()
    cooldownBadge:ApplyPosition()
    cooldownBadge:Refresh()

    -- Le temps restant défile : relu à intervalle lent, et seulement tant
    -- que le suivi est allumé (règle 7).
    if not cooldownTicker then
        cooldownTicker = C_Timer.NewTicker(T.TIMING.PROFESSION_CD_TICK, function()
            if cooldownBadge then cooldownBadge:Refresh() end
        end)
    end
end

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

--- La taille d'un cadre, en chiffres : la même que sa poignée.
---@param key string
---@param needs string
---@param min number
---@param max number
---@return table
local function scaleRow(key, needs, min, max)
    return {
        type     = "slider",
        key      = key,
        text     = L["Frame scale"],
        tooltip  = L["Frame scale tip"],
        min      = min,
        max      = max,
        step     = T.SIZE.FRAME_SCALE_STEP,
        decimals = 2,
        disabled = requires(needs),
    }
end

OUI:RegisterModule(MODULE, {
    title    = L["Professions"],
    category = "QoL",
    -- Juste sous le chat, qui est à 40.
    order    = 45,
    -- Les liaisons prioritaires et les attributs du bouton de lancer de la
    -- pêche ne s'écrivent pas en combat : le core diffère l'allumage et
    -- l'extinction.
    secure   = true,

    defaults = {
        showBadge = false,
        preview   = false,
        lockBadge = false,
        centerBadge = false,
        hideInBattleground = false,
        hideWhenDead       = false,
        -- Position du cadre, en décalage de centre à centre, et son échelle.
        -- Réglages sans contrôle dans la page : ils se changent en faisant
        -- glisser le cadre, ou en tirant son coin.
        badgeX     = 0,
        badgeY     = 0,
        badgeScale = 1,

        fishKey         = "",
        fishDoubleClick = false,
        fishSound       = false,

        showLevels   = false,
        lockLevels   = false,
        centerLevels = false,
        -- Mêmes réglages sans contrôle que ceux du cadre de récolte.
        levelsX      = 0,
        levelsY      = 0,
        levelsScale  = 1,

        showCraftBar    = false,
        previewCraftBar = false,
        lockCraftBar    = false,
        centerCraftBar  = false,
        -- Mêmes réglages sans contrôle que ceux du cadre de récolte.
        craftBarX       = 0,
        craftBarY       = -(T.SIZE.COUNTDOWN_TEXT + T.SIZE.SECTION_H + T.SIZE.TOOL_PAD * 2),
        craftBarScale   = 1,

        showCooldowns   = false,
        previewCooldowns = false,
        lockCooldowns   = false,
        centerCooldowns = false,
        -- Mêmes réglages sans contrôle que ceux du cadre de récolte.
        cooldownsX      = 0,
        cooldownsY      = 0,
        cooldownsScale  = 1,
        -- Assez pour que deux « Disponible » côte à côte ne se touchent pas.
        cooldownsGap    = T.SIZE.BADGE_LABEL_W - T.SIZE.BADGE_ICON + T.SIZE.BADGE_GAP,
    },

    options = {
        { type = "header", text = L["Gathering"] },
        {
            type    = "toggle",
            key     = "showBadge",
            text    = L["Missing tracking"],
            tooltip = L["Missing tracking tip"],
        },
        {
            type     = "toggle",
            key      = "preview",
            edit     = "preview",
            text     = L["Missing tracking preview"],
            tooltip  = L["Missing tracking preview tip"],
            disabled = requires("showBadge"),
        },
        {
            type     = "toggle",
            key      = "lockBadge",
            edit     = "lock",
            text     = L["Lock missing tracking"],
            tooltip  = L["Lock missing tracking tip"],
            disabled = requires("showBadge"),
        },
        {
            type     = "toggle",
            key      = "centerBadge",
            text     = L["Center on screen"],
            tooltip  = L["Center on screen tip"],
            disabled = requires("showBadge"),
        },
        scaleRow("badgeScale", "showBadge", T.SIZE.BADGE_SCALE_MIN, T.SIZE.BADGE_SCALE_MAX),
        {
            type     = "toggle",
            key      = "hideInBattleground",
            text     = L["Hide missing tracking in battlegrounds"],
            tooltip  = L["Hide missing tracking in battlegrounds tip"],
            disabled = requires("showBadge"),
        },
        {
            type     = "toggle",
            key      = "hideWhenDead",
            text     = L["Hide missing tracking when dead"],
            tooltip  = L["Hide missing tracking when dead tip"],
            disabled = requires("showBadge"),
        },

        { type = "header", text = L["Profession levels"] },
        {
            type    = "toggle",
            key     = "showLevels",
            text    = L["Show profession levels"],
            tooltip = L["Show profession levels tip"],
        },
        {
            type     = "toggle",
            key      = "lockLevels",
            edit     = "lock",
            text     = L["Lock profession levels"],
            tooltip  = L["Lock profession levels tip"],
            disabled = requires("showLevels"),
        },
        {
            type     = "toggle",
            key      = "centerLevels",
            text     = L["Center on screen"],
            tooltip  = L["Center on screen tip"],
            disabled = requires("showLevels"),
        },
        scaleRow("levelsScale", "showLevels", T.SIZE.TEXT_BLOCK_SCALE_MIN, T.SIZE.TEXT_BLOCK_SCALE_MAX),

        { type = "header", text = L["Crafting"] },
        {
            type    = "toggle",
            key     = "showCraftBar",
            text    = L["Craft timer"],
            tooltip = L["Craft timer tip"],
        },
        {
            type     = "toggle",
            key      = "previewCraftBar",
            edit     = "preview",
            text     = L["Craft timer preview"],
            tooltip  = L["Craft timer preview tip"],
            disabled = requires("showCraftBar"),
        },
        {
            type     = "toggle",
            key      = "lockCraftBar",
            edit     = "lock",
            text     = L["Lock craft timer"],
            tooltip  = L["Lock craft timer tip"],
            disabled = requires("showCraftBar"),
        },
        {
            type     = "toggle",
            key      = "centerCraftBar",
            text     = L["Center on screen"],
            tooltip  = L["Center on screen tip"],
            disabled = requires("showCraftBar"),
        },
        scaleRow("craftBarScale", "showCraftBar", T.SIZE.TIMER_SCALE_MIN, T.SIZE.TIMER_SCALE_MAX),

        { type = "header", text = L["Profession cooldowns"] },
        {
            type    = "toggle",
            key     = "showCooldowns",
            text    = L["Show profession cooldowns"],
            tooltip = L["Show profession cooldowns tip"],
        },
        {
            type     = "toggle",
            key      = "previewCooldowns",
            edit     = "preview",
            text     = L["Profession cooldowns preview"],
            tooltip  = L["Profession cooldowns preview tip"],
            disabled = requires("showCooldowns"),
        },
        {
            type     = "toggle",
            key      = "lockCooldowns",
            edit     = "lock",
            text     = L["Lock profession cooldowns"],
            tooltip  = L["Lock profession cooldowns tip"],
            disabled = requires("showCooldowns"),
        },
        {
            type     = "toggle",
            key      = "centerCooldowns",
            text     = L["Center on screen"],
            tooltip  = L["Center on screen tip"],
            disabled = requires("showCooldowns"),
        },
        scaleRow("cooldownsScale", "showCooldowns", T.SIZE.BADGE_SCALE_MIN, T.SIZE.BADGE_SCALE_MAX),
        {
            type     = "slider",
            key      = "cooldownsGap",
            text     = L["Icon spacing"],
            tooltip  = L["Icon spacing tip"],
            min      = 0,
            max      = T.SIZE.BADGE_GAP_MAX,
            step     = 1,
            disabled = requires("showCooldowns"),
        },

        { type = "header", text = L["Fishing"] },
        {
            type    = "keybind",
            key     = "fishKey",
            text    = L["Fishing key"],
            tooltip = L["Fishing key tip"],
        },
        {
            type    = "toggle",
            key     = "fishDoubleClick",
            text    = L["Double right-click to fish"],
            tooltip = L["Double right-click to fish tip"],
        },
        {
            type    = "toggle",
            key     = "fishSound",
            text    = L["Fishing sound"],
            tooltip = L["Fishing sound tip"],
        },
    },

    OnEnable = function(self)
        apply(self)
        applyLevels(self)
        enableFishing(self)
        enableCraft(self)
        applyCooldowns(self)

        -- Le client annonce chaque changement de suivi : c'est l'événement qui
        -- allume et éteint les icônes.
        self:RegisterEvent("MINIMAP_UPDATE_TRACKING", queueRefresh)

        -- Le métier appris, oublié, ou simplement rendu par le serveur à la
        -- connexion : la liste des suivis change avec lui.
        self:RegisterEvent("SPELLS_CHANGED", queueRefresh)

        -- La liste n'est pas remplie avant l'entrée en jeu, et un rechargement
        -- à chaud passe par là lui aussi. C'est aussi l'entrée et la sortie
        -- d'un champ de bataille.
        self:RegisterEvent("PLAYER_ENTERING_WORLD", queueRefresh)
        self:RegisterEvent("PLAYER_ENTERING_WORLD", queueLevels)

        -- La mort, le passage en fantôme et la résurrection.
        self:RegisterEvent("PLAYER_DEAD", queueRefresh)
        self:RegisterEvent("PLAYER_ALIVE", queueRefresh)
        self:RegisterEvent("PLAYER_UNGHOST", queueRefresh)

        -- Un point de compétence gagné, un métier appris ou oublié.
        self:RegisterEvent("SKILL_LINES_CHANGED", queueLevels)
        self:RegisterEvent("CHAT_MSG_SKILL", queueLevels)
    end,

    OnDisable = function(self)
        applyCooldowns(self)
        if badge then badge:Stop() end
        if levelsBlock then levelsBlock:Stop() end
        stopBatch()
        if craftBar then craftBar:Stop() end
        disableFishing()
    end,

    OnSettingChanged = function(self)
        apply(self)
        applyLevels(self)
        applyCraftBar(self)
        applyCooldowns(self)
        fishingSettingChanged(self)
    end,
})
