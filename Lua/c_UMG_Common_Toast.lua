local c_UMG_Common_Toast = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Toast:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ToastText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.popupSystem = self.ParentSubModule.SubSystems.PopupSystem
  self.popupSystem.OnPlayFadeOut:Bind(self, self.PlayFadeOut)
end

function c_UMG_Common_Toast:OnUnInitialize()
  self.popupSystem.OnPlayFadeOut:UnBind()
end

function c_UMG_Common_Toast:OnShow()
end

function c_UMG_Common_Toast:SetContent(Content, index)
  if not self.popupSystem then
    return
  end
  self.index = index
  self.popupSystem.isFadeOut[self.index] = false
  self:SetWidgetLuaBindingValue("ToastText", Content)
  self:PlayAnimation("Common_In")
end

function c_UMG_Common_Toast:ShowContent(args, index)
  if not self.popupSystem then
    return
  end
  self.index = index
  self.popupSystem.isFadeOut[self.index] = false
  local ContentID = args.ContentID
  local localizeMark = args.LocalizeMark
  local others = args.others or {}
  _SP.Logger.LogWithGFrameNumber("c_UMG_Common_Toast:ShowContent ContentID : %s", tostring(ContentID))
  self:SetWidgetLuaBindingLocalizedText("ToastText", ContentID, localizeMark, table.unpack(others))
  self:PlayAnimation("Common_In")
end

function c_UMG_Common_Toast:PlayFadeOut()
  self.popupSystem.isFadeIn[self.index] = false
  self:PlayAnimation("Common_Out")
end

function c_UMG_Common_Toast:Common_Out_OnAnimationEnd()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Common_Toast:Common_In_OnAnimationEnd()
  self.popupSystem.isFadeIn[self.index] = true
end

function c_UMG_Common_Toast:OnHidden()
end

return c_UMG_Common_Toast
