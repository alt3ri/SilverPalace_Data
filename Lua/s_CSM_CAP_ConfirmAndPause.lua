local s_CSM_CAP_ConfirmAndPause = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CAP_ConfirmAndPause:OnConstruct()
  self.OnPauseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnButtonActionDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPauseParamChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ParamStack = {}
  self.CurrentUIParam = {}
  self.ActiveShortCutSet = {}
  self.ParamHandleSeed = 0
  self.bInFight = false
  self.bInBattleField = false
  self.OnPauseBattleHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PAUSE_BATTLE.cmd, self, self.PauseBattleRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_CAP_ConfirmAndPause:OnInitialize()
  self.BattleFieldSubModule = self:GetOtherSubModule("BattleFieldModule")
  if self.BattleFieldSubModule then
    self.OnStartBattleFieldDelegateID = self.BattleFieldSubModule:RegisterOnStartBattleField(self, self.OnStartBattleField)
    self.OnBattleFieldEndDelegateID = self.BattleFieldSubModule:RegisterOnFinishBattleField(self, self.OnBattleFieldEnd)
  end
  self.OnWorldStateEnterEventID = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self.PauseMsgList = {}
  self.ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ConfirmAndPauseUI)
  if self.ObserverHandle then
    self.ObserverHandle:RegisterOnSystemFunctionActive(self, self.OnPauseUIActive)
    self.ObserverHandle:RegisterOnSystemFunctionDeActive(self, self.OnPauseUIDeactive)
  end
end

function s_CSM_CAP_ConfirmAndPause:OnUnInitialize()
  if self.OnWorldStateEnterEventID then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterEventID)
    self.OnWorldStateEnterEventID = nil
  end
  if self.BattleFieldSubModule then
    if self.OnStartBattleFieldDelegateID then
      self.BattleFieldSubModule:UnregisterOnStartBattleField(self.OnStartBattleFieldDelegateID)
      self.OnStartBattleFieldDelegateID = nil
    end
    if self.OnBattleFieldEndDelegateID then
      self.BattleFieldSubModule:UnregisterOnFinishBattleField(self.OnBattleFieldEndDelegateID)
      self.OnBattleFieldEndDelegateID = nil
    end
  end
  _SP.NetWork:UnRegisterNetHandler(self.OnPauseBattleHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
  self.PauseMsgList = nil
  self.FeatureInfoVisible = nil
  self.FeatureInfoHiddenReason = nil
  if self.ObserverHandle then
    self.ObserverHandle:UnRegisterAll()
    self.ObserverHandle = nil
  end
end

function s_CSM_CAP_ConfirmAndPause:OnEstablish()
  for _, v in pairs(self.PauseMsgList or {}) do
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PAUSE_BATTLE, v, false)
  end
end

function s_CSM_CAP_ConfirmAndPause:SetPauseParam(Param)
  if nil == Param then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:SetPauseParam Param is nil")
    return nil
  end
  local PauseTypeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CommonPause, Param.PauseType)
  if not PauseTypeRow then
    _SP.Logger.LogCfgError("C_CommonPause", Param.PauseType, nil, "s_CSM_CAP_ConfirmAndPause:SetPauseParam PauseType:%q invalid", Param.PauseType)
    return nil
  end
  local ExistIndex = self:_FindParamIndexByPauseType(Param.PauseType)
  local Handle
  if ExistIndex then
    local Old = self.ParamStack[ExistIndex]
    Handle = Old.Handle
    table.remove(self.ParamStack, ExistIndex)
    local NewParam = self:_BuildParam(Param, PauseTypeRow, Handle)
    self:_InsertParamByPriority(NewParam)
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:SetPauseParam PauseType:%q already in stack, refresh by Priority:%q, Handle:%q, StackDepth=%d", Param.PauseType, NewParam.Priority, Handle, #self.ParamStack)
  else
    self.ParamHandleSeed = self.ParamHandleSeed + 1
    Handle = self.ParamHandleSeed
    local NewParam = self:_BuildParam(Param, PauseTypeRow, Handle)
    self:_InsertParamByPriority(NewParam)
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:SetPauseParam push PauseType:%q Priority:%q Handle:%q success, StackDepth=%d", Param.PauseType, NewParam.Priority, Handle, #self.ParamStack)
  end
  self:_SyncCurrentParamToTop()
  self.OnPauseParamChangeDelegate:Broadcast(true)
  return Handle
