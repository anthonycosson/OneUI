-- =========================================================================
--  OneUI — UI/Widgets/IconBadge.lua
--  Une rangée d'icônes cliquables, posée à même l'écran.
--
--  Même socle que la barre d'outils de groupe (`W.Panel`, voir
--  `UI/Widgets/MarkerBar.lua`) : un cadre, un fond, une position que le joueur
--  pose une fois pour toutes, une poignée d'échelle dans le coin. Rien dedans
--  que des icônes.
--
--  **Une icône vaut la phrase qu'on n'écrit pas.** Celles qu'on y met sont
--  celles du client — l'image que le joueur a déjà vue dans le menu où il
--  devra retourner —, et le cadre n'a donc rien à expliquer : il montre ce qui
--  manque, et le clic va le chercher. Ce qu'il y aurait à dire de plus tient
--  dans l'infobulle de chaque icône, qui est l'endroit de l'addon où vivent
--  les explications.
--
--  **La rangée se recompose à chaque passage.** Les cases sont construites une
--  fois pour toutes — les frames ne se détruisent pas (règle 7) —, mais seules
--  celles qui ont quelque chose à montrer sont posées, et le cadre se remesure
--  sur elles. Une case cachée ne laisse donc pas de trou : deux icônes, une
--  icône, ou pas de cadre du tout. L'appelant peut demander un nombre
--  d'icônes par ligne et le sens dans lequel le cadre grandit.
--
--  Le widget ne sait pas ce qu'il montre : chaque case lui donne une fonction
--  qui dit s'il y a lieu de paraître, une qui rend l'image, et ce que le clic
--  déclenche.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local W    = OUI.Widgets
local U    = OUI.Util

---@class OUI.IconBadgeSlot
---@field shown fun(): boolean        y a-t-il lieu de montrer cette case ?
---@field icon fun(): any             son image : identifiant de fichier ou atlas
---@field title? string               titre de son infobulle
---@field tip? string                 corps de son infobulle
---@field onClick? fun()              ce que le clic déclenche
---@field reserved? fun(): boolean  garde-t-elle sa place dans la rangée ? (`fixedSlots`)
---@field action? fun(): table|nil   attributs de l'action sécurisée du clic (`type`, `spell`, `unit`, `macrotext`)
---@field count? fun(): number|nil   chiffre posé dans le coin de l'icône, montré à partir de 2
---@field countFrom? number           à partir de quel chiffre `count` se montre (2 par défaut)
---@field countWarn? number           stock coloré : vert à partir de ce chiffre, jaune en dessous, rouge à 0
---@field onCooldown? fun(): boolean  le décompte est une recharge, pas un buff : il reste blanc
---@field label? fun(): string|nil   texte posé sous l'icône (déjà coloré par l'appelant)
---@field item? fun(): number|nil   objet dont l'infobulle du client s'affiche au survol, `tip` dessous
---@field dimmed? fun(): boolean     icône grisée : ce qu'elle montre est déjà là
---@field expires? fun(): number|nil instant (`GetTime()`) où finit ce qu'elle montre ; décompte sur l'icône

---@class OUI.IconBadgeOpts
---@field slots OUI.IconBadgeSlot[]
---@field getPos? fun(): number, number
---@field setPos? fun(x: number, y: number)
---@field isLocked? fun(): boolean
---@field isCentered? fun(): boolean
---@field getGap? fun(): number|nil  écart entre deux cases, en pixels (`T.SIZE.BADGE_GAP` par défaut)
---@field chrome? string            habillage du cadre (`W.Panel`) ; "none" pour les icônes seules
---@field fixedSlots? boolean        chaque case garde sa place, même quand une voisine est cachée
---@field getScale? fun(): number|nil
---@field setScale? fun(scale: number)
---@field getLayout? fun(): number|nil, string|nil  icônes par ligne (0 = toutes) et sens (`GROWTH`)
---@field getOrder? fun(): number[]|nil  indices des cases dans l'ordre voulu ; les absentes suivent
---@field getTimerScale? fun(): number|nil  taille du décompte, en multiple de sa police (1 par défaut)
---@field isFolded? fun(): boolean     vrai : la rangée n'est qu'un bandeau à son nom, de même largeur
---@field onFold? fun()                 clic sur l'œil, à droite du cadre ; sans lui, pas d'œil
---@field foldTitle? string             nom écrit sur le bandeau
---@field foldTipTitle? string
---@field foldTip? string|fun(): string
---@field getCountScale? fun(): number|nil  taille du chiffre du coin, de même ; sans elle, la police telle quelle

