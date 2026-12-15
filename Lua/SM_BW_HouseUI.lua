local SM_BW_HouseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_HouseUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HouseUI/SMC_BW_HouseUI"):New()
SM_BW_HouseUI.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_HouseUI/SL_BW_HouseUI"):New()

function SM_BW_HouseUI:OnConstruct(MainModuleConfig)
end

function SM_BW_HouseUI:OnInitialize(MainModuleConfig)
  self.UpdateHouseListEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.HouseUI)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_BW_HouseUI:NeedAutoTickSystem()
  return true
end

function SM_BW_HouseUI:OnActive()
end

function SM_BW_HouseUI:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_BW_HouseUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self:GetViewModel():OpenWidget("UMG_House_Main")
end

function SM_BW_HouseUI:OnSystemFunctionDeActive(Params)
  self:GetViewModel():CloseWidget("UMG_House_Main")
end

function SM_BW_HouseUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_BW_HouseUI
