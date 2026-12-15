local s_CSM_SE_StuckEscapeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SE_StuckEscapeSystem:OnConstruct()
  self.StuckEscapeBeginDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:UnRegisterEvt_Input()
end

function s_CSM_SE_StuckEscapeSystem:OnInitialize()
  self.StuckEscapeEndDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:Init()
  self:UnRegisterEvt()
  self:RegisterSwitchLevelEvent()
  self.StuckEscapeActive = false
end

function s_CSM_SE_StuckEscapeSystem:OnUnInitialize()
  self:UnRegisterEvt()
  self:UnRegisterSwitchLevelEvent()
  self:UnRegisterEvt_OnTransmitSwitchStateChange()
end

function s_CSM_SE_StuckEscapeSystem:SetStuckEscapeActive()
  self.StuckEscapeActive = true
end

function s_CSM_SE_StuckEscapeSystem:GetStuckEscapeActive()
  return self.StuckEscapeActive
end

function s_CSM_SE_StuckEscapeSystem:Init()
  self.MouseLeftClickHandle = nil
  self.KeyLookHandle = nil
  self.KeyMoveHandle = nil
  self.OnSystemFunctionActiveHandle = nil
  self.SwitchLevelEventHandle = nil
  self.bOnTransmit = false
end

function s_CSM_SE_StuckEscapeSystem:RegisterSwitchLevelEvent()
  if _SP.SceneManager ~= nil then
    self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  else
    _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnInitialize, SceneManager is nil")
  end
end

function s_CSM_SE_StuckEscapeSystem:UnRegisterSwitchLevelEvent()
  if _SP.SceneManager ~= nil and nil ~= self.SwitchLevelEventHandle then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
    self.SwitchLevelEventHandle = nil
  end
end

function s_CSM_SE_StuckEscapeSystem:RegisterEvt()
  self.OnSystemFunctionActiveHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
  self:UnRegisterEvt_Input()
  self:RegisterEvt_Input()
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:RegisterEvt,end")
  self:CheckCurrentWorldStateIsStuckEscape()
  self:RegisterEvt_OnTransmitSwitchStateChange()
  self:CheckOtherUIOpened()
end

function s_CSM_SE_StuckEscapeSystem:CheckOtherUIOpened()
  if self.OnSystemFunctionActiveHandle == nil then
    return
  end
  local SystemFunctionController = _SP.SystemFunctionController
  local GroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
  local SwitchState = SystemFunctionController.Config.SwitchState
  local _, MismatchList = SystemFunctionController:GetCurrentGroupsByCategory({
    GroupCategory.Background,
    GroupCategory.Floating
  })
  for i = 1, #MismatchList do
    local State = SystemFunctionController:GetGroupState(MismatchList[i])
    if State ~= SwitchState.DeActivating and State ~= SwitchState.PendingKill and State ~= SwitchState.Past then
      _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:CheckOtherUIOpened, break by opened group: %s", tostring(MismatchList[i]))
      self:OnStuckEscapeEnd()
      return
    end
  end
end

function s_CSM_SE_StuckEscapeSystem:RegisterEvt_OnTransmitSwitchStateChange()
  self:UnRegisterEvt_OnTransmitSwitchStateChange()
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil ~= TransmitModule then
    self.OnTransmitSwitchStateChangeHandle = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitSwitchStateChange)
  end
end

function s_CSM_SE_StuckEscapeSystem:UnRegisterEvt_OnTransmitSwitchStateChange()
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if nil ~= TransmitModule and nil ~= self.OnTransmitSwitchStateChangeHandle then
    TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.OnTransmitSwitchStateChangeHandle)
    self.OnTransmitSwitchStateChangeHandle = nil
  end
end

function s_CSM_SE_StuckEscapeSystem:OnTransmitSwitchStateChange(ArriveState, WaitState)
  if ArriveState == UE.ESPTransmitState.AfterTransmitEnd and self.bOnTransmit then
    self:ShowPopupToast()
    self.bOnTransmit = false
  end
end

function s_CSM_SE_StuckEscapeSystem:OnWorldStateChange(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Focus then
    _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnWorldStateChange \239\188\154%s,:%s", tostring(FromWorldState.EWS), tostring(ToWorldState.EWS))
    self:OnStuckEscapeEnd()
  end
end

function s_CSM_SE_StuckEscapeSystem:CheckCurrentWorldStateIsStuckEscape()
  local worldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if worldState == UE.EWorldState.EWS_Focus then
    self:OnStuckEscapeEnd()
  else
    self:UnRegisterEvt_WorldStateChange()
    self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChange)
  end
