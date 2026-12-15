local SM_Common_FightTestSpawnMonster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FightTestSpawnMonster.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FightTestSpawnMonster/SMC_Common_FightTestSpawnMonster"):New()

function SM_Common_FightTestSpawnMonster:OnConstruct(MainModuleConfig)
  self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function SM_Common_FightTestSpawnMonster:OnInitialize(MainModuleConfig)
  local WorldState = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldStateManager.StaticClass())
  if nil ~= WorldState then
    WorldState:EnterState(UE.EWorldState.EWS_Fight)
  end
end

function SM_Common_FightTestSpawnMonster:OnUnInitialize()
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
end

function SM_Common_FightTestSpawnMonster:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  local SwitchState = UE.ESPGameMainLevelSwitchState
  _SP.Logger.Log(string.format("SubModule_FightTestSpawnMonster:OnMainLevelSwitchStateChange %s , %s", tostring(SwitchToTargetModuleType), tostring(ArriveState)))
  if ArriveState == SwitchState.AfterTravelMainLevel and self.SubModuleConfig.SpawnLocation[SwitchToTargetModuleType] then
    _SP.Logger.Log(string.format("SubModule_FightTestSpawnMonster:11 %s , %s", tostring(SwitchToTargetModuleType), tostring(ArriveState)))
    local CubeClass = UE.LoadClass(self.SubModuleConfig.SpawnPointClass)
    local World = _SP.GetWorld()
    local Transform = _SP.TypeConversion.NewTransform(self.SubModuleConfig.SpawnLocation[SwitchToTargetModuleType], _SP.BaseType.FRotator:new(0, 0, 0))
    _SP.Logger.Log("SubModule_FightTestSpawnMonster:OnMainLevelSwitchStateChange Spawn SpawnPoint_WP_FightTest")
    World:SpawnActor(CubeClass, Transform, UE.ESpawnActorCollisionHandlingMethod.AlwaysSpawn, self, self)
  end
end

return SM_Common_FightTestSpawnMonster
