local SM_Common_Profile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_Profile.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Profile/SMC_Common_Profile"):New()
SM_Common_Profile.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Profile/SL_Common_Profile"):New()

function SM_Common_Profile:OnConstruct(MainModuleConfig)
  self:SetTabWidgetName("UMG_Profile_PlayerInfo")
  self.MainUI = self:GetSubModuleSystem("MainUI")
end

function SM_Common_Profile:OnInitialize(MainModuleConfig)
  self.SensitiveWord = self:GetOtherSubModule("SensitiveWord")
  self.Socialization = self:GetOtherSubModule("Socialization")
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
end

function SM_Common_Profile:OnUnInitialize()
  self.RedDotUI = nil
end

function SM_Common_Profile:OnTabInitialize(tab_current, tab_before, waiting_list)
  if self.MainUI ~= nil and nil ~= self.Socialization then
    self.MainUI:RequestLatestProfile(self.Socialization:GetPlayerUID(), waiting_list:RegisterWaitingList("SM_Common_Profile_QueryProfile"))
  end
end

function SM_Common_Profile:OnTabUnInitialize(tab_current, tab_next)
  if self.MainUI ~= nil then
    self.MainUI:CancelRequestLatestProfile()
  end
end

function SM_Common_Profile:GetMainFrameModule()
  return self:GetTabContainer()
end

return SM_Common_Profile
