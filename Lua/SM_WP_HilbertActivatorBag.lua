local SM_WP_HilbertActivatorBag = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_HilbertActivatorBag.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_HilbertActivatorBag/SMC_WP_HilbertActivatorBag"):New()
SM_WP_HilbertActivatorBag.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_HilbertActivatorBag/SL_WP_HilbertActivatorBag"):New()

function SM_WP_HilbertActivatorBag:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.HilbertActivatorBagUI)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnload)
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_WP_HilbertActivatorBag:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionLoad()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_WP_HilbertActivatorBag:OnSystemFunctionLoad(Params, WaitingList)
  local UISystem = self:GetSubModuleSystem("HilbertActivatorBagSystem")
  UISystem.OpenTabType = 0
  if Params.LoadParams.SystemJump then
    local ParamTable = Params.LoadParams.SystemJump.IntArgs or {}
    UISystem.BagType = ParamTable[1] or 1
  elseif Params.LoadParams.Normal and _SP.SPUtil.CountTableNum(Params.LoadParams.Normal) > 0 then
    local ParamTable = Params.LoadParams.Normal
    UISystem.BagType = ParamTable.BagType or 1
    UISystem.OpenTabType = ParamTable.OpenTabType or 0
  else
    UISystem.BagType = 1
    _SP.Logger.Log("SM_WP_HilbertActivatorBag: OnSystemFunctionLoad, Not Init BagType")
  end
end

function SM_WP_HilbertActivatorBag:OnSystemFunctionUnload(Params)
end

function SM_WP_HilbertActivatorBag:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local UISystem = self:GetSubModuleSystem("HilbertActivatorBagSystem")
  UISystem:InitBagGemData()
  UISystem:InitTeamGemData()
  self:OpenWidget("UMG_WP_HilbertActivatorBag")
  _SP.Logger.Log("SM_WP_HilbertActivatorBag: OnSystemFunctionActive")
end

function SM_WP_HilbertActivatorBag:OnSystemFunctionDeActive(Params)
  self:CloseWidget("UMG_WP_HilbertActivatorBag")
  _SP.Logger.Log("SM_WP_HilbertActivatorBag: OnSystemFunctionDeActive")
end

function SM_WP_HilbertActivatorBag:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return SM_WP_HilbertActivatorBag