--- Sens d'agrandissement -> point du cadre qui reste fixe, coin d'où partent
--- les icônes, et sens des colonnes et des lignes. « Depuis le centre » garde
--- le cadre centré sur sa position, comme avant que le sens se choisisse.
local GROWTH = {
    CENTER     = { anchor = "CENTER",      corner = "TOPLEFT",     sx =  1, sy = -1 },
    RIGHT_DOWN = { anchor = "TOPLEFT",     corner = "TOPLEFT",     sx =  1, sy = -1 },
    LEFT_DOWN  = { anchor = "TOPRIGHT",    corner = "TOPRIGHT",    sx = -1, sy = -1 },
    RIGHT_UP   = { anchor = "BOTTOMLEFT",  corner = "BOTTOMLEFT",  sx =  1, sy =  1 },
    LEFT_UP    = { anchor = "BOTTOMRIGHT", corner = "BOTTOMRIGHT", sx = -1, sy =  1 },
}

--- Les sens proposés, dans l'ordre d'une liste de réglages.
W.ICON_BADGE_GROWTH = { "CENTER", "RIGHT_DOWN", "LEFT_DOWN", "RIGHT_UP", "LEFT_UP" }

--- Pose une image sur une texture. Un nom d'atlas ou un identifiant de
--- fichier : le premier est une chaîne, le second un nombre, et c'est tout ce
--- qu'il y a à distinguer.
---@param texture table
---@param source any
---@return boolean painted
local function paint(texture, source)
    if type(source) == "string" then
        return T.TrySetAtlas(texture, source)
    end

    if source then
        texture:SetTexture(source)
        return true
    end

    return false
end

--- Ce qu'une action sécurisée peut porter.
local ACTION_ATTRIBUTES = { "type", "spell", "unit", "macrotext" }

--- Pose l'action d'un clic ; sans action, le clic ne fait plus rien.
---@param button table
---@param action table|nil
local function arm(button, action)
    for i = 1, #ACTION_ATTRIBUTES do
        local name = ACTION_ATTRIBUTES[i]
        button:SetAttribute(name, action and action[name] or nil)
    end
end

--- Temps restant, court : « 58 m », « 1 h », « 12 s ». Le format du client,
--- déjà traduit, quand il existe.
---@param seconds number
---@return string
local function remaining(seconds)
    if SecondsToTimeAbbrev then
        local format, value = SecondsToTimeAbbrev(seconds)
        if format then return format:format(value) end
    end
    return U.Clock(seconds)
end

