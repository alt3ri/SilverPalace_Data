local s_BWT_AshleyBossWarSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BWT_AshleyBossWarSystem:OnConstruct()
  if _SP.SceneManager ~= nil then
    self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  else
    _SP.Logger.LogWarn(string.format("s_BWT_AshleyBossWarSystem:OnConstruct, can't register OnMainLevelSwitchStateChange because can't find _SP.SceneManager"))
  end
  self.SceneID = 1
  self.DebugInfiniteSkillID = -1
  self.DebugInfiniteSkillDelay = 0
  self.DebugInfiniteSkillInterval = 0
end

function s_BWT_AshleyBossWarSystem:OnInitialize()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_BWT_AshleyBossWarSystem:OnUnInitialize()
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
  self.SwitchLevelEventHandle = nil
  self.DebugInfiniteSkillID = -1
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
end

function s_BWT_AshleyBossWarSystem:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  _SP.Logger.Log(string.format("s_BWT_AshleyBossWarSystem:OnMainLevelSwitchStateChange, %s, %s", tostring(SwitchToTargetModuleType), tostring(ArriveState)))
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.AfterHideLoading then
    self:ResetSceneConfig()
    _SP.Logger.Log(string.format("s_BWT_AshleyBossWarSystem:OnMainLevelSwitchStateChange, ArriveState=AfterHideLoading"))
  end
end

function s_BWT_AshleyBossWarSystem:ResetSceneConfig()
  local BossWarTestTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BossWarDebugTable)
  if nil ~= BossWarTestTable then
    local SceneInfo = BossWarTestTable[self.SceneID]
    local Params = SceneInfo.Params
    if 4 == #Params then
      local bf_module = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
      if nil ~= bf_module and nil ~= SceneInfo then
        local SceneCenter = UE.FVector(tonumber(Params[1]), tonumber(Params[2]), tonumber(Params[3]))
        local GoAroundCircleRadius = tonumber(Params[4])
        local tmp_bfs = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
        if nil ~= tmp_bfs then
          tmp_bfs:DebugResetSceneConfig(SceneCenter, GoAroundCircleRadius)
          tmp_bfs:DebugGM_AshleyBossEnableAI(false)
        end
      end
    end
  end
end

function s_BWT_AshleyBossWarSystem:ReleaseBossSkill(SkillID)
  local tmp_bfs = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil ~= tmp_bfs then
    tmp_bfs:DebugReleaseBossSkill(SkillID)
  end
end

function s_BWT_AshleyBossWarSystem:ReleaseBossSkillInfinite(SkillID)
  self:ReleaseBossSkill(SkillID)
  if self.DebugInfiniteSkillInterval > 0 then
    self.DebugInfiniteSkillDelay = self.DebugInfiniteSkillInterval
    self.DebugInfiniteSkillID = SkillID
  end
end

function s_BWT_AshleyBossWarSystem:SetReleaseBossSkillInfiniteInterval(IntervalTime)
  self.DebugInfiniteSkillInterval = IntervalTime
end

function s_BWT_AshleyBossWarSystem:OnCoreTick(DeltaTime)
  if self.DebugInfiniteSkillID > 0 and self.DebugInfiniteSkillDelay <= 0 then
    self:ReleaseBossSkill(self.DebugInfiniteSkillID)
    self.DebugInfiniteSkillDelay = self.DebugInfiniteSkillInterval
  end
  if self.DebugInfiniteSkillDelay > 0 then
    self.DebugInfiniteSkillDelay = self.DebugInfiniteSkillDelay - DeltaTime
  end
end

function s_BWT_AshleyBossWarSystem:BossMovetoLocation()
end

function s_BWT_AshleyBossWarSystem:StartBossAI(bEnable)
  local tmp_bfs = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil ~= tmp_bfs then
    tmp_bfs:DebugGM_AshleyBossEnableAI(bEnable)
  end
end

function s_BWT_AshleyBossWarSystem:SwitchToHuman()
  local tmp_bfs = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil ~= tmp_bfs then
    tmp_bfs:SwitchToHuman()
  end
end

function s_BWT_AshleyBossWarSystem:SwitchToCarriageResident()
  local tmp_bfs = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil ~= tmp_bfs then
    tmp_bfs:SwitchToCarriageResident()
  end
end

function s_BWT_AshleyBossWarSystem:SwitchToCarriageGoAround()
  local tmp_bfs = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil ~= tmp_bfs then
    tmp_bfs:SwitchToCarriageGoAround()
  end
end

return s_BWT_AshleyBossWarSystem
