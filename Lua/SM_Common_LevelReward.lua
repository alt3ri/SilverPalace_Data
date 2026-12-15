local SM_Common_LevelReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LevelReward.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LevelReward/SMC_Common_LevelReward"):New()
SM_Common_LevelReward.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LevelReward/SL_Common_LevelReward"):New()

function SM_Common_LevelReward:OnConstruct(MainModuleConfig)
end

function SM_Common_LevelReward:OnInitialize(MainModuleConfig)
end

function SM_Common_LevelReward:OnUnInitialize()
end

function SM_Common_LevelReward:Req_PlayerLevelRewardData()
  return self:GetLevelRewardSystem():Req_PlayerLevelRewardData()
end

function SM_Common_LevelReward:Req_PlayerLevelRewardClaim()
  if not self:HasClaimableLevelReward() then
    _SP.Logger.LogWarn("SM_Common_LevelReward:Req_PlayerLevelRewardClaim No claimable level reward")
    return false
  end
  return self:GetLevelRewardSystem():Req_PlayerLevelRewardClaim()
end

function SM_Common_LevelReward:OnProtocolErrorCode(InErrorText, InErrorCode)
  _SP.Logger.LogError("%s: %s", type(InErrorText) == "string" and InErrorText or "SM_Common_LevelReward:OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(InErrorCode))
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    return
  end
  local ErrorText = self.SubModuleConfig.ServerErrorTextTable[InErrorCode]
  if type(ErrorText) == "number" then
    PopupModule:ShowToastWidgetByID(ErrorText)
  elseif type(ErrorText) == "string" then
    PopupModule:ShowToastWidget(ErrorText)
  else
    PopupModule:ShowErrorCodeToast(InErrorCode)
  end
end

function SM_Common_LevelReward:GetLevelRewardSystem()
  return self:GetSubModuleSystem("LevelReward")
end

function SM_Common_LevelReward:RequestLevelRewardData()
  return self:Req_PlayerLevelRewardData()
end

function SM_Common_LevelReward:RequestAllLevelReward()
  return self:Req_PlayerLevelRewardClaim()
end

function SM_Common_LevelReward:HasClaimableLevelReward()
  return self:GetLevelRewardSystem():HasClaimableLevelReward()
end

function SM_Common_LevelReward:GetAllLevelRewardData()
  return self:GetLevelRewardSystem():GetAllLevelRewardData()
end

function SM_Common_LevelReward:GetLevelRewardDataByLevel(InLevel)
  return self:GetLevelRewardSystem():GetLevelRewardDataByLevel(InLevel)
end

function SM_Common_LevelReward:RegisterLevelRewardDataUpdateDelegate(LuaObject, Callback, ...)
  return self:GetLevelRewardSystem():RegisterLevelRewardDataUpdateDelegate(LuaObject, Callback, ...)
end

function SM_Common_LevelReward:UnRegisterLevelRewardDataUpdateDelegate(InBindID)
  self:GetLevelRewardSystem():UnRegisterLevelRewardDataUpdateDelegate(InBindID)
end

function SM_Common_LevelReward:RegisterLevelRewardClaimDelegate(LuaObject, Callback, ...)
  return self:GetLevelRewardSystem():RegisterLevelRewardClaimDelegate(LuaObject, Callback, ...)
end

function SM_Common_LevelReward:UnRegisterLevelRewardClaimDelegate(InBindID)
  self:GetLevelRewardSystem():UnRegisterLevelRewardClaimDelegate(InBindID)
end

function SM_Common_LevelReward:GM_PrintLevelRewardSummary()
  self:GetLevelRewardSystem():GM_PrintLevelRewardSummary()
end

function SM_Common_LevelReward:GM_PrintAllLevelRewardData()
  self:GetLevelRewardSystem():GM_PrintAllLevelRewardData()
end

function SM_Common_LevelReward:GM_PrintLevelRewardDataByLevel(InLevel)
  self:GetLevelRewardSystem():GM_PrintLevelRewardDataByLevel(InLevel)
end

return SM_Common_LevelReward
