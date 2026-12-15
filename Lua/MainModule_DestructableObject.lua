local MainModule_DestructableObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_DestructableObject.MainModuleConfig = _SP.MakeClass("Module/MainModule_DestructableObject/MainModuleConfig_DestructableObject"):New()
MainModule_DestructableObject.SubModuleListConfig = _SP.MakeClass("Module/MainModule_DestructableObject/SubModuleList_DestructableObject"):New()

function MainModule_DestructableObject:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_DestructableObject:OnInitialize(ModuleConfig)
  local InstanceSystemModule = self:GetSubModule("InstanceSystemModule")
  local MapID = self:GetMainModuleConfig().MapID
  if nil ~= InstanceSystemModule and nil ~= MapID then
    InstanceSystemModule:UpdateMapID(MapID)
  end
end

return MainModule_DestructableObject
