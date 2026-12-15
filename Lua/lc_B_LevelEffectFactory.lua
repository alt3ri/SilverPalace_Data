local lc_B_LevelEffectFactory = {}
local _classPathMap

local function _getClassPathMap()
  if _classPathMap then
    return _classPathMap
  end
  local ELE = _SP.DataManager.DataEnumTypeConfig.EBalatroLevelEffect
  _classPathMap = {
    [ELE.BlueNotes] = "Module/CommonSubModule/SubModule_Balatro/Logics/LevelEffects/lc_B_LE_BlueNotes"
  }
  return _classPathMap
end

function lc_B_LevelEffectFactory.CreateAll(effectIDs, gameManager)
  local result = {}
  if not effectIDs then
    return result
  end
  local classPathMap = _getClassPathMap()
  for _, effectID in ipairs(effectIDs) do
    if effectID and 0 ~= effectID then
      local classPath = classPathMap[effectID]
      if classPath then
        local cls = _SP.MakeClass(classPath)
        local instance = cls.New(effectID, gameManager)
        table.insert(result, instance)
      else
        _SP.Logger.LogFormat("[LevelEffect] effectID=%d \230\156\170\230\179\168\229\134\140\229\174\158\231\142\176\239\188\140\232\183\179\232\191\135", effectID)
      end
    end
  end
  return result
end

return lc_B_LevelEffectFactory
