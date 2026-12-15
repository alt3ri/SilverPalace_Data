local SM_BW_CharacterDealActivity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_CharacterDealActivity.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CharacterDealActivity/SMC_BW_CharacterDealActivity"):New()
SM_BW_CharacterDealActivity.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CharacterDealActivity/SL_BW_CharacterDealActivity"):New()

function SM_BW_CharacterDealActivity:OnConstruct(MainModuleConfig)
end

function SM_BW_CharacterDealActivity:OnInitialize(MainModuleConfig)
end

function SM_BW_CharacterDealActivity:OnUnInitialize()
end

function SM_BW_CharacterDealActivity:BindUpdateActiveRedPointDelegate(luaobject, callback, ...)
  return self:GetSubModuleSystem("CharacterDealSystem"):BindUpdateActiveRedPointDelegate(luaobject, callback, ...)
end

function SM_BW_CharacterDealActivity:UnBindUpdateActiveRedPointDelegate(bind_id)
  self:GetSubModuleSystem("CharacterDealSystem"):UnBindUpdateActiveRedPointDelegate(bind_id)
end

function SM_BW_CharacterDealActivity:GetCharacterLimitInfo()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetItemLimitInfo()
end

function SM_BW_CharacterDealActivity:GetCharacterDealActivityTimeInfo()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetCharacterDealActivityTimeInfo()
end

function SM_BW_CharacterDealActivity:SendUpdateActiveRedPoint()
  self:GetSubModuleSystem("CharacterDealSystem"):SendUpdateActiveRedPoint()
end

function SM_BW_CharacterDealActivity:GetActiveRedPoint()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetActiveRedPoint()
end

function SM_BW_CharacterDealActivity:GetCharacterDealActivityTableData_C()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetCharacterDealActivityTableData_C()
end

function SM_BW_CharacterDealActivity:GetCharacterDealActivityTableData_P()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetCharacterDealActivityTableData_P()
end

function SM_BW_CharacterDealActivity:GetActiveEnable()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetActiveEnable()
end

function SM_BW_CharacterDealActivity:GetServerRedPoint()
  return self:GetSubModuleSystem("CharacterDealSystem"):GetServerRedPoint()
end

return SM_BW_CharacterDealActivity
