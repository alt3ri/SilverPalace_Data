local c_UMG_Common_Top = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Top:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.CommonTitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.WBP_Common_Title)
  self.OnCloseBtnClicked = _SP.DeclarationUtil.LuaDelegate()
end

function c_UMG_Common_Top:OnUnInitialize()
  self.CommonTitleController = nil
  self:UnBindCloseBtnClick()
end

function c_UMG_Common_Top:OnShow()
end

function c_UMG_Common_Top:OnHidden()
end

function c_UMG_Common_Top:SetCommonTitle(imgPath, TextTitleID, TextSystemID)
  if self.CommonTitleController then
    self.CommonTitleController:SetCommonTitle(imgPath, TextTitleID, TextSystemID)
  end
end

function c_UMG_Common_Top:BindEvent_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.OnCloseBtnClicked then
    self.OnCloseBtnClicked:ExecuteIfBind()
  end
end

function c_UMG_Common_Top:BindCloseBtnClick(LuaObject, CallBack)
  if self.OnCloseBtnClicked then
    self.OnCloseBtnClicked:Bind(LuaObject, CallBack)
  end
end

function c_UMG_Common_Top:UnBindCloseBtnClick()
  if self.OnCloseBtnClicked then
    self.OnCloseBtnClicked:UnBind()
  end
end

return c_UMG_Common_Top
