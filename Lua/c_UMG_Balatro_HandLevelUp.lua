local Func = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterGameplay.ChallengeEndlessContent.lt_WP_WPG_EndlessStageData").Func
local c_UMG_Balatro_HandLevelUp = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_HandLevelUp:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Calculation_Text_Chips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Calculation_Text_Mult_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Balatro_HandLevelUp:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Balatro_HandLevelUp:OnShow()
  self.BindShowUpUMG = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ShowNewHandLevelEvent, self, self.OnShowUpUMG)
  self.BindSetNewHand = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnSetNewHandLevelEvent, self, self.OnSetNewHand)
  self:PlayAnimation("LevelUp_In")
end

function c_UMG_Balatro_HandLevelUp:OnHidden()
  self:PlayAnimation("LevelUp_Out")
  self.WidgetBP.UMG_Upgrade:PlayAnimation(self.WidgetBP.UMG_Upgrade.ResetAnim)
  if self.BindShowUpUMG then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindShowUpUMG)
    self.BindShowUpUMG = nil
  end
  if self.BindSetNewHand then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindSetNewHand)
    self.BindSetNewHand = nil
  end
end

function c_UMG_Balatro_HandLevelUp:SetHandLevelUp(handTypeEnum, addLevel, planetType)
  self.HandTypeEnum = handTypeEnum
  local handConfig = self.ParentSubModule:GetHandCfgs(handTypeEnum)
  if handConfig then
    local handName = _SP.MultiLanguageManager:GetLanguageTransData(handConfig.CaseName)
    local handLv = self.ParentSubModule:GetHandLevel(handTypeEnum) - addLevel
    local handLvText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000031), handLv)
    self.WidgetBinding.Text_Hand_Text = handName .. " " .. handLvText
    local baseChips = handConfig.Score + handConfig.GrowthScore * (handLv - 1)
    local baseMult = handConfig.Rate + handConfig.GrowthRate * (handLv - 1)
    self.WidgetBinding.Calculation_Text_Chips_Text = baseChips
    self.WidgetBinding.Calculation_Text_Mult_Text = baseMult
    self.WidgetBinding.Text_Level_Text = handName .. " " .. handLvText
  end
  local PlanetIconName = self.ParentSubModule:GetPlanetIconName(planetType)
  if PlanetIconName then
    self.IconLoader:LoadIcon(PlanetIconName, self, self.LoadIcon)
  end
end

function c_UMG_Balatro_HandLevelUp:LoadIcon(Image)
  if not Image then
    return
  end
  local IconWidget = self.WidgetBP.Icon_Planet:GetDynamicMaterial()
  if IconWidget then
    IconWidget:SetTextureParameterValue("BaseColorTexture", Image)
  end
end

function c_UMG_Balatro_HandLevelUp:OnShowUpUMG()
  self.WidgetBP.UMG_Upgrade:PlayAnimation("LevelUp_In")
end

function c_UMG_Balatro_HandLevelUp:OnSetNewHand()
  local handConfig = self.ParentSubModule:GetHandCfgs(self.HandTypeEnum)
  if handConfig then
    local handName = _SP.MultiLanguageManager:GetLanguageTransData(handConfig.CaseName)
    local handLv = self.ParentSubModule:GetHandLevel(self.HandTypeEnum)
    local handLvText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000031), handLv)
    self.WidgetBinding.Text_Hand_Text = handName .. " " .. handLvText
    local baseChips = handConfig.Score + handConfig.GrowthScore * (handLv - 1)
    local baseMult = handConfig.Rate + handConfig.GrowthRate * (handLv - 1)
    self.WidgetBinding.Calculation_Text_Chips_Text = baseChips
    self.WidgetBinding.Calculation_Text_Mult_Text = baseMult
    self.WidgetBinding.Text_Level_Text = handName .. " " .. handLvText
  end
end

return c_UMG_Balatro_HandLevelUp
