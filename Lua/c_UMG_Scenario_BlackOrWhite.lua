local c_UMG_Scenario_BlackOrWhite = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")
local ControllerBase = require(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_BlackOrWhite:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_BlackOrWhite:OnInitialize")
  self.EnterRate = 1
  self.ExitRate = 1
end

function c_UMG_Scenario_BlackOrWhite:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_BlackOrWhite:OnUnInitialize")
  self.CurrentEnterAnimation = nil
  self.LastExitAnimationName = nil
end

function c_UMG_Scenario_BlackOrWhite:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_BlackOrWhite:OnShow")
  local ExitAnimationName = self.LastExitAnimationName
  self.LastExitAnimationName = nil
  if ExitAnimationName then
    self:StopUserWidgetAnimation(self.WidgetBP, ExitAnimationName)
  end
end

function c_UMG_Scenario_BlackOrWhite:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_BlackOrWhite:OnOpenScenarioWidget")
  self.ExitRate = 1
  local ExitRateValue = OpenData and OpenData.ExitRate
  if nil ~= ExitRateValue and "" ~= ExitRateValue then
    local ExitRate = tonumber(ExitRateValue)
    if ExitRate and ExitRate >= 1 and ExitRate <= 5 and 0 == ExitRate % 1 then
      self.ExitRate = ExitRate
    else
      _SP.Logger.LogError("c_UMG_Scenario_BlackOrWhite:OnOpenScenarioWidget invalid ExitRate=%s; using 1", tostring(ExitRateValue))
    end
  end
  if OpenData and OpenData.BlackOrWhite and "" ~= OpenData.BlackOrWhite then
    self.BlackOrWhite = OpenData.BlackOrWhite
    if self.WidgetBP.Overlay_White and self.WidgetBP.Overlay_Black then
      if self.BlackOrWhite == "white" or self.BlackOrWhite == "White" then
        self.WidgetBP.Overlay_White:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.Overlay_Black:SetVisibility(UE.ESlateVisibility.Collapsed)
      elseif self.BlackOrWhite == "black" or self.BlackOrWhite == "Black" then
        self.WidgetBP.Overlay_White:SetVisibility(UE.ESlateVisibility.Collapsed)
        self.WidgetBP.Overlay_Black:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        _SP.Logger.LogError("c_UMG_Scenario_BossName:OnOpenScenarioWidget() BlackOrWhite param is wrong")
      end
    end
    if OpenData.EnterRate and "" ~= OpenData.EnterRate then
      local EnterRateTemp = tonumber(OpenData.EnterRate)
      if 1 == EnterRateTemp or 2 == EnterRateTemp or 3 == EnterRateTemp or 4 == EnterRateTemp or 5 == EnterRateTemp then
        self.EnterRate = EnterRateTemp
      else
        _SP.Logger.LogError("c_UMG_Scenario_BossName:OnOpenScenarioWidget() EnterRateTemp is nil")
      end
    end
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local EnterAnimation = self.WidgetBP["Common_In_0" .. self.EnterRate]
    if EnterAnimation then
      if self.CurrentEnterAnimation and self.CurrentEnterAnimation ~= EnterAnimation then
        self.WidgetBP:StopAnimation(self.CurrentEnterAnimation)
      end
      self.CurrentEnterAnimation = EnterAnimation
      self.WidgetBP:PlayAnimation(EnterAnimation)
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_BossName:OnOpenScenarioWidget() Img_FancyText is nil")
  end
end

function c_UMG_Scenario_BlackOrWhite:PlayCommonInOutRootAnimation(AnimationName, NumLoopsToPlay, Generation)
  if "Common_Out" ~= AnimationName then
    return ControllerBase.PlayCommonInOutRootAnimation(self, AnimationName, NumLoopsToPlay, Generation)
  end
  local ExitAnimationName = string.format("Common_Out_%02d", self.ExitRate)
  if not self.WidgetBP or not self.WidgetBP[ExitAnimationName] then
    _SP.Logger.LogError("c_UMG_Scenario_BlackOrWhite:PlayCommonInOutRootAnimation missing animation %s (ExitRate=%d)", ExitAnimationName, self.ExitRate)
    return false
  end
  local bPlaySuccess = self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = ExitAnimationName,
    EventName = "Common_Out_OnAnimationEnd",
    AnimationGeneration = Generation
  })
  if true ~= bPlaySuccess then
    _SP.Logger.LogError("c_UMG_Scenario_BlackOrWhite:PlayCommonInOutRootAnimation failed to play %s (ExitRate=%d)", ExitAnimationName, self.ExitRate)
    return false
  end
  self.LastExitAnimationName = ExitAnimationName
  return true
end

function c_UMG_Scenario_BlackOrWhite:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_BlackOrWhite:CloseScenarioWidget")
end

function c_UMG_Scenario_BlackOrWhite:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_BlackOrWhite:OnHidden")
  local EnterAnimation = self.CurrentEnterAnimation
  self.CurrentEnterAnimation = nil
  if EnterAnimation and self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP:StopAnimation(EnterAnimation)
  end
end

return c_UMG_Scenario_BlackOrWhite
