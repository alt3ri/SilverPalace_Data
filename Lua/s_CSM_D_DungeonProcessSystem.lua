local s_CSM_D_DungeonProcessSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_D_DungeonProcessSystem:OnConstruct()
  _SP.Logger.Log("[DungeonProcess]:on construct")
  self.DungeonInfo = {
    BattleID = 0,
    DungeonID = 0,
    DungeonType = 0,
    MonsterLevel = 0,
    DungeonTime = 0,
    BattleFieldID = 0,
    BattleAreaID = 0,
    LimitTime = 0,
    BattleStartTime = 0,
    MonsterAttributeScaleID = nil,
    MonsterAttributeRateMap = nil,
    AffixID = nil,
    IsDirectEntryBattle = false,
    ContinuousTimes = 1
  }
  self.bInDungeonBattle = false
  self.DungeonBattleDeltaTime = 0
  self.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
  self.BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_INVALID
  self.bVictory = false
  self.KilledMonsterIDs = {}
  self.CurrentState = {}
  self.bDungeonPause = true
  self.DungeonProcessStatePool = {}
  self.DungeonProcessSettlementOverride = {}
  self.DungeonGameplayPrepare = {}
  self.DungeonGameplayExit = {}
  self.DungeonGameplayLeaveBattleReq = {}
  self.DungeonDeltaTime = 0
  self.Battle_UID = 0
  self.GlobalTimeModule = nil
  self.DungeonUIDispatcherModule = nil
  self.BattleFieldSubModule = nil
  self.FastTickHandle = nil
  self.WaitDungeonsEnterAlreadyMsgHandle = nil
  self.OnDungeonBattleStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonBattleEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
  self.DungeonsEnterAlreadyHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_ENTER_ALREADY.cmd, self, self.DungeonsEnterAlreadyRsp)
end

function s_CSM_D_DungeonProcessSystem:OnInitializeNetworkData(WaitingList)
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    _SP.Logger.Log("[DungeonProcess]:On Initialize NetworkData, is not DungeonType")
    return
  end
  self.WaitDungeonsEnterAlreadyMsgHandle = WaitingList:RegisterWaitingList("WaitDungeonsEnterAlreadyMsg")
  self:DungeonsEnterAlreadyReq()
end

function s_CSM_D_DungeonProcessSystem:OnInitialize(WaitingList)
  _SP.Logger.Log("[DungeonProcess]:On Initialize")
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    _SP.Logger.Log("[DungeonProcess]:On Initialize is not DungeonType")
    return
  end
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTickFast)
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  self.DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
  self.BattleFieldSubModule = self:GetOtherSubModule("BattleFieldModule")
  self:InitProcessStates()
end

function s_CSM_D_DungeonProcessSystem:OnUnInitialize()
  if self.FastTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  if nil ~= self.WaitDungeonsEnterAlreadyMsgHandle then
    self.WaitDungeonsEnterAlreadyMsgHandle:OnWaitingOver()
    self.WaitDungeonsEnterAlreadyMsgHandle = nil
  end
  if nil ~= self.NetReconnectingEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if nil ~= self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  if self.DungeonsEnterAlreadyHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsEnterAlreadyHandle)
    self.DungeonsEnterAlreadyHandle = nil
  end
  for k, v in pairs(self.DungeonProcessStatePool) do
    v:OnDestroy()
  end
  self.DungeonInfo = nil
  self.DungeonProcessStatePool = nil
  self.DungeonGameplayPrepare = nil
  self.DungeonGameplayExit = nil
  self.DungeonGameplayLeaveBattleReq = nil
  self.DungeonProcessSettlementOverride = {}
  self.bInDungeonBattle = false
  self.Battle_UID = 0
end

function s_CSM_D_DungeonProcessSystem:OnCoreTickFast(DeltaTime)
  if next(self.CurrentState) ~= nil and self.SubModuleConfig.DungeonProcessState.Fighting == self.CurrentState.State then
    if self.BattleFieldSubModule then
      DeltaTime = DeltaTime * self.BattleFieldSubModule:GetBattleTimeDilationValue()
    end
  elseif self.GlobalTimeModule then
    DeltaTime = DeltaTime * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  self:OnProcessTick(DeltaTime)
  self:OnDungeonAndBattleTick(DeltaTime)
