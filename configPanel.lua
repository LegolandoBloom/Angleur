local addonName, ang = ...
local pr = ang.pr


Angleur_ConfigPanelMixin = {}

function Angleur_ConfigPanelMixin:OnLoad()
    tinsert(UISpecialFrames, self:GetName())
    self.TitleText:SetText(Angleur_Translate["Angleur Configuration"])
    self.wakeUpButton.text:SetText(Angleur_Translate["Wake!"])
    self:SetMovable(true)
    self:RegisterForDrag("LeftButton")
end

function Angleur_ConfigPanelMixin:OnMouseDown()
    self:Raise()
    if Angleur.visual:IsShown() then
        Angleur.visual:Raise()
    end
end

function Angleur_ConfigPanelMixin:OnDragStart()
    self:StartMoving()
    if Angleur.visual:IsShown() then
        Angleur.visual:Raise()
    end
end

function Angleur_ConfigPanelMixin:OnDragStop()
    self:StopMovingOrSizing()
    if Angleur.visual:IsShown() then
        Angleur.visual:Raise()
    end
end

function Angleur_ConfigPanelMixin:OnShow()
    if AngleurCharacter.sleeping == true then
        self.wakeUpButton:Show()
    end
    pr:TriggerEvent("ConfigPanel_Show")
end