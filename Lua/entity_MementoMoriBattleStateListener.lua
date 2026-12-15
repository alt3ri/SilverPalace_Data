local smc_common_battlefield = require("Module/CommonSubModule/SubModule_BattleField/SMC_Common_BattleField")
local entity_MementoMoriBattleStateListener = _SP.MakeClass("Module/CommonSubModule/SubModule_BattleField/EntityClass/entity_BattleStateListener")
entity_MementoMoriBattleStateListener.SceneLogicHandleMap = {}
local BattleSceneKey_SilverLiquid = 7
local BattleSceneKey_NPCBlowAway = 8

function entity_MementoMoriBattleStateListener:OnTick(DeltaTime)
end

function entity_MementoMoriBattleStateListener:StartBattleField()
  self.MementoMoriSceneStateEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleSceneStateChange, self, self.OnBattleSceneStateEvent)
  self.MementoMoriSkillIDEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnBattleBossSkillReleased, self, self.OnBattleBossSkillReleasedEvent)
  local tmp_handle_silverliquid = self.Processor:CreateSceneLogicBP(BattleSceneKey_SilverLiquid)
  if nil ~= tmp_handle_silverliquid then
    self.SceneLogicHandleMap[BattleSceneKey_SilverLiquid] = tmp_handle_silverliquid
  end
  local tmp_handle_NPCBlowAway = self.Processor:CreateSceneLogicBP(BattleSceneKey_NPCBlowAway)
  if nil ~= tmp_handle_NPCBlowAway then
    self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway] = tmp_handle_NPCBlowAway
  end
end

function entity_MementoMoriBattleStateListener:OnBattleFieldEnd()
  if self.MementoMoriSceneStateEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.MementoMoriSceneStateEventID)
  end
  self.MementoMoriSceneStateEventID = nil
  if nil ~= self.MementoMoriSkillIDEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.MementoMoriSkillIDEventID)
  end
  self.MementoMoriSkillIDEventID = nil
  if nil ~= self.Processor then
    if nil ~= self.SceneLogicHandleMap[BattleSceneKey_SilverLiquid] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BattleSceneKey_SilverLiquid])
      self.SceneLogicHandleMap[BattleSceneKey_SilverLiquid] = nil
    end
    if nil ~= self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway] then
      self.Processor:DestroySceneLogicBP(self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway])
      self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway] = nil
    end
  end
  self.Processor:DeactiveWarStateCamera()
  self.Processor = nil
end

function entity_MementoMoriBattleStateListener:OnBattleSceneStateEvent(InSceneEvent)
  if InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.SilverLiquid and self.SceneLogicHandleMap[BattleSceneKey_SilverLiquid] ~= nil then
    self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BattleSceneKey_SilverLiquid], InSceneEvent)
  end
  if (InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.NPCBlowAway1 or InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.NPCBlowAway2 or InSceneEvent == smc_common_battlefield.BattleSceneStateChangeEnum.NPCBlowAway3) and self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway] ~= nil then
    self.Processor:UpdateSceneLogicEnumValue(self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway], InSceneEvent)
  end
end

function entity_MementoMoriBattleStateListener:OnBattleBossSkillReleasedEvent(InInt)
  if self.Processor ~= nil and nil ~= self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway] then
    self.Processor:UpdateSceneLogicIntValue(self.SceneLogicHandleMap[BattleSceneKey_NPCBlowAway], InInt)
  end
end

return entity_MementoMoriBattleStateListener
