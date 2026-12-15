local SM_Common_OutsideBuff = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_OutsideBuff.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_OutsideBuff/SMC_Common_OutsideBuff"):New()
SM_Common_OutsideBuff.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_OutsideBuff/SL_Common_OutsideBuff"):New()
SM_Common_OutsideBuff.TeamBuffChangePreviewResult = _SP.SPUtil.MakeConst({Add = 1, Replace = 2})

function SM_Common_OutsideBuff:RegisterOnOutsideBuffUpdate(luaobject, callback, ...)
  return self:GetSubModuleSystem("MainData").OnOutsideBuffUpdateDelegate:Register(luaobject, callback, ...)
end

function SM_Common_OutsideBuff:UnRegisterOnOutsideBuffUpdate(bind_id)
  self:GetSubModuleSystem("MainData").OnOutsideBuffUpdateDelegate:UnRegister(bind_id)
end

function SM_Common_OutsideBuff:RequestRefreshOutsideBuffData()
  self:GetSubModuleSystem("MainData"):RequestRefreshOutsideBuffData()
end

function SM_Common_OutsideBuff:GetOutsideBuffDataMap()
  return self:GetSubModuleSystem("MainData"):GetOutsideBuffDataMap()
end

function SM_Common_OutsideBuff:GetOutsideBuffDataList()
  return self:GetSubModuleSystem("MainData"):GetOutsideBuffDataList()
end

function SM_Common_OutsideBuff:GetCharacterBuffEffectInitData(inst_id)
  return self:GetSubModuleSystem("MainData"):GetCharacterBuffEffectInitData(inst_id)
end

function SM_Common_OutsideBuff:GetSilverCreatureBuffEffectIDList(silver_creature_id)
  return self:GetSubModuleSystem("MainData"):GetSilverCreatureBuffEffectIDList(silver_creature_id)
end

function SM_Common_OutsideBuff:GetBuffHealInfo(buff_id)
  return self:GetSubModuleSystem("MainData"):GetBuffHealInfo(buff_id)
end

function SM_Common_OutsideBuff:FindBuffHealInfo(buff_id, attr_enum)
  return self:GetSubModuleSystem("MainData"):FindBuffHealInfo(buff_id, attr_enum)
end

function SM_Common_OutsideBuff:FindHPHealInfo(buff_id)
  return self:GetSubModuleSystem("MainData"):FindHPHealInfo(buff_id)
end

function SM_Common_OutsideBuff:FindPermanentLiquidHealInfo(buff_id)
  return self:GetSubModuleSystem("MainData"):FindPermanentLiquidHealInfo(buff_id)
end

function SM_Common_OutsideBuff:GetBuffTemporaryLiquidInfo(buff_id)
  return self:GetSubModuleSystem("MainData"):GetBuffTemporaryLiquidInfo(buff_id)
end

function SM_Common_OutsideBuff:GetBuffDisplayInfo(max_count, out_display_info_list)
  return self:GetSubModuleSystem("MainData"):GetBuffDisplayInfo(max_count, out_display_info_list)
end

function SM_Common_OutsideBuff:PreviewTeamBuffChange(buff_id)
  return self:GetSubModuleSystem("MainData"):PreviewTeamBuffChange(buff_id)
end

function SM_Common_OutsideBuff:GetBuffEffectID(buff_id)
  return self:GetSubModuleSystem("MainData"):GetBuffEffectID(buff_id)
end

function SM_Common_OutsideBuff:GetBuffDescText(buff_id)
  return self:GetSubModuleSystem("MainData"):GetBuffDescText(buff_id)
end

function SM_Common_OutsideBuff:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

function SM_Common_OutsideBuff:OnInitialize(MainModuleConfig)
end

function SM_Common_OutsideBuff:OnUnInitialize()
end

return SM_Common_OutsideBuff
