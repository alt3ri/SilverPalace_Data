local s_LV1_UL_UserLoginLoad = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PageWidget = {}

function s_LV1_UL_UserLoginLoad:OnConstruct(waitingList)
end

function s_LV1_UL_UserLoginLoad:OnInitialize(waitingList)
  self.ChildName = ""
end

function s_LV1_UL_UserLoginLoad:OnInitializeNetworkData(waitingList)
end

function s_LV1_UL_UserLoginLoad:OnActive()
  self:OpenUserLogin("UMG_UserLogin_login")
end

function s_LV1_UL_UserLoginLoad:OnClear(waitingList)
end

function s_LV1_UL_UserLoginLoad:OnUnInitialize()
end

function s_LV1_UL_UserLoginLoad:OpenUserLogin(ChildName)
  self.ViewModel:OpenWidget("UMG_UserLogin_Main")
  if ChildName and "" ~= ChildName then
    local NewChild = self.ViewModel:GetWidgetLuaObject(ChildName)
    if NewChild then
      self.ViewModel:OpenWidget(ChildName)
      local LoginMain = self.ViewModel:GetWidgetLuaObject("UMG_UserLogin_Main")
      _SP.UIUtil.AddChildToPanel(LoginMain.WidgetBP.Slot_UserLogin, LoginMain.WidgetBP, LoginMain.ControllerID, NewChild.WidgetBP, NewChild.ControllerID)
      LoginMain:SetChildLuaObjects(NewChild)
      NewChild:SetOwner(LoginMain)
    end
  end
end

function s_LV1_UL_UserLoginLoad:CloseUserLogin()
  if self.ChildName and self.ChildName ~= "" then
    self.ViewModel:CloseWidget(self.ChildName)
  end
  self.ViewModel:CloseWidget("UMG_UserLogin_Main")
end

function s_LV1_UL_UserLoginLoad:CloseLoginQueue()
  self.ViewModel:CloseWidget("UMG_Login_Queue")
end

function s_LV1_UL_UserLoginLoad:CloseUserLoginSuccess()
  self:CloseUserLogin()
  self:QueueEndsCloseUI()
end

function s_LV1_UL_UserLoginLoad:QueueEndsCloseUI()
  _SP.ModuleManager.CurrentModule.SubModules.LoginV1:CloseLimitAge()
  if _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate then
    _SP.ModuleManager.CurrentModule.SubModules.VersionUpdate:CloseAgreementPopup()
  end
  _SP.ModuleManager.CurrentModule.SubModules.Announcement:CloseAnnouncePanel()
  _SP.ModuleManager.CurrentModule.SubModules.LoginV1:CloseLoginOutPopup()
  _SP.ModuleManager.CurrentModule.SubModules.GameSettingUI:OnCloseUI(0, "GameSettingUI", 0, 0, "SwitchStep_FadeInToBlack")
  _SP.ModuleManager.CurrentModule.SubModules.Popup.SubSystems.PopupSystem:OnCloseDialog()
  self:CloseLoginQueue()
end

function s_LV1_UL_UserLoginLoad:OnOpenDialog(InData)
  local LoginQueueController = self.ViewModel:GetWidgetLuaObject("UMG_Login_Queue")
  _SP.Logger.Log("[LoginProcedure] s_LV1_UL_UserLoginLoad:OnOpenDialog LoginQueueController=" .. tostring(LoginQueueController))
  if not LoginQueueController then
    _SP.Logger.LogError("[LoginProcedure] OnOpenDialog: UMG_Login_Queue controller is nil, queue UI will not show")
    return
  end
  self.ViewModel:OpenWidget("UMG_Login_Queue")
  LoginQueueController:SetNewShowData(InData)
end

return s_LV1_UL_UserLoginLoad
