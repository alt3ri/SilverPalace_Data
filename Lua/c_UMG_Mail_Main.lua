local c_UMG_Mail_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Mail_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Mail_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MailUISys = self:GetSubModuleSystem("MailUI")
  self.CurrencyCreateHandle = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1010400001)
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
end

function c_UMG_Mail_Main:OnUnInitialize()
  self.MailUISys.Delegate_MailCountUpdate:UnBind()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Mail_Main:OnShow()
  self.MailUISys.Delegate_MailCountUpdate:Bind(self, self.MailCountUpdate)
  self:SetWidgetLuaBindingValue("Switcher_PCOrPhone", 0)
  self.WidgetBP.Slot_PC_Toast:AddChild(self.ViewModel:GetWidgetBlueprintObject("UMG_Mail_Toast"))
  self:MailCountUpdate()
  self:AddRuleBtn()
end

function c_UMG_Mail_Main:AddRuleBtn()
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if TopInfoController then
    TopInfoController:SetFeatureKey("Mail")
  end
end

function c_UMG_Mail_Main:OnHidden()
  if self.SystemIconLoadDelegateId then
    _SP.LoadManager:ReleaseLoadHandle(self.SystemIconLoadDelegateId)
  end
  self.SystemIconLoadDelegateId = nil
  if self.SystemTextIconLoadDelegateId then
    _SP.LoadManager:ReleaseLoadHandle(self.SystemTextIconLoadDelegateId)
  end
  self.SystemTextIconLoadDelegateId = nil
  self:RemoveOperation()
end

function c_UMG_Mail_Main:MailCountUpdate()
  local MaxCount = self.MailUISys:GetMaxMailCount()
  local MailCount = self.MailUISys:GetMailCount()
  self:SetWidgetLuaBindingLocalizedText("Txt_Mail_Number_Text", 1010400012, nil, MailCount .. "/" .. MaxCount)
end

function c_UMG_Mail_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_Mail_Main:Button_Tips_OnButtonClicked()
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo("Mail")
  end
end

function c_UMG_Mail_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_Mail_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1011100009},
    {DescID = 1080100013},
    {DescID = 1080100011}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_Mail_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_Mail_Main:SetOperationOnGamepad(OperationListGamepad)
  if self.OperationController then
    self.OperationController:SetOperationOnGamepad(OperationListGamepad)
  end
end

return c_UMG_Mail_Main
