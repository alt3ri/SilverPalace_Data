local SM_BW_LiquidSilverRadar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_LiquidSilverRadar.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_LiquidSilverRadar/SMC_BW_LiquidSilverRadar"):New()
SM_BW_LiquidSilverRadar.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_LiquidSilverRadar/SL_BW_LiquidSilverRadar"):New()

function SM_BW_LiquidSilverRadar:OnConstruct()
  self.UpdateMonsterOrientation = _SP.DeclarationUtil.LuaDelegate()
  self.UpdateCollectingOrientation = _SP.DeclarationUtil.LuaDelegate()
end

function SM_BW_LiquidSilverRadar:OnInitialize(MainModuleConfig)
  self.bLSR_TickEnable = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.LiquidSilverRadar)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.LiquidSilverRadar)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionLock(self, self.OnSystemFunctionLock)
    self.Handle:RegisterOnSystemFunctionUnlock(self, self.OnSystemFunctionUnlock)
    self.Handle:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
    self.Handle:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
  end
end

function SM_BW_LiquidSilverRadar:NeedAutoTickSystem()
  return true
end

function SM_BW_LiquidSilverRadar:GetSystemFunctionHandle()
  return self.Handle
end

function SM_BW_LiquidSilverRadar:ResetRadarLevel()
  local Sys = self.SubSystems and self.SubSystems.LiquidSilverRadar or nil
  if not Sys then
    return
  end
  Sys.NpcCurLevel = 0
  Sys.CollectionCurLevel = 0
end

function SM_BW_LiquidSilverRadar:GetRadarCurrentState()
  local Sys = self.SubSystems and self.SubSystems.LiquidSilverRadar or nil
  if not Sys then
    return 0, 0, 0, 0
  end
  return Sys.NpcRotation or 0, Sys.NpcCurLevel or 0, Sys.CollectionRotation or 0, Sys.CollectionCurLevel or 0
end

function SM_BW_LiquidSilverRadar:_ResetRadarRuntimeState()
  local Sys = self.SubSystems and self.SubSystems.LiquidSilverRadar or nil
  if not Sys then
    return
  end
  local oldNpcCurLevel = Sys.NpcCurLevel or 0
  local oldCollectionCurLevel = Sys.CollectionCurLevel or 0
  Sys.NpcCurLevel = 0
  Sys.CollectionCurLevel = 0
  self.UpdateMonsterOrientation:ExecuteIfBind(0, oldNpcCurLevel, 0)
  self.UpdateCollectingOrientation:ExecuteIfBind(0, oldCollectionCurLevel, 0)
end

function SM_BW_LiquidSilverRadar:OnSystemFunctionUnlock()
  self.bLSR_TickEnable = true
end

function SM_BW_LiquidSilverRadar:OnSystemFunctionLock()
  self.bLSR_TickEnable = false
  self:_ResetRadarRuntimeState()
end

function SM_BW_LiquidSilverRadar:OnSystemFunctionEnable()
  self.bLSR_TickEnable = true
end

function SM_BW_LiquidSilverRadar:OnSystemFunctionDisable()
  self.bLSR_TickEnable = false
  self:_ResetRadarRuntimeState()
end

function SM_BW_LiquidSilverRadar:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionLock()
    self.Handle:UnRegisterOnSystemFunctionUnLock()
    self.Handle:UnRegisterOnSystemFunctionEnable()
    self.Handle:UnRegisterOnSystemFunctionDisable()
  end
  self.Handle = nil
  self.SwitcherHandle = nil
end

return SM_BW_LiquidSilverRadar
