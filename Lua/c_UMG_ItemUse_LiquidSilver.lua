local c_UMG_ItemUse_LiquidSilver = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_Base")
local ReactorDisplayConfig = require("Module/CommonSubModule/SubModule_UIController/SMC_Common_UIController")
local Visible = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed

function c_UMG_ItemUse_LiquidSilver:OnInitialize()
  c_UMG_ItemUse_LiquidSilver.Super.OnInitialize(self)
  local ReactorWidget = self.WidgetBP.UMG_ReactorWidget_New
  if ReactorWidget then
    self.ReactorCurrentMaterial = ReactorWidget.Img_ProgressBar:GetDynamicMaterial()
    self.ReactorPreviewMaterial = ReactorWidget.Img_ProgressBar_Pre:GetDynamicMaterial()
    ReactorWidget.Img_ProgressBar_Pre:SetVisibility(Collapsed)
  end
end

function c_UMG_ItemUse_LiquidSilver:OnUnInitialize()
  self.ReactorCurrentMaterial = nil
  self.ReactorPreviewMaterial = nil
  c_UMG_ItemUse_LiquidSilver.Super.OnUnInitialize(self)
end

function c_UMG_ItemUse_LiquidSilver:ResetRuntimeState()
  c_UMG_ItemUse_LiquidSilver.Super.ResetRuntimeState(self)
  self.ReactorDisplayIconPaths = {}
  self.ReactorCurrentPercent = 0
  self.ReactorDisplayStep = nil
end

function c_UMG_ItemUse_LiquidSilver:RefreshReactorPreview()
  local ReactorWidget = self.WidgetBP.UMG_ReactorWidget_New
  local DataSystem = self.DataSystem
  if not (ReactorWidget and DataSystem) or not DataSystem:GetItemData() then
    return
  end
  local ReactorData = DataSystem:GetReactorData()
  local CurrentStep = tonumber(ReactorData.CurrentStep) or 0
  local IsShowRoman = CurrentStep > 0
  ReactorWidget.Img_Number:SetVisibility(IsShowRoman and Visible or Collapsed)
  if IsShowRoman then
    local RomanIconPath = ReactorDisplayConfig.RomanNumIconPaths[CurrentStep]
    if RomanIconPath and "" ~= RomanIconPath then
      self.ReactorDisplayIconPaths.Img_Number = RomanIconPath
      self:LoadIcon(RomanIconPath, self, self.OnReactorIconLoaded, "Img_Number", RomanIconPath)
    end
  else
    self.ReactorDisplayIconPaths.Img_Number = nil
  end
  local ProgressStyleIndex = CurrentStep >= 3 and 3 or CurrentStep >= 1 and 2 or 1
  local ProgressIconPath = ReactorDisplayConfig.ProgressBarIconPaths[ProgressStyleIndex]
  if ProgressIconPath and "" ~= ProgressIconPath then
    self.ReactorDisplayIconPaths.Img_ProgressBar = ProgressIconPath
    self:LoadIcon(ProgressIconPath, self, self.OnReactorIconLoaded, "Img_ProgressBar", ProgressIconPath)
  end
  for Index = 1, 3 do
    local BeanWidget = ReactorWidget["UMGReactorBean0" .. Index]
    if BeanWidget then
      local IsActive = CurrentStep >= Index
      BeanWidget.Img_BlackBean:SetVisibility(IsActive and Collapsed or Visible)
      BeanWidget.Img_LightBean:SetVisibility(IsActive and Visible or Collapsed)
    end
  end
  ReactorWidget.CanvasPanel_Bg_NoWar:SetVisibility(Visible)
  ReactorWidget.CanvasPanel_Bg_War:SetVisibility(Collapsed)
  local CurrentPercent, PreviewPercent = DataSystem:GetReactorPreviewPercents()
  if not CurrentPercent then
    ReactorWidget.Img_ProgressBar_Pre:SetVisibility(Collapsed)
    return
  end
  self.ReactorCurrentPercent = CurrentPercent
  if self.ReactorCurrentMaterial then
    self.ReactorCurrentMaterial:SetScalarParameterValue("LiquidHeight", CurrentPercent)
    self.ReactorCurrentMaterial:SetScalarParameterValue("LiquidAnimateControl", 0)
  end
  if self.ReactorPreviewMaterial then
    local PreLiquidHeight = self.ReactorPreviewMaterial:K2_GetVectorParameterValue("MaskProcess")
    if PreLiquidHeight then
      PreLiquidHeight.R = PreviewPercent
      self.ReactorPreviewMaterial:SetVectorParameterValue("MaskProcess", PreLiquidHeight)
    end
    ReactorWidget.Img_ProgressBar_Pre:SetVisibility(Visible)
  else
    ReactorWidget.Img_ProgressBar_Pre:SetVisibility(Collapsed)
  end
  local PreviousStep = self.ReactorDisplayStep
  self.ReactorDisplayStep = CurrentStep
  if PreviousStep and CurrentStep > PreviousStep then
    local AnimationName = "Activate_Lv" .. CurrentStep
    if ReactorWidget[AnimationName] then
      self:StopReactorStateAnimation()
      self.ReactorStateAnimationName = AnimationName
      ReactorWidget:PlayAnimation(ReactorWidget[AnimationName])
    end
  end
