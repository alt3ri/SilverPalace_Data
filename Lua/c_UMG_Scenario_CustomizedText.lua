local c_UMG_Scenario_CustomizedText = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_CustomizedText:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_7_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_1_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_2_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_3_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_4_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_5_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_6_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_7_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_4_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_5_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_6_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_7_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_1_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_2_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_3_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_4_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_5_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_6_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_7_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType
  }
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:OnInitialize")
end

function c_UMG_Scenario_CustomizedText:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:OnShow")
end

function c_UMG_Scenario_CustomizedText:OnHidden()
  if not self.ScenarioUILayoutClosing then
    self:SetScenarioUILayout(nil)
  end
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:OnHidden")
end

function c_UMG_Scenario_CustomizedText:OnUnInitialize()
  self:ClearScenario3DOutTimer()
  self.Scenario3DOpenGeneration = (self.Scenario3DOpenGeneration or 0) + 1
  self.Opened3DUIInstanceID = nil
  self.bOpenedAs3DUI = nil
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:OnUnInitialize")
  c_UMG_Scenario_CustomizedText.Super.OnUnInitialize(self)
end

function c_UMG_Scenario_CustomizedText:OnOpenScenarioWidget(OpenData, UIInstanceID)
  self:ClearScenario3DOutTimer()
  local bIs3DUI = OpenData and not not OpenData.bIs3DUI
  if bIs3DUI or self.bOpenedAs3DUI then
    self.Scenario3DOpenGeneration = (self.Scenario3DOpenGeneration or 0) + 1
  end
  self.bOpenedAs3DUI = bIs3DUI
  self.Opened3DUIInstanceID = self.bOpenedAs3DUI and UIInstanceID or nil
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:OnOpenScenarioWidget")
  if OpenData then
    if (self.WidgetName == "UMG_Drifting_Words_10" or self.WidgetName == "UMG_Drifting_Words_11") and not OpenData.bIs3DUI then
      _SP.Logger.Log("c_UMG_Scenario_CustomizedText:AddWidgetToLayer, WidgetName is UMG_Drifting_Words_10 or UMG_Drifting_Words_11")
      local WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault
      if self.ScenarioUILayout and self.WidgetInfo and self.WidgetInfo.WindowLayer and self.WidgetInfo.WindowLayer > 0 then
        WindowLayer = self.WidgetInfo.WindowLayer
      end
      _SP.UIManager.UIManager:AddWidgetToLayer(WindowLayer, self.ControllerID, 0)
    end
    self:InitText(OpenData)
    if OpenData.Content1Position then
      local PositionParam = OpenData.Content1Position
      self:SetPosition(PositionParam)
    end
    if OpenData.BGVisible ~= nil and (OpenData.BGVisible == "false" or OpenData.BGVisible == "False") and self.WidgetBP and self.WidgetBP.Img_Bg then
      self.WidgetBP.Img_Bg:SetVisibility(UE.ESlateVisibility.Hidden)
    end
  end
  if not OpenData or not OpenData.bIs3DUI then
    if self.WidgetBP then
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    end
  else
    _SP.Logger.Log("c_UMG_Scenario_CustomizedText:OnOpenScenarioWidget - bIs3DUI, skip Common_In animation")
  end
end

function c_UMG_Scenario_CustomizedText:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:CloseScenarioWidget")
  if self.bOpenedAs3DUI then
    local UIInstanceID = self.Opened3DUIInstanceID
    if not UIInstanceID or self.Scenario3DOutTimer then
      return
    end
    local Widget = self.WidgetBP
    local OutAnimation = self:Is3DUIAttached(UIInstanceID) and Widget and Widget:IsValid() and Widget.Common_Out
    local OutTime = OutAnimation and OutAnimation:GetEndTime()
    if OutTime and OutTime > 0 then
      Widget:StopAllAnimations()
      self.Scenario3DOutTimer = self.ViewModel:StartTimer_Callback(OutTime, self, self.OnScenario3DOutFinished, {UIInstanceID})
      Widget:PlayAnimation(OutAnimation)
    else
      self:OnScenario3DOutFinished(UIInstanceID)
    end
    return
  end
  if self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, table.pack(self.Scenario3DOpenGeneration))
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  end
end

function c_UMG_Scenario_CustomizedText:ClearScenario3DOutTimer()
  if self.Scenario3DOutTimer then
    self.ViewModel:ClearTimer(self.Scenario3DOutTimer)
    self.Scenario3DOutTimer = nil
    if self.WidgetBP and self.WidgetBP:IsValid() then
      self.WidgetBP:StopAllAnimations()
    end
  end
end

function c_UMG_Scenario_CustomizedText:OnScenario3DOutFinished(UIInstanceID)
  if self.Opened3DUIInstanceID == UIInstanceID then
    self.Scenario3DOutTimer = nil
    self.Opened3DUIInstanceID = nil
    self:Destroy3DUI(UIInstanceID)
  end
end

