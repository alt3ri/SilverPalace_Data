local SM_LoginV1_LoginV1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_LoginV1_LoginV1.SubModuleConfig = _SP.MakeClass("/Module/MainModule_LoginV1/SM_LoginV1_LoginV1/SMC_LoginV1_LoginV1"):New()
SM_LoginV1_LoginV1.SystemListConfig = _SP.MakeClass("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/SL_LV1_LoginV1"):New()
SM_LoginV1_LoginV1.LoginPlayingID = 0

function SM_LoginV1_LoginV1:OnInitialize(MainModuleConfig)
  self.OpenDialogBindId = _SP.VersionUpdateManager.Authentic:RegisterOpenDialogDelegate(self, self.OnOpenDialog)
end

function SM_LoginV1_LoginV1:OnSubModuleWaitingOver()
end

function SM_LoginV1_LoginV1:OnConstruct()
end

function SM_LoginV1_LoginV1:OnSubModuleActive()
end

function SM_LoginV1_LoginV1:OnUnInitialize()
  if self.OpenDialogBindId then
    _SP.VersionUpdateManager.Authentic:UnRegisterOpenDialogDelegate(self.OpenDialogBindId)
  end
end

function SM_LoginV1_LoginV1:NeedAutoTickSystem()
  return true
end

function SM_LoginV1_LoginV1:StartHotUpdate()
  self.SubSystems.HotUpdateSystemV1:StartHotUpdate()
end

function SM_LoginV1_LoginV1:EndHotUpdate()
  self.SubSystems.HotUpdateSystemV1:EndHotUpdate()
end

function SM_LoginV1_LoginV1:OpenLoginOutPopup()
  self:GetViewModel():OpenWidget("UMG_Login_LogOut")
end

function SM_LoginV1_LoginV1:CloseLoginOutPopup()
  self:GetViewModel():CloseWidget("UMG_Login_LogOut")
end

function SM_LoginV1_LoginV1:OpenLimitAge()
  self:GetViewModel():OpenWidget("UMG_Login_LimitAge")
end

function SM_LoginV1_LoginV1:CloseLimitAge()
  self:GetViewModel():CloseWidget("UMG_Login_LimitAge")
end

function SM_LoginV1_LoginV1:OnOpenDialog(args)
  local Popup = _SP.ModuleManager.CurrentModule.SubModules.Popup
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  PopupSystem:OnOpenDialog(args)
end

return SM_LoginV1_LoginV1
