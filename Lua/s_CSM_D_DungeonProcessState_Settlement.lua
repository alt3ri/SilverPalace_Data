local s_CSM_D_DungeonProcessState_Settlement = _SP.MakeClass("Module/CommonSubModule/SubModule_Dungeon/ModuleSystem/ProcessSystem/s_CSM_D_DungeonProcessState_Base")

function s_CSM_D_DungeonProcessState_Settlement:OnConstruct(OwnerSystem)
  self.Super.Super:OnConstruct(OwnerSystem)
  self.State = self.OwnerSystem.SubModuleConfig.DungeonProcessState.Settlement
  self.Name = "DungeonProcessState_Settlement"
  self.CurUIParam = nil
  self.bNetWorkReady = false
  self.CurrentNetData = nil
  self.DungeonExitTimer = nil
  self.DungeonExitCountDownTime = -1
end

function s_CSM_D_DungeonProcessState_Settlement:OnEnter()
  _SP.Logger.Log("[DungeonProcessSettlement]:Enter")
  local SettlementOverride
  if self.OwnerSystem.DungeonProcessSettlementOverride[self.OwnerSystem.SubModuleConfig.DungeonProcessOverrideLayer.Specificity] then
    SettlementOverride = nil
  elseif self.OwnerSystem.DungeonProcessSettlementOverride[self.OwnerSystem.SubModuleConfig.DungeonProcessOverrideLayer.Runtime] then
    SettlementOverride = self.OwnerSystem.DungeonProcessSettlementOverride[self.OwnerSystem.SubModuleConfig.DungeonProcessOverrideLayer.Runtime]
  elseif self.OwnerSystem.DungeonProcessSettlementOverride[self.OwnerSystem.SubModuleConfig.DungeonProcessOverrideLayer.MainModule] then
    SettlementOverride = self.OwnerSystem.DungeonProcessSettlementOverride[self.OwnerSystem.SubModuleConfig.DungeonProcessOverrideLayer.MainModule]
  end
  if SettlementOverride then
    self.bNetWorkReady = true
    SettlementOverride.Func(SettlementOverride.LuaObj)
  else
    _SP.Logger.Log("[DungeonProcessSettlement]:no override settlement")
    self:FinishDungeon()
  end
end

function s_CSM_D_DungeonProcessState_Settlement:OnTick(DeltaTime)
  if self.bNetWorkReady and self.CurrentNetData then
    self:DealDungeonsFinish()
  end
  if self.DungeonExitTimer then
    self.DungeonExitTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_D_DungeonProcessState_Settlement:OnExit()
  _SP.Logger.Log("[DungeonProcessSettlement]:exit")
  self.CurUIParam = nil
  self.bNetWorkReady = false
  self.CurrentNetData = nil
  self.bCompleted = false
  if self.DungeonsFinishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
end

function s_CSM_D_DungeonProcessState_Settlement:HandleEvent(EventName)
  local NextState = self.OwnerSystem.SubModuleConfig.DungeonProcessState.None
  _SP.Logger.Log(string.format("[DungeonProcessSettlement]:Handle Event, EventName=%d, NextState=%d", EventName, NextState))
  return NextState
end

function s_CSM_D_DungeonProcessState_Settlement:OnDestroy()
  if self.DungeonsFinishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
  if self.DungeonExitTimer then
    self.DungeonExitTimer:UnBind()
    self.DungeonExitTimer = nil
  end
end

function s_CSM_D_DungeonProcessState_Settlement:OnEstablish()
  if not self.bNetWorkReady then
    _SP.Logger.Log("[DungeonProcessSettlement]:On Establish")
    self:FinishDungeon()
  end
end

function s_CSM_D_DungeonProcessState_Settlement:FinishDungeon()
  _SP.Logger.Log("[DungeonProcessSettlement]:Finish Dungeon = ", self.OwnerSystem.bVictory)
  self.bNetWorkReady = false
  if self.OwnerSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self.OwnerSystem.bVictory = true
  elseif self.OwnerSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    self.OwnerSystem.bVictory = false
  elseif self.OwnerSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
    self.OwnerSystem.bVictory = false
  elseif self.OwnerSystem.BattleResultType == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    self.OwnerSystem.bVictory = false
  end
  if not self.OwnerSystem.bVictory then
    local battleField = _SP.ModuleManager.CurrentModule:GetSubModule("BattleFieldModule")
    if battleField then
      battleField:EndCurrentBattle()
    end
  end
  if self.DungeonsFinishHandle == nil then
    self.DungeonsFinishHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DUNGEONS_FINISH.cmd, self, self.DungeonsFinishRsp)
  end
  self:DungeonsFinishReq()
end

