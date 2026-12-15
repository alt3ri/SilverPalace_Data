local c_UMG_CoffeeMake_CountDown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_CountDown:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Countdown_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_CoffeeMake_CountDown:OnUnInitialize()
end

function c_UMG_CoffeeMake_CountDown:OnShow()
end

function c_UMG_CoffeeMake_CountDown:OnHidden()
end

function c_UMG_CoffeeMake_CountDown:ShowTimeUp(LuaObject, Callback)
  _SP.Logger.Log("c_UMG_CoffeeMake_CountDown:ShowTimeUp")
  if LuaObject and Callback then
    self.OnTimeUpAnimFinishDelegate = _SP.DeclarationUtil.LuaDelegate()
    self.OnTimeUpAnimFinishDelegate:Bind(LuaObject, Callback)
  end
  self:PlayAnimation("CountDown_In")
  self:SetWidgetLuaBindingLocalizedText("Text_Countdown_Text", 1890210214)
end

function c_UMG_CoffeeMake_CountDown:ShowPreCountDown(LuaObject, Callback)
  _SP.Logger.Log("c_UMG_CoffeeMake_CountDown:ShowPreCountDown")
  if LuaObject and Callback then
    self.OnTimeUpAnimFinishDelegate = _SP.DeclarationUtil.LuaDelegate()
    self.OnTimeUpAnimFinishDelegate:Bind(LuaObject, Callback)
  end
  self:PlayAnimation("CountDown_In")
  self:SetWidgetLuaBindingLocalizedText("Text_Countdown_Text", 1890210159)
end

function c_UMG_CoffeeMake_CountDown:CountDown_In_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_CoffeeMake_CountDown:CountDown_In_OnAnimationEnd")
  self:PlayAnimation("CountDown_Out")
end

function c_UMG_CoffeeMake_CountDown:CountDown_Out_OnAnimationEnd()
  _SP.Logger.Log("c_UMG_CoffeeMake_CountDown:CountDown_Out_OnAnimationEnd")
  if self.OnTimeUpAnimFinishDelegate then
    self.OnTimeUpAnimFinishDelegate:ExecuteIfBind()
    self.OnTimeUpAnimFinishDelegate = nil
  end
  self.ParentSubModule:CloseWidget(self.WidgetName)
end

return c_UMG_CoffeeMake_CountDown
