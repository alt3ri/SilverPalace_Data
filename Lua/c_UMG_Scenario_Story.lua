local c_UMG_Scenario_Story = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Story:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CommContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.Log("c_UMG_Scenario_Story:OnInitialize")
end

function c_UMG_Scenario_Story:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Story:OnUnInitialize")
end

function c_UMG_Scenario_Story:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Story:OnShow")
  self.registId1 = self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:Register(self, self.ShowLine)
  self.registId3 = self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:Register(self, self.HideCurrentLine)
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  if self.WidgetBP.TextDesc then
    self.WidgetBP.TextDesc:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.needAnimation = true
end

function c_UMG_Scenario_Story:UnRegisterEvents()
  if self.registId1 then
    self.ParentSubModule.SubSystems.Dialogue.ShowOneLineEvent:UnRegister(self.registId1)
    self.registId1 = nil
  end
  if self.registId3 then
    self.ParentSubModule.SubSystems.ScenarioUISys.OnHideCurrentLine:UnRegister(self.registId3)
    self.registId3 = nil
  end
end

function c_UMG_Scenario_Story:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Story:OnHidden")
  self:UnRegisterEvents()
end

function c_UMG_Scenario_Story:ShowLine(text)
  _SP.Logger.Log("c_UMG_Scenario_Story:ShowLine" .. tostring(text))
  self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingScenarioLocalized("CommContent", tonumber(text))
  if self.needAnimation then
    self:PlayAnimation("_In")
    self.needAnimation = false
  end
end

function c_UMG_Scenario_Story:HideCurrentLine()
  _SP.Logger.Log("c_UMG_Scenario_Story:HideCurrentLine")
  if not self.needAnimation then
    self:PlayAnimation("_Out")
    self.needAnimation = true
  end
end

function c_UMG_Scenario_Story:_Out_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_Scenario_Story:_Out_OnAnimationEnd")
  if self.ParentSubModule.SubSystems.ScenarioUISys:UIStyleIsVaild(_SP.DataManager.DataEnumTypeConfig.ScenarioType.F, 6) then
    self:SetWidgetLuaBindingValue("TextViewVisi", UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.TextDesc then
    self.WidgetBP.TextDesc:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.needClose then
    self.ViewModel:CloseWidget(self.WidgetName)
    self.needClose = false
  end
end

function c_UMG_Scenario_Story:CloseWithAnim()
  _SP.Logger.Log("c_UMG_Scenario_Story:CloseWithAnim")
  self:UnRegisterEvents()
  self.needClose = true
  self:PlayAnimation("_Out")
  self.needAnimation = true
end

return c_UMG_Scenario_Story