end

function s_CSM_SE_StuckEscapeSystem:RegisterEvt_Input()
  local worldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self.MouseLeftClickHandle = self.InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse0, UE.ESPInputTriggerType.Click, self, self.OnMouseLeftClick)
  self.MouseRClickHandle = self.InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse1, UE.ESPInputTriggerType.Click, self, self.OnMouseLeftClick)
  self.KeyMoveHandle = self.InputSystem:BindLogicKeyAxisValueEvent(_SP.DataManager.DataEnumTypeConfig.InputState.BigWorldNormal, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move, self, self.OnMoveKeyDelta)
end

function s_CSM_SE_StuckEscapeSystem:UnRegisterEvt_WorldStateChange()
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
end

function s_CSM_SE_StuckEscapeSystem:UnRegisterEvt_Input()
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if self.InputSystem == nil then
    return
  end
  if nil ~= self.MouseLeftClickHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.MouseLeftClickHandle)
    self.MouseLeftClickHandle = nil
  end
  if nil ~= self.MouseRClickHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.MouseRClickHandle)
    self.MouseRClickHandle = nil
  end
  if nil ~= self.KeyLookHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.KeyLookHandle)
    self.KeyLookHandle = nil
  end
  if nil ~= self.KeyMoveHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.KeyMoveHandle)
    self.KeyMoveHandle = nil
  end
end

function s_CSM_SE_StuckEscapeSystem:UnRegisterEvt()
  self:UnRegisterEvt_WorldStateChange()
  self:UnRegisterEvt_Input()
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
  if nil ~= self.OnSystemFunctionActiveHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionActive(self.OnSystemFunctionActiveHandle)
    self.OnSystemFunctionActiveHandle = nil
  end
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:UnRegisterEvt, end")
end

function s_CSM_SE_StuckEscapeSystem:OnSystemFunctionActive(SystemName, IsActive, Params)
  if not IsActive then
    return
  end
  if self:_IsResidentSystemOnly(SystemName) then
    _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnSystemFunctionActive, ignore resident system: %s", tostring(SystemName))
    return
  end
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnSystemFunctionActive, break by system: %s", tostring(SystemName))
  self:OnStuckEscapeEnd()
end

function s_CSM_SE_StuckEscapeSystem:_IsResidentSystemOnly(SystemFunctionType)
  if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.GetAwayFromStuck then
    return true
  end
  local SystemFunctionController = _SP.SystemFunctionController
  local GroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
  local MatchList, MismatchList = SystemFunctionController:GetCurrentGroupsByCategory({
    GroupCategory.Background,
    GroupCategory.Floating
  })
  for i = 1, #MismatchList do
    if self:_IsSystemInGroup(MismatchList[i], SystemFunctionType) then
      return false
    end
  end
  for i = 1, #MatchList do
    if self:_IsSystemInGroup(MatchList[i], SystemFunctionType) then
      return true
    end
  end
  return false
end

function s_CSM_SE_StuckEscapeSystem:_IsSystemInGroup(SystemFunctionGroup, SystemFunctionType)
  local GroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup]
  if nil == GroupConfig or nil == GroupConfig.SystemTypeList then
    return false
  end
  for _, ExistingSystemFunctionType in pairs(GroupConfig.SystemTypeList) do
    if ExistingSystemFunctionType == SystemFunctionType then
      return true
    end
  end
  return false
end

function s_CSM_SE_StuckEscapeSystem:OnStuckEscapeEnd()
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnStuckEscapeEnd")
  self.StuckEscapeEndDelegate:Broadcast(false)
  self:UnRegisterEvt()
  self.StuckEscapeActive = false
end

function s_CSM_SE_StuckEscapeSystem:ClearStuckEscapeActive()
  self:UnRegisterEvt()
  if not self.StuckEscapeActive then
    return
  end
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:ClearStuckEscapeActive")
  self.StuckEscapeActive = false
  self.StuckEscapeEndDelegate:Broadcast(false)
end

function s_CSM_SE_StuckEscapeSystem:OnMouseLeftClick()
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnMouseLeftClick, begin")
  self:OnStuckEscapeEnd()