end

function c_UMG_ItemUse_LiquidSilver:StopReactorStateAnimation()
  local ReactorWidget = self.WidgetBP and self.WidgetBP.UMG_ReactorWidget_New
  local AnimationName = self.ReactorStateAnimationName
  if ReactorWidget and AnimationName and ReactorWidget[AnimationName] then
    ReactorWidget:StopAnimation(ReactorWidget[AnimationName])
    ReactorWidget:SetAnimationCurrentTime(ReactorWidget[AnimationName], 0)
  end
  self.ReactorStateAnimationName = nil
end

function c_UMG_ItemUse_LiquidSilver:OnRefreshContent()
  c_UMG_ItemUse_LiquidSilver.Super.OnRefreshContent(self)
  local ReactorWidget = self.WidgetBP.UMG_ReactorWidget_New
  if ReactorWidget then
    ReactorWidget:SetVisibility(Visible)
  end
  self:RefreshReactorPreview()
end

function c_UMG_ItemUse_LiquidSilver:StopAllRoleEffects()
  c_UMG_ItemUse_LiquidSilver.Super.StopAllRoleEffects(self)
  self:StopReactorStateAnimation()
end

function c_UMG_ItemUse_LiquidSilver:IsPlayingSuccessEffect()
  local ReactorWidget = self.WidgetBP.UMG_ReactorWidget_New
  local AnimationName = self.ReactorStateAnimationName
  return nil ~= ReactorWidget and nil ~= AnimationName and ReactorWidget:IsAnimationPlaying(ReactorWidget[AnimationName]) or c_UMG_ItemUse_LiquidSilver.Super.IsPlayingSuccessEffect(self)
end

function c_UMG_ItemUse_LiquidSilver:OnConfirm()
  local ReactorData = self.DataSystem:GetReactorData()
  local SumValue = tonumber(ReactorData.SumValue) or 0
  local MaxElement = tonumber(ReactorData.MaxElement) or 0
  if MaxElement > 0 and SumValue >= MaxElement - 0.01 then
    self.DataSystem:OpenLimitConfirmDialog({
      ContentID = 1019900007,
      LuaObject = self,
      ConfirmCallBack = self.UseItem,
      CancelCallBack = self.OnClickCancel
    })
    return
  end
  self:UseItem()
end

function c_UMG_ItemUse_LiquidSilver:OnReactorIconLoaded(Material, WidgetName, IconPath)
  if not (Material and self.ReactorDisplayIconPaths) or self.ReactorDisplayIconPaths[WidgetName] ~= IconPath then
    return
  end
  local ReactorWidget = self.WidgetBP and self.WidgetBP.UMG_ReactorWidget_New
  local TargetWidget = ReactorWidget and ReactorWidget[WidgetName]
  if not TargetWidget then
    return
  end
  TargetWidget:SetBrushFromMaterial(Material)
  if "Img_ProgressBar" == WidgetName then
    self.ReactorCurrentMaterial = TargetWidget:GetDynamicMaterial()
    if self.ReactorCurrentMaterial then
      self.ReactorCurrentMaterial:SetScalarParameterValue("LiquidHeight", self.ReactorCurrentPercent or 0)
      self.ReactorCurrentMaterial:SetScalarParameterValue("LiquidAnimateControl", 0)
    end
  end
end

return c_UMG_ItemUse_LiquidSilver
