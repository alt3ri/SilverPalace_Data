local s_BA_GameFlowSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BA_GameFlowSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_BA_GameFlowSystem:OnConstruct"))
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self.CommonBattleAreaSystem = self.ParentSubModule.MainModule.SubModules.BattleAreaSubModule.SubSystems.BattleArea
  self.TargetBattleAreaID = 0
  self.BattleStartWaitTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.BattleStartWaitTimer:Bind(self, self.OnBattleAreaWaitOver)
end

function s_BA_GameFlowSystem:OnActive()
  self.CommonBattleAreaSystem:PreloadBattleAreaForDebug(self.TargetBattleAreaID)
end

function s_BA_GameFlowSystem:OnUnInitialize()
  _SP.Logger.Log(string.format("s_BA_GameFlowSystem:OnUnInitialize"))
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
  self.SwitchLevelEventHandle = nil
  self.BattleStartWaitTimer:UnBind()
  self.BattleStartWaitTimer = nil
  self.CommonBattleAreaSystem = nil
end

function s_BA_GameFlowSystem:OnCoreTick(DeltaTime)
  self.BattleStartWaitTimer:TickEvent(DeltaTime)
end

function s_BA_GameFlowSystem:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.AfterTravelMainLevel then
    local BattleAreaDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleAreaDebugTable)
    if nil ~= BattleAreaDebugTable and nil ~= BattleAreaDebugTable[1] then
      self.TargetBattleAreaID = BattleAreaDebugTable[1].BattleAreaID
      self.WaitStartTime = BattleAreaDebugTable[1].WaitStartTime
      self.SpawnLocation = BattleAreaDebugTable[1].SpawnLocation + _SP.BaseType.FVector.One()
      self.DefaultTransform = _SP.TypeConversion.NewTransform(self.SpawnLocation, _SP.BaseType.FRotator:new(0, 0, 0))
    end
    local RoleManager = self.ParentSubModule.MainModule.SubModules.RoleManager
    if RoleManager and self.DefaultTransform then
      RoleManager:SetCharacterTransform(self.DefaultTransform)
    end
    local WorldRegion = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if nil ~= WorldRegion then
      WorldRegion.SubSystems.InitialCoordinator.bActive = false
    end
  elseif ArriveState == SwitchState.SwitchMainLevelOver then
    self.BattleStartWaitTimer:Start(false, self.WaitStartTime)
    _SP.Logger.Log(string.format("s_BA_GameFlowSystem:OnMainLevelSwitchStateChange, BattleStartWaitTimer:Start"))
  end
end

function s_BA_GameFlowSystem:OnBattleAreaWaitOver()
  _SP.Logger.Log(string.format("s_BA_GameFlowSystem:OnBattleAreaWaitOver"))
  local BattleAssetLoadHandle
  local battleFieldID = self.CommonBattleAreaSystem:GetBattleFieldID(self.TargetBattleAreaID)
  if nil ~= battleFieldID and battleFieldID > 0 then
    local BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      local BattleFieldSystem = BattleFieldModule.SubSystems.BattleFieldSystem
      if nil ~= BattleFieldSystem then
        BattleAssetLoadHandle = BattleFieldSystem:LoadBattleFieldAssets(battleFieldID, true, nil, nil)
      end
    end
  end
  local NPCEnterBattleSubModule = self.ParentSubModule:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattleSubModule then
    local BattleOverrideParam = {
      BattleAreaID = self.TargetBattleAreaID,
      BattleAssetLoadHandle = BattleAssetLoadHandle
    }
    NPCEnterBattleSubModule:StartBattle(BattleOverrideParam)
  end
end

return s_BA_GameFlowSystem
