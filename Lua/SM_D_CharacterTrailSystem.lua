local SM_D_CharacterTrailSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_D_CharacterTrailSystem.SubModuleConfig = _SP.MakeClass("Module/MainModule_Dungeon/SM_D_CharacterTrailSystem/SMC_D_CharacterTrailSystem"):New()
SM_D_CharacterTrailSystem.SystemListConfig = _SP.MakeClass("Module/MainModule_Dungeon/SM_D_CharacterTrailSystem/SL_D_CharacterTrailSystem"):New()

function SM_D_CharacterTrailSystem:OnInitialize(MainModuleConfig)
end

function SM_D_CharacterTrailSystem:OnUnInitialize()
end

function SM_D_CharacterTrailSystem:OpenCharacterTrailUI()
  return self:GetTrailSystem():OpenCharacterTrailUI()
end

function SM_D_CharacterTrailSystem:GetCurrentDungeonTrailInfo()
  return self:GetTrailSystem().CurrentDungeonTrailInfo
end

function SM_D_CharacterTrailSystem:GetTrailSystem()
  return self:GetSubModuleSystem("CharacterTrailSystem")
end

function SM_D_CharacterTrailSystem:SetViewPageState(ViewPageState)
  self:GetTrailSystem():SetViewPageState(ViewPageState)
end

function SM_D_CharacterTrailSystem:GetViewPageState()
  return self:GetTrailSystem():GetViewPageState()
end

return SM_D_CharacterTrailSystem