end

function s_CSM_SE_StuckEscapeSystem:OnLookKeyDelta(LogicKey, KeyValue)
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnLookKeyDelta, begin")
  self:OnStuckEscapeEnd()
end

function s_CSM_SE_StuckEscapeSystem:OnMoveKeyDelta(LogicKey, KeyValue)
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnMoveKeyDelta, begin")
  self:OnStuckEscapeEnd()
end

function s_CSM_SE_StuckEscapeSystem:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnMainLevelSwitchStateChange, begin")
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.AfterHideLoading then
    local showToast = _SP.NetWork:IsStuckEscape()
    if showToast then
      self:ShowPopupToast()
      _SP.NetWork:EndStuckEscape()
    end
  end
end

function s_CSM_SE_StuckEscapeSystem:ShowPopupToast()
  local errcode = self.ParentSubModule.SubModuleConfig.ToastID
  if self:GetOtherSubModule("Popup") then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(errcode)
  end
  self.StuckEscapeActive = false
end

function s_CSM_SE_StuckEscapeSystem:OnStuckEscapeBegin()
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnStuckEscapeBegin, begin")
  self.StuckEscapeBeginDelegate:Broadcast()
  self:RegisterEvt()
end

function s_CSM_SE_StuckEscapeSystem:OnTravalMap()
  _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnTravalMap, begin")
  self:UnRegisterEvt()
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  local bTravelStarted = false
  if ModuleType == _SP.CommonDefine.ModuleType.BigWorld then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if WorldRegionModule then
      local currentMapID = WorldRegionModule:GetCurrentHostMapID()
      _SP.NetWork:BeginStuckEscape()
      _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnTravalMap, currentMapID = " .. currentMapID)
      WorldRegionModule:TravelForStuckEscape(currentMapID)
      bTravelStarted = true
    end
  elseif ModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    local WantedPosterGameplay = self.ParentSubModule:GetOtherSubModule("WantedPosterGameplay")
    if WantedPosterGameplay then
      _SP.NetWork:BeginStuckEscape()
      WantedPosterGameplay:ForceRechallenge()
      bTravelStarted = true
    else
      _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnTravalMap, WantedPosterGameplay is not exist")
    end
  end
  if not bTravelStarted then
    _SP.Logger.Log("s_CSM_SE_StuckEscapeSystem:OnTravalMap, travel not started, ModuleType = " .. tostring(ModuleType))
    self:ClearStuckEscapeActive()
    return
  end
  self.StuckEscapeEndDelegate:Broadcast(true)
end

function s_CSM_SE_StuckEscapeSystem:BindStuckEscapeEndDelegate(luaobject, callback, ...)
  if self.StuckEscapeEndDelegate ~= nil then
    return self.StuckEscapeEndDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_SE_StuckEscapeSystem:UnBindStuckEscapeEndDelegate(bind_id)
  if self.StuckEscapeEndDelegate ~= nil then
    self.StuckEscapeEndDelegate:UnRegister(bind_id)
  end
end

function s_CSM_SE_StuckEscapeSystem:BindStuckEscapeBeginDelegate(luaobject, callback, ...)
  if self.StuckEscapeBeginDelegate ~= nil then
    return self.StuckEscapeBeginDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function s_CSM_SE_StuckEscapeSystem:UnBindStuckEscapeBeginDelegate(bind_id)
  if self.StuckEscapeBeginDelegate ~= nil then
    self.StuckEscapeBeginDelegate:UnRegister(bind_id)
  end
end

function s_CSM_SE_StuckEscapeSystem:TryTravalInMap()
  local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if LocationPointModule then
    local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
    if nil == RoleManagerSubModule then
      _SP.Logger.LogError("s_CSM_SE_StuckEscapeSystem:TryTravalInMap, RoleManagerSubModule is nil")
      return
    end
    local PlayerLocX, PlayerLocY, PlayerLocZ = RoleManagerSubModule:GetCurrentCharacterLocation()
    local ID = LocationPointModule:GetNearestTransmitIDByWorldID(_SP.BaseType.FVector:new(PlayerLocX, PlayerLocY, PlayerLocZ), nil, true, nil)
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if TransmitModule then
      self.bOnTransmit = true
      TransmitModule:TransmitByID(ID)
    end
  end
  self.StuckEscapeActive = false
end

return s_CSM_SE_StuckEscapeSystem
