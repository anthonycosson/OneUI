-- =========================================================================
--  OneUI — Modules/Notes.lua
--  Des notes à soi, posées à l'écran.
--
--  Chaque note a son cadre, que le joueur montre ou non, déplace, verrouille,
--  élargit, et habille ou non d'un fond noir dont il choisit l'opacité. On
--  les écrit dans une fenêtre à part (`W.NoteEditor`), ouverte depuis la page
--  ou par `/oui notes`.
--
--  ## La syntaxe
--
--      # Titre        ## Sous-titre      ### Petit titre
--      - puce         1. numérotée       [ ] tâche     [x] tâche faite
--      @[ ] tâche hebdomadaire, décochée seule à la remise à zéro du mercredi
--      **gras**       *italique*         ~~barré~~     {rouge}couleur{/}
--      ---            séparateur
--
--  Deux espaces devant une puce, une case ou un numéro la décalent d'un
--  niveau. Une case cochée à l'écran passe sa ligne en vert et barrée : le
--  module réécrit `[ ]` en `[x]` dans le texte, qui reste la seule source.
--
--  ## Où vivent les notes
--
--  **Au compte, hors profils** (`AccountData`) : les mêmes notes sur tous les
--  personnages, et une bascule de profil n'en perd aucune. Ce ne sont pas des
--  réglages — rien à mettre à zéro, rien à exporter avec un profil.
--
--  Les cadres sont posés par `UI/Widgets/NoteView.lua` : le module ne dessine
--  rien. Réversibilité (règle 6) : éteint, tous les cadres se cachent et la
--  fenêtre se ferme.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local U    = OUI.Util
local W    = OUI.Widgets
local L    = ns.L

local MODULE = "Notes"

---@return table|nil
local function module()
    return OUI.Modules:Get(MODULE)
end

--- Les notes, dans l'ordre de création.
---@param mod table
---@return table
local function notes(mod)
    local data = mod:AccountData()
    data.notes = data.notes or {}
    return data.notes
end

-- =========================================================================
--  Les cadres
-- =========================================================================

--- Un cadre par note, par identifiant. Jamais détruits (règle 7) : une note
--- supprimée laisse un cadre caché, et son identifiant n'est jamais redonné.
local views = {}

