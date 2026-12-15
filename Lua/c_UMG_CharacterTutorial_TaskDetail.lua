local c_UMG_CharacterTutorial_TaskDetail = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTutorial_TaskDetail:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RichText_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self.ParentSubModule.SubSystems.CharacterTutorialUISystem
  self.OnGroupUpdateHandle = self.UISystem:RegisterOnGroupUpdate(self, self.OnGroupUpdate)
  self.bIsCombatTutorial = false
  self.bIsContentEmpty = false
end

function c_UMG_CharacterTutorial_TaskDetail:OnUnInitialize()
  self.UISystem:UnRegisterOnGroupUpdate(self.OnGroupUpdateHandle)
end

function c_UMG_CharacterTutorial_TaskDetail:OnShow()
  self.SubModule_InputHubSystem = self:GetOtherSubModule("InputSystem")
  if self.SubModule_InputHubSystem ~= nil then
    self.Handle_InputStateChanged = self.SubModule_InputHubSystem:RegisterOnInputStateChanged(self, self.OnInputStateChanged)
  end
  if nil ~= _SP.GameSettingSystem then
    self.Handle_InputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  end
end

function c_UMG_CharacterTutorial_TaskDetail:OnHidden()
  if self.Handle_InputStateChanged ~= nil and nil ~= self.SubModule_InputHubSystem then
    self.SubModule_InputHubSystem:UnRegisterOnInputStateChanged(self.Handle_InputStateChanged)
    self.Handle_InputStateChanged = nil
  end
  if nil ~= self.Handle_InputDeviceChanged then
    if nil ~= _SP.GameSettingSystem then
      _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.Handle_InputDeviceChanged)
    end
    self.Handle_InputDeviceChanged = nil
  end
end

function c_UMG_CharacterTutorial_TaskDetail:GetContentID(InputDevice, TutorialGroupConfig)
  local ContentID = TutorialGroupConfig.QuestPanelContentID
  if CurInputDevice == UE.EHardwareDevicePrimaryType.Gamepad then
    ContentID = TutorialGroupConfig.QuestPanelContentID_Gamepad or TutorialGroupConfig.QuestPanelContentID
  elseif CurInputDevice == UE.EHardwareDevicePrimaryType.Touch then
    ContentID = TutorialGroupConfig.QuestPanelContentID_Mobile or TutorialGroupConfig.QuestPanelContentID
  end
  return 0 ~= ContentID and ContentID or TutorialGroupConfig.QuestPanelContentID
end

function c_UMG_CharacterTutorial_TaskDetail:UpdateTaskDetail()
  local curGroup = self.UISystem:GetCurGroupInfo()
  if curGroup and curGroup.TutorialGroupConfig then
    local bAnim = false
    if curGroup.TutorialGroupConfig.QuestPanelTitleID then
      self:SetWidgetLuaBindingLocalizedText("RichText_Title_Text", curGroup.TutorialGroupConfig.QuestPanelTitleID)
      bAnim = true
      _SP.Logger.LogFormat("c_UMG_CharacterTutorial_TaskDetail:UpdateTaskDetail QuestPanelTitleID")
    else
      self:SetWidgetLuaBindingValue("RichText_Title_Text", "")
    end
    local ContentID = self:GetContentID(_SP.GameSettingSystem:GetCurrentInputDevice(), curGroup.TutorialGroupConfig)
    if ContentID then
      self:SetWidgetLuaBindingLocalizedText("RichText_Description_Text", ContentID)
      bAnim = true
    else
      self:SetWidgetLuaBindingValue("RichText_Description_Text", "")
    end
    if bAnim then
      self:PlayAnimation("Switch_In")
    end
  end
end

function c_UMG_CharacterTutorial_TaskDetail:OnGroupUpdate()
  if self.CurInputType and self.CurInputType == _SP.DataManager.DataEnumTypeConfig.InputState.NewPlayerGuide then
    self:SetWidgetLuaBindingValue("RichText_Title_Text", "")
    self:SetWidgetLuaBindingValue("RichText_Description_Text", "")
    return
  end
  self:UpdateTaskDetail()
end

function c_UMG_CharacterTutorial_TaskDetail:OnInputStateChanged(PreInputType, CurInputType)
  if self.bIsCombatTutorial then
    return
  end
  self.CurInputType = CurInputType
  if CurInputType == _SP.DataManager.DataEnumTypeConfig.InputState.NewPlayerGuide then
    self:SetWidgetLuaBindingValue("RichText_Title_Text", "")
    self:SetWidgetLuaBindingValue("RichText_Description_Text", "")
    return
  end
  self:UpdateTaskDetail()
end

function c_UMG_CharacterTutorial_TaskDetail:OnInputDeviceChanged(InputDeviceType)
  if self.bIsCombatTutorial then
    return
  end
  local curGroup = self.UISystem:GetCurGroupInfo()
  if curGroup and curGroup.TutorialGroupConfig then
    local ContentID = self:GetContentID(InputDeviceType, curGroup.TutorialGroupConfig)
    if ContentID then
      self:SetWidgetLuaBindingLocalizedText("RichText_Description_Text", ContentID)
    else
      self:SetWidgetLuaBindingValue("RichText_Description_Text", "")
    end
  end
end

function c_UMG_CharacterTutorial_TaskDetail:SetTutorialType(bIsCombatTutorial)
  self.bIsCombatTutorial = bIsCombatTutorial
end

function c_UMG_CharacterTutorial_TaskDetail:UpdateCombatTutorialTaskDetail(QuestExtraDescText)
  self:SetWidgetLuaBindingValue("RichText_Title_Visibility", UE.ESlateVisibility.Collapsed)
  if nil == QuestExtraDescText then
    if not self.bIsContentEmpty then
      self:PlayUserWidgetAnimation({
        WidgetBP = self.WidgetBP,
        AnimationName = "Common_Out",
        LuaObject = self,
        Callback = function()
          self:SetWidgetLuaBindingValue("RichText_Description_Visibility", UE.ESlateVisibility.Collapsed)
        end
      })
    end
    self.bIsContentEmpty = true
  else
    if self.bIsContentEmpty then
      self:SetWidgetLuaBindingValue("RichText_Description_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:PlayAnimation("Common_In")
    else
      self:PlayAnimation("Switch_In")
    end
    self:SetWidgetLuaBindingLocalizedText("RichText_Description_Text", QuestExtraDescText)
    self.bIsContentEmpty = false
  end
end

return c_UMG_CharacterTutorial_TaskDetail