end

function s_CSM_D_DungeonProcessSystem:OnDungeonAndBattleTick(DeltaTime)
  if self:IsPauseDungeon() then
    return
  end
  if next(self.CurrentState) == nil or self.SubModuleConfig.DungeonProcessState.None == self.CurrentState.State then
    return
  end
  self.DungeonDeltaTime = self.DungeonDeltaTime + DeltaTime
  if self.DungeonDeltaTime >= self.DungeonInfo.DungeonTime or self.DungeonBattleDeltaTime >= self.DungeonInfo.LimitTime then
    self:PauseResumeDungeon(true)
    self.DungeonDeltaTime = self.DungeonInfo.DungeonTime
    self.DungeonBattleDeltaTime = self.DungeonInfo.LimitTime
    self.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL
    self:SendEvent(self.SubModuleConfig.DungeonProcessEvents.Timeout)
  end
end

function s_CSM_D_DungeonProcessSystem:PauseResumeDungeon(bPause)
  self.bDungeonPause = bPause
end

function s_CSM_D_DungeonProcessSystem:IsPauseDungeon()
  return self.bDungeonPause
end

function s_CSM_D_DungeonProcessSystem:GetCurrentBattleTimeSpan()
  if self.CurrentState.State == self.SubModuleConfig.DungeonProcessState.Fighting and 0 ~= self.DungeonInfo.BattleID then
    return self.DungeonInfo.LimitTime - self.DungeonBattleDeltaTime
  end
  return 0
end

function s_CSM_D_DungeonProcessSystem:OnProcessTick(DeltaTime)
  if next(self.CurrentState) == nil then
    return
  end
  self.CurrentState:OnTick(DeltaTime)
  if not self.CurrentState:IsCompleted() then
    return
  end
  local NextState = self.CurrentState:HandleEvent(self.SubModuleConfig.DungeonProcessEvents.NextState)
  if NextState == self.SubModuleConfig.DungeonProcessState.None then
    return
  end
  _SP.Logger.Log(string.format("[DungeonProcess]:On Process Tick, CurrentState=%d, NextState=%d", self.CurrentState.State, NextState))
  self:ChangeProcessState(NextState)
end

function s_CSM_D_DungeonProcessSystem:InitProcessStates()
  _SP.Logger.Log("[DungeonProcess]:Init Process States")
  for _, v in pairs(self.SubModuleConfig.DungeonProcessDefine[self.BattleType]) do
    local StateInstance = self.DungeonProcessStatePool[v]
    if not StateInstance then
      local StateClass = require(self.SubModuleConfig.DungeonProcessStatePath["DungeonProcessState_" .. v])
      StateInstance = _SP.LuaClass_CustomConstruct(StateClass, "OnConstruct").New(self)
      self.DungeonProcessStatePool[StateInstance.State] = StateInstance
    end
  end
end

function s_CSM_D_DungeonProcessSystem:ChangeProcessState(NewState)
  _SP.Logger.Log("[DungeonProcess]:Change Process State to ", NewState)
  local StateInstance = self.DungeonProcessStatePool[NewState]
  if not StateInstance then
    _SP.Logger.Log("[DungeonProcess]:Change Process State is not State = ", NewState)
    return
  end
  if next(self.CurrentState) ~= nil then
    self.CurrentState:OnExit()
  end
  self.CurrentState = StateInstance
  self.CurrentState:OnEnter()
end

function s_CSM_D_DungeonProcessSystem:SendEvent(EventName)
  _SP.Logger.Log("[DungeonProcess]:Send Event to ", EventName)
  if next(self.CurrentState) == nil then
    return
  end
  local NextState = self.CurrentState:HandleEvent(EventName)
  if NextState == self.SubModuleConfig.DungeonProcessState.None then
    return
  end
  self:ChangeProcessState(NextState)
end

