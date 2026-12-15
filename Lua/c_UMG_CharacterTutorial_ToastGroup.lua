local c_UMG_CharacterTutorial_ToastGroup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTutorial_ToastGroup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Current_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.CharacterTutorialUISystem
  self._inAnimationHandleID = self:RegisterCommonInAnimationEndDelegate(self, self._OnCommonInAnimationEnd)
end

function c_UMG_CharacterTutorial_ToastGroup:OnUnInitialize()
  if self._inAnimationHandleID then
    self:UnRegisterCommonInAnimationEndDelegate(self._inAnimationHandleID)
    self._inAnimationHandleID = nil
  end
end

function c_UMG_CharacterTutorial_ToastGroup:OnShow()
  self:InitStaticTrans()
  self.UISystem:UpdateToastActive(true)
end

function c_UMG_CharacterTutorial_ToastGroup:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Text_Current_Text", 1863000005)
end

function c_UMG_CharacterTutorial_ToastGroup:OnHidden()
  self.UISystem:UpdateToastActive(false)
end

function c_UMG_CharacterTutorial_ToastGroup:_OnCommonInAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterTutorial_ToastGroup