--- Rangée d'icônes, masquée au départ.
---@param opts OUI.IconBadgeOpts
---@return table
function W.IconBadge(opts)
    local slots = opts.slots or {}

    -- **Une case sécurisée protège tout le cadre** : en combat, le client
    -- refuse de le montrer, le cacher, le retailler ou le déplacer. La rangée
    -- reste alors telle quelle, et l'appelant la relit à la sortie de combat.
    local secure = false
    for index = 1, #slots do
        if slots[index].action then secure = true end
    end

    ---@return boolean
    local function frozen()
        return secure and InCombatLockdown()
    end

    --- Icônes par ligne (0 = toutes sur une) et sens d'agrandissement.
    ---@return number perRow, table growth
    local function layout()
        local perRow, growth
        if opts.getLayout then perRow, growth = opts.getLayout() end
        return math.max(math.floor(tonumber(perRow) or 0), 0), GROWTH[growth] or GROWTH.CENTER
    end

    -- L'état posé à l'écran, pas le réglage : en combat, le second change
    -- avant le premier.
    local folded = opts.isFolded ~= nil and opts.isFolded() == true

    -- Taille provisoire : le cadre se mesure sur les cases qu'il montre, à
    -- chaque passage.
    local panel = W.Panel({
        width    = T.SIZE.BADGE_ICON,
        height   = T.SIZE.BADGE_ICON,
        chrome   = opts.chrome,
        getPos   = opts.getPos,
        setPos   = opts.setPos,
        isLocked = function()
            return frozen() or (opts.isLocked ~= nil and opts.isLocked() == true)
        end,
        isCentered = opts.isCentered,
        getAnchor  = function()
            local _, growth = layout()
            if not folded then return growth.anchor end
            -- Réduit, c'est le haut qui reste fixe : l'œil ne bouge pas.
            local side = growth.anchor:match("LEFT") or growth.anchor:match("RIGHT") or ""
            return "TOP" .. side
        end,

        -- Le cadre ne se retaille pas, il change d'**échelle** : ce que le
        -- joueur règle est de quelle taille il voit la rangée, et les icônes
        -- grossissent avec elle. Le verrou range la poignée avec la position.
        minScale = T.SIZE.BADGE_SCALE_MIN,
        maxScale = T.SIZE.BADGE_SCALE_MAX,
        getScale = opts.getScale,
        setScale = opts.setScale,
    })

    -- **La poignée sort du cadre.** Il n'y a plus de marge où la loger, et la
    -- poser dans le coin la mettrait sur ce qui se clique : le geste de
    -- redimensionner disputerait ses pixels au geste que ce cadre existe pour
    -- offrir. Accrochée par son propre coin haut-gauche au coin bas-droit du
    -- panneau, elle pend dehors, ne recouvre rien, et disparaît avec le verrou
    -- comme avant.
    if panel.ResizeGrip then
        panel.ResizeGrip:ClearAllPoints()
        panel.ResizeGrip:SetPoint("TOPLEFT", panel, "BOTTOMRIGHT", 0, 0)
    end

    local foldTitle
    if opts.onFold then
        panel:AddSideButton(T.TEXTURE.NOTE_COLLAPSE, opts.onFold, opts.foldTipTitle, opts.foldTip)

        foldTitle = panel:CreateFontString(nil, "ARTWORK", T.FONT.SECTION)
        foldTitle:SetPoint("LEFT", panel, "LEFT", T.SIZE.BADGE_GAP, 0)
        foldTitle:SetPoint("RIGHT", panel, "RIGHT", -T.SIZE.BADGE_GAP, 0)
        foldTitle:SetJustifyH("CENTER")
        foldTitle:SetWordWrap(false)
        foldTitle:SetTextColor(T.COLOR.NORMAL:GetRGB())
        foldTitle:SetText(opts.foldTitle or "")
        foldTitle:Hide()
    end

    local buttons = {}

    -- Une case qui écrit sous son icône allonge toutes les cases de la
    -- hauteur du texte : la grille reste régulière.
    local labelled = false
    for index = 1, #slots do
        if slots[index].label then labelled = true end
    end

    for index = 1, #slots do
        local slot   = slots[index]
        local template = slot.action and T.Template("SECURE_ACTION")
        local button = CreateFrame("Button", nil, panel, template or nil)
        button:SetSize(T.SIZE.BADGE_ICON, T.SIZE.BADGE_ICON)
        button:Hide()

        -- Au relâchement seulement, pour que l'action ne parte pas deux fois
        -- (voir `UI/Widgets/SecureMenu.lua`).
        if template then
            button:RegisterForClicks("AnyUp")
            button:SetAttribute("useOnKeyDown", false)
            button.secureAction = true
        end

        local image = button:CreateTexture(nil, "ARTWORK")
        image:SetAllPoints(button)
        button.image = image

        -- **La surbrillance du client, et par-dessus l'icône.** La lueur
        -- centrale des boutons de la barre d'outils passe derrière, ce qui
        -- marche pour un marqueur de raid — troué — et pas du tout pour une
        -- icône de sort, qui est un carré plein : rien ne s'allumerait sous le
        -- curseur, et rien n'annoncerait que ça se clique.
        button:SetHighlightTexture(T.TEXTURE.ICON_HIGHLIGHT, "ADD")

        -- Le chiffre dit combien il en manque, quand une icône en vaut plusieurs.
        if slot.count then
            local count = button:CreateFontString(nil, "OVERLAY", T.FONT.SLOT_BADGE)
            count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -T.SIZE.BADGE_GAP, T.SIZE.BADGE_GAP)
            button.count = count
            -- Sa couleur d'origine, rendue quand un zéro rouge remonte.
            button.countColor = CreateColor(count:GetTextColor())
        end

        -- Le temps qui reste, au milieu de l'icône grisée.
        if slot.expires then
            local timer = button:CreateFontString(nil, "OVERLAY", T.FONT.BADGE_TIMER)
            timer:SetPoint("CENTER", button, "CENTER", 0, 0)
            button.timer = timer
            button.timerColor = CreateColor(timer:GetTextColor())        end

        if slot.label then
            local label = button:CreateFontString(nil, "OVERLAY", T.FONT.BADGE_LABEL)
            label:SetPoint("TOP", button, "BOTTOM", 0, -T.SIZE.BADGE_LABEL_GAP)
            label:SetWidth(T.SIZE.BADGE_LABEL_W)
            label:SetJustifyH("CENTER")
            label:SetWordWrap(false)
            button.label = label
        end

        if slot.onClick then
            button:SetScript("OnClick", function() slot.onClick() end)
        end

        -- **Glisser une icône déplace le cadre.** Une case prend la souris
        -- pour son clic et son infobulle ; sans contour autour, il ne restait
        -- presque rien du cadre à saisir. Le geste est rendu au panneau, qui
        -- refuse lui-même quand il est verrouillé.
        button:RegisterForDrag("LeftButton")
        button:SetScript("OnDragStart", function()
            local start = panel:GetScript("OnDragStart")
            if start then start(panel) end
        end)
        button:SetScript("OnDragStop", function()
            local stop = panel:GetScript("OnDragStop")
            if stop then stop(panel) end
        end)

        -- **C'est ici que l'explication vit.** Le cadre ne porte aucun texte :
        -- une case dit ce qui manque par son image, et le reste — son nom, ce
        -- que le clic fera — se lit au survol, comme partout ailleurs dans
        -- l'addon. Chaque case a son titre : elle ne montre jamais qu'une
        -- seule chose.
        --
        -- Une case qui montre un objet prête l'infobulle du client à cet
        -- objet : ce qu'il fait, exactement comme dans les sacs. Ce que le
        -- clic fera suit, en dessous.
        if slot.item then
            button:SetScript("OnEnter", function(self)
                local item = slot.item()
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if item and GameTooltip.SetItemByID then
                    GameTooltip:SetItemByID(item)
                elseif slot.title then
                    GameTooltip_SetTitle(GameTooltip, slot.title)
                end
                if slot.tip then
                    GameTooltip:AddLine(" ")
                    GameTooltip_AddNormalLine(GameTooltip, slot.tip, true)
                end
                GameTooltip:Show()
            end)
            button:SetScript("OnLeave", function() GameTooltip:Hide() end)
        elseif slot.title or slot.tip then
            W.Tooltip(button, slot.title, slot.tip)
        end

        buttons[index] = button
    end

    --- Place de chaque case dans la grille (à partir de 0). Une seule table,
    --- réemployée (règle 7).
    local places = {}

    --- Les indices des cases dans l'ordre où les poser : celui que l'appelant
    --- demande, puis celles qu'il n'a pas nommées, dans l'ordre de `slots`.
    local sequence, seen = {}, {}

    ---@return number[]
    local function ordered()
        wipe(sequence)
        wipe(seen)
        local wanted = opts.getOrder and opts.getOrder()
        if wanted then
            for i = 1, #wanted do
                local index = wanted[i]
                if slots[index] and not seen[index] then
                    seen[index] = true
                    sequence[#sequence + 1] = index
                end
            end
        end
        for index = 1, #slots do
            if not seen[index] then sequence[#sequence + 1] = index end
        end
        return sequence
    end

    --- Pose les cases visibles sur la grille et remesure le cadre.
    ---
    --- Avec `fixedSlots`, la place d'une case ne dépend que des cases
    --- réservées, jamais de celles qu'on montre : une case cachée laisse son
    --- trou, et rien ne glisse quand elle revient. Sans, les cases visibles se
    --- suivent.
    ---
    --- **Le cadre est la grille, au pixel près** : aucune marge, ni pour
    --- respirer ni pour loger la poignée. Il porte des icônes, qui sont déjà des
    --- carrés finis, et l'habillage les cerne de lui-même en débordant vers
    --- l'extérieur (voir `W.PanelChrome`).
    ---@param visible table  indices des cases à montrer, dans l'ordre
    local function reflow(visible)
        wipe(places)
        local count = 0

        if opts.fixedSlots then
            local order = ordered()
            for i = 1, #order do
                local index = order[i]
                if slots[index].reserved == nil or slots[index].reserved() then
                    places[index] = count
                    count = count + 1
                end
            end
        end

        -- Une case visible sans place réservée prend la suivante.
        for i = 1, #visible do
            if not places[visible[i]] then
                places[visible[i]] = count
                count = count + 1
            end
        end

        local perRow, growth = layout()
        local columns = (perRow > 0 and perRow < count) and perRow or count
        local rows    = math.ceil(count / columns)
        local icon = T.SIZE.BADGE_ICON
        local gap  = math.max(tonumber(opts.getGap and opts.getGap()) or T.SIZE.BADGE_GAP, 0)

        -- Une case a la largeur de l'icône : l'écart réglé est celui qu'on voit
        -- entre deux icônes. Le texte, centré dessous, peut déborder de part
        -- et d'autre ; c'est à l'écart de lui laisser la place. La case
        -- grandit seulement de la hauteur du texte.
        local labelH = labelled and (T.SIZE.BADGE_LABEL_GAP + T.SIZE.BADGE_LABEL_H) or 0
        local cellW  = icon
        local cellH  = icon + labelH
        local insetX = 0
        -- Vers le haut, la case part de son bas : l'icône monte de la hauteur
        -- du texte pour le garder sous elle.
        local insetY = growth.sy > 0 and labelH or 0

        -- Réduite, la rangée garde sa largeur et perd sa hauteur.
        local height = folded and T.SIZE.BADGE_FOLDED_H or rows * cellH + (rows - 1) * gap
        panel:SetSize(columns * cellW + (columns - 1) * gap, height)
        if foldTitle then foldTitle:SetShown(folded) end
        if folded then
            for i = 1, #buttons do buttons[i]:Hide() end
            return
        end

        -- Posées depuis le coin d'où le cadre grandit, qui est aussi celui qui
        -- reste fixe à l'écran (voir `W.Panel`).
        for i = 1, #visible do
            local place  = places[visible[i]]
            local button = buttons[visible[i]]
            button:ClearAllPoints()
            button:SetPoint(growth.corner, panel, growth.corner,
                growth.sx * ((place % columns) * (cellW + gap) + insetX),
                growth.sy * (math.floor(place / columns) * (cellH + gap) + insetY))
            button:Show()
        end
    end

    -- =====================================================================
    --  Le visage d'une case : chiffre, grisé, décompte
    -- =====================================================================
    -- Rien de tout cela n'est protégé : le visage se repeint aussi en combat,
    -- quand la rangée elle-même est gelée.

    --- Le visage d'une case : chiffre, grisé. Une case dont le stock est
    --- montré et tombé à zéro se grise aussi, son zéro en rouge : il n'y a
    --- plus rien à boire, et le décompte reste réservé au buff qui tient.
    ---@param slot table
    ---@param button table
    local function paintFace(slot, button)
        local empty = false
        if button.count then
            local n = slot.count()
            button.count:SetText(n and n >= (slot.countFrom or 2) and tostring(n) or "")
            empty = n == 0 and (slot.countFrom or 2) <= 0
            local color = button.countColor
            if empty then
                color = T.COLOR.RED
            elseif n and slot.countWarn then
                color = n >= slot.countWarn and T.COLOR.GREEN or T.COLOR.YELLOW
            end
            if color then button.count:SetTextColor(color:GetRGB()) end
        end
        local dim = empty or (slot.dimmed ~= nil and slot.dimmed() == true)
        button.image:SetDesaturated(dim)
        button.image:SetAlpha(dim and T.ALPHA.BADGE_DIM or 1)
    end

    --- Le décompte qui tourne, et seulement tant qu'une case en montre un.
    local ticker

    --- Réécrit les décomptes. Rend vrai s'il en reste un à faire tourner.
    ---@return boolean running
    local function tickTimers()
        local running = false
        local now = GetTime()
        for index = 1, #slots do
            local button = buttons[index]
            if button.timer and button:IsShown() then
                local ends = slots[index].dimmed and slots[index].dimmed() and slots[index].expires()
                local left = ends and ends - now
                if left and left > 0 then
                    button.timer:SetText(remaining(left))
                    local color = button.timerColor
                    if not (slots[index].onCooldown and slots[index].onCooldown()) then
                        color = (left >= T.TIMING.BADGE_TIMER_WARN and T.COLOR.GREEN)
                            or (left >= T.TIMING.BADGE_TIMER_ALERT and T.COLOR.YELLOW)
                            or T.COLOR.RED
                    end
                    if color then button.timer:SetTextColor(color:GetRGB()) end
                    running = true
                elseif button.timer:GetText() ~= "" then
                    -- Un décompte vient de finir : la case se repeint sans
                    -- attendre une annonce du client (une recharge qui finit
                    -- n'en fait pas).
                    button.timer:SetText("")
                    paintFace(slots[index], button)
                end
            end
        end
        return running
    end

    --- Lance le décompte s'il y a lieu, l'arrête sinon. Un buff de flacon dure
    --- des heures : une relecture par seconde suffit, et aucune quand rien ne
    --- se décompte (règle 7).
    local function runTimers()
        local running = tickTimers()
        if running and not ticker then
            ticker = C_Timer.NewTicker(T.TIMING.BADGE_TIMER, function()
                if not tickTimers() and ticker then
                    ticker:Cancel()
                    ticker = nil
                end
            end)
        elseif not running and ticker then
            ticker:Cancel()
            ticker = nil
        end
    end

    --- Repeint les cases déjà posées, sans rien poser ni cacher : ce qui se
    --- peut en combat.
    function panel:RefreshFaces()
        for index = 1, #slots do
            if buttons[index]:IsShown() then paintFace(slots[index], buttons[index]) end
        end
        runTimers()
    end

    --- Les cases à montrer, du passage en cours. Une seule table, réemployée :
    --- elle est refaite à chaque relecture, et en créer une par passage ne
    --- servirait qu'à donner du travail au ramasse-miettes (règle 7).
    local showing = {}

    --- Ce qui a lieu de paraître, et ce qui reste rangé.
    ---@return table visible
    local function collect()
        wipe(showing)

        local order = ordered()
        for i = 1, #order do
            local index  = order[i]
            local slot   = slots[index]
            local button = buttons[index]
            local show   = slot.shown == nil or slot.shown() == true

            if show and paint(button.image, slot.icon and slot.icon()) then
                if button.secureAction then arm(button, slot.action()) end
                paintFace(slot, button)
                if button.label then button.label:SetText(slot.label() or "") end
                showing[#showing + 1] = index
            else
                button:Hide()
            end
        end

        return showing
    end

    --- Relit toutes les cases et repose le cadre. Rien à montrer, pas de
    --- cadre : un panneau vide est un panneau qui se déplace tout seul sous le
    --- curseur pour rien.
    ---
    --- Les cases ne se reposent qu'à l'annonce du client, jamais avec le
    --- temps : poser une boucle pour relire une image qui ne bouge qu'au clic
    --- serait payer pour rien (règle 7). Seuls les décomptes tournent, et
    --- seulement tant qu'il y en a un à l'écran.
    function panel:Refresh()
        if frozen() then return end

        -- La taille réglée du décompte : la police d'origine, multipliée.
        local scale = tonumber(opts.getTimerScale and opts.getTimerScale()) or 1
        for index = 1, #buttons do
            local button = buttons[index]
            if button.timer then T.ScaleFont(button.timer, "BADGE_TIMER", scale) end
            if button.count and opts.getCountScale then
                T.ScaleFont(button.count, "SLOT_BADGE", tonumber(opts.getCountScale()) or 1)
            end
        end

        local visible = collect()

        if #visible == 0 then
            self:Hide()
            runTimers()
            return
        end

        -- **On réduit après avoir changé de point fixe, on rouvre avant** : la
        -- position se relève toujours sur la rangée à sa pleine hauteur, ou
        -- sur un haut qui n'a pas bougé.
        local fold = opts.isFolded ~= nil and opts.isFolded() == true
        if fold ~= folded then
            folded = fold
            if fold then self:ApplyPosition() end
        end

        reflow(visible)
        -- Le sens peut avoir changé, et avec lui le point fixe du cadre.
        self:ApplyPosition()
        self:Show()
        runTimers()
    end

    --- Les réglages viennent d'un autre profil : l'état réduit et la position
    --- vont ensemble, rien n'est à convertir.
    function panel:Adopt()
        if frozen() then return end
        folded = opts.isFolded ~= nil and opts.isFolded() == true
        self:ForgetAnchor()
    end

    --- Range le cadre. Position et taille restent : rallumer ne redemande
    --- rien.
    function panel:Stop()
        if frozen() then return end
        self:Hide()
        if ticker then
            ticker:Cancel()
            ticker = nil
        end
    end

    -- L'échelle rangée est reposée tout de suite, et la position avec elle :
    -- la seconde se convertit dans la première (voir `W.Panel:ApplyPosition`).
    panel:ApplyScale()
    panel:ApplyLock()

    panel:Hide()
    return panel
end
