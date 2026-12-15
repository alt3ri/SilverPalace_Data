local c_UMG_Scenario_Video_Subtitles = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")

function c_UMG_Scenario_Video_Subtitles:GetScenarioUILayoutDefinition()
  return false
end

function c_UMG_Scenario_Video_Subtitles:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Video_Subtitles_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.OpenGeneration = 0
  self.DynamicSkipBlockActive = false
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:OnInitialize")
end

function c_UMG_Scenario_Video_Subtitles:OnUnInitialize()
  self:ReleaseDynamicSkipBlock()
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:OnUnInitialize")
end

function c_UMG_Scenario_Video_Subtitles:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:OnShow")
end

function c_UMG_Scenario_Video_Subtitles:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:OnHidden")
end

function c_UMG_Scenario_Video_Subtitles:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:OnOpenScenarioWidget")
  self.OpenGeneration = (self.OpenGeneration or 0) + 1
  local Generation = self.OpenGeneration
  self:AcquireDynamicSkipBlock()
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.WidgetBP.Panel_BG then
      self.WidgetBP.Panel_BG:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if self.WidgetBP.Image_BG_Black then
      self.WidgetBP.Image_BG_Black:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      if OpenData.Content1Position and OpenData.Content1Position ~= "" then
        local ContentPositionParam = OpenData.Content1Position
        self:SetContentPosition(ContentPositionParam)
      end
      if self.WidgetBP.Txt_Video_Subtitles then
        if OpenData.Content1 and "" ~= OpenData.Content1 then
          self:SetWidgetLuaBindingScenarioLocalized("Txt_Video_Subtitles_Text", tonumber(OpenData.Content1))
        end
        if OpenData.ShrinkWrapWidth and "" ~= OpenData.ShrinkWrapWidth and self.WidgetBP.Txt_Video_Subtitles then
          local ShrinkWrapWidth = tonumber(OpenData.ShrinkWrapWidth)
          self.WidgetBP.Txt_Video_Subtitles:SetShrinkWrapWidth(ShrinkWrapWidth)
        end
      end
      if OpenData.BGPosition and "" ~= OpenData.BGPosition then
        local BGPositionParam = OpenData.BGPosition
        self:SetBGPosition(BGPositionParam)
      end
      if OpenData.BGTexturePath and "" ~= OpenData.BGTexturePath then
        if self.WidgetBP.Img_Icon then
          _SP.LoadManager:AsyncLoadAsset(OpenData.BGTexturePath, self, self.OnLoadIcon, {
            self.WidgetBP.Img_Icon,
            Generation
          }, "Scenario")
        else
          _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:OnOpenScenarioWidget() Img_Icon is nil")
        end
      else
        self:PlayCommonIn(Generation)
      end
    else
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      self:ReleaseDynamicSkipBlock()
    end
  end
end

function c_UMG_Scenario_Video_Subtitles:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:CloseScenarioWidget")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
    if self.WidgetBP.Common_Out then
      local AnimEndTime = self.WidgetBP.Common_Out:GetEndTime()
      local Generation = self.OpenGeneration
      self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.AnimCommonOutPlayEnd, {Generation})
      self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
    else
      self:AnimCommonOutPlayEnd()
    end
  end
end

function c_UMG_Scenario_Video_Subtitles:AnimCommonOutPlayEnd(Generation)
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:AnimCommonOutPlayEnd")
  if nil ~= Generation and Generation ~= self.OpenGeneration then
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:ReleaseDynamicSkipBlock()
end

function c_UMG_Scenario_Video_Subtitles:AcquireDynamicSkipBlock()
  if self.DynamicSkipBlockActive then
    return
  end
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.PushDynamicSkipBlock then
    ScenarioUISys:PushDynamicSkipBlock(self)
    self.DynamicSkipBlockActive = true
  end
end

function c_UMG_Scenario_Video_Subtitles:ReleaseDynamicSkipBlock()
  if not self.DynamicSkipBlockActive then
    return
  end
  local ScenarioUISys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.ScenarioUISys
  if ScenarioUISys and ScenarioUISys.PopDynamicSkipBlock then
    ScenarioUISys:PopDynamicSkipBlock(self)
  end
  self.DynamicSkipBlockActive = false
end

function c_UMG_Scenario_Video_Subtitles:PlayCommonIn(Generation)
  if nil ~= Generation and Generation ~= self.OpenGeneration then
    return
  end
  if self.WidgetBP and self.WidgetBP:IsValid() and self.WidgetBP.Common_In then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_Scenario_Video_Subtitles:SetBGPosition(InPositionParam)
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    local Widget_Img_Icon = self.WidgetBP.Img_Icon_1
    if Widget_Img_Icon and PositionArr and PositionArr[1] and PositionArr[2] then
      local Img_Icon_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_Img_Icon)
      if Img_Icon_Slot then
        Img_Icon_Slot:SetPosition(UE.FVector2D(PositionArr[1], PositionArr[2]))
      else
        _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:SetPosition - Img_Icon_Slot is nil")
      end
    else
      _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:SetPosition - self.WidgetBP.Img_Icon is nil")
    end
  end
end

function c_UMG_Scenario_Video_Subtitles:SetContentPosition(InPositionParam)
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:SetContentPosition")
  if InPositionParam and "" ~= InPositionParam then
    local PositionArr = _SP.SPUtil.split(InPositionParam, ",")
    local Widget_Txt_Video_Subtitles = self.WidgetBP.Txt_Video_Subtitles
    if Widget_Txt_Video_Subtitles and PositionArr and PositionArr[1] and PositionArr[2] then
      local Txt_Video_Subtitles_Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget_Txt_Video_Subtitles)
      if Txt_Video_Subtitles_Slot then
        Txt_Video_Subtitles_Slot:SetPosition(UE.FVector2D(PositionArr[1], PositionArr[2]))
      else
        _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:SetPosition - Txt_Video_Subtitles_Slot is nil")
      end
    else
      _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:SetPosition - self.WidgetBP.Txt_Video_Subtitles is nil")
    end
  end
end

function c_UMG_Scenario_Video_Subtitles:OnLoadIcon(DeleID, IconObject, ImgWidget, Generation, ErrorCode)
  _SP.Logger.Log("c_UMG_Scenario_Video_Subtitles:OnLoadIcon")
  _SP.LoadManager:ReleaseLoadHandle(DeleID)
  if Generation ~= self.OpenGeneration then
    return
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:OnLoadIcon load failed, ErrorCode=%s", tostring(ErrorCode))
    return
  end
  if IconObject and ImgWidget and ImgWidget:IsValid() then
    ImgWidget:SetBrushFromTexture(IconObject)
  else
    _SP.Logger.LogError("c_UMG_Scenario_Video_Subtitles:OnLoadIcon IconObject or ImgWidget is nil")
    return
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.WidgetBP.Panel_BG then
    self.WidgetBP.Panel_BG:SetVisibility(UE.ESlateVisibility.Visible)
  end
  if self.WidgetBP.Image_BG_Black then
    self.WidgetBP.Image_BG_Black:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self:PlayCommonIn(Generation)
end

return c_UMG_Scenario_Video_Subtitles
