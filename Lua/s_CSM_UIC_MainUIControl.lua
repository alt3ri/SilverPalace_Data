local s_CSM_UIC_MainUIControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_MainUIControl:OnConstruct()
  self.WidgetOpenedBySystemFunctionActive = {}
  self.SystemFunctionTypeDisableState = {}
end

function s_CSM_UIC_MainUIControl:OnInitialize()
  self.StatusBarProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterStatusBar,
    WidgetName = "UMG_StatusBar"
  })
  self.BattleHealthProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleHealthUI,
    WidgetName = "UMG_HealthBar"
  })
  self.SkillNoticeIconProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon,
    WidgetName = "UMG_Skills_MouseKey"
  })
  self.QuitProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ControllerQuit,
    WidgetName = "UMG_Controller_Quit"
  })
  self.BattleOutReactorProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleOutReactorUI,
    WidgetName = "UMG_Reactor_BattleOutside"
  })
  self.BattleReactorProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleReactorUI,
    WidgetName = "UMG_ReactorWidget"
  })
  self.ProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MainHeadList,
    WidgetName = "UMG_MainHeadList"
  })
  self.HorseFlyShowProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_HorseFlyShow,
    WidgetName = "UMG_Operation_HorseFly"
  })
  self.OperationHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.OperationTip)
  if self.OperationHandle then
    self.OperationHandle:RegisterOnSystemFunctionActive(self, self.OnOperationTipActive)
    self.OperationHandle:RegisterOnSystemFunctionDeActive(self, self.OnOperationTipDeActive)
  end
end

function s_CSM_UIC_MainUIControl:OnUnInitialize()
  if self.OperationHandle then
    self.OperationHandle:UnRegisterOnSystemFunctionActive()
    self.OperationHandle:UnRegisterOnSystemFunctionDeActive()
  end
end

function s_CSM_UIC_MainUIControl:OnOperationTipActive(Params)
  self.ParentSubModule:OpenWidget("UMG_Common_Operation")
end

function s_CSM_UIC_MainUIControl:OnOperationTipDeActive(Params)
  self.ParentSubModule:CloseWidget("UMG_Common_Operation")
end

function s_CSM_UIC_MainUIControl:OnSystemFunctionActive(Params, SystemFunctionType)
  self.WidgetOpenedBySystemFunctionActive[SystemFunctionType] = true
  if self.SystemFunctionTypeDisableState[SystemFunctionType] then
    return
  end
  if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.CharacterStatusBar then
    self.ParentSubModule:OpenWidget("UMG_StatusBar")
  elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.BattleHealthUI then
    self.ParentSubModule:OpenWidget("UMG_HealthBar")
  elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon then
    self.ParentSubModule:OpenWidget("UMG_Skills_MouseKey")
  elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_HorseFlyShow then
    self.ParentSubModule:OpenWidget("UMG_Operation_HorseFly")
  end
end

function s_CSM_UIC_MainUIControl:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.WidgetOpenedBySystemFunctionActive[SystemFunctionType] = nil
  if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.CharacterStatusBar then
    self.ParentSubModule:CloseWidget("UMG_StatusBar")
  elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.BattleHealthUI then
    self.ParentSubModule:CloseWidget("UMG_HealthBar")
  elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon then
    self.ParentSubModule:CloseWidget("UMG_Skills_MouseKey")
  elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_HorseFlyShow then
    self.ParentSubModule:CloseWidget("UMG_Operation_HorseFly")
  end
end

function s_CSM_UIC_MainUIControl:OnSystemFunctionEnable(Params, SystemFunctionType)
  if self.WidgetOpenedBySystemFunctionActive[SystemFunctionType] then
    if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.CharacterStatusBar then
      self.ParentSubModule:OpenWidget("UMG_StatusBar")
    elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.BattleHealthUI then
      self.ParentSubModule:OpenWidget("UMG_HealthBar")
    elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon then
      self.ParentSubModule:OpenWidget("UMG_Skills_MouseKey")
    end
  end
  self.SystemFunctionTypeDisableState[SystemFunctionType] = nil
end

function s_CSM_UIC_MainUIControl:OnSystemFunctionDisable(Params, SystemFunctionType)
  if self.WidgetOpenedBySystemFunctionActive[SystemFunctionType] then
    if SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.CharacterStatusBar then
      self.ParentSubModule:CloseWidget("UMG_StatusBar")
    elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.BattleHealthUI then
      self.ParentSubModule:CloseWidget("UMG_HealthBar")
    elseif SystemFunctionType == _SP.SystemFunctionController.Config.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon then
      self.ParentSubModule:CloseWidget("UMG_Skills_MouseKey")
    end
  end
  self.SystemFunctionTypeDisableState[SystemFunctionType] = true
end

return s_CSM_UIC_MainUIControl
