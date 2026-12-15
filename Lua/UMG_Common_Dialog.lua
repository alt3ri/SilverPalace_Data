local UMG_Common_Dialog = UnLua.Class()

local function SetIsVisible(Widget, bShow)
  if not Widget then
    return
  end
  if bShow then
    if Widget.__name == "UButton" then
      Widget:SetVisibility(UE.ESlateVisibility.Visible)
    else
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function UMG_Common_Dialog:Construct()
  self.Button_Confirm.OnClicked:Add(self, self.OnClickedButtonConfirm)
  self.Button_Cancel.OnClicked:Add(self, self.OnClickedButtonCancel)
end

function UMG_Common_Dialog:Init(args)
  self.TextBlock_Title:SetText(args.title or "")
  self.TextBlock_Content:SetText(args.content or "")
  self.confirmCallBack = args.confirmCallBack
  self.cancelCallBack = args.cancelCallBack
  self.luaObject = args.luaObject
  SetIsVisible(self.Button_Confirm, self.confirmCallBack ~= nil or self.cancelCallBack == nil)
  SetIsVisible(self.Button_Cancel, self.cancelCallBack ~= nil)
end

function UMG_Common_Dialog:OnClickedButtonConfirm()
  if self.confirmCallBack then
    if self.luaObject then
      self.confirmCallBack(self.luaObject)
    else
      self.confirmCallBack()
    end
  end
  _SP.UIManager:HideCommonDialogWidget()
end

function UMG_Common_Dialog:OnClickedButtonCancel()
  if self.cancelCallBack then
    if self.luaObject then
      self.cancelCallBack(self.luaObject)
    else
      self.cancelCallBack()
    end
  end
  _SP.UIManager:HideCommonDialogWidget()
end

return UMG_Common_Dialog