end

function s_CSM_CAP_ConfirmAndPause:_FindParamIndexByPauseType(PauseType)
  for i = #self.ParamStack, 1, -1 do
    if self.ParamStack[i].PauseType == PauseType then
      return i
    end
  end
  return nil
end

function s_CSM_CAP_ConfirmAndPause:_InsertParamByPriority(NewParam)
  local NewPriority = NewParam.Priority or 0
  local InsertIndex = #self.ParamStack + 1
  for i = 1, #self.ParamStack do
    if NewPriority < (self.ParamStack[i].Priority or 0) then
      InsertIndex = i
      break
    end
  end
  table.insert(self.ParamStack, InsertIndex, NewParam)
end

function s_CSM_CAP_ConfirmAndPause:_BuildParam(Param, PauseTypeRow, Handle)
  local NewParam = {}
  NewParam.Handle = Handle
  NewParam.InputActionList = PauseTypeRow.InputActionList
  NewParam.Priority = PauseTypeRow.Priority or 0
  NewParam.PauseType = Param.PauseType
  NewParam.LuaObject = Param.LuaObject
  NewParam.BattlePauseParamFuncLuaObject = Param.BattlePauseParamFuncLuaObject or Param.LuaObject
  NewParam.PauseButtonCallback = Param.PauseButtonCallback
  local UserParamFunc = Param.BattlePauseParamFunc
  if UserParamFunc then
    local PauseTypeForLog = Param.PauseType
    
    function NewParam.BattlePauseParamFunc(LuaObj)
      local r1, r2, r3 = UserParamFunc(LuaObj)
      if nil == r3 then
        _SP.Logger.LogWarn("[CAP] BattlePauseParamFunc legacy 2-return contract detected (PauseType:%q). Upgrade to (BattleUID, BattleType, BattleFieldID); BattleUID defaults to 0 for now.", PauseTypeForLog)
        return 0, r1, r2
      end
      return r1, r2, r3
    end
  else
    NewParam.BattlePauseParamFunc = nil
  end
  return NewParam
end

function s_CSM_CAP_ConfirmAndPause:ClearPauseParam(Handle)
  if nil == Handle then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:ClearPauseParam Handle is nil, ignore")
    return
  end
  if 0 == #self.ParamStack then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:ClearPauseParam stack is empty, Handle:%q not found", Handle)
    return
  end
  local FoundIndex
  for i = #self.ParamStack, 1, -1 do
    if self.ParamStack[i].Handle == Handle then
      FoundIndex = i
      break
    end
  end
  if not FoundIndex then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:ClearPauseParam Handle:%q not found in stack", Handle)
    return
  end
  local Removed = self.ParamStack[FoundIndex]
  table.remove(self.ParamStack, FoundIndex)
  _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:ClearPauseParam remove Handle:%q PauseType:%q at index:%d, StackDepth=%d", Handle, Removed and Removed.PauseType or "nil", FoundIndex, #self.ParamStack)
  self:_SyncCurrentParamToTop()
  if 0 == #self.ParamStack then
    self.OnPauseParamChangeDelegate:Broadcast(false)
  else
    self.OnPauseParamChangeDelegate:Broadcast(true)
  end
end

function s_CSM_CAP_ConfirmAndPause:ClearAllPauseParam()
  _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:ClearAllPauseParam clear all, StackDepth=%d", #(self.ParamStack or {}))
  self.ParamStack = {}
  self:_SyncCurrentParamToTop()
  self.OnPauseParamChangeDelegate:Broadcast(false)
end