--- Coche ou décoche la case de la ligne `index` du texte.
---@param text string
---@param index number
---@return string
local function toggleLine(text, index)
    local out, i = {}, 0
    for line in ((text or "") .. "\n"):gmatch("([^\n]*)\n") do
        i = i + 1
        if i == index then
            local first, last, mark = line:find("%[([ xX])%]")
            if first and last then
                line = line:sub(1, first) .. (mark == " " and "x" or " ") .. line:sub(last)
            end
        end
        out[#out + 1] = line
    end
    return table.concat(out, "\n")
end

local editor
local openEditor   -- déclarée plus bas

-- =========================================================================
--  Les cases hebdomadaires
-- =========================================================================

local WEEK = 7 * 24 * 3600

--- L'heure (`time()`) de la dernière remise à zéro hebdomadaire. Le client
--- la donne quand il le peut ; à défaut, le dernier mercredi à l'heure du
--- thème.
---@return number
local function lastWeeklyReset()
    local now = time()
    if C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset then
        local left = C_DateAndTime.GetSecondsUntilWeeklyReset()
        if type(left) == "number" and left > 0 then return now + left - WEEK end
    end

    local today = date("*t", now)
    local back = (today.wday - T.TIMING.WEEKLY_RESET_WDAY) % 7
    local reset = time({
        year = today.year, month = today.month, day = today.day - back,
        hour = T.TIMING.WEEKLY_RESET_HOUR, min = 0, sec = 0,
    })
    if reset > now then reset = reset - WEEK end
    return reset
end

--- Décoche les cases hebdomadaires (`@[x]`, `- @[x]`) d'un texte.
---@param text string
---@return string
local function uncheckWeekly(text)
    local out = {}
    for line in ((text or "") .. "\n"):gmatch("([^\n]*)\n") do
        line = line:gsub("^(%s*@%[)[xX]%]", "%1 ]")
        line = line:gsub("^(%s*%- @%[)[xX]%]", "%1 ]")
        out[#out + 1] = line
    end
    return table.concat(out, "\n")
end

local applyNote   -- déclarée plus bas

--- Décoche ce qui doit l'être depuis la dernière remise à zéro.
---
--- Une note retient la remise qu'elle a déjà vue (`resetAt`). Une heure de
--- marge : l'API rend un compte de secondes qui bouge d'un appel à l'autre,
--- et la même remise ne doit pas passer deux fois.
---@param mod table
local function checkResets(mod)
    local reset = lastWeeklyReset()
    local list = notes(mod)
    for i = 1, #list do
        local note = list[i]
        if not note.resetAt then
            note.resetAt = reset
        elseif reset > note.resetAt + 3600 then
            note.resetAt = reset
            local text = uncheckWeekly(note.text)
            if text ~= note.text then
                note.text = text
                applyNote(mod, note)
                if editor then editor:Reload(note) end
            end
        end
    end
end

---@type table|nil
local resetTicker

---@param mod table
---@param note table
function applyNote(mod, note)
    local view = views[note.id]

    if not (mod:IsEnabled() and note.shown) then
        if view then view:Stop() end
        return
    end

    if not view then
        view = W.NoteView({
            getText       = function() return note.text end,
            emptyText     = L["Empty note"],
            weeklyTip     = L["Weekly checkbox tip"],
            onToggle      = function(line)
                note.text = toggleLine(note.text, line)
                view:Refresh()
                if editor then editor:Reload(note) end
            end,
            getWidth      = function() return note.width end,
            hasBackground = function() return note.background == true end,
            getOpacity    = function() return note.opacity end,
            -- Le mode édition libère toutes les notes, sans toucher à leur
            -- verrou : il revient tel quel à la sortie.
            isLocked      = function() return note.locked == true and not OUI:IsEditMode() end,
            -- Même chose pour le survol : en mode édition, tout se voit.
            revealOnHover = function() return note.hoverOnly == true and not OUI:IsEditMode() end,
            -- Le crayon, à droite, ouvre la fenêtre sur cette note, même verrouillée.
            onEdit        = function() openEditor(mod, note) end,
            editTitle     = L["Edit note"],
            editTip       = L["Edit note tip"],
            -- L'œil, au-dessus, réduit la note à un bandeau à son nom.
            isCollapsed   = function() return note.collapsed == true end,
            getTitle      = function() return note.title or "" end,
            onCollapse    = function()
                note.collapsed = not note.collapsed
                view:Refresh()
            end,
            collapseTitle = L["Collapse note"],
            collapseTip   = function()
                return L[note.collapsed and "Expand note tip" or "Collapse note tip"]
            end,
            getPos        = function() return note.x or 0, note.y or 0 end,
            setPos        = function(x, y) note.x, note.y = x, y end,
            getScale      = function() return note.scale end,
            setScale      = function(scale) note.scale = scale end,
        })
        views[note.id] = view
    end

    view:Apply()
end

---@param mod table
local function applyAll(mod)
    local list = notes(mod)
    for i = 1, #list do applyNote(mod, list[i]) end
end

--- La frappe arrive lettre par lettre : les cadres se relisent une fois la
--- rafale passée (règle 7).
local queueRefresh = U.Debounce(T.TIMING.NOTE_SAVE_DELAY, function()
    local mod = module()
    if mod and mod:IsEnabled() then applyAll(mod) end
end)

-- =========================================================================
--  La fenêtre d'édition
-- =========================================================================

---@param mod table
---@return table
local function newNote(mod)
    local data = mod:AccountData()
    data.nextId = (data.nextId or 0) + 1

    -- Une note neuve se montre tout de suite, sur fond noir : c'est le geste
    -- du joueur qui la crée, pas un défaut de l'addon.
    local note = {
        id         = data.nextId,
        title      = L["Note number"]:format(data.nextId),
        text       = "",
        shown      = true,
        locked     = false,
        hoverOnly  = false,
        background = true,
        opacity    = T.ALPHA.NOTE_BG_DEFAULT,
        width      = T.SIZE.NOTE_W,
        scale      = 1,
        x          = 0,
        y          = 0,
        resetAt    = lastWeeklyReset(),
    }
    local list = notes(mod)
    list[#list + 1] = note
    applyNote(mod, note)
    return note
end

---@param mod table
---@param note table
local function deleteNote(mod, note)
    local list = notes(mod)
    for i = #list, 1, -1 do
        if list[i] == note then table.remove(list, i) end
    end
    if views[note.id] then views[note.id]:Stop() end
end

--- Ouvre la fenêtre, sur `target` quand elle est donnée.
---@param mod table
---@param target? table
function openEditor(mod, target)
    if not editor then
        editor = W.NoteEditor("OneUINoteEditor", {
            notes    = function() return notes(mod) end,
            create   = function() return newNote(mod) end,
            delete   = function(note) deleteNote(mod, note) end,
            setField = function(note, key, value)
                note[key] = value
                -- Le titre est écrit sur le bandeau d'une note réduite.
                if key == "text" or key == "title" then
                    queueRefresh()
                else
                    applyNote(mod, note)
                end
            end,
        })
    end
    editor:Open(target)
end

-- =========================================================================
--  Déclaration du module
-- =========================================================================

OUI:RegisterModule(MODULE, {
    title    = L["Notes"],
    category = "MythicRaid",
    order    = 40,

    options = {
        { type = "header", text = L["Notes"] },
        { type = "description", text = L["Notes description"] },
        {
            type    = "button",
            text    = L["Open notes"],
            label   = L["Open"],
            tooltip = L["Open notes tip"],
            onClick = function()
                local mod = module()
                if mod and mod:IsEnabled() then openEditor(mod) end
            end,
        },
    },

    OnEnable = function(self)
        checkResets(self)
        applyAll(self)

        self:RegisterMessage(OUI.MESSAGES.EDIT_MODE, function() applyAll(self) end)

        -- La fin d'un écran de chargement : au premier lancement du jeu, la
        -- police des notes n'est souvent prête qu'à ce moment.
        self:RegisterEvent("PLAYER_ENTERING_WORLD", function(_, login, reload)
            queueRefresh()
            if not (login or reload) then return end
            for _, view in pairs(views) do view:WatchFont() end
        end)

        -- La remise à zéro peut tomber en jeu : on la guette, lentement.
        if not resetTicker then
            resetTicker = C_Timer.NewTicker(T.TIMING.NOTE_RESET_CHECK, function()
                local mod = module()
                if mod and mod:IsEnabled() then checkResets(mod) end
            end)
        end
    end,

    OnDisable = function(self)
        if resetTicker then
            resetTicker:Cancel()
            resetTicker = nil
        end
        applyAll(self)
        if editor then editor:Hide() end
    end,

    --- `/oui notes`.
    OpenEditor = function(self)
        if self:IsEnabled() then openEditor(self) end
    end,
})
