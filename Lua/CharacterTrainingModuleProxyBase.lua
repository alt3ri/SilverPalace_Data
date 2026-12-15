local CharacterTrainingModuleProxyBase = {}
CharacterTrainingModuleProxyBase.__metatable = false
CharacterTrainingModuleProxyBase.__index = CharacterTrainingModuleProxyBase

function CharacterTrainingModuleProxyBase:__newindex(key, value)
  _SP.Logger.LogWarn("[CharacterTrainingModuleProxyBase] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function CharacterTrainingModuleProxyBase:GetCharacterTrainingDataSystem()
  return self._data_system
end

function CharacterTrainingModuleProxyBase:GetTargetModule()
  return self._target_module
end

return CharacterTrainingModuleProxyBase
