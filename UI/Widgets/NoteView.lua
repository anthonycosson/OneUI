-- =========================================================================
--  OneUI — UI/Widgets/NoteView.lua
--  Une note à l'écran, mise en forme à partir de son texte.
--
--  **Le texte est la seule source.** Le joueur écrit dans une syntaxe proche
--  du Markdown (voir `Modules/Notes.lua`) ; ce widget la lit à chaque
--  `Refresh` et pose ce qu'elle décrit : titres, puces, listes numérotées,
--  cases à cocher, séparateurs, et dans une ligne le gras, l'italique, le
--  barré et la couleur. Cocher une case ne change rien ici : l'appelant
--  réécrit `[ ]` en `[x]` dans le texte, et la note se relit.
--
--  **Une ligne est faite de morceaux.** Une chaîne du client n'a qu'une
--  police : un mot en gras au milieu d'une phrase demande donc son propre
--  texte, posé à la suite du précédent. Le retour à la ligne se fait ici, mot
--  par mot, en mesurant chaque morceau — le client ne sait pas couper une
--  ligne faite de plusieurs textes.
--
--  **Les polices sont embarquées** (Noto Sans, voir `T.NOTE_FONT`) : le client
--  n'a ni italique ni vrai gras. Un fichier absent retombe sur la police de
--  l'interface plutôt que de laisser un texte vide.
--
--  Comme `W.TextBlock`, le cadre verrouillé rend les clics au monde ; les
--  cases à cocher, elles, restent cliquables : ce sont des enfants qui
--  prennent la souris eux-mêmes.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local W    = OUI.Widgets

---@class OUI.NoteViewOpts
---@field getText fun(): string
---@field emptyText string                  écrit quand la note n'a rien à montrer
---@field onToggle fun(line: number)        une case cliquée, par numéro de ligne du texte
---@field weeklyTip? string                 infobulle d'une case hebdomadaire
---@field getWidth fun(): number
---@field hasBackground fun(): boolean
---@field getOpacity fun(): number
---@field revealOnHover? fun(): boolean     vrai : la note ne paraît qu'au survol
---@field onEdit? fun()                      clic sur le crayon du coin
---@field editTitle? string
---@field editTip? string
---@field onCollapse? fun()                  clic sur l'œil du coin
---@field isCollapsed? fun(): boolean        vrai : la note n'est qu'un bandeau à son nom
---@field getTitle? fun(): string            le nom écrit sur ce bandeau
---@field collapseTitle? string
---@field collapseTip? string|fun(): string
---@field getPos? fun(): number, number
---@field setPos? fun(x: number, y: number)
---@field isLocked? fun(): boolean
---@field getScale? fun(): number|nil
---@field setScale? fun(scale: number)

-- =========================================================================
--  Lecture du texte
-- =========================================================================

--- Nom de couleur -> couleur, en français comme en anglais.
local COLOR_BY_NAME = {}
for i = 1, #T.NOTE_COLORS do
    local entry = T.NOTE_COLORS[i]
    for j = 1, #entry.names do COLOR_BY_NAME[entry.names[j]] = entry.color end
end

--- `{#rrggbb}` : une couleur libre.
---@param hex string
---@return table|nil
local function hexColor(hex)
    local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
    if not r then return nil end
    return CreateColor(tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255)
end

