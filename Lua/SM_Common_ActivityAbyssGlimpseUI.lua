local SM_Common_ActivityAbyssGlimpseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityAbyssGlimpseUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityAbyssGlimpseUI/SMC_Common_ActivityAbyssGlimpseUI"):New()
SM_Common_ActivityAbyssGlimpseUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityAbyssGlimpseUI/SL_Common_ActivityAbyssGlimpseUI"):New()

function SM_Common_ActivityAbyssGlimpseUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivityAbyssGlimpseUI:OnUnInitialize()
end

function SM_Common_ActivityAbyssGlimpseUI:GetAbyssGlimpseSystem()
  return self:GetSubModuleSystem("AbyssGlimpseUISystem")
end

function SM_Common_ActivityAbyssGlimpseUI:SetActivityID(ActivityID)
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    _SP.Logger.LogWarn("SM_Common_ActivityAbyssGlimpseUI:SetActivityID system is unavailable, ActivityID:%d", tonumber(ActivityID) or 0)
    return
  end
  AbyssGlimpseSystem:SetActivityID(ActivityID)
end

function SM_Common_ActivityAbyssGlimpseUI:GetActivityID()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    return 0
  end
  return AbyssGlimpseSystem:GetActivityID()
end

function SM_Common_ActivityAbyssGlimpseUI:IsAbyssDataReady()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    return false
  end
  return AbyssGlimpseSystem:IsAbyssDataReady()
end

function SM_Common_ActivityAbyssGlimpseUI:GetPermanentProgress()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    return -1, -1
  end
  return AbyssGlimpseSystem:GetPermanentProgress()
end

function SM_Common_ActivityAbyssGlimpseUI:GetRotationProgress()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    return -1, -1
  end
  return AbyssGlimpseSystem:GetRotationProgress()
end

function SM_Common_ActivityAbyssGlimpseUI:GetRotationEndTime()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    return nil
  end
  return AbyssGlimpseSystem:GetRotationEndTime()
end

function SM_Common_ActivityAbyssGlimpseUI:GetRewardPreviewList()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    return {}
  end
  return AbyssGlimpseSystem:GetRewardPreviewList()
end

function SM_Common_ActivityAbyssGlimpseUI:GM_PrintData()
  local AbyssGlimpseSystem = self:GetAbyssGlimpseSystem()
  if not AbyssGlimpseSystem then
    _SP.Logger.LogWarn("[ActivityAbyssGlimpse][GM] AbyssGlimpseUISystem is unavailable")
    return false
  end
  return AbyssGlimpseSystem:GM_PrintData()
end

return SM_Common_ActivityAbyssGlimpseUI
