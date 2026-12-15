local c_UMG_CoffeeMake_Achievement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_Achievement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.StepUISystem = self:GetSubModuleSystem("StepUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_CoffeeMake_Achievement:OnUnInitialize()
  self.StepUISystem = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CoffeeMake_Achievement:OnShow()
end

function c_UMG_CoffeeMake_Achievement:ShowMatch(bMatched, CoffeeIcon)
  local MatchAnimationNameList = {
    "Success_In",
    "Success_Out",
    "Fail_In",
    "Fail_Out"
  }
  for _, AnimationName in ipairs(MatchAnimationNameList) do
    self:StopAnimation(AnimationName)
  end
  if bMatched then
    self:PlayAnimation("Success_In")
    self.PlayingAnimName = "Success_In"
  else
    self:PlayAnimation("Fail_In")
    self.PlayingAnimName = "Fail_In"
  end
  if CoffeeIcon then
    self.IconLoader:LoadIcon(CoffeeIcon, self, self._OnCoffeeIconLoaded)
  end
end

function c_UMG_CoffeeMake_Achievement:OnHidden()
end

function c_UMG_CoffeeMake_Achievement:_OnCoffeeIconLoaded(Texture)
  if Texture and self.WidgetBP.Img_Icon then
    self.WidgetBP.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CoffeeMake_Achievement:Success_In_OnAnimationEnd()
  if self.PlayingAnimName == "Success_In" then
    self:PlayAnimation("Success_Out")
  end
end

function c_UMG_CoffeeMake_Achievement:Fail_In_OnAnimationEnd()
  if self.PlayingAnimName == "Fail_In" then
    self:PlayAnimation("Fail_Out")
  end
end

function c_UMG_CoffeeMake_Achievement:Success_Out_OnAnimationEnd()
end

function c_UMG_CoffeeMake_Achievement:Fail_Out_OnAnimationEnd()
end

return c_UMG_CoffeeMake_Achievement