function s_CSM_D_DungeonProcessSystem:DungeonsEnterAlreadyReq()
  _SP.Logger.Log("[DungeonProcess]:DungeonsEnterAlreadyReq")
  if _SP.NetWork:IsNetMode() then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_ENTER_ALREADY, {}, false)
  end
end

function s_CSM_D_DungeonProcessSystem:DungeonsEnterAlreadyRsp(msg)
  _SP.Logger.Log(string.format("[DungeonProcess]:Dungeons Enter AlreadyRsp"))
  if msg and 0 == msg.result then
    local GameplaySystem
    if 1 == msg.cur_system and self.ParentSubModule:GetDungeonTypeByID(msg.dungeons_info.dungeons_id) == _SP.DataManager.DataEnumTypeConfig.DungeonType.CharacterTutorial then
      GameplaySystem = self:GetSubModuleOtherSystem("CharacterTrialGameplay")
      if not GameplaySystem or not GameplaySystem.DungeonsEnterAlready then
        _SP.Logger.LogWarn(string.format("[DungeonProcess]:Dungeons Enter AlreadyRsp, invalid GameplaySystem"))
        return
      end
    else
      local GameplaySystemName = self.SubModuleConfig.DungeonGameplaySystems[msg.cur_system]
      if not GameplaySystemName then
        _SP.Logger.LogWarn(string.format("[DungeonProcess]:Dungeons Enter AlreadyRsp, DungeonGameplaySystems Nil At :%d", msg.cur_system))
        return
      end
      GameplaySystem = self:GetSubModuleOtherSystem(GameplaySystemName)
      if not GameplaySystem then
        _SP.Logger.LogWarn(string.format("[DungeonProcess]:Dungeons Enter AlreadyRsp, GameplaySystem Nil At :%s", GameplaySystemName))
        return
      end
      if not GameplaySystem.DungeonsEnterAlready then
        _SP.Logger.LogWarn(string.format("[DungeonProcess]:Dungeons Enter AlreadyRsp, DungeonsEnterAlready Function Nil"))
        return
      end
    end
    GameplaySystem:DungeonsEnterAlready(msg)
  else
    _SP.Logger.Log("[DungeonProcess]:Dungeons Enter AlreadyRsp: Unknown")
    self:DoDungeonExit()
  end
  if self.WaitDungeonsEnterAlreadyMsgHandle ~= nil then
    self.WaitDungeonsEnterAlreadyMsgHandle:OnWaitingOver()
    self.WaitDungeonsEnterAlreadyMsgHandle = nil
  end
end

function s_CSM_D_DungeonProcessSystem:GetCurrentBattleID()
  return self.DungeonInfo.BattleID
end

function s_CSM_D_DungeonProcessSystem:GetCurrentDungeonType()
  return self.DungeonInfo.DungeonType
end

function s_CSM_D_DungeonProcessSystem:GetCurrentDungeonID()
  return self.DungeonInfo.DungeonID
end

function s_CSM_D_DungeonProcessSystem:IsDirectEntryBattle()
  return self.DungeonInfo.IsDirectEntryBattle
end

function s_CSM_D_DungeonProcessSystem:SetDungeonBattleType()
  if self.DungeonInfo.BattleType ~= nil then
    self.BattleType = self.DungeonInfo.BattleType
    _SP.Logger.Log(string.format("[DungeonProcess]:Set Dungeon Battle Type, custom battletype:[%d]", self.DungeonInfo.BattleType))
    return
  end
  local CurrentDungeonType = self:GetCurrentDungeonType()
  if CurrentDungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.Week or CurrentDungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.SBoss or CurrentDungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.ResourceRush or CurrentDungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.AbyssRush then
    self.BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WEEK_DUNGEON
  else
    self.BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_REPEAT_DUNGEON
  end
end

function s_CSM_D_DungeonProcessSystem:MidwayQuit()
  self.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL
  self:PauseResumeDungeon(true)
  self:SendEvent(self.SubModuleConfig.DungeonProcessEvents.Quit)
end