function s_CSM_D_DungeonProcessState_Settlement:DungeonsFinishReq()
  local SettlementBody = {
    dungeons_id = self.OwnerSystem.DungeonInfo.DungeonID,
    victory = self.OwnerSystem.bVictory,
    leave = false
  }
  if _SP.NetWork:IsNetMode() then
    self.SettlementBody = SettlementBody
    _SP.Logger.Log(string.format("[DungeonProcessSettlement]:dungeon finish req,dungeon id:[%s]", tostring(self.OwnerSystem.DungeonInfo.DungeonID)))
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DUNGEONS_FINISH, self.SettlementBody, false)
  end
end

function s_CSM_D_DungeonProcessState_Settlement:DungeonsFinishRsp(msg)
  if self.DungeonsFinishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.DungeonsFinishHandle)
    self.DungeonsFinishHandle = nil
  end
  if nil == self.SettlementBody then
    _SP.Logger.Log("[DungeonProcessSettlement]:Dungeons FinishRsp SettlementBody is nil")
    self:DoDungeonExit()
    return
  end
  _SP.Logger.Log("[DungeonProcessSettlement]:Dungeons FinishRsp")
  self.bNetWorkReady = true
  self.CurrentNetData = msg
end

function s_CSM_D_DungeonProcessState_Settlement:DealDungeonsFinish()
  local msg = self.CurrentNetData
  self.CurrentNetData = nil
  if 0 == msg.result or msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_FAIL then
    self:SetDungeonSettlementUIParam(msg, false)
    self:ShowDungeonSettlementUI()
    _SP.Logger.Log(string.format("[DungeonProcessSettlement]:Dungeons FinishRsp, Result=%d", msg.result))
  elseif msg.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_DUNGEONS_COUNT_MAX then
    self:SetDungeonSettlementUIParam(msg, true)
    self:ShowDungeonSettlementUI()
    _SP.Logger.Log(string.format("[DungeonProcessSettlement]:Dungeons FinishRsp, Result=%d", msg.result))
  else
    _SP.Logger.Log("[DungeonProcessSettlement]:Dungeons FinishRsp: MsgInfo is nil")
    self:DoDungeonExit()
  end
end

function s_CSM_D_DungeonProcessState_Settlement:SetDungeonSettlementUIParam(msg, bLimitReached)
  self.CurUIParam = nil
  self.CurUIParam = {
    DungeonType = self.OwnerSystem:GetCurrentDungeonType(),
    Victory = self.SettlementBody.victory,
    RewardList = msg.reward_list,
    Result = msg.result,
    PrevWorldLevel = msg.team_lv_before,
    CurrentWorldLevel = msg.team_lv_after,
    CountDownTime = self.DungeonExitCountDownTime,
    Luaobject = self,
    DungeonID = self.OwnerSystem:GetCurrentDungeonID(),
    Callback = self.DoDungeonExit,
    ContinuousTimes = msg.continuous_times,
    RemainCount = msg.remain_count
  }
end

function s_CSM_D_DungeonProcessState_Settlement:ShowDungeonSettlementUI()
  _SP.Logger.Log("[DungeonProcessSettlement]:Show Dungeon SettlementUI")
  local UIParam = self.CurUIParam
  local SettlementOverride = self.OwnerSystem.DungeonProcessSettlementOverride[self.OwnerSystem.SubModuleConfig.DungeonProcessOverrideLayer.Specificity]
  if SettlementOverride then
    if SettlementOverride.UIParam then
      for k, v in pairs(SettlementOverride.UIParam) do
        UIParam[k] = v
      end
      self.DungeonExitCountDownTime = UIParam.CountDownTime or self.DungeonExitCountDownTime
    end
    SettlementOverride.Func(SettlementOverride.LuaObj, UIParam)
  else
    self:ProcessSettlementDefault(UIParam)
  end
  if self.DungeonExitCountDownTime > 0 then
    self:StartDungeonExitCountDown()
  end
end

function s_CSM_D_DungeonProcessState_Settlement:ProcessSettlementDefault(UIParam)
  local DungeonUIDispatcherModule = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
  if nil ~= DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.ShowDungeonSettlementUI, UIParam)
  end
end

function s_CSM_D_DungeonProcessState_Settlement:StartDungeonExitCountDown()
  self.DungeonExitTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.DungeonExitTimer:Bind(self, self.DoDungeonExit)
  self.DungeonExitTimer:Start(false, self.DungeonExitCountDownTime)
end

function s_CSM_D_DungeonProcessState_Settlement:DoDungeonExit()
  if self.DungeonExitTimer then
    self.DungeonExitTimer:UnBind()
    self.DungeonExitTimer = nil
  end
  self.OwnerSystem:DoDungeonExit()
end

return s_CSM_D_DungeonProcessState_Settlement
