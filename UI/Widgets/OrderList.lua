-- =========================================================================
--  OneUI — UI/Widgets/OrderList.lua
--  Une liste qu'on réordonne : une ligne par élément, deux flèches chacune.
--
--  Le widget ne sait pas ce qu'il range : l'appelant lui donne, à chaque
--  relecture, les éléments dans l'ordre courant, et ce que fait un clic sur
--  une flèche. Après le clic, la page se relit (le réglage a changé) et la
--  liste se repeint dans le nouvel ordre : c'est la liste elle-même qui bouge,
--  pas seulement ce qu'elle commande.
--
--  Les lignes sont créées à la demande puis réemployées : une frame ne se
--  détruit pas (règle 7). Celles qui ne servent plus se cachent.
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local W    = OUI.Widgets

---@class OUI.OrderItem
---@field id string        identifiant rendu à `move`
---@field text string      libellé de la ligne
---@field icon? any        image posée devant le libellé (identifiant de fichier)

---@class OUI.OrderListOpts
---@field items fun(): OUI.OrderItem[]           éléments, dans l'ordre courant
---@field move fun(id: string, delta: number)    -1 : monter ; 1 : descendre
---@field indent? boolean|number                 retrait des lignes (voir `W.Row`)
---@field empty? string                          ce qu'on lit quand la liste est vide
---@field upTip? string                          infobulle de la flèche du haut
---@field downTip? string                        infobulle de la flèche du bas

--- Une flèche : le bouton de défilement du client, ou à défaut un bouton
--- texte.
---@param parent table
---@param kind string   "ORDER_UP" | "ORDER_DOWN"
---@param fallback string
---@return table
local function arrow(parent, kind, fallback)
    local template = T.Template(kind)
    local button
    if template then
        button = CreateFrame("Button", nil, parent, template)
    else
        button = W.Button(parent, fallback, nil, T.SIZE.ORDER_ARROW)
    end
    button:SetSize(T.SIZE.ORDER_ARROW, T.SIZE.ORDER_ARROW)
    return button
end

--- Répartit chaque ligne d'après l'abscisse de contrôle que la page a donnée
--- à la liste.
---@param list table
local function arrangeList(list)
    for i = 1, #list.rows do
        local row = list.rows[i]
        row._controlX = list._controlX
        row:Arrange()
    end
end

--- Liste réordonnable, à poser comme une ligne d'option.
---@param parent table
---@param opts OUI.OrderListOpts
---@return table
function W.OrderList(parent, opts)
    local list = W.Container(parent)
    list:SetHeight(T.SIZE.ROW_H)
    list.rows = {}

    -- Ce qu'on lit quand rien n'est à ranger.
    local empty = W.Row(list, opts.empty or "", opts.indent)
    empty:SetPoint("TOPLEFT", list, "TOPLEFT", 0, 0)
    empty:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, 0)
    T.SetTextEnabled(empty.label, false)

    --- La ligne `index`, créée au premier besoin.
    ---@param index number
    ---@return table
    local function rowAt(index)
        local row = list.rows[index]
        if row then return row end

        row = W.Row(list, "", opts.indent)
        local step = T.SIZE.ROW_H + T.SIZE.ROW_GAP
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(index - 1) * step)
        row:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, -(index - 1) * step)

        -- L'image devant le libellé, qui recule d'autant.
        local size = T.SIZE.ORDER_ICON
        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(size, size)
        icon:SetPoint("LEFT", row, "LEFT", row._labelX, 0)
        row.icon = icon
        row._labelX = row._labelX + size + T.SIZE.LABEL_INDENT
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", row, "LEFT", row._labelX, 0)

        local holder = CreateFrame("Frame", nil, row)
        holder:SetSize(T.SIZE.ORDER_ARROW * 2 + T.SIZE.ROW_GAP, T.SIZE.ROW_H)

        local up = arrow(holder, "ORDER_UP", "^")
        up:SetPoint("LEFT", holder, "LEFT", 0, 0)
        local down = arrow(holder, "ORDER_DOWN", "v")
        down:SetPoint("LEFT", up, "RIGHT", T.SIZE.ROW_GAP, 0)

        up:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            if row.id then opts.move(row.id, -1) end
        end)
        down:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            if row.id then opts.move(row.id, 1) end
        end)
        if opts.upTip then W.Tooltip(up, opts.upTip) end
        if opts.downTip then W.Tooltip(down, opts.downTip) end

        row.up, row.down = up, down
        W.PlaceControl(row, holder)
        list.rows[index] = row
        return row
    end

    --- Relit les éléments et repeint la liste dans leur ordre.
    function list:Refresh()
        local items = opts.items() or {}
        for i = 1, #items do
            local item, row = items[i], rowAt(i)
            row.id = item.id
            row.label:SetText(item.text or "")
            row.icon:SetTexture(item.icon)
            row.up:SetEnabled(i > 1)
            row.down:SetEnabled(i < #items)
            row:Show()
        end
        for i = #items + 1, #self.rows do
            self.rows[i].id = nil
            self.rows[i]:Hide()
        end

        empty:SetShown(#items == 0)
        local count = math.max(#items, 1)
        self:SetHeight(count * T.SIZE.ROW_H + (count - 1) * T.SIZE.ROW_GAP)
        arrangeList(self)
    end

    list.Arrange = arrangeList
    list:Refresh()
    return list
end
