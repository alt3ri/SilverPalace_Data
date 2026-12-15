local smc_common_battlefield = require("Module/CommonSubModule/SubModule_BattleField/SMC_Common_BattleField")
local entity_AshleyBattleStateListener = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleStateListener")
local BattleSceneKey_MoltenSteel = 2
local BAttleSceneKey_FirePlace = 3
local BAttleSceneKey_1FEarthquake = 5
local BAttleSceneKey_HandCoffin = 6

function entity_AshleyBattleStateListener:OnTick(DeltaTime)
  if self.GlobalTimeSystemCPP ~= nil then
    DeltaTime = DeltaTime * self.GlobalTimeSystemCPP:QueryCurrentGlobalTimeDilationValue()
  end
  if nil ~= self.EarthquakeTimer then
    self.EarthquakeTimer:TickEvent(DeltaTime)
    if self.EarthquakeTimer:IsStart() == false then
      local TimeInterval = self:GetEarthquakeInterval()
      self.EarthquakeTimer:Start(false, TimeInterval)
    end
  end
  if nil ~= self.EarthquakeDelayTimer then
    self.EarthquakeDelayTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.BattleField and nil ~= self.BattleField.battlefield_ashley then
    local NowIsHumanForm = self.BattleField.battlefield_ashley:IsHumanForm()
    if self.IsHumanForm ~= NowIsHumanForm then
      self.IsHumanForm = NowIsHumanForm
    end
  end
end

function entity_AshleyBattleStateListener:StartBattleField()
  if self.GlobalTimeSystemCPP == nil then
    self.GlobalTimeSystemCPP = _SP.GetSPGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  end
  self.SceneLogicHandleMap = {}
  self.BattleField.OnBossWarStateChange:Bind(self, self.OnBossWarStateChange)
  self.AshleyBattleSceneStateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleSceneStateChange, self, self.OnAshleyBattleSceneStateEvent)
  self.EarthquakeTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.EarthquakeTimer:Bind(self, self.OnEarthquakeTimerCallback)
  self.EarthquakeDelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.EarthquakeDelayTimer:Bind(self, self.OnEarthquakeDelayTimerCallback)
  local tmp_handle_moltensteel = self.Processor:CreateSceneLogicBP(BattleSceneKey_MoltenSteel)
  if nil ~= tmp_handle_moltensteel then
    self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel] = tmp_handle_moltensteel
  end
  local tmp_handle_fireplace = self.Processor:CreateSceneLogicBP(BAttleSceneKey_FirePlace)
  if nil ~= tmp_handle_fireplace then
    self.SceneLogicHandleMap[BAttleSceneKey_FirePlace] = tmp_handle_fireplace
  end
  local tmp_handle_earthquake = self.Processor:CreateSceneLogicBP(BAttleSceneKey_1FEarthquake)
  if nil ~= tmp_handle_earthquake then
    self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake] = tmp_handle_earthquake
  end
  local tmp_handle_handcoffin = self.Processor:CreateSceneLogicBP(BAttleSceneKey_HandCoffin)
  if nil ~= tmp_handle_handcoffin then
    self.SceneLogicHandleMap[BAttleSceneKey_HandCoffin] = tmp_handle_handcoffin
  end
end

function entity_AshleyBattleStateListener:OnBattleFieldEnd()
  self.GlobalTimeSystemCPP = nil
  if nil ~= self.AshleyBattleSceneStateEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.AshleyBattleSceneStateEventID)
    self.AshleyBattleSceneStateEventID = nil
  end
  if nil ~= self.Processor then
    if nil ~= self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel] then
      self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel], smc_common_battlefield.BattleSceneStateChangeEnum.MoltenSteelFall)
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel])
      self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel] = nil
    end
    if nil ~= self.SceneLogicHandleMap[BAttleSceneKey_FirePlace] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BAttleSceneKey_FirePlace])
      self.SceneLogicHandleMap[BAttleSceneKey_FirePlace] = nil
    end
    if nil ~= self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake])
      self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake] = nil
    end
    if nil ~= self.SceneLogicHandleMap[BAttleSceneKey_HandCoffin] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BAttleSceneKey_HandCoffin])
      self.SceneLogicHandleMap[BAttleSceneKey_HandCoffin] = nil
    end
    self.Processor:DeactiveWarStateCamera()
    self.Processor = nil
  end
  if nil ~= self.EarthquakeTimer then
    self.EarthquakeTimer:UnBind()
    self.EarthquakeTimer = nil
  end
  if nil ~= self.EarthquakeDelayTimer then
    self.EarthquakeDelayTimer:UnBind()
    self.EarthquakeDelayTimer = nil
  end
