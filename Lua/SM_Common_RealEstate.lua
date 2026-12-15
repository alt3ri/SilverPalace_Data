local SM_Common_RealEstate = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_RealEstate.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RealEstate/SMC_Common_RealEstate"):New()
SM_Common_RealEstate.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_RealEstate/SL_Common_RealEstate"):New()

function SM_Common_RealEstate:OnInitialize(MainModuleConfig)
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.RealEstate)
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnRealEstateHandleActive)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnRealEstateHandleDeActive)
  end
  self.SwitcherHandle = nil
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealEstateUISystem = self:GetSubModuleSystem("RealEstateUISystem")
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "RealEstate")
end

function SM_Common_RealEstate:OnUnInitialize()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
    self.SystemFunctionHandle = nil
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_RealEstate:OnRealEstateHandleActive(Params)
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  self.HouseModule:CheckHouseV2Event()
  self.RealEstateUISystem:BuildBaseConfig()
  self.RealEstateUISystem:BuildHouseData()
  self.RealEstateUISystem:BuildHouseListData()
  self.RealEstateUISystem:BuildHouseClaimIncome()
  self.RealEstateUISystem:BuildHouseEstimateIncome()
  self.RealEstateUISystem:ParseActiveParams(Params)
  self:OpenWidget("UMG_RealEstate_Main")
end

function SM_Common_RealEstate:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function SM_Common_RealEstate:OnRealEstateHandleDeActive(Params)
  self:CloseWidget("UMG_RealEstate_Main")
end

function SM_Common_RealEstate:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_Common_RealEstate
