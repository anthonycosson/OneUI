-- =========================================================================
--  OneUI — UI/Widgets/NoteEditor.lua
--  La fenêtre où l'on écrit ses notes.
--
--  **On écrit une syntaxe, on voit le résultat à l'écran.** La zone de
--  saisie du client n'a qu'un style : impossible d'y montrer un mot en gras
--  au milieu d'une phrase. Le texte reste donc du texte (`# Titre`,
--  `**gras**`, `[ ] tâche`…), la barre d'outils l'écrit à la place du joueur,
--  et la note posée à l'écran (`W.NoteView`) se met à jour à chaque frappe.
--
--  La barre ne lit pas la sélection — le client ne la donne pas. Un bouton
--  de ligne (titre, puce, case) agit sur la ligne du curseur et se retire s'il
--  y est déjà ; un bouton de style pose sa paire de marques au curseur et le
--  place entre les deux.
--
--  Le widget ne connaît pas la base : il lit les notes que l'appelant lui
--  donne, et chaque changement repasse par `setField`.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local W    = OUI.Widgets
local L    = ns.L

---@class OUI.NoteEditorOpts
---@field notes fun(): table                              la liste des notes, dans l'ordre
---@field create fun(): table                             crée une note et la rend
---@field delete fun(note: table)
---@field setField fun(note: table, key: string, value: any)

--- Les débuts de ligne que la barre sait poser, et qu'elle retire avant d'en
--- poser un autre. Du plus précis au plus large.
local LINE_PREFIXES = {
    "^#+%s+", "^%- @?%[[ xX]%]%s?", "^@?%[[ xX]%]%s?", "^[%-%+%*] ", "^%d+[%.%)] ",
}

--- Début et fin (inclus) de la ligne qui porte le curseur.
---@param text string
---@param cursor number  nombre d'octets avant le curseur
---@return number first
---@return number last
local function lineAt(text, cursor)
    local first = cursor
    while first > 0 and text:sub(first, first) ~= "\n" do first = first - 1 end
    local stop = text:find("\n", cursor + 1, true)
    return first + 1, stop and stop - 1 or #text
end

