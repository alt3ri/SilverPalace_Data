local SM_Common_GachaUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GachaUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GachaUI/SMC_Common_GachaUI"):New()
SM_Common_GachaUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GachaUI/SL_Common_GachaUI"):New()

function SM_Common_GachaUI:OnConstruct(MainModuleConfig)
  self.GachaUISystem = self:GetGachaUISystem()
  self.GachaRecordSystem = self:GetGachaRecordSystem()
  self.UILoaderSystem = self:GetUILoaderystem()
end

function SM_Common_GachaUI:OnInitialize(MainModuleConfig)
end

function SM_Common_GachaUI:OnUnInitialize()
end

function SM_Common_GachaUI:GetGachaUISystem()
  return self:GetSubModuleSystem("GachaUI")
end

function SM_Common_GachaUI:OnEndShowResult()
  self.GachaUISystem:OnEndShowResult()
end

function SM_Common_GachaUI:GetGachaRecordSystem()
  return self:GetSubModuleSystem("GachaRecord")
end

function SM_Common_GachaUI:GetUILoaderystem()
  return self:GetSubModuleSystem("UILoader")
end

function SM_Common_GachaUI:GetGachaRecordURL(PoolID)
  return self.GachaRecordSystem:GetGachaRecordURL(PoolID)
end

function SM_Common_GachaUI:RequestGachaRecordURL(PoolID, LuaObject, Callback)
  self.GachaRecordSystem:RequestGachaRecordURL(PoolID, LuaObject, Callback)
end

function SM_Common_GachaUI:CancelGachaRecordRequest()
  self.GachaRecordSystem:CancelGachaRecordRequest()
end

function SM_Common_GachaUI:GM_TestTicketSwitchRapid(Param1)
  self.GachaRecordSystem:GM_TestTicketSwitchRapid(Param1)
end

function SM_Common_GachaUI:GetPoolDetailData(PoolID)
  return self.GachaUISystem:GetPoolDetailData(PoolID)
end

function SM_Common_GachaUI:OnStartPerformGacha(bIsScenarioCeremony)
  self.GachaUISystem:OnStartPerformGacha(bIsScenarioCeremony)
end

function SM_Common_GachaUI:OnEndPerformGacha()
  self.GachaUISystem:OnEndPerformGacha()
end

function SM_Common_GachaUI:SetPoolBackgroundPaused(bPaused, Reason)
  return self.GachaUISystem:SetPoolBackgroundPaused(bPaused, Reason)
end

function SM_Common_GachaUI:GetDrawCardState()
  return self.GachaUISystem:GetDrawCardState()
end

function SM_Common_GachaUI:OnUILoaderProcessed(BSuccess)
  _SP.Logger.Log("[Gacha] SM_Common_GachaUI:OnUILoaderProcessed BSuccess:" .. tostring(BSuccess))
  self.GachaUISystem:OnUILoaderProcessed(BSuccess)
end

function SM_Common_GachaUI:TryLoadUI()
  _SP.Logger.Log("[Gacha] SM_Common_GachaUI:TryLoadUI")
  self.UILoaderSystem:TryLoadUI()
end

return SM_Common_GachaUI
