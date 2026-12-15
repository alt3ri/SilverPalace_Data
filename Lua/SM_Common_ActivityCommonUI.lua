local SM_Common_ActivityCommonUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivityCommonUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/SM_Common_ActivityCommonUI/SMC_Common_ActivityCommonUI"):New()
SM_Common_ActivityCommonUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/SM_Common_ActivityCommonUI/SL_Common_ActivityCommonUI"):New()

function SM_Common_ActivityCommonUI:OnInitialize(MainModuleConfig)
  local ActivityUIModule = self:GetOtherSubModule("ActivityUI")
  self.ActivityMainUISystem = ActivityUIModule and ActivityUIModule:GetSubModuleSystem("ActivityUI_Main") or nil
end

function SM_Common_ActivityCommonUI:OnUnInitialize()
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:CancelActivityWidgetOpen(self)
  end
  self.ActivityMainUISystem = nil
end

function SM_Common_ActivityCommonUI:SetActivityID(ActivityID)
  self:GetActivityMainSystem():SetActivityID(ActivityID)
end

function SM_Common_ActivityCommonUI:GetActivityMainSystem()
  return self:GetSubModuleSystem("ActivityInfo")
end

function SM_Common_ActivityCommonUI:ShowActivityPopUp(ActivityID)
  self.PendingActivityID = ActivityID
  if self.ActivityMainUISystem then
    self.ActivityMainUISystem:OpenActivityWidget("CommonActivityUI", "UMG_Activity_Popup", ActivityID, self)
  end
end

return SM_Common_ActivityCommonUI
