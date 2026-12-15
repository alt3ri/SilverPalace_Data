local smc_common_battlefield = require("Module/CommonSubModule/SubModule_BattleField/SMC_Common_BattleField")
local entity_AshleyFinalBattleStateListener = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleStateListener")
entity_AshleyFinalBattleStateListener.SceneLogicHandleMap = {}
local BattleSceneKey_FloatFloor = 1
local BattleSceneKey_Earthquake = 4

function entity_AshleyFinalBattleStateListener:OnTick(DeltaTime)
  if self.EarthquakeTimer ~= nil and self.EarthquakeTimer:IsStart() then
    if nil == self.GlobalTimeSystemCPP then
      self.GlobalTimeSystemCPP = _SP.GetSPGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
    end
    if nil ~= self.GlobalTimeSystemCPP then
      DeltaTime = DeltaTime * self.GlobalTimeSystemCPP:QueryCurrentGlobalTimeDilationValue()
    end
    self.EarthquakeTimer:TickEvent(DeltaTime)
  end
end

function entity_AshleyFinalBattleStateListener:StartBattleField()
  if self.BattleFieldSystem ~= nil and nil ~= self.BattleFieldSystem.UEBattleFieldSystem then
    self.currentbattlefield = self.BattleFieldSystem.UEBattleFieldSystem:GetCurrentBattleField()
  end
  if nil ~= self.BattleField and nil ~= self.BattleField.OnBossWarStateChange then
    self.BattleField.OnBossWarStateChange:Bind(self, self.OnBossWarStateChange)
  end
  self.AshleyBattleSceneStateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleSceneStateChange, self, self.OnAshleyBattleSceneStateEvent)
  self.EarthquakeTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.EarthquakeTimer:Bind(self, self.OnEarthquakeTimerCallback)
  local tmp_handle_floatfloor = self.Processor:CreateSceneLogicBP(BattleSceneKey_FloatFloor)
  if nil ~= tmp_handle_floatfloor then
    self.SceneLogicHandleMap[BattleSceneKey_FloatFloor] = tmp_handle_floatfloor
  end
  local tmp_handle_earthquake = self.Processor:CreateSceneLogicBP(BattleSceneKey_Earthquake)
  if nil ~= tmp_handle_earthquake then
    self.SceneLogicHandleMap[BattleSceneKey_Earthquake] = tmp_handle_earthquake
    if self.currentbattlefield then
      self.EarthquakeTimer:Start(true, self.currentbattlefield:GetEarthquakeTimeInterval())
    end
  end
end

function entity_AshleyFinalBattleStateListener:OnBattleFieldEnd()
  _SP.CppEventCenter:UnRegisterCppEvent(self.AshleyBattleSceneStateEventID)
  self.AshleyBattleSceneStateEventID = nil
  self.EarthquakeTimer:UnBind()
  self.EarthquakeTimer = nil
  self.GlobalTimeSystemCPP = nil
  if nil ~= self.Processor then
    if nil ~= self.SceneLogicHandleMap[BattleSceneKey_FloatFloor] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BattleSceneKey_FloatFloor])
      self.SceneLogicHandleMap[BattleSceneKey_FloatFloor] = nil
    end
    if nil ~= self.SceneLogicHandleMap[BattleSceneKey_Earthquake] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BattleSceneKey_Earthquake])
      self.SceneLogicHandleMap[BattleSceneKey_Earthquake] = nil
    end
  end
  self.Processor:DeactiveWarStateCamera()
  self.Processor = nil
  self.currentbattlefield = nil
end

function entity_AshleyFinalBattleStateListener:OnBossWarStateChange(NewState)
  if NewState == _SP.DataManager.DataEnumTypeConfig.AshleyBossWarStateEnum.StartWar then
    if self.SceneLogicHandleMap[BattleSceneKey_Earthquake] ~= nil and self.currentbattlefield then
      self.EarthquakeTimer:Start(true, self.currentbattlefield:GetEarthquakeTimeInterval())
    end
  elseif NewState == _SP.DataManager.DataEnumTypeConfig.AshleyBossWarStateEnum.EndWar and self.SceneLogicHandleMap[BattleSceneKey_Earthquake] ~= nil and nil ~= self.EarthquakeTimer then
    self.EarthquakeTimer:Reset()
  end
end

function entity_AshleyFinalBattleStateListener:OnAshleyBattleSceneStateEvent(InSceneEvent)
end

function entity_AshleyFinalBattleStateListener:OnEarthquakeTimerCallback()
  if self.SceneLogicHandleMap[BattleSceneKey_Earthquake] ~= nil then
    self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BattleSceneKey_Earthquake], smc_common_battlefield.BattleSceneStateChangeEnum.Earthquake)
    if self.currentbattlefield then
      self.currentbattlefield:CallSpawnEarthquakeGameEffect()
    end
  end
end

return entity_AshleyFinalBattleStateListener