end

function entity_AshleyBattleStateListener:OnBossWarStateChange(NewState)
  if NewState == _SP.DataManager.DataEnumTypeConfig.AshleyBossWarStateEnum.StartWar then
    if self.BattleField ~= nil and nil ~= self.BattleField.battlefield_ashley then
      self.EarthquakeMinTime = self.BattleField.battlefield_ashley:GetEarthquakeMinTime()
      self.EarthquakeMaxTime = self.BattleField.battlefield_ashley:GetEarthquakeMaxTime()
      local DelayTime = self.BattleField.battlefield_ashley:GetEarthquakeDelayTime()
      if DelayTime <= 0 then
        self:OnEarthquakeDelayTimerCallback()
      else
        self.EarthquakeDelayTimer:Start(false, DelayTime)
      end
    end
  elseif NewState == _SP.DataManager.DataEnumTypeConfig.AshleyBossWarStateEnum.EndWar and nil ~= self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake] and nil ~= self.EarthquakeTimer then
    self.EarthquakeTimer:Reset()
  end
end

function entity_AshleyBattleStateListener:OnAshleyBattleSceneStateEvent(InSceneEvent)
  if self.Processor == nil then
    return
  end
  if InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.FireplaceOpen then
    if nil ~= self.SceneLogicHandleMap[BAttleSceneKey_FirePlace] then
      self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BAttleSceneKey_FirePlace], InSceneEvent)
    end
  elseif InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.MoltenSteelRise or InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.MoltenSteelFall then
    if nil ~= self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel] then
      self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BattleSceneKey_MoltenSteel], InSceneEvent)
    end
  elseif InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.HandCoffin then
    if nil ~= self.SceneLogicHandleMap[BAttleSceneKey_HandCoffin] then
      if nil ~= self.BattleField and nil ~= self.BattleField.battlefield_ashley then
        self.BattleField.battlefield_ashley:CallSpawnHandCoffin()
      end
      self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BAttleSceneKey_HandCoffin], InSceneEvent)
    end
  elseif InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.Earthquake and nil ~= self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake] then
    if nil ~= self.BattleField and nil ~= self.BattleField.battlefield_ashley then
      self.BattleField.battlefield_ashley:CallSpawnEarthquakeGameEffect()
    end
    self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BAttleSceneKey_1FEarthquake], InSceneEvent)
  end
end

function entity_AshleyBattleStateListener:GetEarthquakeInterval()
  local MinTime = 0
  local MaxTime = 0
  if self.EarthquakeMinTime ~= nil then
    MinTime = self.EarthquakeMinTime * 1000
  end
  if nil ~= self.EarthquakeMaxTime then
    MaxTime = self.EarthquakeMaxTime * 1000
  end
  local TimeInterval = math.random(MinTime, MaxTime)
  return TimeInterval / 1000
end

function entity_AshleyBattleStateListener:OnEarthquakeDelayTimerCallback()
  local TimeInterval = self:GetEarthquakeInterval()
  self.EarthquakeTimer:Start(false, TimeInterval)
  self.EarthquakeDelayTimer:UnBind()
  self.EarthquakeDelayTimer = nil
end

function entity_AshleyBattleStateListener:OnEarthquakeTimerCallback()
  self:OnAshleyBattleSceneStateEvent(smc_common_battlefield.BattleSceneStateChangeEnum.Earthquake)
end

return entity_AshleyBattleStateListener
