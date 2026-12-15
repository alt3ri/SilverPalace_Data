local logger = require("Global.Common.Logger")
local entity_BattleStateProcess = {UEBattleSceneStateManager = nil}

function entity_BattleStateProcess:PlayAudioAt2D(AudioID)
  if nil == AudioID then
    _SP.Logger.LogWarn("entity_BattleStateProcess:PlayAudioAt2D failed because AudioID is nil")
    return
  end
  _SP.Logger.Log("entity_BattleStateProcess:PlayAudioAt2D " .. tostring(AudioID))
  _SP.AudioUtil.PlayAudioAt2DSync(AudioID)
end

function entity_BattleStateProcess:CreateSceneLogicBP(BattleSceneConfigKey)
  if nil ~= BattleSceneConfigKey then
    local tmp_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleSceneStateSystemTable, BattleSceneConfigKey)
    if nil ~= tmp_cfg and tmp_cfg.Enable == true and nil ~= self.UEBattleSceneStateManager then
      local handle = self.UEBattleSceneStateManager:CreateSceneLogicBP(tmp_cfg.Path, tmp_cfg.EnableSimulatePhysics)
      return handle
    end
  end
  return nil
end

function entity_BattleStateProcess:DestroySceneLogicBP(SceneLogicBPHandle)
  if nil ~= SceneLogicBPHandle and nil ~= self.UEBattleSceneStateManager then
    self.UEBattleSceneStateManager:DestroySceneLogicBP(SceneLogicBPHandle)
  end
end

function entity_BattleStateProcess:UpdateSceneLogicEnumValue(SceneLogicBPHandle, ValueType, EnumValue)
  if nil ~= SceneLogicBPHandle and nil ~= self.UEBattleSceneStateManager then
    self.UEBattleSceneStateManager:UpdateSceneLogicEnumValue(SceneLogicBPHandle, ValueType, EnumValue)
  end
end

function entity_BattleStateProcess:UpdateSceneLogicIntValue(SceneLogicBPHandle, ValueType, EnumValue)
  if nil ~= SceneLogicBPHandle and nil ~= self.UEBattleSceneStateManager then
    self.UEBattleSceneStateManager:UpdateSceneLogicIntValue(SceneLogicBPHandle, ValueType, EnumValue)
  end
end

function entity_BattleStateProcess:OnBattleFieldEnd()
end

function entity_BattleStateProcess:ActiveWarStateCamera(Type)
  _SP.CameraSystem:ActiveWarStateCamera(Type)
end

function entity_BattleStateProcess:DeactiveWarStateCamera()
  _SP.CameraSystem:DeactiveWarStateCamera()
end

return entity_BattleStateProcess
