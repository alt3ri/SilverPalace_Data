local SM_Common_FilterConsumable = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FilterConsumable.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterConsumable/SMC_Common_FilterConsumable"):New()
SM_Common_FilterConsumable.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterConsumable/SL_Common_FilterConsumable"):New()

function SM_Common_FilterConsumable:OnInitialize(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("FilterConsumable")
end

function SM_Common_FilterConsumable:OnUnInitialize()
end

function SM_Common_FilterConsumable:GetIsShowNum()
  return self.DataSystem ~= nil and self.DataSystem:GetIsShowNum()
end

function SM_Common_FilterConsumable:GetLuaObject()
  return self.DataSystem ~= nil and self.DataSystem:GetLuaObject()
end

function SM_Common_FilterConsumable:GetFunction()
  return self.DataSystem ~= nil and self.DataSystem:GetFunction()
end

function SM_Common_FilterConsumable:GetFilterTable()
  return self.DataSystem ~= nil and self.DataSystem:GetFilterTable()
end

function SM_Common_FilterConsumable:TryExitSystem()
  if self.DataSystem ~= nil then
    self.DataSystem:TryExitSystem()
  end
end

function SM_Common_FilterConsumable:GetRecoverItemNum(RecoverType)
  return self.DataSystem ~= nil and self.DataSystem:GetRecoverItemNum(RecoverType) or 0
end

return SM_Common_FilterConsumable