function s_CSM_CAP_ConfirmAndPause:_SyncCurrentParamToTop()
  local TopParam = self.ParamStack[#self.ParamStack]
  self.CurrentUIParam = TopParam or {}
  local TargetSet = {}
  if TopParam and TopParam.InputActionList then
    for _, v in pairs(TopParam.InputActionList) do
      TargetSet[v] = true
    end
  end
  for Action, _ in pairs(self.ActiveShortCutSet) do
    if not TargetSet[Action] then
      self:_RemoveShortCutOne(Action)
    end
  end
  for Action, _ in pairs(TargetSet) do
    if not self.ActiveShortCutSet[Action] then
      self:_AddShortCutOne(Action)
    end
  end
end

function s_CSM_CAP_ConfirmAndPause:_AddShortCutOne(Action)
  if self.ActiveShortCutSet[Action] then
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:_AddShortCutOne Action:%q already bound, skip", Action)
    return
  end
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if not InputSystem then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:_AddShortCutOne InputSystem not valid, Action:%q", Action)
    return
  end
  InputSystem:BindInputStateAndInputActionForOtherSystem(Action, true, self, self.OpenPauseUI)
  self.ActiveShortCutSet[Action] = true
  _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:_AddShortCutOne bind ShortCut Action:%q success", Action)
end

function s_CSM_CAP_ConfirmAndPause:_RemoveShortCutOne(Action)
  if not self.ActiveShortCutSet[Action] then
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:_RemoveShortCutOne Action:%q not bound, skip", Action)
    return
  end
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if not InputSystem then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:_RemoveShortCutOne InputSystem not valid, Action:%q", Action)
    self.ActiveShortCutSet[Action] = nil
    return
  end
  InputSystem:UnBindInputStateAndInputActionForOtherSystem(Action, true, self)
  self.ActiveShortCutSet[Action] = nil
  _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:_RemoveShortCutOne unbind ShortCut Action:%q success", Action)
end

function s_CSM_CAP_ConfirmAndPause:AddShortCut(InputActionList)
  for _, v in pairs(InputActionList or {}) do
    self:_AddShortCutOne(v)
  end
end

function s_CSM_CAP_ConfirmAndPause:RemoveShortCut(InputActionList)
  for _, v in pairs(InputActionList or {}) do
    self:_RemoveShortCutOne(v)
  end
end

function s_CSM_CAP_ConfirmAndPause:OpenPauseUI()
  if next(self.CurrentUIParam) == nil then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:OpenPauseUI UIParam is empty, Use SetPauseParam First")
    return
  end
  local GroupState = _SP.SystemFunctionController:GetGroupState("ConfirmAndPauseUI")
  local SwitchState = _SP.SystemFunctionController.Config.SwitchState
  if GroupState ~= SwitchState.None and GroupState ~= SwitchState.Past and GroupState ~= SwitchState.Active then
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:OpenPauseUI skipped, ConfirmAndPauseUI is switching, State:%q", GroupState)
    return
  end
  local CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if CharacterInfoFacade and CharacterInfoFacade:IsHeroDuringUltimateSkillPlayingSequence() then
    _SP.Logger.Log("s_CSM_CAP_ConfirmAndPause:OpenPauseUI skipped, hero is during ultimate skill sequence")
    return
  end
  _SP.Logger.Log("s_CSM_CAP_ConfirmAndPause:OpenPauseUI")
  local PauseUISwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("ConfirmAndPauseUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "PauseUI", {
    PauseParam = self.CurrentUIParam
  })
  if not PauseUISwitcherHandle then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:OpenPauseUI PauseUI open failed")
    return
  end
end

function s_CSM_CAP_ConfirmAndPause:OnPauseUIActive()
  _SP.Logger.Log("s_CSM_CAP_ConfirmAndPause:OnPauseUIActive")
  local bFirstActivating = _SP.SystemFunctionController:IsGroupFirstActivating("ConfirmAndPauseUI")
  if not bFirstActivating then
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:OnPauseUIActive not first activating, skip")
    return
  end
  if self.CurrentUIParam.BattlePauseParamFunc then
    local BattleUID, BattleType, BattleFieldID = self.CurrentUIParam.BattlePauseParamFunc(self.CurrentUIParam.BattlePauseParamFuncLuaObject)
    self:PauseBattleReq(BattleUID, BattleType, BattleFieldID, true)
  end
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if nil ~= SystemStateObserverModule then
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, true, "s_CSM_CAP_ConfirmAndPause")
  end
  self.OnPauseDelegate:Broadcast(true)
  local HorseRaceModule = self:GetOtherSubModule("HorseRaceGameplay")
  if HorseRaceModule and HorseRaceModule.OpenMenu then
    HorseRaceModule:OpenMenu()
  end
end

