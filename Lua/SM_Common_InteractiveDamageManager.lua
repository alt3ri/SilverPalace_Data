local SM_Common_InteractiveDamageManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_InteractiveDamageManager.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InteractiveDamageManager/SMC_Common_InteractiveDamageManager"):New()
SM_Common_InteractiveDamageManager.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_InteractiveDamageManager/SL_Common_InteractiveDamageManager"):New()

function SM_Common_InteractiveDamageManager:OnConstruct(MainModuleConfig)
end

function SM_Common_InteractiveDamageManager:OnInitialize(MainModuleConfig)
end

function SM_Common_InteractiveDamageManager:OnUnInitialize()
end

function SM_Common_InteractiveDamageManager:RegisterOnInteractiveDamaged(LuaObject, Callback, ...)
  local System = self:GetSubModuleSystem("InteractiveDamageManager")
  if nil ~= System then
    return System:RegisterOnInteractiveDamaged(LuaObject, Callback, ...)
  end
  return -1
end

function SM_Common_InteractiveDamageManager:UnRegisterOnInteractiveDamaged(InBindID)
  if type(InBindID) ~= "number" then
    return
  end
  local System = self:GetSubModuleSystem("InteractiveDamageManager")
  if nil ~= System then
    System:UnRegisterOnInteractiveDamaged(InBindID)
  end
end

function SM_Common_InteractiveDamageManager:GenerateInteractiveDamage(InLuaDamageInfo)
  local System = self:GetSubModuleSystem("InteractiveDamageManager")
  if nil ~= System then
    System:GenerateInteractiveDamageFromLua(InLuaDamageInfo)
  end
end

return SM_Common_InteractiveDamageManager
