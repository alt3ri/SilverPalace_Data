local SM_Common_AffinityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_AffinityUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityUI/SMC_Common_AffinityUI"):New()
SM_Common_AffinityUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_AffinityUI/SL_Common_AffinityUI"):New()

function SM_Common_AffinityUI:NeedAutoTickSystem()
  return true
end

function SM_Common_AffinityUI:OnConstruct(MainModuleConfig)
end

function SM_Common_AffinityUI:OnInitialize(MainModuleConfig)
  self.AffinityMainUISystem = self:GetAffinityMainUISystem()
  self.AffinityDisplayController = self:GetAffinityDisplayController()
end

function SM_Common_AffinityUI:OnUnInitialize()
end

function SM_Common_AffinityUI:GetAffinityMainUISystem()
  return self:GetSubModuleSystem("AffinityMainUI")
end

function SM_Common_AffinityUI:SetCurrentCharacterUID(UniqueID)
  self.AffinityMainUISystem:SetCurrentCharacterUID(UniqueID)
end

function SM_Common_AffinityUI:GetAffinityDisplayController()
  return self:GetSubModuleSystem("DisplayController")
end

function SM_Common_AffinityUI:SetSelectedDateInfo(affinityAppointmentData)
  self.SelectedDateInfo = affinityAppointmentData
end

function SM_Common_AffinityUI:GetSelectedDateInfo()
  return self.SelectedDateInfo
end

return SM_Common_AffinityUI
