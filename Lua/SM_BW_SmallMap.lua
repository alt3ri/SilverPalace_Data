local SM_BW_SmallMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_BW_SmallMap.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SmallMap/SMC_BW_SmallMap"):New()
SM_BW_SmallMap.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_SmallMap/SL_BW_SmallMap"):New()
local MapModeSettingID = 160000

function SM_BW_SmallMap:OnInitialize(MainModuleConfig)
  self.EnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.MapModeChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local SettingMapMode = _SP.GameSettingSystem:GetSettingValue(MapModeSettingID)
  self.MapMode = SettingMapMode or self.SubModuleConfig.MapMode.RotateMode
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.MiniMap)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_BW_SmallMap:OnSystemFunctionActive()
  self:OpenWidget("UMG_MiniMap")
end

function SM_BW_SmallMap:OnSystemFunctionDeActive()
  self:CloseWidget("UMG_MiniMap")
end

function SM_BW_SmallMap:ShowMiniMap()
  self:OpenWidget("UMG_MiniMap")
end

function SM_BW_SmallMap:HideMiniMap()
  self:CloseWidget("UMG_MiniMap")
end

function SM_BW_SmallMap:OnConstruct()
end

function SM_BW_SmallMap:SwitchMapMode(MapMode)
  self.MapMode = MapMode
  self.MapModeChange:Broadcast(MapMode)
end

function SM_BW_SmallMap:OnCoreTick(DeltaTime)
end

function SM_BW_SmallMap:NeedAutoTickSubModule()
  return true
end

function SM_BW_SmallMap:NeedAutoTickSystem()
  return true
end

function SM_BW_SmallMap:OnEnterWorldState(fromState, toState)
  self:TryUpdateMapMode(fromState, toState)
end

function SM_BW_SmallMap:SyncMapMode()
  local NewMapMode = _SP.GameSettingSystem:GetSettingValue(MapModeSettingID)
  if not NewMapMode then
    return
  end
  if NewMapMode ~= self.MapMode then
    self:SwitchMapMode(NewMapMode)
  end
end

function SM_BW_SmallMap:TryUpdateMapMode(fromState, toState)
  if fromState.EWS ~= UE.EWorldState.EWS_UISystem then
    return
  end
  self:SyncMapMode()
end

function SM_BW_SmallMap:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
  if nil ~= self.EnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.EnterWorldStateHandle)
  end
end

return SM_BW_SmallMap
