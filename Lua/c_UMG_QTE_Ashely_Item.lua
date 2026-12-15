local c_UMG_QTE_Ashely_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QTE_Ashely_Item:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    AshelyQTEVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AshelPCBtnVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AshelMobileBtnVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AshelyPCVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AshelyMobileVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AshelyBtn_Tip = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.LastQTEPercent = 0
  self.QTENSIndex = 0
  self.QTEEntrySystem = self:GetSubModuleSystem("Entry")
  self.BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  self.QTE_PercentMat = self.WidgetBP.Image_QTE_Progress:GetDynamicMaterial()
  self.QTEComplete = false
  self:SetWidgetLuaBindingLocalizedText("AshelyBtn_Tip", 1000012128)
  self.bInQTE = false
end

function c_UMG_QTE_Ashely_Item:OnUnInitialize()
  self.QTE_PercentMat = nil
end

function c_UMG_QTE_Ashely_Item:OnShow()
  if not self.BattleFieldModule then
    _SP.Logger.LogWarn("BattleFieldModule is nil")
    return
  end
  self.QTEEntrySystem.OnQTEPercentChange:Bind(self, self.QTE_UpdatePercent)
  self.QTEEntrySystem.OnQTEPress:Bind(self, self.OnQTEPress)
  self.QTEEntrySystem.OnQTEVisibilityChange:Bind(self, self.OnQTEVisibilityChange)
  self:SetWidgetLuaBindingValue("AshelyQTEVisibility", UE.ESlateVisibility.Collapsed)
  self:SetPlatform()
end

function c_UMG_QTE_Ashely_Item:OnHidden()
  if not self.BattleFieldModule then
    _SP.Logger.LogWarn("BattleFieldModule is nil")
    return
  end
  self.QTEEntrySystem.OnQTEPercentChange:UnBind()
  self.QTEEntrySystem.OnQTEPress:UnBind()
  self.QTEEntrySystem.OnQTEVisibilityChange:UnBind()
end

function c_UMG_QTE_Ashely_Item:QTE_OnShow()
  self.bInQTE = true
  self:SetWidgetLuaBindingLocalizedText("AshelyBtn_Tip", 1000012128)
  self.QTEComplete = false
  self:SetWidgetLuaBindingValue("AshelyQTEVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayAnimation("QTEAppear")
  self.WidgetBP:PlayAnimation(self.WidgetBP.QTEDecorateLoop, 0, 0)
  self.WidgetBP:PlayAnimation(self.WidgetBP.QTEDecorateLoop2, 0, 0)
end

function c_UMG_QTE_Ashely_Item:QTE_Hide()
  if not self.QTEComplete then
    self:PlayAnimation("QTEComplete")
    self.WidgetBP.NS_QTEParticule_Complete:ActivateSystem(true)
    self.bInQTE = false
    self.QTEComplete = true
  end
end

function c_UMG_QTE_Ashely_Item:QTE_UpdatePercent(percent)
  local PercentVal = percent
  if PercentVal > self.LastQTEPercent then
    self:OnQTEPercentUp()
  end
  self.LastQTEPercent = PercentVal
  if self.QTE_PercentMat then
    self.QTE_PercentMat:SetScalarParameterValue("Percent", PercentVal)
  end
  local Angle = PercentVal * 360
  self.WidgetBP.CanvasPanel_QTE_Pos:SetRenderTransformAngle(Angle)
  if PercentVal >= 1.0 then
    self:QTE_Hide()
  end
end

function c_UMG_QTE_Ashely_Item:OnQTEPercentUp(...)
  if not self.WidgetBP["NS_QTEParticule_Press_" .. self.QTENSIndex] then
    return
  end
  self.WidgetBP["NS_QTEParticule_Press_" .. self.QTENSIndex]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP["NS_QTEParticule_Press_" .. self.QTENSIndex]:ActivateSystem(true)
  local lastIndex = self.QTENSIndex - 3
  if lastIndex < 0 then
    lastIndex = lastIndex + 7
  end
  self.WidgetBP["NS_QTEParticule_Press_" .. lastIndex]:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.QTENSIndex = self.QTENSIndex + 1
  if self.QTENSIndex > 7 then
    self.QTENSIndex = 0
  end
end

function c_UMG_QTE_Ashely_Item:OnQTEPress()
  if self.bInQTE then
    _SP.Logger.LogWithGFrameNumber("c_UMG_QTE_Ashely_Item:OnQTEPress() Play Audio")
    self:PlayAnimation("QTEPress")
  end
end

function c_UMG_QTE_Ashely_Item:OnQTEVisibilityChange(isVisiable)
  if isVisiable then
    self:QTE_OnShow()
  else
    self:SetWidgetLuaBindingValue("AshelyQTEVisibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_QTE_Ashely_Item:QTEAppear_OnAnimationEnd()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if UE.EWorldState.EWS_Fight ~= WorldState then
    self:SetWidgetLuaBindingValue("AshelyQTEVisibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_QTE_Ashely_Item:QTEComplete_OnAnimationEnd()
  self:SetWidgetLuaBindingValue("AshelyQTEVisibility", UE.ESlateVisibility.Collapsed)
  self.QTENSIndex = 0
end

function c_UMG_QTE_Ashely_Item:QTEPress_OnAnimationEnd()
end

function c_UMG_QTE_Ashely_Item:SetPlatform()
  self:SetWidgetLuaBindingValue("AshelyPCVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("AshelyMobileVisibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("AshelPCBtnVisibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("AshelMobileBtnVisibility", UE.ESlateVisibility.Collapsed)
end

return c_UMG_QTE_Ashely_Item
