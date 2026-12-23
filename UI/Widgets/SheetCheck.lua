-- =========================================================================
--  OneUI — UI/Widgets/SheetCheck.lua
--  Petite case à cocher posée sur une fenêtre du client (la fiche de
--  personnage), dans son coin bas gauche, avec son libellé à droite.
--
--  Réversibilité : la case se cache, rien du client n'est touché (règle 6).
-- =========================================================================

local _, ns = ...
local OUI = ns.OUI
local T    = OUI.Theme
local W    = OUI.Widgets

--- Case posée en bas à gauche, sur `parent` : contre le bord gauche de `left`,
--- à la hauteur du bas de `bottom`.
---
--- Deux repères et non le coin de la fenêtre : le cadre du client déborde de
--- son dessin (marges transparentes, onglets en dessous), et la case posée
--- dans son coin tombait hors de la fiche. Le bas de la dernière rangée
--- d'emplacements, lui, est toujours sur la fiche.
---@param parent table
---@param left table    le cadre dont on prend le bord gauche
---@param bottom table  le cadre dont on prend le bas
---@param text string
---@param tooltip? string
---@param get fun(): boolean
---@param set fun(value: boolean)
---@return table check
function W.SheetCheck(parent, left, bottom, text, tooltip, get, set)
    local check = CreateFrame("CheckButton", nil, parent, T.Template("CHECKBOX"))
    check:SetSize(T.SIZE.SHEET_CHECK, T.SIZE.SHEET_CHECK)
    check:SetPoint("BOTTOMLEFT", bottom, "BOTTOMLEFT", 0, 0)
    check:SetFrameLevel(bottom:GetFrameLevel() + 1)

    local label = check:CreateFontString(nil, "OVERLAY", T.FONT.SLOT_INFO)
    label:SetPoint("LEFT", check, "RIGHT", 0, 0)
    label:SetText(text)

    check:SetScript("OnClick", function(self)
        local value = self:GetChecked() and true or false
        PlaySound(value and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON
                        or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
        set(value)
    end)
    W.Tooltip(check, text, tooltip)

    --- Relit la valeur, met la case à jour et la recale contre le bord gauche.
    ---
    --- Le décalage se mesure ici, fiche ouverte : avant, les cadres n'ont pas
    --- encore de position.
    function check:Refresh()
        local x, from = left:GetLeft(), bottom:GetLeft()
        if x and from then
            self:ClearAllPoints()
            self:SetPoint("BOTTOMLEFT", bottom, "BOTTOMLEFT", x - from + T.SIZE.SHEET_CHECK_INSET,
                          -T.SIZE.SHEET_CHECK_DROP)
        end
        self:SetChecked(get() and true or false)
    end

    check:Refresh()
    return check
end