function s_CSM_D_DungeonProcessSystem:ReChallenge()
  _SP.Logger.Log("[DungeonProcess]:Re-Challenge")
  self.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_RECHALLENGE
  self:PauseResumeDungeon(true)
  self:SendEvent(self.SubModuleConfig.DungeonProcessEvents.Quit)
end

function s_CSM_D_DungeonProcessSystem:SetDungeonGameplayPrepare(inLuaObj, inFunc)
  if nil == inLuaObj or nil == inFunc then
    return
  end
  self.DungeonGameplayPrepare = {LuaObj = inLuaObj, Func = inFunc}
end

function s_CSM_D_DungeonProcessSystem:SetDungeonGameplayExit(inLuaObj, inFunc)
  if nil == inLuaObj or nil == inFunc then
    return
  end
  self.DungeonGameplayExit = {LuaObj = inLuaObj, Func = inFunc}
end

function s_CSM_D_DungeonProcessSystem:SetDungeonGameplayLeaveBattleReq(inLuaObj, inFunc)
  if nil == inLuaObj or nil == inFunc then
    self.DungeonGameplayLeaveBattleReq = {}
    return
  end
  self.DungeonGameplayLeaveBattleReq = {LuaObj = inLuaObj, Func = inFunc}
end

function s_CSM_D_DungeonProcessSystem:SetDungeonSettlementForSpecificity(LuaObj, Func, UIParam)
  _SP.Logger.Log("[DungeonProcess]:SetDungeon Settlement For Specificity")
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    return
  end
  local Type = self.SubModuleConfig.DungeonProcessOverrideLayer.Specificity
  self:SetDungeonSettlement(Type, LuaObj, Func, UIParam)
end

function s_CSM_D_DungeonProcessSystem:SetDungeonSettlementForMainModule(LuaObj, Func, UIParam)
  _SP.Logger.Log("[DungeonProcess]:Set Dungeon Settlement For MainModule")
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    return
  end
  local Type = self.SubModuleConfig.DungeonProcessOverrideLayer.MainModule
  self:SetDungeonSettlement(Type, LuaObj, Func, UIParam)
end

function s_CSM_D_DungeonProcessSystem:SetDungeonSettlement(inType, inLuaObj, inFunc, inUIParam)
  if nil == inType or nil == inLuaObj or nil == inFunc then
    return
  end
  self.DungeonProcessSettlementOverride[inType] = {
    LuaObj = inLuaObj,
    Func = inFunc,
    UIParam = inUIParam
  }
end

function s_CSM_D_DungeonProcessSystem:UpdateDungeonInfo(InDungeonInfo)
  if 0 == InDungeonInfo.BattleID or 0 == InDungeonInfo.DungeonID then
    _SP.Logger.Log("[DungeonProcess]:Update DungeonInfo, Invalid Dungeon Info")
    return
  end
  self.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
  self.DungeonInfo = InDungeonInfo
  self:SetDungeonBattleType()
end

function s_CSM_D_DungeonProcessSystem:StartRepeatableDungeon(LuaParam)
  _SP.Logger.Log("[DungeonProcess]:Start RepeatableDungeon")
  local ModuleType = _SP.ModuleManager.CurrentModuleType
  if ModuleType ~= _SP.CommonDefine.ModuleType.Dungeon then
    return
  end
  self:SetDungeonGameplayPrepare(LuaParam.LuaObj, LuaParam.PrepareFunc)
  self:SetDungeonSettlement(LuaParam.Type, LuaParam.LuaObj, LuaParam.SettlementFunc)
  self:SetDungeonGameplayExit(LuaParam.LuaObj, LuaParam.ExitFunc)
  self:SetDungeonGameplayLeaveBattleReq(LuaParam.LuaObj, LuaParam.LeaveBattleReqFunc)
  self:ResetDungeonProcess()
  self:StartDungeonProcess()
end

function s_CSM_D_DungeonProcessSystem:ResetDungeonProcess()
  self.BattleResultType = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
  self.DungeonBattleDeltaTime = 0
  self.DungeonDeltaTime = 0
  self.bVictory = false
  for k, v in pairs(self.DungeonProcessStatePool) do
    v:OnExit()
  end
