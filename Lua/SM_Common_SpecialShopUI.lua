local SM_Common_SpecialShopUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_SpecialShopUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_SpecialShopUI/SMC_Common_SpecialShopUI"):New()
SM_Common_SpecialShopUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ShopsUI/SubModule_SpecialShopUI/SL_Common_SpecialShopUI"):New()

function SM_Common_SpecialShopUI:OnConstruct(MainModuleConfig, WaitingList)
  self.HandleProxy = self:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SpecialShopUI,
    AudioID = 0,
    WidgetName = "UMG_Main_SpecialShopUI"
  })
  local Params = _SP.SystemFunctionController:GetSystemFunctionActiveParams(_SP.SystemFunctionController.Config.SystemFunctionType.SpecialShopUI)
  if Params.ActiveParams.SystemJump then
    self.CurShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    self.CurShopID = Params.ActiveParams.OpenShop.ShopID
    self.CurNpcInstanceID = Params.ActiveParams.OpenShop.NpcInstanceID or 0
  else
    _SP.Logger.LogError(string.format("SM_Common_SpecialShopUI:OnSystemFunctionActive Params is unknown Params:%s", _SP.TableToString(Params, 1)))
    self:TryExitSystem(true)
    return
  end
  self.WaitingList = WaitingList
  self:GetShopSystem():InitShopId(self.CurShopID)
  self:GetShopSystem():InitCameraAnimation()
  self.ShopModule = self:GetOtherSubModule("ShopModule")
  self.ShopModule:InitShopNetData(self.CurShopID, WaitingList)
  if 0 == self.CurNpcInstanceID then
    self.ShopModule:GetSequencePlayerSystem():LoadShopSequence(WaitingList, self.CurShopID, self, self.OnSequenceLoaded)
  end
end

function SM_Common_SpecialShopUI:OnInitialize(MainModuleConfig)
end

function SM_Common_SpecialShopUI:OnUnInitialize()
  if self.CurrentSequenceID then
    local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
    local SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
    SPSequenceSystem:UnLoadSPSequence(self.CurrentSequenceID)
  end
end

function SM_Common_SpecialShopUI:NeedAutoTickSystem()
  return true
end

function SM_Common_SpecialShopUI:OnSystemFunctionActive(Params)
  self:RealOpenShopUI()
end

function SM_Common_SpecialShopUI:OnSystemFunctionDeActive(Params)
  self.SubSystems.SpecialShopUI:CloseShop()
end

function SM_Common_SpecialShopUI:OnSystemFunctionLoad(Params)
  if not self.ShopModule:IsShopDataValid(self.CurShopID) then
    _SP.Logger.LogWarn("SM_Common_SpecialShopUI:OnSystemFunctionLoad Shop Data is invalid ShopID:%d", self.CurShopID)
    self:TryExitSystem(true)
  end
end

function SM_Common_SpecialShopUI:OnSystemFunctionUnLoad(Params)
  if self.CurNpcInstanceID or 0 == self.CurNpcInstanceID then
    self.ShopModule:GetSequencePlayerSystem():UnloadShopSequence(self.CurShopID)
  end
end

function SM_Common_SpecialShopUI:OnSequenceLoaded()
  if 0 == self.CurNpcInstanceID then
    self.ShopModule:GetSequencePlayerSystem():PlayShopSequence(self.CurShopID, 1)
  end
end

function SM_Common_SpecialShopUI:RealOpenShopUI()
  self.SubSystems.SpecialShopUI:RealOpenShopUI(self.CurNpcInstanceID)
end

function SM_Common_SpecialShopUI:SetShopUIOpen(IsOpen)
  if not IsOpen then
    self:CloseWidget("UMG_Main_SpecialShopUI")
  else
    self:OpenWidget("UMG_Main_SpecialShopUI")
  end
end

function SM_Common_SpecialShopUI:TryExitSystem(IsFromUI)
  if not IsFromUI then
    _SP.AudioUtil.PlayAudioAt2DSync(14012)
  end
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function SM_Common_SpecialShopUI:GetShopSystem()
  return self:GetSubModuleSystem("SpecialShopUI")
end

return SM_Common_SpecialShopUI
