local SM_Common_CharacterTutorialUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CharacterTutorialUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterTutorialUI/SMC_Common_CharacterTutorialUI"):New()
SM_Common_CharacterTutorialUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CharacterTutorialUI/SL_Common_CharacterTutorialUI"):New()

function SM_Common_CharacterTutorialUI:OnInitialize(MainModuleConfig)
  self.StepListProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterTutorialUI,
    WidgetName = "CharacterTutorialList"
  })
  self.TaskDetailProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterTutorialTask,
    WidgetName = "CharacterTutorialTaskDetail"
  })
  self.StageProgressProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharBattleTutorial_Progress,
    WidgetName = "UMG_CharBattleTutorial_Specialty"
  })
  self.UIDispatchSystem = self:GetSubModuleSystem("CharacterTutorialUIDispatchSystem")
end

function SM_Common_CharacterTutorialUI:OnUnInitialize()
end

function SM_Common_CharacterTutorialUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_CharacterTutorialUI:StartUIGuide(UIGuideID)
  if not UIGuideID then
    _SP.Logger.LogError("SM_Common_CharacterTutorialUI:StartUIGuide - Invalid UIGuideID")
    return
  end
  if not self.UIDispatchSystem then
    _SP.Logger.LogError("SM_Common_CharacterTutorialUI:StartUIGuide - UIDispatchSystem is nil")
    return
  end
  self.UIDispatchSystem:StartUIGuide(UIGuideID)
end

function SM_Common_CharacterTutorialUI:StopUIGuide(UIGuideID)
  if not UIGuideID then
    _SP.Logger.LogError("SM_Common_CharacterTutorialUI:StopUIGuide - Invalid UIGuideID")
    return false
  end
  if not self.UIDispatchSystem then
    _SP.Logger.LogError("SM_Common_CharacterTutorialUI:StopUIGuide - UIDispatchSystem is nil")
    return false
  end
  return self.UIDispatchSystem:StopUIGuide(UIGuideID)
end

function SM_Common_CharacterTutorialUI:IsUIGuideGuiding(UIGuideID)
  if not UIGuideID then
    _SP.Logger.LogError("SM_Common_CharacterTutorialUI:IsUIGuideGuiding - Invalid UIGuideID")
    return false
  end
  if not self.UIDispatchSystem then
    _SP.Logger.LogError("SM_Common_CharacterTutorialUI:IsUIGuideGuiding - UIDispatchSystem is nil")
    return false
  end
  return self.UIDispatchSystem:IsUIGuideGuiding(UIGuideID)
end

function SM_Common_CharacterTutorialUI:BindUIGuideStopDelegate(LuaObject, Callback)
  if not self.UIDispatchSystem then
    _SP.Logger.LogWarn("SM_Common_CharacterTutorialUI:BindUIGuideStopDelegate - UIDispatchSystem is nil")
    return
  end
  self.UIDispatchSystem:BindUIGuideStopDelegate(LuaObject, Callback)
end

function SM_Common_CharacterTutorialUI:UnBindUIGuideStopDelegate()
  if not self.UIDispatchSystem then
    _SP.Logger.LogWarn("SM_Common_CharacterTutorialUI:UnBindUIGuideStopDelegate - UIDispatchSystem is nil")
    return
  end
  self.UIDispatchSystem:UnBindUIGuideStopDelegate()
end

function SM_Common_CharacterTutorialUI:SwitchToCharacterTutorialHUDGroup()
end

function SM_Common_CharacterTutorialUI:UpdateSkillButtonUIShowState(HideWidgetList)
  local UISkillButtonModule = self:GetOtherSubModule("UISkillButton")
  if UISkillButtonModule then
    local SkillButtonStateInfo = {}
    local SkillButtonEnumMap = {}
    SkillButtonEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.Attack] = "isShowAttack"
    SkillButtonEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.Weapon] = "isShowStrafe"
    SkillButtonEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.Ultimate] = "isShowUltimate"
    SkillButtonEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.Sprint] = "isShowSprint"
    SkillButtonEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.Aim] = "isShowAim"
    for _, HideWidgetKey in pairs(SkillButtonEnumMap) do
      SkillButtonStateInfo[HideWidgetKey] = 1
    end
    for _, HideWidgetEnum in pairs(HideWidgetList or {}) do
      if SkillButtonEnumMap[HideWidgetEnum] then
        SkillButtonStateInfo[SkillButtonEnumMap[HideWidgetEnum]] = 0
      end
    end
    UISkillButtonModule:ShowSkillButtonByState(SkillButtonStateInfo)
  end
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    local HeadListShowStateInfo = {}
    local HeadListEnumMap = {}
    HeadListEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.CharacterUpSlot] = 1
    HeadListEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.CharacterLeftSlot] = 2
    HeadListEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.CharacterDownSlot] = 3
    HeadListEnumMap[_SP.DataManager.DataEnumTypeConfig.HideWidgetEnum.CharacterRightSlot] = 4
    for _, HideWidgetIndex in pairs(HeadListEnumMap) do
      HeadListShowStateInfo[HideWidgetIndex] = false
    end
    for _, HideWidgetEnum in pairs(HideWidgetList or {}) do
      if HeadListEnumMap[HideWidgetEnum] then
        HeadListShowStateInfo[HeadListEnumMap[HideWidgetEnum]] = true
      end
    end
    CommonUISubModule:ShowHeadListByBannedList(HeadListShowStateInfo)
  end
end

function SM_Common_CharacterTutorialUI:ShowAllSkillButtonUI()
  self:UpdateSkillButtonUIShowState()
end

function SM_Common_CharacterTutorialUI:NeedAutoTickSystem()
  return true
end

return SM_Common_CharacterTutorialUI