end

function s_CSM_D_DungeonProcessSystem:StartDungeonProcess()
  if 0 == self.DungeonInfo.BattleID or 0 == self.DungeonInfo.DungeonID then
    _SP.Logger.Log("[DungeonProcess]:Start Dungeon Process, Invalid BattleID or DungeonID")
    self:DoDungeonExit()
    return
  end
  self:ChangeProcessState(self.SubModuleConfig.DungeonProcessState.Prepare)
end

function s_CSM_D_DungeonProcessSystem:DungeonGameplayPrepareReady()
  self:PauseResumeDungeon(false)
end

function s_CSM_D_DungeonProcessSystem:StartDungeonBattle()
  _SP.Logger.Log("[DungeonProcess]:Star tDungeon Battle")
  if self.CurrentState.State ~= self.SubModuleConfig.DungeonProcessState.Prepare then
    _SP.Logger.Log("[DungeonProcess]:Start Dungeon Battle CurrentState is not Prepare")
    return
  end
  self:SendEvent(self.SubModuleConfig.DungeonProcessEvents.NextState)
end

function s_CSM_D_DungeonProcessSystem:GetDungeonTotalTimerData()
  return self.DungeonInfo.DungeonTime, self.DungeonDeltaTime
end

function s_CSM_D_DungeonProcessSystem:GetDungeonCurrentBattleTimerData()
  if self.CurrentState.State == self.SubModuleConfig.DungeonProcessState.Fighting then
    return self.DungeonInfo.LimitTime, self.DungeonBattleDeltaTime
  end
  return nil
end

function s_CSM_D_DungeonProcessSystem:SetKilledMonsterIDs(InKilledMonsterIDs)
  self.KilledMonsterIDs = InKilledMonsterIDs or {}
end

function s_CSM_D_DungeonProcessSystem:DoDungeonExit(InLeaveBattleRspMsg)
  _SP.Logger.Log("[DungeonProcess]:Do Dungeon Exit")
  if next(self.DungeonGameplayExit) then
    self.DungeonGameplayExit.Func(self.DungeonGameplayExit.LuaObj, InLeaveBattleRspMsg)
  end
end

function s_CSM_D_DungeonProcessSystem:SendLeaveBattleReqByGameplay(Body)
  local Override = self.DungeonGameplayLeaveBattleReq
  if nil == Override or nil == Override.Func then
    return false
  end
  return Override.Func(Override.LuaObj, Body) == true
end

function s_CSM_D_DungeonProcessSystem:IsInDungeonBattle()
  return self.bInDungeonBattle
end

function s_CSM_D_DungeonProcessSystem:OnEstablish()
  _SP.Logger.Log("[DungeonProcess]:On Establish")
  self.CurrentState:OnEstablish()
end

function s_CSM_D_DungeonProcessSystem:RegisterDungeonBattleStart(luaobject, callback, ...)
  return self.OnDungeonBattleStart:Register(luaobject, callback, ...)
end

function s_CSM_D_DungeonProcessSystem:RegisterDungeonBattleEnd(luaobject, callback, ...)
  return self.OnDungeonBattleEnd:Register(luaobject, callback, ...)
end

function s_CSM_D_DungeonProcessSystem:UnRegisterDungeonBattleStart(BindID)
  self.OnDungeonBattleStart:UnRegister(BindID)
end

function s_CSM_D_DungeonProcessSystem:UnRegisterDungeonBattleEnd(BindID)
  self.OnDungeonBattleEnd:UnRegister(BindID)
end

function s_CSM_D_DungeonProcessSystem:PauseResumeDungeonDebug(IsPause)
  if self.ParentSubModule.bEnableDebug == true then
    self:DoGamePauseDebug(IsPause)
  end
end

function s_CSM_D_DungeonProcessSystem:DoGamePauseDebug(IsPause)
  local TimeDilation = self:GetOtherSubModule("TimeDilation")
  if nil == TimeDilation then
    return
  end
  if IsPause then
    TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.UISystem)
  else
    TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.UISystem)
  end
end

return s_CSM_D_DungeonProcessSystem