function c_UMG_Scenario_CustomizedText:AnimCommonOutPlayEnd(Generation)
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:AnimCommonOutPlayEnd")
  if Generation == self.Scenario3DOpenGeneration and not self.bOpenedAs3DUI and self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_CustomizedText:SetPosition(InPositionParam)
  if not InPositionParam or "" == InPositionParam then
    return
  end
  if not self.WidgetBP or not self.WidgetBP.Overlay_Text_Content then
    _SP.Logger.LogWarn("c_UMG_Scenario_CustomizedText:SetPosition - WidgetBP or Overlay_Text_Content is nil")
    return
  end
  local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
  local PositionX = PositionArr and tonumber(PositionArr[1])
  local PositionY = PositionArr and tonumber(PositionArr[2])
  if not PositionX or not PositionY then
    _SP.Logger.Log("c_UMG_Scenario_CustomizedText:SetPosition - Content1Position is invalid")
    return
  end
  local Widget_Overlay_Text_Content = self.WidgetBP.Overlay_Text_Content
  local TextContentSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_Overlay_Text_Content)
  if not TextContentSlot then
    _SP.Logger.Log("c_UMG_Scenario_CustomizedText:SetPosition - TextContentSlot is nil")
    return
  end
  self:PrepareScenarioUILayoutUpdate()
  TextContentSlot:SetPosition(UE.FVector2D(PositionX, PositionY))
  if self.ScenarioUILayout and not self.bScenarioUILayout3DUI then
    self:RequestScenarioUILayout()
    return
  end
  self.WidgetBP:ForceLayoutPrepass()
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  if not ViewportScale or ViewportScale <= 0 then
    _SP.Logger.Log("c_UMG_Scenario_CustomizedText:SetPosition - ViewportScale is invalid")
    return
  end
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld()) / ViewportScale
  if not ViewportSize or ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
    _SP.Logger.Log("c_UMG_Scenario_CustomizedText:SetPosition - ViewportSize is invalid")
    return
  end
  local TextContentSize = TextContentSlot:GetSize()
  local TextContentAlignment = TextContentSlot:GetAlignment()
  local ScreenEdgeMargin = 15
  local ViewportCenterX = ViewportSize.X * 0.5
  local ViewportCenterY = ViewportSize.Y * 0.5
  local MinPositionX = ScreenEdgeMargin - ViewportCenterX + TextContentSize.X * TextContentAlignment.X
  local MinPositionY = ScreenEdgeMargin - ViewportCenterY + TextContentSize.Y * TextContentAlignment.Y
  local MaxPositionX = math.max(MinPositionX, ViewportCenterX - ScreenEdgeMargin - TextContentSize.X + TextContentSize.X * TextContentAlignment.X)
  local MaxPositionY = math.max(MinPositionY, ViewportCenterY - ScreenEdgeMargin - TextContentSize.Y + TextContentSize.Y * TextContentAlignment.Y)
  local ClampedPositionX = math.min(math.max(PositionX, MinPositionX), MaxPositionX)
  local ClampedPositionY = math.min(math.max(PositionY, MinPositionY), MaxPositionY)
  if ClampedPositionX == PositionX and ClampedPositionY == PositionY then
    return
  end
  TextContentSlot:SetPosition(UE.FVector2D(ClampedPositionX, ClampedPositionY))
end

function c_UMG_Scenario_CustomizedText:InitText(InOpenData)
  self:PrepareScenarioUILayoutUpdate()
  self:RequestScenarioUILayout()
  _SP.Logger.Log("c_UMG_Scenario_CustomizedText:InitText")
  if self.WidgetBP then
    for i = 1, 7 do
      if InOpenData["Content" .. i] and InOpenData["Content" .. i] ~= "" then
        if InOpenData.FontSize and "" ~= InOpenData.FontSize and self.WidgetBP["Txt_" .. i] then
          local FontStyle = self.WidgetBP["Txt_" .. i].Font
          if FontStyle then
            FontStyle.Size = tonumber(InOpenData.FontSize)
            self.WidgetBP["Txt_" .. i]:SetFont(FontStyle)
          end
        end
        if InOpenData.ShrinkWrapWidth and "" ~= InOpenData.ShrinkWrapWidth and self.WidgetBP["Txt_" .. i] then
          local ShrinkWrapWidth = tonumber(InOpenData.ShrinkWrapWidth)
          self.WidgetBP["Txt_" .. i]:SetShrinkWrapWidth(ShrinkWrapWidth)
        end
        local TxtId = InOpenData["Content" .. i]
        local VmVarName = "Txt_" .. tostring(i) .. "_Text"
        self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, VmVarName, tonumber(TxtId))
      elseif self.WidgetBP["Txt_" .. i] then
        self.WidgetBP["Txt_" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Scenario_CustomizedText:GetScenarioUILayoutDefinition()
  if not self.WidgetBP or not self.WidgetBP.Overlay_Text_Content then
    return nil
  end
  local TextWidgets = {}
  for Index = 1, 7 do
    local TextWidget = self.WidgetBP["Txt_" .. Index]
    if TextWidget then
      TextWidgets[#TextWidgets + 1] = TextWidget
    end
  end
  return {
    Role = "Content",
    Widgets = {
      self.WidgetBP.Overlay_Text_Content
    },
    MeasureWidgets = TextWidgets
  }
end

return c_UMG_Scenario_CustomizedText