function s_CSM_CAP_ConfirmAndPause:OnPauseUIDeactive()
  _SP.Logger.Log("s_CSM_CAP_ConfirmAndPause:OnPauseUIDeactive")
  local bIsJumpingOut = _SP.SystemFunctionController:IsGroupJumpingOut("ConfirmAndPauseUI")
  if bIsJumpingOut then
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:OnPauseUIDeactive is jumping out, skip")
    return
  end
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if nil ~= SystemStateObserverModule then
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, false, "s_CSM_CAP_ConfirmAndPause")
  end
  if self.CurrentUIParam.BattlePauseParamFunc then
    local BattleUID, BattleType, BattleFieldID = self.CurrentUIParam.BattlePauseParamFunc(self.CurrentUIParam.BattlePauseParamFuncLuaObject)
    self:PauseBattleReq(BattleUID, BattleType, BattleFieldID, false)
  end
  self.OnPauseDelegate:Broadcast(false)
end

function s_CSM_CAP_ConfirmAndPause:PauseBattleReq(BattleUID, BattleType, BattleFieldID, bPause)
  _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:PauseBattleReq, BattleUID=%q, BattleType=%q, BattleFieldID=%q, bPause=%q", tostring(BattleUID), BattleType, BattleFieldID, bPause)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if not (BattleUID and not (BattleUID <= 0) and BattleType and not (BattleType <= 0) and BattleFieldID) or BattleFieldID <= 0 then
    _SP.Logger.LogFormat("s_CSM_CAP_ConfirmAndPause:PauseBattleReq, BattleUID:%q or BattleType:%q or BattleFieldID:%q is invalid", BattleUID, BattleType, BattleFieldID)
    return
  end
  local TimeStamp = 0
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:PauseBattleReq ServerTime invalid!")
  else
    TimeStamp = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  local body = {
    battle_uid = BattleUID or 0,
    battle_type = BattleType,
    battle_field_id = BattleFieldID,
    pause = bPause or false,
    time_stamp = math.floor(TimeStamp)
  }
  table.insert(self.PauseMsgList, body)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PAUSE_BATTLE, body, false)
end

function s_CSM_CAP_ConfirmAndPause:PauseBattleRsp(MsgInfo)
  table.remove(self.PauseMsgList, 1)
  if 0 == MsgInfo.result then
    if MsgInfo.pause then
      _SP.Logger.Log("s_CSM_CAP_ConfirmAndPause:PauseBattleRsp Pause")
    else
      _SP.Logger.Log("s_CSM_CAP_ConfirmAndPause:PauseBattleRsp Resume")
    end
  else
    _SP.Logger.LogWarn("s_CSM_CAP_ConfirmAndPause:PauseBattleRsp: reuslt = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
  end
end

function s_CSM_CAP_ConfirmAndPause:IsParamSet()
  return self.CurrentUIParam and next(self.CurrentUIParam) ~= nil
end

function s_CSM_CAP_ConfirmAndPause:GetPauseParamStackDepth()
  return #(self.ParamStack or {})
end

function s_CSM_CAP_ConfirmAndPause:SetFeatureInfoVisible(bVisible, Reason)
  self.FeatureInfoVisible = bVisible
  self.FeatureInfoHiddenReason = Reason
end

function s_CSM_CAP_ConfirmAndPause:GetFeatureInfoVisible()
  if self.FeatureInfoVisible == nil then
    return true, nil
  end
  return self.FeatureInfoVisible, self.FeatureInfoHiddenReason
end

function s_CSM_CAP_ConfirmAndPause:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Fight then
    self.bInFight = true
  else
    self.bInFight = false
  end
end

function s_CSM_CAP_ConfirmAndPause:OnStartBattleField()
  self.bInBattleField = true
  local MonsterInfoDataList = {}
  self.BattleMonsterSubModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if self.BattleMonsterSubModule then
    local AllBattleMonsterInstanceIDs = UE.USPBattleFieldSystem.GetCurrentBattleFieldAllMonsterInstID_CPP(_SP.GetWorld())
    for _, MonsterInstanceId in pairs(AllBattleMonsterInstanceIDs) do
      local MonsterInfo = self.BattleMonsterSubModule:GetMonsterInfoByInstanceID(MonsterInstanceId)
      if MonsterInfo then
        MonsterInfoDataList[#MonsterInfoDataList + 1] = MonsterInfo
      end
    end
  end
end

function s_CSM_CAP_ConfirmAndPause:OnBattleFieldEnd()
  self.bInBattleField = false
end

function s_CSM_CAP_ConfirmAndPause:IsInBattleField()
  return self.bInBattleField or self.bInFight
end

return s_CSM_CAP_ConfirmAndPause
