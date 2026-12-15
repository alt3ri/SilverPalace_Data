local c_UMG_Scenario_DialogueF1 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_DialogueF1:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CommSpeaker = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommSpeakerVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CommSpeakerOpac = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:OnInitialize")
end

function c_UMG_Scenario_DialogueF1:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:OnUnInitialize")
end

function c_UMG_Scenario_DialogueF1:OnShow()
  self.LanguageType = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  self.ColonString = "\239\188\154"
  if self.LanguageType ~= _SP.DataManager.DataEnumTypeConfig.LanguageTypeEnum.c_zh then
    self.ColonString = ":"
  elseif "c_zh" ~= _SP.MultiLanguageManager.LanguageTable then
    self.ColonString = ":"
  end
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:OnShow")
  self.registId1 = self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:Register(self, self.ShowLine)
  self.registId2 = self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:Register(self, self.ShowSpeaker)
  self.registId3 = self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:Register(self, self.HideCurrentLine)
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  self.needAnimation = true
end

function c_UMG_Scenario_DialogueF1:UnRegisterEvents()
  if self.registId1 then
    self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:UnRegister(self.registId1)
    self.registId1 = nil
  end
  if self.registId2 then
    self.ParentSubModule.SubSystems.Dialogue.ShowSpeakerEvent:UnRegister(self.registId2)
    self.registId2 = nil
  end
  if self.registId3 then
    self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:UnRegister(self.registId3)
    self.registId3 = nil
  end
end

function c_UMG_Scenario_DialogueF1:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:OnHidden")
  self:UnRegisterEvents()
end

function c_UMG_Scenario_DialogueF1:ShowLine(text)
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:ShowLine:" .. tostring(text))
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingScenarioLocalized("CommContent", tonumber(text))
  if self.needAnimation then
    self:PlayAnimation("_In")
    self.needAnimation = false
  end
end

function c_UMG_Scenario_DialogueF1:ShowSpeaker(speakerID)
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:ShowSpeaker:" .. tostring(speakerID))
  local speakerId = tonumber(speakerID)
  if 0 == speakerId then
    local playerInfo = _SP.NetWork:GetPlayerInfo()
    local playName = "Player"
    if playerInfo then
      playName = playerInfo.role_name
    end
    playName = playName .. self.ColonString
    self:SetWidgetLuaBindingValue("CommSpeaker", playName)
    self:SetWidgetLuaBindingValue("CommSpeakerVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("CommSpeakerOpac", 1)
  elseif 10000 == speakerId then
    self:SetWidgetLuaBindingValue("CommSpeaker", "")
    self:SetWidgetLuaBindingValue("CommSpeakerVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("CommSpeakerOpac", 0)
  else
    local speakerRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ScenarioSpeakerNameConfig, speakerId)
    if speakerRow then
      local speakerName = self.ParentSubModule.SubSystems.ScenarioUISys:GetGeneralTransFormatText(speakerRow.TextID) .. self.ColonString or ""
      self:SetWidgetLuaBindingValue("CommSpeaker", speakerName)
      self:SetWidgetLuaBindingValue("CommSpeakerVisi", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue("CommSpeakerOpac", 1)
    else
      self:SetWidgetLuaBindingValue("CommSpeaker", "")
      self:SetWidgetLuaBindingValue("CommSpeakerVisi", UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue("CommSpeakerOpac", 0)
      _SP.Logger.LogWarn("speakerId:" .. speakerID .. " not in the table ScenarioSpeakerNameConfig")
    end
  end
end

function c_UMG_Scenario_DialogueF1:HideCurrentLine()
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:HideCurrentLine")
  self:PlayAnimation("_Out")
  self.needAnimation = true
end

function c_UMG_Scenario_DialogueF1:_Out_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:_Out_OnAnimationEnd")
  if self.ParentSubModule.SubSystems.ScenarioUISys:UIStyleIsVaild(_SP.DataManager.DataEnumTypeConfig.ScenarioType.F, 3) then
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  end
  if self.needClose then
    self.ViewModel:CloseWidget(self.WidgetName)
    self.needClose = false
  end
end

function c_UMG_Scenario_DialogueF1:CloseWithAnim()
  _SP.Logger.Log("c_UMG_Scenario_DialogueF1:CloseWithAnim")
  self:UnRegisterEvents()
  self.needClose = true
  self:PlayAnimation("_Out")
  self.needAnimation = true
end

return c_UMG_Scenario_DialogueF1
