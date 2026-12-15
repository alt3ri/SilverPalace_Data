local c_UMG_Scenario_BossName = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_BossName:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Drifting_Words_9_Txt_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.Log("c_UMG_Scenario_BossName:OnInitialize")
end

function c_UMG_Scenario_BossName:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_BossName:OnUnInitialize")
end

function c_UMG_Scenario_BossName:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_BossName:OnShow")
end

function c_UMG_Scenario_BossName:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_BossName:OnOpenScenarioWidget")
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      if OpenData.TexturePath and OpenData.TexturePath ~= "" then
        if self.WidgetBP.Img_FancyText then
          _SP.LoadManager:AsyncLoadAsset(OpenData.TexturePath, self, self.OnLoadIcon, {
            self.WidgetBP.Img_FancyText
          }, "Scenario")
        else
          _SP.Logger.LogError("c_UMG_Scenario_BossName:OnOpenScenarioWidget() Img_FancyText is nil")
        end
      end
      if OpenData.Content1Position and "" ~= OpenData.Content1Position then
        local PositionParam = OpenData.Content1Position
        self:SetPosition(PositionParam)
      end
      if self.WidgetBP.UMG_Drifting_Words_9 and OpenData.BossName and "" ~= OpenData.BossName then
        self:SetWidgetLuaBindingScenarioLocalized("UMG_Drifting_Words_9_Txt_1_Text", tonumber(OpenData.BossName))
      end
    end
  end
end

function c_UMG_Scenario_BossName:SetPosition(InPositionParam)
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    local Widget_Panel_Text = self.WidgetBP.Panel_Text
    if Widget_Panel_Text and PositionArr and PositionArr[1] and PositionArr[2] then
      local Panel_Text_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_Panel_Text)
      if Panel_Text_Slot then
        Panel_Text_Slot:SetPosition(UE.FVector2D(PositionArr[1], PositionArr[2]))
      else
        _SP.Logger.LogError("c_UMG_Scenario_BossName:SetPosition - Panel_Text_Slot is nil")
      end
    else
      _SP.Logger.LogError("c_UMG_Scenario_BossName:SetPosition - self.WidgetBP.Panel_Text is nil")
    end
  end
end

function c_UMG_Scenario_BossName:OnLoadIcon(DeleID, IconObject, ImgWidget, ErrorCode)
  _SP.Logger.Log("c_UMG_Scenario_BossName:OnLoadIcon")
  _SP.LoadManager:ReleaseLoadHandle(DeleID)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_Scenario_BossName:OnLoadIcon load failed, ErrorCode=%s", tostring(ErrorCode))
    return
  end
  if IconObject and ImgWidget and ImgWidget:IsValid() then
    local BossNameMaterial = ImgWidget:GetDynamicMaterial()
    if BossNameMaterial then
      BossNameMaterial:SetTextureParameterValue("BaseColorTexture", IconObject)
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_BossName:OnLoadIcon IconObject or ImgWidget is nil")
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.Common_In then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
    end
    if self.WidgetBP.UMG_Drifting_Words_9 and self.WidgetBP.UMG_Drifting_Words_9.Common_In_BossName then
      self.WidgetBP.UMG_Drifting_Words_9:PlayAnimation(self.WidgetBP.UMG_Drifting_Words_9.Common_In_BossName)
    end
  end
end

function c_UMG_Scenario_BossName:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_BossName:CloseScenarioWidget")
  if self.WidgetBP then
    self.WidgetBP:StopAllAnimations()
    local AnimEndTime = 0.3
    if self.WidgetBP.Common_Out then
      AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    end
    self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {})
  end
end

function c_UMG_Scenario_BossName:AnimCommonOutPlayEnd()
  _SP.Logger.Log("c_UMG_Scenario_BossName:AnimCommonOutPlayEnd")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Scenario_BossName:OnHidden()
end

return c_UMG_Scenario_BossName