--- Fenêtre d'édition des notes, masquée au départ.
---@param globalName string
---@param opts OUI.NoteEditorOpts
---@return table
function W.NoteEditor(globalName, opts)
    local S = T.SIZE
    local frame = W.Window(globalName, L["Notes"], S.NOTE_EDITOR_W, S.NOTE_EDITOR_H)

    local current   -- la note ouverte
    local syncing = false   -- vrai pendant que la fenêtre écrit elle-même ses champs

    -- ---------------------------------------------------------------------
    --  La liste des notes
    -- ---------------------------------------------------------------------

    local listPanel = W.Inset(frame)
    listPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", S.CHROME_SIDE, -S.CHROME_TOP)
    listPanel:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", S.CHROME_SIDE, S.CHROME_BOTTOM + S.ROW_H + S.PANEL_PAD)
    listPanel:SetWidth(S.NOTE_LIST_W)

    local items = {}
    local selectNote   -- déclarée plus bas

    local function refreshList()
        local notes = opts.notes()
        for i = 1, #notes do
            local item = items[i]
            if not item then
                item = W.SidebarItem(listPanel, "", true)
                local top = -S.PANEL_PAD - (i - 1) * S.SIDEBAR_ITEM_H
                item:SetPoint("TOPLEFT", listPanel, "TOPLEFT", S.PANEL_PAD, top)
                item:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -S.PANEL_PAD, top)
                item:SetScript("OnClick", function(self) selectNote(self.note) end)
                items[i] = item
            end
            item.note = notes[i]
            item.text:SetText(notes[i].title or "")
            item:SetSelected(notes[i] == current)
            item:Show()
        end
        for i = #notes + 1, #items do items[i]:Hide() end
    end

    local listButtonW = (S.NOTE_LIST_W - S.NOTE_TOOL_GAP) / 2
    local create = W.Button(frame, L["New note"], function()
        local note = opts.create()
        selectNote(note)
    end, listButtonW)
    create:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", S.CHROME_SIDE, S.CHROME_BOTTOM)

    local remove = W.DangerButton(frame, L["Delete"], function()
        if not current then return end
        local note = current
        W.Confirm(L["Delete note confirm"]:format(note.title or ""), function()
            opts.delete(note)
            -- Supprimée, elle n'a plus rien à valider.
            if note == current then current = nil end
            selectNote(opts.notes()[1])
        end)
    end, listButtonW)
    remove:SetPoint("LEFT", create, "RIGHT", S.NOTE_TOOL_GAP, 0)

    -- ---------------------------------------------------------------------
    --  La note ouverte
    -- ---------------------------------------------------------------------

    -- Tout ce qui suit vit dans un conteneur : sans note, il se cache d'un
    -- coup et laisse le rappel « créez une note ».
    local body = W.Container(frame)
    body:SetPoint("TOPLEFT", listPanel, "TOPRIGHT", S.PANEL_PAD * 2, 0)
    body:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -S.CHROME_SIDE, S.CHROME_BOTTOM)

    local empty = frame:CreateFontString(nil, "OVERLAY", T.FONT.NOTICE)
    empty:SetPoint("CENTER", body, "CENTER")
    empty:SetText(L["No note yet"])

    -- Le titre.
    local titleLabel = body:CreateFontString(nil, "ARTWORK", T.FONT.LABEL)
    titleLabel:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -S.PANEL_PAD)
    titleLabel:SetText(L["Note title"])

    -- Enregistrer et Annuler, au bout de la ligne du titre (branchés plus bas).
    -- Une rangée invisible, centrée sur le libellé, les tient à sa hauteur.
    local titleRow = W.Container(body)
    titleRow:SetHeight(S.ROW_H)
    titleRow:SetPoint("LEFT", titleLabel, "LEFT")
    titleRow:SetPoint("RIGHT", body, "RIGHT")

    local cancel = W.Button(body, L["Cancel"], nil, S.NOTE_SAVE_W)
    cancel:SetPoint("RIGHT", titleRow, "RIGHT")
    local save = W.Button(body, L["Save"], nil, S.NOTE_SAVE_W)
    save:SetPoint("RIGHT", cancel, "LEFT", -S.NOTE_TOOL_GAP, 0)

    local titleBox = CreateFrame("EditBox", nil, body, T.Template("EDITBOX"))
    titleBox:SetHeight(S.ROW_H)
    titleBox:SetPoint("LEFT", titleLabel, "RIGHT", S.PADDING, 0)
    titleBox:SetPoint("RIGHT", save, "LEFT", -S.PANEL_PAD * 2, 0)
    titleBox:SetAutoFocus(false)
    titleBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    titleBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

    -- La zone de saisie, posée plus bas ; la barre d'outils en a besoin.
    local edit

    -- **Ce qui est enregistré, et ce qui ne l'est pas encore.** La note à
    -- l'écran suit la frappe, pour qu'on voie ce qu'on écrit ; `saved` garde
    -- le titre et le texte de la dernière validation. Annuler les y ramène.
    local saved = {}

    --- La note ouverte a-t-elle des changements pas encore validés ?
    ---@return boolean
    local function dirty()
        if not current then return false end
        return (current.text or "") ~= saved.text or (current.title or "") ~= saved.title
    end

    local function updateButtons()
        local pending = dirty()
        save:SetEnabled(pending)
        cancel:SetEnabled(pending)
    end

    --- Prend la note telle qu'elle est comme référence.
    local function snapshot()
        saved.text  = current and current.text or ""
        saved.title = current and current.title or ""
        updateButtons()
    end

    --- Le texte a été changé par la fenêtre elle-même : la note à l'écran le
    --- montre tout de suite, sans qu'il soit encore validé.
    local function commit()
        if current then opts.setField(current, "text", edit:GetText() or "") end
        updateButtons()
    end

    --- Pose (ou retire) un début de ligne sur la ligne du curseur.
    ---@param prefix string
    local function setPrefix(prefix)
        local text   = edit:GetText() or ""
        local first, last = lineAt(text, edit:GetCursorPosition())
        local indent, rest = text:sub(first, last):match("^( *)(.*)$")

        local old = ""
        for i = 1, #LINE_PREFIXES do
            local found = rest:match(LINE_PREFIXES[i])
            if found then old = found break end
        end
        rest = rest:sub(#old + 1)

        local line = indent .. (old == prefix and "" or prefix) .. rest
        edit:SetText(text:sub(1, first - 1) .. line .. text:sub(last + 1))
        edit:SetCursorPosition(first - 1 + #line)
        edit:SetFocus()
        commit()
    end

    --- Pose une paire de marques au curseur et le place entre les deux.
    ---@param open string
    ---@param close string
    local function wrap(open, close)
        edit:Insert(open .. close)
        edit:SetCursorPosition(edit:GetCursorPosition() - #close)
        edit:SetFocus()
        commit()
    end

    -- La barre d'outils.
    local TOOLS = {
        { label = "H1", title = L["Heading 1"], tip = "# ",    line = "# " },
        { label = "H2", title = L["Heading 2"], tip = "## ",   line = "## " },
        { label = "H3", title = L["Heading 3"], tip = "### ",  line = "### " },
        { gap = true },
        { label = L["Bold short"],   title = L["Bold"],   tip = "**…**", open = "**", close = "**" },
        { label = L["Italic short"], title = L["Italic"], tip = "*…*",   open = "*",  close = "*" },
        { label = L["Strike short"], title = L["Strikethrough"], tip = "~~…~~", open = "~~", close = "~~" },
        { gap = true },
        { label = "•",   title = L["Bullet list"],   tip = "- ",   line = "- " },
        { label = "1.",  title = L["Numbered list"], tip = "1. ",  line = "1. " },
        { label = "[ ]", title = L["Checklist"],     tip = "[ ] ", line = "[ ] " },
        { label = "@[ ]", title = L["Weekly checklist"], tip = "@[ ] ", line = "@[ ] " },
        { label = "—",   title = L["Separator"],     tip = "---",  insert = "\n---\n" },
    }

    local toolbar = W.Container(body)
    toolbar:SetHeight(S.ROW_H)
    toolbar:SetPoint("TOPLEFT", titleLabel, "BOTTOMLEFT", 0, -S.PANEL_PAD * 2)
    toolbar:SetPoint("RIGHT", body, "RIGHT")

    local x = 0
    for i = 1, #TOOLS do
        local tool = TOOLS[i]
        if tool.gap then
            x = x + S.NOTE_TOOL_GAP * 3
        else
            local button = W.Button(toolbar, tool.label, function()
                if tool.line then
                    setPrefix(tool.line)
                elseif tool.insert then
                    edit:Insert(tool.insert)
                    edit:SetFocus()
                    commit()
                else
                    wrap(tool.open, tool.close)
                end
            end, S.NOTE_TOOL_W)
            button:SetPoint("LEFT", toolbar, "LEFT", x, 0)
            W.Tooltip(button, tool.title, L["Note syntax"]:format(tool.tip))
            x = x + S.NOTE_TOOL_W + S.NOTE_TOOL_GAP
        end
    end

    -- Les couleurs : une pastille par couleur de `T.NOTE_COLORS`.
    x = x + S.NOTE_TOOL_GAP * 3
    for i = 1, #T.NOTE_COLORS do
        local entry = T.NOTE_COLORS[i]
        local swatch = CreateFrame("Button", nil, toolbar)
        swatch:SetSize(S.NOTE_SWATCH, S.NOTE_SWATCH)
        swatch:SetPoint("LEFT", toolbar, "LEFT", x, 0)
        local fill = swatch:CreateTexture(nil, "ARTWORK")
        fill:SetAllPoints(swatch)
        fill:SetColorTexture(entry.color:GetRGB())
        swatch:SetHighlightTexture(T.TEXTURE.ICON_HIGHLIGHT, "ADD")
        swatch:SetScript("OnClick", function()
            wrap("{" .. entry.key .. "}", "{/}")
        end)
        W.Tooltip(swatch, L["Text color"], L["Note syntax"]:format("{" .. entry.names[#entry.names] .. "}…{/}"))
        x = x + S.NOTE_SWATCH + S.NOTE_TOOL_GAP
    end

    -- Les réglages du cadre de la note, en bas, sur deux colonnes.
    local settings = W.Container(body)
    settings:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", 0, 0)
    settings:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, 0)
    settings:SetHeight(S.ROW_H * 4)

    local rows = {}

    ---@param key string
    ---@return fun(): any
    local function getter(key)
        return function() return current and current[key] end
    end

    ---@param key string
    ---@return fun(value: any)
    local function setter(key)
        return function(value)
            if current and not syncing then opts.setField(current, key, value) end
        end
    end

    local ROWS = {
        { column = 1, kind = "toggle", key = "shown",
          text = L["Show on screen"], tip = L["Show on screen tip"] },
        { column = 1, kind = "toggle", key = "locked",
          text = L["Lock note"], tip = L["Lock note tip"] },
        { column = 1, kind = "toggle", key = "hoverOnly",
          text = L["Show on hover"], tip = L["Show on hover tip"] },
        { column = 1, kind = "toggle", key = "background",
          text = L["Black background"], tip = L["Black background tip"] },
        { column = 2, kind = "toggle", key = "editButton",
          text = L["Edit button"], tip = L["Edit button tip"] },
        { column = 2, kind = "slider", key = "opacity",
          text = L["Background opacity"], tip = L["Background opacity tip"],
          min = 0, max = 1, step = T.SIZE.FRAME_SCALE_STEP, decimals = 2 },
        { column = 2, kind = "slider", key = "width",
          text = L["Note width"], tip = L["Note width tip"],
          min = S.NOTE_W_MIN, max = S.NOTE_W_MAX, step = S.NOTE_W_STEP },
        { column = 2, kind = "slider", key = "scale",
          text = L["Frame scale"], tip = L["Frame scale tip"],
          min = S.NOTE_SCALE_MIN, max = S.NOTE_SCALE_MAX, step = T.SIZE.FRAME_SCALE_STEP, decimals = 2 },
    }

    local placed = { 0, 0 }
    for i = 1, #ROWS do
        local spec = ROWS[i]
        local row
        if spec.kind == "toggle" then
            row = W.Toggle(settings, { text = spec.text, tooltip = spec.tip,
                get = getter(spec.key), set = setter(spec.key) })
        else
            row = W.Slider(settings, { text = spec.text, tooltip = spec.tip,
                min = spec.min, max = spec.max, step = spec.step, decimals = spec.decimals,
                get = getter(spec.key), set = setter(spec.key) })
        end
        local left = (spec.column - 1) * S.NOTE_SETTINGS_W
        row:SetPoint("TOPLEFT", settings, "TOPLEFT", left, -placed[spec.column] * S.ROW_H)
        row:SetWidth(S.NOTE_SETTINGS_W)
        row:Arrange()
        placed[spec.column] = placed[spec.column] + 1
        rows[#rows + 1] = row
    end

    -- Le rappel de la syntaxe, juste au-dessus des réglages.
    local hint = body:CreateFontString(nil, "OVERLAY", T.FONT.HINT)
    hint:SetPoint("BOTTOMLEFT", settings, "TOPLEFT", 0, S.PANEL_PAD)
    hint:SetPoint("BOTTOMRIGHT", settings, "TOPRIGHT", 0, S.PANEL_PAD)
    hint:SetJustifyH("LEFT")
    hint:SetText(L["Note syntax help"])

    -- La zone de saisie, entre la barre d'outils et le rappel.
    local panel = W.Inset(body)
    panel:SetPoint("TOPLEFT", toolbar, "BOTTOMLEFT", 0, -S.PANEL_PAD)
    panel:SetPoint("RIGHT", body, "RIGHT")
    panel:SetPoint("BOTTOM", hint, "TOP", 0, S.PANEL_PAD)

    local scroll = CreateFrame("ScrollFrame", nil, body, T.Template("SCROLLPANE"))
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", S.PANEL_PAD, -S.PANEL_PAD)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -S.PANEL_PAD - S.SCROLLBAR_W, S.PANEL_PAD)
    if scroll.ScrollBar then
        W.StripScrollBar(scroll.ScrollBar)
        scroll:HookScript("OnScrollRangeChanged", W.UpdateScrollThumb)
    end

    edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(0)
    T.SetNoteFont(edit, S.NOTE_EDIT_TEXT)
    edit:SetTextColor(T.COLOR.NOTE_TEXT:GetRGB())
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    edit:SetScript("OnTextChanged", function(_, userInput)
        if userInput and not syncing then commit() end
        W.UpdateScrollThumb(scroll)
    end)
    -- Le curseur reste visible quand on écrit en bas de la zone.
    edit:SetScript("OnCursorChanged", function(_, _, y, _, height)
        local top = scroll:GetVerticalScroll()
        local view = scroll:GetHeight()
        if -y < top then
            scroll:SetVerticalScroll(-y)
        elseif -y + height > top + view then
            scroll:SetVerticalScroll(-y + height - view)
        end
    end)
    scroll:SetScrollChild(edit)

    -- Un clic dans la zone, même sous la dernière ligne, donne le clavier.
    panel:EnableMouse(true)
    panel:SetScript("OnMouseDown", function() edit:SetFocus() end)

    local function fit()
        edit:SetWidth(math.max(1, scroll:GetWidth()))
        W.UpdateScrollThumb(scroll)
    end
    scroll:SetScript("OnSizeChanged", fit)
    frame._onResize = fit
    fit()

    titleBox:SetScript("OnTextChanged", function(self, userInput)
        if not (userInput and current) or syncing then return end
        opts.setField(current, "title", self:GetText() or "")
        refreshList()
        updateButtons()
    end)

    -- ---------------------------------------------------------------------
    --  Sélection
    -- ---------------------------------------------------------------------

    --- Montre la note ouverte dans les champs.
    local function sync()
        syncing = true
        titleBox:SetText(current.title or "")
        edit:SetText(current.text or "")
        edit:SetCursorPosition(0)
        scroll:SetVerticalScroll(0)
        for i = 1, #rows do rows[i]:Refresh() end
        syncing = false
    end

    --- Ouvre une note dans la fenêtre ; `nil` montre la fenêtre vide. La
    --- référence n'est reprise que pour une autre note : rouvrir la fenêtre
    --- sur la même garde ce qui n'était pas encore validé.
    ---@param note table|nil
    local function show(note)
        local other = note ~= current
        current = note
        refreshList()
        body:SetShown(note ~= nil)
        empty:SetShown(note == nil)
        remove:SetShown(note ~= nil)
        if not note then return end

        sync()
        if other then snapshot() else updateButtons() end
    end

    --- Valide les changements de la note ouverte.
    local function keep()
        snapshot()
    end

    --- Rend à la note ouverte son titre et son texte validés.
    local function revert()
        if not current then return end
        opts.setField(current, "title", saved.title)
        opts.setField(current, "text", saved.text)
        refreshList()
        sync()
        updateButtons()
    end

    save:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        keep()
    end)
    cancel:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        revert()
    end)

    --- Demande quoi faire des changements en cours, puis continue.
    ---@param after fun()
    local function settle(after)
        if not dirty() then
            after()
            return
        end
        W.Choose(L["Note unsaved confirm"]:format(saved.title or ""),
            L["Save"], function() keep() after() end,
            L["Discard"], function() revert() after() end)
    end

    --- Changer de note, c'est d'abord régler le sort de celle qu'on quitte.
    ---@param note table|nil
    function selectNote(note)
        if note == current then
            show(note)
            return
        end
        settle(function() show(note) end)
    end

    --- Relit la note ouverte, quand elle a changé hors de la fenêtre (une
    --- case cochée à l'écran). Le curseur reste où il était. Sans changement
    --- en attente, la case cochée est validée avec le reste.
    ---@param note table
    function frame:Reload(note)
        if not self:IsShown() or note ~= current then return end
        local pending = edit:GetText() ~= saved.text
        syncing = true
        local cursor = edit:GetCursorPosition()
        edit:SetText(note.text or "")
        edit:SetCursorPosition(math.min(cursor, #(note.text or "")))
        for i = 1, #rows do rows[i]:Refresh() end
        syncing = false
        if not pending then saved.text = note.text or "" end
        updateButtons()
    end

    --- Ouvre la fenêtre sur `note`, sinon sur la note en cours, ou la première.
    --- Une autre note demandée passe par le changement ordinaire : ce qui
    --- n'était pas validé sur la précédente est d'abord réglé.
    ---@param note? table
    function frame:Open(note)
        self:Show()
        if note then
            selectNote(note)
            return
        end
        local notes = opts.notes()
        local found
        for i = 1, #notes do
            if notes[i] == current then found = current end
        end
        show(found or notes[1])
    end

    -- Fermer avec des changements en attente : la fenêtre se ferme, et on
    -- demande. « Annuler » laisse les changements en attente, retrouvés à la
    -- réouverture.
    frame:HookScript("OnHide", function()
        edit:ClearFocus()
        titleBox:ClearFocus()
        if dirty() then settle(function() end) end
    end)

    return frame
end
