local UMG_Common_Toast = UnLua.Class()

function UMG_Common_Toast:Init(content)
  self.TextBlock_Content:SetText(content)
  self:PlayAnimation(self.FadeOut)
  _SP.Logger.Log(string.format("CommonToast:%s", content or ""))
end

function UMG_Common_Toast:OnFadeEnd()
  _SP.UIManager:HideToastWidget()
end

return UMG_Common_Toast