--- Découpe une ligne en morceaux de même style.
---
--- `**gras**`, `*italique*`, `~~barré~~`, `{rouge}…{/}`. Une balise de
--- couleur inconnue reste du texte, et `\` rend littéral le caractère qui
--- suit : `\*` écrit une étoile.
---@param text string
---@return table runs  { text, bold, italic, strike, color }
local function parseInline(text)
    local runs, buffer, colors = {}, {}, {}
    local bold, italic, strike = false, false, false

    local function flush()
        if #buffer == 0 then return end
        runs[#runs + 1] = {
            text = table.concat(buffer), bold = bold, italic = italic,
            strike = strike, color = colors[#colors],
        }
        wipe(buffer)
    end

    local i, n = 1, #text
    while i <= n do
        local c, pair = text:sub(i, i), text:sub(i, i + 1)
        if c == "\\" and i < n then
            buffer[#buffer + 1] = text:sub(i + 1, i + 1)
            i = i + 2
        elseif pair == "**" then
            flush(); bold = not bold; i = i + 2
        elseif pair == "~~" then
            flush(); strike = not strike; i = i + 2
        elseif c == "*" then
            flush(); italic = not italic; i = i + 1
        else
            local close = c == "{" and text:find("}", i + 1, true)
            local tag   = close and text:sub(i + 1, close - 1):lower()
            local color = tag and (COLOR_BY_NAME[tag] or hexColor(tag))
            if tag == "/" then
                flush(); colors[#colors] = nil; i = close + 1
            elseif color then
                flush(); colors[#colors + 1] = color; i = close + 1
            else
                buffer[#buffer + 1] = c
                i = i + 1
            end
        end
    end

    flush()
    return runs
end

--- La nature d'une ligne, d'après son début.
---@param line string
---@return table block  { kind, level?, text?, done?, mark? }
local function parseBlock(line)
    local spaces = line:match("^( *)")
    local level  = math.floor(#spaces / 2)
    local body   = line:sub(#spaces + 1)

    if body:match("^%s*$") then return { kind = "blank" } end
    if body:match("^%-%-%-+%s*$") or body:match("^___+%s*$") then return { kind = "rule" } end

    local hashes, heading = body:match("^(#+)%s+(.*)$")
    if hashes and #hashes <= 3 then
        return { kind = "heading", level = #hashes, text = heading }
    end

    -- `@[ ]` : une case hebdomadaire, que l'appelant décoche à la remise à
    -- zéro du mercredi. Elle se dessine comme les autres.
    local weekly, mark, task = body:match("^%- (@?)%[([ xX])%]%s?(.*)$")
    if not mark then weekly, mark, task = body:match("^(@?)%[([ xX])%]%s?(.*)$") end
    if mark then
        return { kind = "check", level = level, done = mark ~= " ", weekly = weekly == "@", text = task }
    end

    local item = body:match("^[%-%+%*] (.*)$")
    if item then return { kind = "bullet", level = level, text = item } end

    local number, entry = body:match("^(%d+[%.%)]) (.*)$")
    if number then return { kind = "number", level = level, mark = number, text = entry } end

    return { kind = "text", text = body }
end

--- Les lignes du texte, dans l'ordre — la même découpe que celle de
--- l'appelant quand il coche une case : leurs numéros doivent concorder.
---@param text string
---@return fun(): string|nil
local function lines(text)
    return ((text or "") .. "\n"):gmatch("([^\n]*)\n")
end

-- =========================================================================
--  Le widget
-- =========================================================================

--- Note à l'écran, masquée au départ.
---@param opts OUI.NoteViewOpts
---@return table
function W.NoteView(opts)
    local S   = T.SIZE
    local pad = S.NOTE_PAD

    local panel = W.Panel({
        width      = S.NOTE_W,
        height     = pad * 2,
        chrome     = "none",
        getPos     = opts.getPos,
        setPos     = opts.setPos,
        isLocked   = opts.isLocked,
        -- Le haut-gauche reste fixe : une ligne ajoutée allonge la note vers le
        -- bas, une largeur changée la pousse vers la droite.
        getAnchor  = function() return "TOPLEFT" end,
        minScale   = S.NOTE_SCALE_MIN,
        maxScale   = S.NOTE_SCALE_MAX,
        getScale   = opts.getScale,
        setScale   = opts.setScale,
    })

    if panel.ResizeGrip then
        panel.ResizeGrip:ClearAllPoints()
        panel.ResizeGrip:SetPoint("TOPLEFT", panel, "BOTTOMRIGHT", 0, 0)
    end

    -- L'habillage des autres panneaux de l'addon — fond sombre et contour —,
    -- que la note montre ou cache. L'opacité réglée ne touche que le fond : le
    -- contour reste net, même sur un fond presque transparent.
    local border = W.PanelChrome(panel)
    local background = panel.background

    -- **Les boutons du coin haut-droit** : le crayon (éditer) et, à sa gauche,
    -- l'œil (réduire en bandeau). Les premières lignes s'arrêtent avant eux
    -- (voir `Refresh`). Ils gardent leur souris quand la note est verrouillée,
    -- comme les cases à cocher : c'est le cadre qui laisse passer les clics,
    -- pas ce qu'il porte.
    local cornerW = 0
    local lastCorner

    ---@param texture string
    ---@param onClick fun()
    ---@param title string|nil
    ---@param tip string|fun(): string|nil
    local function cornerButton(texture, onClick, title, tip)
        local size = S.TEXT_BLOCK_BUTTON
        local button = CreateFrame("Button", nil, panel)
        button:SetSize(size, size)
        if lastCorner then
            button:SetPoint("RIGHT", lastCorner, "LEFT", -S.TEXT_BLOCK_BUTTON_GAP, 0)
        else
            button:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -pad / 2, -pad / 2)
        end
        button:SetNormalTexture(texture)
        button:SetHighlightTexture(T.TEXTURE.ICON_HIGHLIGHT, "ADD")
        button:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            onClick()
        end)
        W.Tooltip(button, title, tip)
        cornerW = cornerW + size + S.TEXT_BLOCK_BUTTON_GAP
        lastCorner = button
        return button
    end

    if opts.onEdit then
        cornerButton(T.TEXTURE.NOTE_EDIT, opts.onEdit, opts.editTitle, opts.editTip)
    end
    if opts.onCollapse then
        cornerButton(T.TEXTURE.NOTE_COLLAPSE, opts.onCollapse, opts.collapseTitle, opts.collapseTip)
    end

    ---@return boolean
    local function collapsed()
        return opts.isCollapsed ~= nil and opts.isCollapsed() == true
    end

    local setFont = T.SetNoteFont

    -- Le texte de mesure : présent mais invisible, un texte caché ne se
    -- mesurant pas toujours.
    local measure = panel:CreateFontString(nil, "ARTWORK")
    measure:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    measure:SetAlpha(0)
    measure:SetWordWrap(false)
    local measured

    --- Vrai quand la mise en page en cours a rencontré une police pas encore
    --- prête : la police de secours a servi, ou un texte posé ne mesure rien.
    --- `Refresh` recommence alors un peu plus tard.
    local fontPending = false

    ---@param text string
    ---@param size number
    ---@param bold boolean
    ---@param italic boolean
    ---@return number
    local function widthOf(text, size, bold, italic)
        local key = size .. (bold and "b" or "") .. (italic and "i" or "")
        if key ~= measured then
            -- Une police de secours ne reste pas en cache : la suivante
            -- mesure retente la vraie.
            measured = setFont(measure, size, bold, italic) and key or nil
            if not measured then fontPending = true end
        end
        measure:SetText(text)
        return measure:GetStringWidth() or 0
    end

    -- Réserves de pièces : créées à la demande, jamais détruites (règle 7).
    -- Une note plus courte cache ce qui ne sert plus.
    local texts, strikes, rules, checks = {}, {}, {}, {}
    local used = { texts = 0, strikes = 0, rules = 0, checks = 0 }

    ---@return table
    local function nextText()
        used.texts = used.texts + 1
        local text = texts[used.texts]
        if not text then
            text = panel:CreateFontString(nil, "ARTWORK")
            text:SetJustifyH("LEFT")
            text:SetWordWrap(false)
            text:SetShadowOffset(1, -1)
            text:SetShadowColor(0, 0, 0, 1)
            texts[used.texts] = text
        end
        return text
    end

    ---@param pool table
    ---@param key string
    ---@return table
    local function nextLine(pool, key)
        used[key] = used[key] + 1
        local line = pool[used[key]]
        if not line then
            line = panel:CreateTexture(nil, "ARTWORK")
            pool[used[key]] = line
        end
        return line
    end

    ---@return table
    local function nextCheck()
        used.checks = used.checks + 1
        local check = checks[used.checks]
        if not check then
            check = CreateFrame("Button", nil, panel)
            check:SetSize(S.NOTE_CHECK, S.NOTE_CHECK)
            check:SetNormalTexture(T.TEXTURE.NOTE_CHECK_UP)
            check:SetHighlightTexture(T.TEXTURE.NOTE_CHECK_HL, "ADD")
            local mark = check:CreateTexture(nil, "OVERLAY")
            mark:SetAllPoints(check)
            mark:SetTexture(T.TEXTURE.NOTE_CHECK_ON)
            check.mark = mark
            check:SetScript("OnClick", function(self)
                PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
                opts.onToggle(self.line)
            end)
            checks[used.checks] = check
        end
        return check
    end

    --- Pose un morceau de texte et rend sa largeur.
    ---@param str string
    ---@param x number
    ---@param y number
    ---@param size number
    ---@param bold boolean
    ---@param italic boolean
    ---@param strike boolean
    ---@param color table
    ---@return number
    local function place(str, x, y, size, bold, italic, strike, color)
        local text = nextText()
        if not setFont(text, size, bold, italic) then fontPending = true end
        text:SetText(str)
        text:SetTextColor(color:GetRGB())
        text:ClearAllPoints()
        text:SetPoint("TOPLEFT", panel, "TOPLEFT", x, -y)
        text:Show()

        if strike then
            local line = nextLine(strikes, "strikes")
            line:SetColorTexture(color:GetRGB())
            -- Même précaution que pour un séparateur : un pixel au moins.
            if PixelUtil then
                PixelUtil.SetHeight(line, S.NOTE_STRIKE_H, 1)
            else
                line:SetHeight(S.NOTE_STRIKE_H)
            end
            line:ClearAllPoints()
            line:SetPoint("LEFT", text, "LEFT", 0, 0)
            line:SetPoint("RIGHT", text, "RIGHT", 0, 0)
            line:Show()
        end

        local width = text:GetStringWidth() or 0
        -- Un texte visible qui ne mesure rien : sa police n'est pas lue.
        if width <= 0 and str:find("%S") then fontPending = true end
        return width
    end

    --- Le plus long début de `str` qui tienne dans `room`, coupé à une espace.
    --- Sans espace qui convienne, en début de ligne, on coupe dans le mot —
    --- un caractère au moins, pour avancer toujours.
    ---@return string|nil piece
    ---@return string rest
    local function fit(str, room, size, bold, italic, lineStart)
        if widthOf(str, size, bold, italic) <= room then return str, "" end

        local best
        local from = 1
        while true do
            local space = str:find(" ", from, true)
            if not space then break end
            local head = str:sub(1, space - 1)
            if not head:match("^%s*$") then
                if widthOf(head, size, bold, italic) > room then break end
                best = space
            end
            from = space + 1
        end
        if best then return str:sub(1, best - 1), str:sub(best + 1) end
        if not lineStart then return nil, str end

        -- Un mot plus large que la note : coupé au caractère (UTF-8).
        local cut = 0
        for char in str:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            if cut > 0 and widthOf(str:sub(1, cut + #char), size, bold, italic) > room then break end
            cut = cut + #char
        end
        return str:sub(1, cut), str:sub(cut + 1)
    end

    local right   -- bord droit du texte, relu à chaque passage

    --- Écrit des morceaux à la suite, en revenant à la ligne quand il le faut.
    --- Rend la hauteur atteinte sous le dernier rang.
    ---@param runs table
    ---@param startX number
    ---@param y number
    ---@param size number
    ---@param style table  { bold?, strike?, color, force? }
    ---@return number
    local function flow(runs, startX, y, size, style)
        local lineH = size * S.NOTE_LEADING
        local x = startX

        for i = 1, #runs do
            local run    = runs[i]
            local bold   = run.bold or style.bold or false
            local italic = run.italic
            local strike = run.strike or style.strike or false
            local color  = style.force or run.color or style.color
            local rest   = run.text

            while rest ~= "" do
                local piece, remainder = fit(rest, right - x, size, bold, italic, x <= startX)
                if piece then
                    x = x + place(piece, x, y, size, bold, italic, strike, color)
                    rest = remainder
                end
                if rest ~= "" then
                    x = startX
                    y = y + lineH
                    rest = (rest:gsub("^ +", ""))
                end
            end
        end

        return y + lineH
    end

    local HEADING_SIZE = { S.NOTE_H1, S.NOTE_H2, S.NOTE_H3 }

    --- Nouvelles tentatives après une police pas prête, et l'une d'elles en
    --- attente (une seule à la fois).
    local retries, retryQueued = 0, false

    --- Relit le texte et repose toute la note.
    function panel:Refresh()
        for key in pairs(used) do used[key] = 0 end
        fontPending = false

        local width = opts.getWidth() or S.NOTE_W
        local fullRight = width - pad
        right = fullRight
        local y, index, shown = pad, 0, false

        -- Les boutons du coin occupent le haut du bord droit : une ligne qui
        -- commence à leur hauteur s'arrête avant eux.
        local cornerBottom = pad / 2 + S.TEXT_BLOCK_BUTTON
        local cornerRight  = width - pad / 2 - cornerW

        -- **Réduite, la note n'est plus qu'un bandeau à son nom**, juste assez
        -- large pour lui et les boutons : on la retrouve, on la rouvre d'un
        -- clic sur l'œil, et elle ne cache plus rien.
        local folded = collapsed()
        if folded then
            local title = opts.getTitle and opts.getTitle() or ""
            local titleW = widthOf(title, S.NOTE_TEXT, true, false)
            width = math.min(width, math.ceil(pad + titleW + S.TEXT_BLOCK_BUTTON_GAP + cornerW + pad / 2))
            right = width - pad / 2 - cornerW
            y = flow({ { text = title } }, pad, y, S.NOTE_TEXT, { bold = true, color = T.COLOR.NOTE_HEADING })
            shown = true
        end

        for line in lines(opts.getText()) do
            if folded then break end
            index = index + 1
            right = (cornerW > 0 and y < cornerBottom) and math.min(fullRight, cornerRight) or fullRight
            local block = parseBlock(line)
            local indent = pad + (block.level or 0) * S.NOTE_INDENT
            local body = S.NOTE_TEXT

            if block.kind == "blank" then
                if shown then y = y + S.NOTE_BLANK end

            elseif block.kind == "rule" then
                y = y + S.NOTE_RULE_GAP
                local rule = nextLine(rules, "rules")
                rule:SetColorTexture(T.COLOR.NOTE_RULE:GetRGB())
                rule:SetAlpha(T.ALPHA.NOTE_RULE)
                rule:ClearAllPoints()
                -- **Calé sur les pixels de l'écran.** Un trait d'un point tombe
                -- souvent entre deux pixels, et le moteur l'arrondit alors à
                -- rien : le séparateur disparaissait selon la hauteur où les
                -- lignes vides l'avaient poussé. `PixelUtil` le pose sur une
                -- rangée de pixels entière, d'un pixel au moins.
                local ry = math.floor(y + 0.5)
                if PixelUtil then
                    PixelUtil.SetHeight(rule, S.NOTE_RULE_H, 1)
                    PixelUtil.SetPoint(rule, "TOPLEFT", panel, "TOPLEFT", pad, -ry)
                    PixelUtil.SetPoint(rule, "TOPRIGHT", panel, "TOPLEFT", right, -ry)
                else
                    rule:SetHeight(S.NOTE_RULE_H)
                    rule:SetPoint("TOPLEFT", panel, "TOPLEFT", pad, -ry)
                    rule:SetPoint("TOPRIGHT", panel, "TOPLEFT", right, -ry)
                end
                rule:Show()
                y = y + S.NOTE_RULE_H + S.NOTE_RULE_GAP
                shown = true

            elseif block.kind == "heading" then
                if shown then y = y + S.NOTE_HEADING_GAP end
                y = flow(parseInline(block.text), pad, y, HEADING_SIZE[block.level],
                    { bold = true, color = T.COLOR.NOTE_HEADING })
                shown = true

            elseif block.kind == "check" then
                local check = nextCheck()
                check.line = index
                check.mark:SetShown(block.done)
                -- La case hebdomadaire porte la teinte de la remise à zéro, et
                -- le dit au survol.
                -- Sans titre, `W.Tooltip` ne montre rien : une case ordinaire
                -- n'a pas d'infobulle.
                W.Tooltip(check, block.weekly and opts.weeklyTip or nil)
                if block.weekly then
                    check:GetNormalTexture():SetVertexColor(T.COLOR.NOTE_WEEKLY:GetRGB())
                else
                    check:GetNormalTexture():SetVertexColor(T.COLOR.WHITE:GetRGB())
                end
                check:ClearAllPoints()
                check:SetPoint("TOPLEFT", panel, "TOPLEFT", indent,
                    -(y + (body * S.NOTE_LEADING - S.NOTE_CHECK) / 2))
                check:Show()
                y = flow(parseInline(block.text), indent + S.NOTE_CHECK + S.NOTE_CHECK_GAP, y, body, {
                    color  = T.COLOR.NOTE_TEXT,
                    strike = block.done,
                    force  = block.done and T.COLOR.NOTE_DONE or nil,
                })
                shown = true

            elseif block.kind == "bullet" or block.kind == "number" then
                local mark = block.kind == "bullet" and "•" or block.mark
                local markW = place(mark, indent, y, body, block.kind == "number", false, false, T.COLOR.NOTE_TEXT)
                local startX = indent + math.max(S.NOTE_BULLET_W, markW + S.NOTE_CHECK_GAP)
                y = flow(parseInline(block.text), startX, y, body, { color = T.COLOR.NOTE_TEXT })
                shown = true

            else
                y = flow(parseInline(block.text), pad, y, body, { color = T.COLOR.NOTE_TEXT })
                shown = true
            end
        end

        -- Une note vide se montre quand même : sans rien à l'écran, on ne
        -- saurait ni où elle est ni la déplacer.
        if not shown then
            y = flow({ { text = opts.emptyText, italic = true } }, pad, y, S.NOTE_TEXT,
                { color = T.COLOR.NOTE_EMPTY })
        end

        for i = used.texts + 1, #texts do texts[i]:Hide() end
        for i = used.strikes + 1, #strikes do strikes[i]:Hide() end
        for i = used.rules + 1, #rules do rules[i]:Hide() end
        for i = used.checks + 1, #checks do checks[i]:Hide() end

        local dressed = opts.hasBackground()
        background:SetShown(dressed)
        border:SetShown(dressed)
        background:SetAlpha(opts.getOpacity() or 1)

        self:SetSize(width, y + pad)
        self:Show()

        -- Une police pas encore prête : on recommence un peu plus tard, un
        -- nombre de fois borné, jusqu'à une mise en page qui en a eu une.
        if fontPending then
            retries = retries + 1
            if retries <= T.TIMING.NOTE_FONT_WATCH / T.TIMING.NOTE_FONT_SETTLE and not retryQueued then
                retryQueued = true
                C_Timer.After(T.TIMING.NOTE_FONT_SETTLE, function()
                    retryQueued = false
                    if self:IsShown() then self:Refresh() end
                end)
            end
        else
            retries = 0
        end
    end

    --- Le verrou du socle range la poignée ; celui-ci rend aussi les clics au
    --- monde. Les cases à cocher gardent les leurs.
    local applyLock = panel.ApplyLock
    function panel:ApplyLock()
        applyLock(self)
        self:EnableMouse(not (opts.isLocked and opts.isLocked() == true))
    end

    --- **Une police embarquée n'est mesurée juste qu'une fois chargée**, et au
    --- tout premier lancement du jeu elle arrive tard — après l'écran de
    --- chargement, parfois plusieurs secondes après la première pose. La note
    --- mesure donc un texte témoin à intervalle régulier, un temps, et se
    --- remet en page dès que la mesure bouge : la police vient d'arriver.
    local settled = false
    local SAMPLE = "Notes 0123456789 ABCDEFGHIJKLMNOPQRSTUVWXYZ abcdefghijklmnopqrstuvwxyz"

    ---@return number
    local function sampleWidth()
        measured = nil   -- la police est reposée : une police arrivée entre-temps est prise
        local plain = widthOf(SAMPLE, S.NOTE_TEXT, false, false)
        local bold  = widthOf(SAMPLE, S.NOTE_TEXT, true, false)
        return plain + bold
    end

    local function watchFont()
        local last = sampleWidth()
        local ticks = math.floor(T.TIMING.NOTE_FONT_WATCH / T.TIMING.NOTE_FONT_SETTLE)
        C_Timer.NewTicker(T.TIMING.NOTE_FONT_SETTLE, function()
            local now = sampleWidth()
            if now ~= last then
                last = now
                if panel:IsShown() then panel:Refresh() end
            end
        end, ticks)
    end

    --- Pose la note : échelle, verrou, position, contenu.
    function panel:Apply()
        self:ApplyScale()
        self:ApplyLock()
        self:Refresh()
        self:ApplyPosition()
        -- Effacée tant que le curseur n'est pas dessus : le survol se mesure à
        -- la géométrie, il marche aussi sur une note verrouillée.
        self:SetRevealOnHover(opts.revealOnHover ~= nil and opts.revealOnHover() == true)

        if not settled then
            settled = true
            watchFont()
            -- Et une fois quoi qu'il arrive, comme avant : une police déjà
            -- chargée au premier passage ne bougera pas la mesure.
            C_Timer.After(T.TIMING.NOTE_FONT_SETTLE, function()
                if self:IsShown() then self:Refresh() end
            end)
        end
    end

    --- Range la note. Position et taille restent.
    function panel:Stop()
        self:Hide()
    end

    panel:Hide()
    return panel
end
